import 'package:material_ui/material_ui.dart';

import '../common.dart';
import 'components.dart';

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      children: [
        const MistPageHeader(title: 'Tools', subtitle: '6 UTILITIES · OFFLINE'),
        const MistSectionLabel(label: 'NETWORK'),
        const Row(
          children: [
            Expanded(
              child: ToolTile(
                icon: Icons.speed_rounded,
                title: 'Speed Test',
                subtitle: 'THROUGHPUT',
                tint: MistColors.jade,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ToolTile(
                icon: Icons.dns_outlined,
                title: 'DNS Lookup',
                subtitle: 'RESOLVER BENCH',
                tint: MistColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: ToolTile(
                icon: Icons.router_outlined,
                title: 'NAT Type',
                subtitle: 'STUN PROBE',
                tint: MistColors.amber,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ToolTile(
                icon: Icons.route_rounded,
                title: 'Route Trace',
                subtitle: 'HOP LATENCY',
                tint: MistColors.violet,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const MistSectionLabel(label: 'DIAGNOSTICS'),
        const Row(
          children: [
            Expanded(
              child: ToolTile(
                icon: Icons.my_location_rounded,
                title: 'IP Check',
                subtitle: 'EXIT ADDRESS',
                tint: MistColors.jade,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ToolTile(
                icon: Icons.waves_rounded,
                title: 'Traffic',
                subtitle: 'LIVE SNIFFER',
                tint: MistColors.rose,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const MistSectionLabel(label: 'LAST RUN'),
        MistCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const MistGlyph(icon: Icons.dns_outlined, tint: MistColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DNS Lookup',
                      style: TextStyle(
                        fontFamily: AppText.body,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: .84),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '1.1.1.1 · 12 ms · 2 min ago',
                      style: TextStyle(
                        fontFamily: AppText.mono,
                        fontSize: 8.5,
                        letterSpacing: .4,
                        color: Colors.white.withValues(alpha: .30),
                      ),
                    ),
                  ],
                ),
              ),
              const LatencyBars(latency: 12),
            ],
          ),
        ),
      ],
    );
  }
}
