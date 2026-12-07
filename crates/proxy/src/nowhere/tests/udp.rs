#![allow(
    clippy::disallowed_methods,
    reason = "the fixture accepts one loopback TLS carrier"
)]

use std::future::poll_fn;

use concord_common::{DialCx, Initiator, PacketBuf};
use concord_tls::TrustStore;
use sha2::{Digest, Sha256};
use tokio::io::{AsyncReadExt, AsyncWriteExt};
use tokio::net::TcpListener;
use tokio_rustls::TlsAcceptor;

use super::*;
use crate::testing::{test_env, test_tasks};

#[tokio::test]
async fn a_real_uot_session_has_addressless_setup_and_per_packet_targets_and_reply_sources() {
    tokio::time::timeout(Duration::from_secs(10), async {
        let made = rcgen::generate_simple_self_signed(vec!["localhost".into()]).unwrap();
        let pin = hex::encode(Sha256::digest(made.cert.der().as_ref()));
        let mut tls = rustls::ServerConfig::builder_with_provider(Arc::new(
            rustls::crypto::aws_lc_rs::default_provider(),
        ))
        .with_protocol_versions(&[&rustls::version::TLS13])
        .unwrap()
        .with_no_client_auth()
        .with_single_cert(
            vec![made.cert.der().clone()],
            rustls::pki_types::PrivatePkcs8KeyDer::from(made.signing_key.serialize_der()).into(),
        )
        .unwrap();
        tls.alpn_protocols = vec![nowhere::ALPN.to_vec()];
        let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let port = listener.local_addr().unwrap().port();
        let server = tokio::spawn(async move {
            let (tcp, _) = listener.accept().await.unwrap();
            let mut stream = TlsAcceptor::from(Arc::new(tls)).accept(tcp).await.unwrap();
            let mut authentication = [0; 16];
            stream.read_exact(&mut authentication).await.unwrap();
            assert_eq!(stream.read_u8().await.unwrap(), 1, "UDP setup is just 01");
            stream.write_all(&[0]).await.unwrap();
            stream.flush().await.unwrap();
            for (request, reply) in [
                (&b"\x03\x0bdns.example\x00\x35question"[..], &b"\x01\xc0\x00\x02\x09\x14\xe9answer"[..]),
                (&b"\x01\xc0\x00\x02\x07\x12\x34question"[..], &b"\x04\x20\x01\x0d\xb8\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x09\x01\xbbanswer"[..]),
                (&b"\x04\x20\x01\x0d\xb8\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x07\x14\xb4question"[..], &b"\x03\x0brep.example\x00\x63answer"[..]),
            ] {
                let length = stream.read_u16().await.unwrap();
                let mut frame = vec![0; usize::from(length)];
                stream.read_exact(&mut frame).await.unwrap();
                assert_eq!(frame, request, "UoT length must include this packet's full address");
                // A malformed addressed response must not hide the next valid datagram.
                stream.write_all(&[0, 2, 1, 0]).await.unwrap();
                stream.write_u16(reply.len() as u16).await.unwrap();
                stream.write_all(reply).await.unwrap();
                stream.flush().await.unwrap();
            }
        });
        let def = super::tests::def(serde_json::json!({
            "name": "uot-fixture", "type": "nowhere", "server": "127.0.0.1",
            "port": port, "password": "0123456789abcdef0123456789abcdef",
            "sni": "localhost", "pin": pin, "morph": false, "udp": true,
        }));
        let concord_config::proxy::ProxyKind::Nowhere(opts) = &def.kind else {
            panic!("fixture is not Nowhere")
        };
        let node = build(&def, opts, &BuildCtx::new(TrustStore::new(b"", Vec::new()), test_tasks())).unwrap();
        let env = test_env();
        let cx = DialCx::new(&env, Initiator::App, None);
        // The hint differs from every request and every reply, including the address family.
        let session = node.associate(&cx, &Address::new("hint.example", 9)).await.unwrap();
        assert!(node.multi_destination_udp());
        for (destination, source) in [
            (Address::new("dns.example", 53), Address::new("192.0.2.9", 5353)),
            (Address::new("192.0.2.7", 0x1234), Address::new("2001:db8::9", 443)),
            (Address::new("2001:db8::7", 5300), Address::new("rep.example", 99)),
        ] {
            let mut packet = PacketBuf::from_slice(b"question");
            poll_fn(|cx| session.poll_send(cx, &mut packet, &destination)).await.unwrap();
            let mut response = PacketBuf::take();
            let actual = poll_fn(|cx| session.poll_recv(cx, &mut response)).await.unwrap();
            assert_eq!(actual, source);
            assert_eq!(response.as_slice(), b"answer");
        }
        session.close();
        server.await.unwrap();
        node.reset_sessions();
    }).await.unwrap();
}
