use super::*;

fn session() -> (NowherePackets, mpsc::Receiver<PacketBuf>) {
    let (out, receiver) = mpsc::channel(QUEUE);
    (
        NowherePackets {
            out,
            inbox: Arc::new(Mutex::new(Inbox {
                packets: VecDeque::new(),
                waker: None,
                closed: false,
                error: None,
            })),
            send_waker: Arc::new(Mutex::new(None)),
            closed: AtomicBool::new(false),
            cancel: tokio_util::sync::CancellationToken::new(),
        },
        receiver,
    )
}

fn sent(result: Poll<io::Result<()>>) {
    match result {
        Poll::Ready(result) => result.unwrap(),
        Poll::Pending => panic!("uncongested send did not queue the packet"),
    }
}

#[test]
fn one_session_writes_every_target_and_port_before_the_payload() {
    let (session, mut receiver) = session();
    let mut cx = Context::from_waker(Waker::noop());
    for (destination, header) in [
        (
            Address::new("192.0.2.7", 0x1234),
            vec![1, 192, 0, 2, 7, 0x12, 0x34],
        ),
        (
            Address::new("2001:db8::7", 5300),
            vec![
                4, 0x20, 1, 0x0d, 0xb8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7, 0x14, 0xb4,
            ],
        ),
        (
            Address::new("dns.example", 53),
            b"\x03\x0bdns.example\x00\x35".to_vec(),
        ),
    ] {
        let mut payload = PacketBuf::from_slice(b"\x00payload\xff");
        sent(session.poll_send(&mut cx, &mut payload, &destination));
        assert!(payload.is_empty());
        let wire = receiver.try_recv().unwrap();
        assert_eq!(&wire.as_slice()[..header.len()], header);
        assert_eq!(&wire.as_slice()[header.len()..], b"\x00payload\xff");
    }
}

#[test]
fn responses_use_each_wire_source_and_deliver_only_its_payload() {
    let (session, _receiver) = session();
    let mut cx = Context::from_waker(Waker::noop());
    for (wire, source, expected) in [
        (
            &b"\x01\xc0\x00\x02\x09\x14\xe9reply"[..],
            Address::new("192.0.2.9", 5353),
            &b"reply"[..],
        ),
        (
            &b"\x03\x0bdns.example\x00\x35"[..],
            Address::new("dns.example", 53),
            &b""[..],
        ),
        (
            &b"\x04\x20\x01\x0d\xb8\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x09\x01\xbbv6"[..],
            Address::new("2001:db8::9", 443),
            &b"v6"[..],
        ),
    ] {
        lock(&session.inbox)
            .packets
            .push_back(decode_packet(wire).unwrap());
        let mut out = PacketBuf::take();
        match session.poll_recv(&mut cx, &mut out) {
            Poll::Ready(result) => assert_eq!(result.unwrap(), source),
            Poll::Pending => panic!("queued response was not delivered"),
        }
        assert_eq!(out.as_slice(), expected);
    }
}

#[test]
fn wire_length_limit_includes_address_and_accepts_the_exact_boundary() {
    let (session, mut receiver) = session();
    let mut cx = Context::from_waker(Waker::noop());
    let destination = Address::new("192.0.2.7", 53);
    let length = u16::MAX as usize - 7;
    let mut payload = PacketBuf::from_slice(&vec![0x5a; length]);
    sent(session.poll_send(&mut cx, &mut payload, &destination));
    assert_eq!(receiver.try_recv().unwrap().len(), u16::MAX as usize);
    let mut payload = PacketBuf::from_slice(&vec![0x5a; length + 1]);
    match session.poll_send(&mut cx, &mut payload, &destination) {
        Poll::Ready(Err(error)) => assert_eq!(error.kind(), io::ErrorKind::InvalidInput),
        _ => panic!("oversized addressed datagram was accepted"),
    }
    assert_eq!(payload.len(), length + 1);
    assert!(receiver.try_recv().is_err());
}

#[test]
fn backpressure_preserves_payload_and_retry_does_not_prepend_twice() {
    let (session, mut receiver) = session();
    let mut cx = Context::from_waker(Waker::noop());
    let destination = Address::new("192.0.2.7", 53);
    for _ in 0..QUEUE {
        sent(session.poll_send(&mut cx, &mut PacketBuf::from_slice(b"queued"), &destination));
    }
    let mut payload = PacketBuf::from_slice(b"retry");
    assert!(
        session
            .poll_send(&mut cx, &mut payload, &destination)
            .is_pending()
    );
    assert_eq!(payload.as_slice(), b"retry");
    assert!(lock(&session.send_waker).is_some());
    receiver.try_recv().unwrap();
    sent(session.poll_send(&mut cx, &mut payload, &destination));
    for _ in 1..QUEUE {
        receiver.try_recv().unwrap();
    }
    assert_eq!(
        receiver.try_recv().unwrap().as_slice(),
        b"\x01\xc0\x00\x02\x07\x00\x35retry"
    );
}

#[test]
fn malformed_addresses_do_not_queue_or_deliver_packets() {
    let (session, mut receiver) = session();
    let mut cx = Context::from_waker(Waker::noop());
    for destination in [
        Address::new("192.0.2.1", 0),
        Address::new("bad..example", 53),
        Address::new("-bad.example", 53),
        Address::new("é.example", 53),
        Address::new(&format!("{}.example", "a".repeat(64)), 53),
    ] {
        let mut payload = PacketBuf::from_slice(b"untouched");
        assert!(matches!(
            session.poll_send(&mut cx, &mut payload, &destination),
            Poll::Ready(Err(_))
        ));
        assert_eq!(payload.as_slice(), b"untouched");
    }
    assert!(receiver.try_recv().is_err());
    for wire in [
        &b""[..],
        &b"\x01\x7f"[..],
        &b"\x03\x01a\x00"[..],
        &b"\x01\x7f\x00\x00\x01\x00\x00"[..],
    ] {
        assert!(decode_packet(wire).is_err());
    }
}
