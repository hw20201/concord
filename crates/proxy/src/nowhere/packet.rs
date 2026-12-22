use std::collections::VecDeque;
use std::io;
use std::sync::Arc;
use std::sync::Mutex;
use std::sync::atomic::{AtomicBool, Ordering};
use std::task::{Context, Poll, Waker};

use concord_common::addr_codec::{MAX_ADDR_LEN, SOCKS};
use concord_common::{Address, PacketBuf, PacketSession, Tasks};
use nowhere::UdpTunnel;
use tokio::sync::mpsc;

use crate::util::lock;

/// Datagrams a session holds before its reader takes them or its pump runs.
const QUEUE: usize = 64;

struct Received {
    source: Address,
    payload: PacketBuf,
}

struct Inbox {
    packets: VecDeque<Received>,
    waker: Option<Waker>,
    closed: bool,
    error: Option<(io::ErrorKind, String)>,
}

/// A pump owns one multi-target UDP flow, with an address on every datagram.
/// Queued packets retain pooled storage and drop the oldest when the reader falls behind.
pub(crate) struct NowherePackets {
    out: mpsc::Sender<PacketBuf>,
    inbox: Arc<Mutex<Inbox>>,
    send_waker: Arc<Mutex<Option<Waker>>>,
    closed: AtomicBool,
    cancel: tokio_util::sync::CancellationToken,
}

impl NowherePackets {
    pub(crate) fn new(tunnel: UdpTunnel, tasks: &Tasks) -> Self {
        let (out, rx) = mpsc::channel(QUEUE);
        let inbox = Arc::new(Mutex::new(Inbox {
            packets: VecDeque::new(),
            waker: None,
            closed: false,
            error: None,
        }));
        let send_waker = Arc::new(Mutex::new(None));
        let session = NowherePackets {
            out,
            inbox: inbox.clone(),
            send_waker: send_waker.clone(),
            closed: AtomicBool::new(false),
            cancel: tunnel.cancellation(),
        };
        tasks.spawn(pump(tunnel, rx, inbox, send_waker));
        session
    }
}

async fn pump(
    mut tunnel: UdpTunnel,
    mut rx: mpsc::Receiver<PacketBuf>,
    inbox: Arc<Mutex<Inbox>>,
    send_waker: Arc<Mutex<Option<Waker>>>,
) {
    let cancel = tunnel.cancellation();
    let mut buf = Vec::new();
    let error = loop {
        let (sender, receiver) = tunnel.split_mut();
        tokio::select! {
            _ = cancel.cancelled() => break None,
            received = receiver.recv_into(&mut buf) => {
                match received {
                    Ok(Some(packet)) => {
                        let Ok(packet) = decode_packet(packet.payload(&buf)) else {
                            continue;
                        };
                        let waker = {
                            let mut inbox = lock(&inbox);
                            if inbox.packets.len() >= QUEUE {
                                inbox.packets.pop_front();
                            }
                            inbox.packets.push_back(packet);
                            inbox.waker.take()
                        };
                        if let Some(waker) = waker {
                            waker.wake();
                        }
                    }
                    Ok(None) => break None,
                    Err(err) => break Some(io::Error::other(err)),
                }
            }
            payload = rx.recv() => {
                if let Some(waker) = lock(&send_waker).take() {
                    waker.wake();
                }
                let Some(payload) = payload else {
                    break None;
                };
                let sent = tokio::select! {
                    _ = cancel.cancelled() => break None,
                    sent = sender.send(payload.as_slice()) => sent,
                };
                match sent {
                    Ok(true) => {},
                    Ok(false) => break Some(io::Error::other("nowhere: UDP datagram too large")),
                    Err(err) => break Some(io::Error::other(err)),
                }
            }
        }
    };
    tunnel.close().await;
    {
        let mut inbox = lock(&inbox);
        inbox.closed = true;
        inbox.error = error.map(|err| (err.kind(), err.to_string()));
        if let Some(waker) = inbox.waker.take() {
            waker.wake();
        }
    }
    if let Some(waker) = lock(&send_waker).take() {
        waker.wake();
    }
}

fn closed_error() -> io::Error {
    io::Error::new(io::ErrorKind::BrokenPipe, "nowhere: UDP tunnel closed")
}

