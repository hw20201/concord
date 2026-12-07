use std::io;

use super::{IfaceInfo, Plan, Prefix, RouteSpec, RuleSpec, Step, TunOptions, plan, rules};

/// Routes a device opened by a privileged Android helper without changing netd's resolver.
pub fn plan_android(options: &TunOptions, iface: &IfaceInfo) -> io::Result<Plan> {
    android_tables(options)?;
    plan(options, iface, true)
}

/// Android's resolver can sit outside the private route ranges. Local port 53 therefore gets a
/// device-only table in both families, including an IPv6 device without an IPv6 address.
pub(super) fn dns_table(options: &TunOptions) -> u32 {
    options.iproute2_table_index + 1
}

pub(super) fn push_dns_routes(options: &TunOptions, iface: &IfaceInfo, plan: &mut Plan) {
    if !options.inet4_address.is_empty() || !options.inet6_address.is_empty() {
        for dest in ["0.0.0.0/0", "::/0"]
            .into_iter()
            .filter(|dest| !options.inet4_address.is_empty() || dest.contains(':'))
            .filter_map(Prefix::parse)
        {
            plan.steps.push(Step::Route(RouteSpec {
                dest,
                gateway: None,
                if_index: iface.index,
                table: Some(dns_table(options)),
            }));
        }
    }
}

pub(crate) fn android_tables(options: &TunOptions) -> io::Result<[u32; 2]> {
    let (table, _) = options.linux_routing()?;
    let dns = table.checked_add(1).ok_or_else(|| {
        io::Error::new(
            io::ErrorKind::InvalidInput,
            "Android DNS table index overflows",
        )
    })?;
    Ok([table, dns])
}

pub fn rules_for_android(options: &TunOptions, name: &str) -> io::Result<Vec<RuleSpec>> {
    android_tables(options)?;
    rules(options, name, true)
}
