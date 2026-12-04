import 'package:material_ui/material_ui.dart';

import '../common.dart';
import 'components.dart';

class ProxiesPage extends StatelessWidget {
  const ProxiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      children: [
        const MistPageHeader(title: 'Proxies', subtitle: '12 NODES · 3 GROUPS'),
        const _SearchField(),
        const SizedBox(height: 18),
        const MistSectionLabel(label: 'SELECTED'),
        MistCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              const _GroupHeader(
                icon: Icons.bolt_rounded,
                tint: MistColors.jade,
                name: 'Auto Select',
                latency: 42,
                expanded: true,
              ),
              const MistDivider(indent: 54),
              const NodeRow(name: 'Tokyo Edge 01', protocol: 'VLESS', latency: 42, selected: true),
              const NodeRow(name: 'Hong Kong 02', protocol: 'Trojan', latency: 88),
              const NodeRow(name: 'Singapore 03', protocol: 'VLESS', latency: 132),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const MistSectionLabel(label: 'PROXY GROUPS'),
        MistCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              const _GroupHeader(
                icon: Icons.play_circle_outline_rounded,
                tint: MistColors.violet,
                name: 'Streaming',
                latency: 61,
                expanded: true,
              ),
              const MistDivider(indent: 54),
              const NodeRow(name: 'JP Netflix', protocol: 'Shadowsocks', latency: 61),
              const NodeRow(name: 'US West', protocol: 'VLESS', latency: 168),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MistCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              const _GroupHeader(
                icon: Icons.work_outline_rounded,
                tint: MistColors.amber,
                name: 'Work',
                latency: 210,
                expanded: false,
              ),
              const MistDivider(indent: 54),
              const _GroupHeader(
                icon: Icons.public_rounded,
                tint: MistColors.accent,
                name: 'Global',
                latency: 120,
                expanded: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const PrimaryButton(icon: Icons.speed_rounded, label: 'Speed test all nodes'),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return GlassAccent(
      radius: 22,
      height: 44,
      padding: const EdgeInsets.only(left: 14, right: 10),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 17, color: Colors.white.withValues(alpha: .32)),
          const SizedBox(width: 10),
          Text(
            'Search node, group or protocol',
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 11.5,
              color: Colors.white.withValues(alpha: .28),
            ),
          ),
          const Spacer(),
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: Colors.white.withValues(alpha: .06),
              border: Border.all(color: Colors.white.withValues(alpha: .08)),
            ),
            child: Icon(Icons.filter_list_rounded, size: 14, color: Colors.white.withValues(alpha: .45)),
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.icon,
    required this.tint,
    required this.name,
    required this.latency,
    required this.expanded,
  });

  final IconData icon;
  final Color tint;
  final String name;
  final int latency;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          MistGlyph(icon: icon, tint: tint, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontFamily: AppText.body,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: .82),
              ),
            ),
          ),
          LatencyBars(latency: latency),
          const SizedBox(width: 8),
          Text(
            '$latency ms',
            style: TextStyle(
              fontFamily: AppText.mono,
              fontSize: 9.5,
              color: Colors.white.withValues(alpha: .38),
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            size: 16,
            color: Colors.white.withValues(alpha: .24),
          ),
        ],
      ),
    );
  }
}
