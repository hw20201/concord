use super::super::ranges::excluded_uids;
use super::dns_table;
use super::{Family, RuleAction, RulePriority, RuleRange, RuleSpec};
use crate::options::{Prefix, TunOptions};
use crate::redirect::Marks;

/// sing-tun's chain when connections are told apart by mark (`tun_linux.go:805-882`): the filters
/// are nftables' then, and a rule after the main table's takes what that has no route for.
pub(super) fn mark_rules(
    opt: &TunOptions,
    table: u32,
    range: RuleRange,
    marks: &Marks,
) -> Vec<RuleSpec> {
    let carried = [
        (Family::V4, !opt.inet4_address.is_empty()),
        (Family::V6, !opt.inet6_address.is_empty()),
    ];
    if !carried.iter().any(|(_, carried)| *carried) {
        return Vec::new();
    }
    let mask = marks.mask();
    let [(_, p4), (_, p6)] = carried;
    let mut cur = Cursor {
        p4,
        p6,
        v4: range.start,
        v6: range.start,
        rules: Vec::new(),
    };
    cur.both(RuleAction::Goto(range.end), |rule| {
        rule.fwmark = Some((marks.output(), mask));
    });
    cur.next();
    for (family, carried) in carried {
        if carried {
            cur.push(family, RuleAction::Table(table), |rule| {
                rule.fwmark = Some((marks.input(), mask));
            });
        } else if opt.strict_route {
            cur.push(family, RuleAction::Unreachable, |_| {});
        }
    }
    let mut rules = cur.finish(range);
    for (family, carried) in carried {
        if carried {
            let mut rule = RuleSpec::new(
                family,
                RulePriority::Fixed(marks.fallback_rule_index()),
                RuleAction::Table(table),
            );
            rule.invert = true;
            rule.fwmark = Some((marks.output(), mask));
            rules.push(rule);
        }
    }
    rules
}

/// sing-tun's one rule without `auto_route` (`tun_linux.go:769-779`).
pub(super) fn oif_rule(options: &TunOptions, name: &str, table: u32) -> Option<RuleSpec> {
    if options.inet6_address.is_empty() {
        return None;
    }
    let mut rule = RuleSpec::new(
        Family::V6,
        RulePriority::FromTable,
        RuleAction::Table(table),
    );
    rule.oif = Some(name.to_owned());
    Some(rule)
}

struct Cursor {
    p4: bool,
    p6: bool,
    v4: u32,
    v6: u32,
    rules: Vec<RuleSpec>,
}

impl Cursor {
    fn push(&mut self, family: Family, action: RuleAction, build: impl FnOnce(&mut RuleSpec)) {
        let priority = if family == Family::V4 {
            self.v4
        } else {
            self.v6
        };
        let mut rule = RuleSpec::new(family, RulePriority::Fixed(priority), action);
        build(&mut rule);
        self.rules.push(rule);
    }

    fn both(&mut self, action: RuleAction, build: impl Fn(&mut RuleSpec)) {
        if self.p4 {
            self.push(Family::V4, action, &build);
        }
        if self.p6 {
            self.push(Family::V6, action, &build);
        }
    }

    fn next(&mut self) {
        if self.p4 {
            self.v4 += 1;
        }
        if self.p6 {
            self.v6 += 1;
        }
    }

    fn push_filters(&mut self, options: &TunOptions, end: u32) {
        let before = self.rules.len();
        for uid in excluded_uids(&options.include_uid, &options.exclude_uid) {
            self.both(RuleAction::Goto(end), |r| {
                r.uid_range = Some((uid.start, uid.end))
            });
        }
        for port in &options.exclude_src_port {
            self.both(RuleAction::Goto(end), |r| {
                r.sport = Some((port.start as u16, port.end as u16))
            });
        }
        for port in &options.exclude_dst_port {
            self.both(RuleAction::Goto(end), |r| {
                r.dport = Some((port.start as u16, port.end as u16))
            });
        }
        if self.rules.len() > before {
            self.next();
        }

        if !options.include_interface.is_empty() {
            let group_start = self.rules.len();
            for iface in &options.include_interface {
                self.both(RuleAction::Goto(0), |rule| rule.iif = Some(iface.clone()));
            }
            let group_end = self.rules.len();
            self.next();
            self.both(RuleAction::Goto(end), |_| {});
            self.next();
            let (land4, land6) = (self.v4, self.v6);
            self.both(RuleAction::Nop, |_| {});
            for rule in self.rules.iter_mut().take(group_end).skip(group_start) {
                rule.action = RuleAction::Goto(if rule.family == Family::V4 {
                    land4
                } else {
                    land6
                });
            }
            self.next();
        } else if !options.exclude_interface.is_empty() {
            for iface in &options.exclude_interface {
                self.both(RuleAction::Goto(end), |rule| rule.iif = Some(iface.clone()));
            }
            self.next();
        }

        if options.strict_route {
            if !self.p4 {
                self.push(Family::V4, RuleAction::Unreachable, |_| {});
            }
            if !self.p6 {
                self.push(Family::V6, RuleAction::Unreachable, |_| {});
            }
        }
    }

