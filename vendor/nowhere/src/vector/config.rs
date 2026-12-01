// Copyright (C) 2026 NodePassProject <https://github.com/NodePassProject>
// SPDX-License-Identifier: GPL-3.0-only

//! Validated `vector://` URL parsing with first-value query semantics.

use std::collections::HashMap;
use std::time::Duration;

use anyhow::{Context, Result, anyhow, bail};
use url::Url;

use crate::common::{
    CarrierEndpoint, DialPolicy, ServiceEndpoint, SocksCredentials, decode_query_component,
    format_host_port, parse_host_port, parse_rate, parse_socks_value, query_first,
    query_first_with_unlisted,
};
use crate::protocol::Credentials;
use crate::transport::{MorphKeys, parse_morph};

const VECTOR_CLIENT_QUERY_KEYS: &[&str] = &[
    "sni",
    "pin",
    "rate",
    "etar",
    "morph",
    "grade",
    "cipher",
    // Concord: per-node timeouts and prelude policies, read by the client
    // configuration below; only the selected carrier's prelude key is parsed.
    "handshake-timeout",
    "setup-timeout",
    "tcp-prelude",
    "udp-prelude",
];

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub(crate) enum CarrierMode {
    Tcp,
    Udp,
}

impl CarrierMode {
    pub(crate) const fn carrier(self) -> crate::protocol::Carrier {
        match self {
            Self::Tcp => crate::protocol::Carrier::TlsTcp,
            Self::Udp => crate::protocol::Carrier::Quic,
        }
    }
}

#[derive(Clone, Debug)]
// Concord: public so Concord's proxy crate can hold a parsed client configuration; its
// fields stay crate-visible and it is built through `from_probe_url`.
pub struct PortalClientConfig {
    pub(crate) handshake_timeout: Duration,
    // Concord: flow-setup timeout for this client; 0 in the URL leaves the
    // `NOW_FLOW_SETUP_TIMEOUT` default (20 s) in place.
    pub(crate) setup_timeout: Duration,
    pub(crate) remote: ServiceEndpoint,
    pub(crate) net: CarrierMode,
    pub(crate) morph_keys: Option<MorphKeys>,
    pub(crate) sni: Option<String>,
    pub(crate) pin: Option<String>,
    pub(crate) dial_policy: DialPolicy,
}

impl PortalClientConfig {
    pub(crate) fn parse(url: &Url, query: &HashMap<String, String>) -> Result<Self> {
        let context = match url.scheme() {
            "vector" => "vector endpoint",
            "egress" => "egress endpoint",
            "nowhere" => "share link endpoint",
            _ => bail!("unsupported client URL scheme"),
        };
        if url.password().is_some() || url.fragment().is_some() {
            bail!("invalid URL password or fragment");
        }
        let remote = ServiceEndpoint::parse(url, false, context)?;
        let net = match url.scheme() {
            "vector" => {
                if !url.path().is_empty() && remote.has_tcp() && remote.has_udp() {
                    bail!("{context}: path must declare exactly one carrier");
                }
                if remote.has_tcp() {
                    CarrierMode::Tcp
                } else {
                    CarrierMode::Udp
                }
            }
            "egress" => {
                if url.path().is_empty() {
                    CarrierMode::Udp
                } else if remote.has_tcp() != remote.has_udp() {
                    if remote.has_tcp() {
                        CarrierMode::Tcp
                    } else {
                        CarrierMode::Udp
                    }
                } else {
                    bail!("{context}: path must declare exactly one carrier");
                }
            }
            "nowhere" => match query.get("net").map(String::as_str) {
                None | Some("tcp" | "udp") => CarrierMode::Tcp,
                Some(_) => bail!("share link net must be tcp or udp"),
            },
            _ => bail!("unsupported client URL scheme"),
        };
        let morph = parse_morph(query).map_err(|error| anyhow::anyhow!("{context}: {error}"))?;
        // Concord: let the selected carrier's URL policy override its environment
        // without validating the unused carrier or prechecking the environment.
        let morph_keys = morph
            .map(|(grade, cipher)| {
                MorphKeys::from_url_for_carrier(url, cipher, grade, net.carrier())
            })
            .transpose()?;
        let sni = query
            .get("sni")
            .filter(|value| !value.is_empty() && value.as_str() != "none")
            .map(|value| {
                if !value.is_ascii()
                    || value.len() > 253
                    || value.contains([':', '[', ']'])
                    || value.parse::<std::net::IpAddr>().is_ok()
                {
                    bail!("{context}: sni must be an ASCII DNS name");
                }
                Ok(value.to_owned())
            })
            .transpose()?;
        let pin = query
            .get("pin")
            .filter(|value| !value.is_empty() && value.as_str() != "none")
            .cloned();
        if pin.as_ref().is_some_and(|pin| {
            pin.len() != 64
                || !pin
                    .bytes()
                    .all(|c| c.is_ascii_digit() || (b'a'..=b'f').contains(&c))
        }) {
            bail!("pin must be 64 lowercase hex characters");
        }
        Ok(Self {
            handshake_timeout: match timeout_ms(query, "handshake-timeout", context)? {
                Some(ms) => Duration::from_millis(ms),
                None => crate::common::read_handshake_timeout(&mut crate::common::env_value, url)?,
            },
            setup_timeout: timeout_ms(query, "setup-timeout", context)?
                .map(Duration::from_millis)
                .unwrap_or_else(crate::common::flow_setup_timeout),
            remote,
            net,
            morph_keys,
            sni,
            pin,
            dial_policy: DialPolicy::default(),
        })
    }