// The shared SOCKS codec writes borrowed domains; these are Nowhere's stricter DNS rules.
fn validate_address(address: &Address) -> io::Result<()> {
    let valid_domain = address.domain().is_none_or(|host| {
        !host.is_empty()
            && host.len() <= 253
            && host.split('.').all(|label| {
                !label.is_empty()
                    && label.len() <= 63
                    && !label.starts_with('-')
                    && !label.ends_with('-')
                    && label
                        .bytes()
                        .all(|byte| byte.is_ascii_alphanumeric() || byte == b'-')
            })
    });
    if address.port() == 0 || !valid_domain {
        return Err(io::Error::new(
            io::ErrorKind::InvalidInput,
            "nowhere: invalid UDP address",
        ));
    }
    Ok(())
}

fn decode_packet(bytes: &[u8]) -> io::Result<Received> {
    let (source, length) = SOCKS.parse(bytes)?.ok_or_else(|| {
        io::Error::new(io::ErrorKind::InvalidData, "nowhere: truncated UDP address")
    })?;
    validate_address(&source)?;
    let payload = bytes.get(length..).ok_or_else(|| {
        io::Error::new(io::ErrorKind::InvalidData, "nowhere: truncated UDP address")
    })?;
    Ok(Received {
        source,
        payload: PacketBuf::from_slice(payload),
    })
}

impl PacketSession for NowherePackets {
    fn poll_send_with(
        &self,
        cx: &mut Context<'_>,
        _ticket: Option<&mut concord_common::waiters::Ticket>,
        pkt: &mut PacketBuf,
        dst: &Address,
    ) -> Poll<io::Result<()>> {
        if self.closed.load(Ordering::Relaxed) || self.cancel.is_cancelled() {
            return Poll::Ready(Err(closed_error()));
        }
        validate_address(dst)?;
        let mut header = [0; MAX_ADDR_LEN];
        let length = SOCKS.write_into(dst, &mut header)?;
        let header = header.get(..length).ok_or_else(|| {
            io::Error::new(io::ErrorKind::InvalidInput, "nowhere: invalid UDP address")
        })?;
        // The u16 wire length includes Address || Payload, for both UoT and QUIC.
        if length + pkt.len() > u16::MAX as usize {
            return Poll::Ready(Err(io::Error::new(
                io::ErrorKind::InvalidInput,
                "nowhere: UDP datagram too large",
            )));
        }
        // Register under the same lock the pump takes after freeing a channel slot.
        let mut waker = lock(&self.send_waker);
        match self.out.try_reserve() {
            Ok(permit) => {
                pkt.prepend(length).copy_from_slice(header);
                permit.send(std::mem::replace(pkt, PacketBuf::take()));
                Poll::Ready(Ok(()))
            }
            Err(mpsc::error::TrySendError::Full(_)) => {
                *waker = Some(cx.waker().clone());
                Poll::Pending
            }
            Err(mpsc::error::TrySendError::Closed(_)) => Poll::Ready(Err(closed_error())),
        }
    }

    fn poll_recv(&self, cx: &mut Context<'_>, out: &mut PacketBuf) -> Poll<io::Result<Address>> {
        let mut inbox = lock(&self.inbox);
        if let Some(mut packet) = inbox.packets.pop_front() {
            std::mem::swap(out, &mut packet.payload);
            return Poll::Ready(Ok(packet.source));
        }
        if let Some((kind, message)) = &inbox.error {
            return Poll::Ready(Err(io::Error::new(*kind, message.clone())));
        }
        if inbox.closed || self.closed.load(Ordering::Relaxed) {
            return Poll::Ready(Err(closed_error()));
        }
        inbox.waker = Some(cx.waker().clone());
        Poll::Pending
    }

    fn headroom(&self) -> usize {
        MAX_ADDR_LEN
    }

    fn close(&self) {
        self.closed.store(true, Ordering::Relaxed);
        self.cancel.cancel();
        if let Some(waker) = lock(&self.send_waker).take() {
            waker.wake();
        }
        if let Some(waker) = lock(&self.inbox).waker.take() {
            waker.wake();
        }
    }
}

#[cfg(test)]
#[path = "tests/packet.rs"]
mod tests;