    fn finish(mut self, range: RuleRange) -> Vec<RuleSpec> {
        self.v4 = range.end;
        self.v6 = range.end;
        self.both(RuleAction::Nop, |_| {});
        self.rules
    }
}

pub(super) fn build_rules(
    opt: &TunOptions,
    name: &str,
    table: u32,
    r: RuleRange,
    android: bool,
) -> Vec<RuleSpec> {
    let (p4, p6) = (!opt.inet4_address.is_empty(), !opt.inet6_address.is_empty());
    if !p4 && !p6 {
        return Vec::new();
    }
    let dns6 = android && !p6;
    let mut cur = Cursor {
        p4,
        p6: p6 || dns6,
        v4: r.start,
        v6: r.start,
        rules: Vec::new(),
    };
    cur.push_filters(opt, r.end);
    if dns6 && opt.strict_route {
        cur.push(Family::V6, RuleAction::Unreachable, |_| {});
    }
    if !android {
        main_table_rules(&mut cur, opt, table);
    }
    let loopback = |rule: &mut RuleSpec| rule.iif = Some("lo".to_owned());
    let dns = |rule: &mut RuleSpec| {
        loopback(rule);
        rule.dport = Some((53, 53));
    };
    if p4 {
        cur.push(Family::V4, RuleAction::Goto(r.end), |rule| {
            rule.iif = Some(name.to_owned());
        });
        cur.v4 += 1;
        if android {
            cur.push(Family::V4, RuleAction::Table(dns_table(opt)), dns);
        }
        cur.push(Family::V4, RuleAction::Table(table), |rule| {
            rule.invert = true;
            loopback(rule);
        });
        cur.push(Family::V4, RuleAction::Table(table), |rule| {
            loopback(rule);
            rule.src = Prefix::parse("0.0.0.0/32");
        });
        for address in &opt.inet4_address {
            cur.push(Family::V4, RuleAction::Table(table), |rule| {
                loopback(rule);
                rule.src = Some(address.masked());
            });
        }
    }
    if p6 {
        cur.push(Family::V6, RuleAction::Goto(r.end), |rule| {
            rule.iif = Some(name.to_owned());
        });
        cur.v6 += 1;
        if android {
            cur.push(Family::V6, RuleAction::Table(dns_table(opt)), dns);
        }
        for address in &opt.inet6_address {
            cur.push(Family::V6, RuleAction::Table(table), |rule| {
                loopback(rule);
                rule.src = Some(address.masked());
            });
        }
        // netd's otherwise empty main table cannot resolve an unbound local IPv6 socket.
        if android {
            cur.push(Family::V6, RuleAction::Table(table), |rule| {
                loopback(rule);
                rule.src = Prefix::parse("::/128");
            });
        }
        cur.v6 += 1;
        for half in ["::/1", "8000::/1"] {
            cur.push(Family::V6, RuleAction::Goto(r.end), |rule| {
                loopback(rule);
                rule.src = Prefix::parse(half);
            });
        }
        cur.v6 += 1;
        cur.push(Family::V6, RuleAction::Table(table), |_| {});
    } else if dns6 {
        cur.push(Family::V6, RuleAction::Goto(r.end), |rule| {
            rule.iif = Some(name.to_owned());
        });
        cur.v6 += 1;
        cur.push(Family::V6, RuleAction::Table(dns_table(opt)), dns);
    }
    cur.finish(r)
}

fn main_table_rules(cur: &mut Cursor, options: &TunOptions, table: u32) {
    if cur.p4 {
        for address in &options.inet4_address {
            cur.push(Family::V4, RuleAction::Table(table), |rule| {
                rule.dst = Some(address.masked());
            });
        }
        cur.v4 += 1;
        cur.push(Family::V4, RuleAction::Table(table), |rule| {
            rule.suppress_prefixlen = Some(0);
        });
        cur.v4 += 1;
    }
    if cur.p6 {
        cur.push(Family::V6, RuleAction::Table(table), |rule| {
            rule.suppress_prefixlen = Some(0);
        });
        cur.v6 += 1;
    }
    cur.both(RuleAction::Table(254), |rule| {
        rule.invert = true;
        rule.dport = Some((53, 53));
        rule.suppress_prefixlen = Some(0);
    });
}
