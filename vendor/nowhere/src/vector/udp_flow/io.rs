// Copyright (C) 2026 NodePassProject <https://github.com/NodePassProject>
// SPDX-License-Identifier: GPL-3.0-only

//! UDP packet ownership, transport I/O, and byte accounting.

use std::ops::Range;
use std::sync::atomic::Ordering;

use anyhow::{Result, bail};
use tokio::io::AsyncWriteExt;

use crate::common::{BudgetedDatagram, UdpDatagramSend};
use crate::protocol::{UDP_PACKET_MAX, validate_target, write_udp_packet};

use super::{UdpReceiveTransport, UdpSendTransport, UdpTunnelReceiver, UdpTunnelSender};

impl UdpTunnelSender {
    pub async fn send(&mut self, payload: &[u8]) -> Result<bool> {
        if self.cancel.is_cancelled() {
            bail!("UDP Flow closed");
        }
        if payload.len() > UDP_PACKET_MAX {
            return Ok(false);
        }
        let sent = match &mut self.transport {
            UdpSendTransport::Stream { writer, .. } => {
                write_udp_packet(writer, payload).await?;
                writer.flush().await?;
                true
            }
            UdpSendTransport::Quic {
                connection,
                id,
                packet_id,
            } => {
                crate::common::send_quic_udp_packet(&connection.connection, *id, packet_id, payload)
                    .await?
                    == UdpDatagramSend::Sent
            }
        };
        if sent && self.account {
            self.stats
                .udp_upload_bytes
                .fetch_add(payload.len() as u64, Ordering::Relaxed);
        }
        Ok(sent)
    }
}

impl UdpTunnelReceiver {
    pub async fn recv_into(&mut self, payload: &mut Vec<u8>) -> Result<Option<ReceivedUdpPacket>> {
        while let Some(packet) = self.recv_body(payload).await? {
            if self.account && validate_target(packet.payload(payload)).is_err() {
                continue;
            }
            if self.account {
                self.stats
                    .udp_download_bytes
                    .fetch_add(packet.len() as u64, Ordering::Relaxed);
            }
            return Ok(Some(packet));
        }
        Ok(None)
    }

    pub(crate) async fn recv_body(
        &mut self,
        payload: &mut Vec<u8>,
    ) -> Result<Option<ReceivedUdpPacket>> {
        tokio::select! {
            biased;
            _ = self.cancel.cancelled() => Ok(None),
            packet = async {
                match &mut self.transport {
                    UdpReceiveTransport::Stream { reader, framing } => {
                        Ok(framing.read_packet(reader, payload).await?
                            .map(|size| ReceivedUdpPacket::Buffered(0..size)))
                    }
                    UdpReceiveTransport::Quic(datagrams) => {
                        Ok(datagrams.recv().await.map(ReceivedUdpPacket::Owned))
                    }
                }
            } => packet,
        }
    }
}

// Concord: public packet ownership is part of the embedding client surface.
pub enum ReceivedUdpPacket {
    Buffered(Range<usize>),
    Owned(BudgetedDatagram),
}

impl ReceivedUdpPacket {
    pub fn len(&self) -> usize {
        match self {
            Self::Buffered(range) => range.len(),
            Self::Owned(bytes) => bytes.payload.len(),
        }
    }

    // Concord: pairs the public length query with an emptiness query.
    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }

    pub fn payload<'a>(&'a self, buffer: &'a [u8]) -> &'a [u8] {
        match self {
            Self::Buffered(range) => &buffer[range.clone()],
            Self::Owned(bytes) => &bytes.payload,
        }
    }
}

#[cfg(test)]
#[path = "../../tests/vector/udp_flow/io.rs"]
mod tests;

// Concord: covers the public emptiness query for both packet ownership forms.
#[cfg(test)]
mod packet_api_tests {
    use std::sync::Arc;

    use bytes::Bytes;
    use tokio::sync::Semaphore;

    use super::*;

    #[test]
    fn buffered_packets_report_empty_and_nonempty_payloads() {
        assert!(ReceivedUdpPacket::Buffered(3..3).is_empty());
        assert!(!ReceivedUdpPacket::Buffered(3..4).is_empty());
    }

    #[test]
    fn owned_packets_report_empty_and_nonempty_payloads() {
        let budget = Arc::new(Semaphore::new(7));
        for (payload, empty) in [
            (Bytes::new(), true),
            (Bytes::from_static(b"payload"), false),
        ] {
            let permit = crate::common::reserve_udp_budget(budget.clone(), payload.len()).unwrap();
            let packet = ReceivedUdpPacket::Owned(BudgetedDatagram::new(payload, permit));
            assert_eq!(packet.is_empty(), empty);
        }
    }
}