    fn parse_vector_url(
        url: &Url,
    ) -> Result<(Self, Credentials, [i32; 2], Option<SocksListenConfig>)> {
        if url.scheme() != "vector" {
            bail!("probe requires vector://");
        }
        let mut socks = None;
        let query = query_first_with_unlisted(url, VECTOR_CLIENT_QUERY_KEYS, |key, raw| {
            if key == "in" && socks.is_none() {
                let ingress = SocksListenConfig::parse(raw);
                if ingress.is_err() {
                    decode_query_component(raw, "query value")?;
                }
                socks = Some(ingress);
            }
            Ok(())
        })?;
        let rates = [parse_rate(&query, "rate")?, parse_rate(&query, "etar")?];
        let socks = socks.transpose()?;
        let credentials = Credentials::new(url)?;
        let portal = Self::parse(url, &query)?;
        Ok((portal, credentials, rates, socks))
    }

    // Concord: public so Concord's proxy crate can parse a `vector://` URL into a client
    // configuration and credentials without the `Vector` runtime.
    pub fn from_probe_url(url: &Url) -> Result<(Self, Credentials)> {
        let (portal, credentials, _, _) = Self::parse_vector_url(url)?;
        Ok((portal, credentials))
    }

    pub(crate) fn from_fingerprint_url(url: &Url) -> Result<Self> {
        if url.scheme() != "nowhere" {
            bail!("fingerprint requires a nowhere:// share link");
        }
        Credentials::validated_shared_key(url, "Fingerprint configuration")?;
        if !url.path().is_empty() {
            bail!("share links require HOST:PORT without carrier paths");
        }
        let mut clean = url.clone();
        clean.set_fragment(None);
        let query = query_first(&clean, &["net", "morph", "grade", "cipher", "sni"])?;
        if !query.contains_key("morph") {
            bail!("fingerprint requires morph=0 or morph=1");
        }
        Self::parse(&clean, &query)
    }

    // Concord: public so Concord's proxy crate can report the endpoint a client dials.
    pub fn endpoint(&self) -> String {
        self.remote.canonical()
    }

    pub(crate) fn host(&self) -> &str {
        &self.remote.host
    }

    pub(crate) fn tcp_endpoint(&self) -> Option<CarrierEndpoint> {
        self.remote.tcp
    }

    pub(crate) fn udp_endpoint(&self) -> Option<CarrierEndpoint> {
        self.remote.udp
    }
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub(crate) struct SocksListenConfig {
    pub(super) host: String,
    pub(super) port: u16,
    pub(super) credentials: Option<SocksCredentials>,
}

impl SocksListenConfig {
    fn parse(raw: &str) -> Result<Self> {
        let (endpoint, credentials) = parse_socks_value(raw)?;
        let (host, port) = parse_host_port(&endpoint, "SOCKS ingress", true)?;
        Ok(Self {
            host,
            port,
            credentials,
        })
    }

    pub(super) fn endpoint(&self) -> String {
        format_host_port(&self.host, self.port)
    }
}

#[derive(Clone, Debug)]
pub(crate) struct VectorConfig {
    pub(crate) portal: PortalClientConfig,
    pub(super) rate_mbps: i32,
    pub(super) etar_mbps: i32,
    pub(super) socks: SocksListenConfig,
}

impl std::ops::Deref for VectorConfig {
    type Target = PortalClientConfig;
    fn deref(&self) -> &Self::Target {
        &self.portal
    }
}

impl VectorConfig {
    pub(super) fn from_url(url: &Url) -> Result<(Self, Credentials)> {
        let (portal, credentials, [rate_mbps, etar_mbps], socks) =
            PortalClientConfig::parse_vector_url(url)?;
        let socks = socks.context("Vector configuration: in parameter is required")?;
        Ok((
            Self {
                portal,
                rate_mbps,
                etar_mbps,
                socks,
            },
            credentials,
        ))
    }

    pub(crate) fn portal_client_config(&self) -> PortalClientConfig {
        self.portal.clone()
    }

    pub(super) fn effective_url(&self) -> String {
        format!(
            "vector://{}?in={}&sni={}&pin={}&{}&rate={}&etar={}",
            self.endpoint(),
            self.socks.endpoint(),
            self.sni.as_deref().unwrap_or(self.host()),
            self.pin.as_deref().unwrap_or("none"),
            MorphKeys::effective_query(self.morph_keys.as_ref()),
            self.rate_mbps,
            self.etar_mbps,
        )
    }
}

// Concord: a timeout query value in milliseconds; absent or 0 leaves the
// default in place, anything else must stay within 0..=300000.
fn timeout_ms(query: &HashMap<String, String>, key: &str, context: &str) -> Result<Option<u64>> {
    let Some(raw) = query.get(key) else {
        return Ok(None);
    };
    let value: u64 = raw
        .parse()
        .ok()
        .filter(|value| *value <= 300_000)
        .ok_or_else(|| anyhow!("{context}: {key} must be between 0 and 300000 milliseconds"))?;
    Ok(if value == 0 { None } else { Some(value) })
}

#[cfg(test)]
#[path = "../tests/vector/config.rs"]
mod tests;
