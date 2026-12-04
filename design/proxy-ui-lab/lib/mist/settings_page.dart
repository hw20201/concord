import 'package:material_ui/material_ui.dart';

import 'components.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      children: [
        const MistPageHeader(title: 'Settings', subtitle: 'CONCORD 1.0.0 · MIST'),
        const MistSectionLabel(label: 'CONNECTION'),
        MistCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              const SettingsRow(
                icon: Icons.lan_rounded,
                tint: MistColors.jade,
                title: 'TUN mode',
                subtitle: 'Capture all system traffic',
                trailing: MistSwitch(value: true),
              ),
              const MistDivider(),
              const SettingsRow(
                icon: Icons.dns_outlined,
                tint: MistColors.accent,
                title: 'DNS',
                subtitle: 'Override resolver',
                trailing: MistValue(text: '1.1.1.1'),
              ),
              const MistDivider(),
              const SettingsRow(
                icon: Icons.swap_horiz_rounded,
                tint: MistColors.violet,
                title: 'Mixed port',
                subtitle: 'HTTP + SOCKS',
                trailing: MistValue(text: '7890'),
              ),
              const MistDivider(),
              const SettingsRow(
                icon: Icons.devices_rounded,
                tint: MistColors.amber,
                title: 'Allow LAN',
                subtitle: 'Share with local devices',
                trailing: MistSwitch(value: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const MistSectionLabel(label: 'APPEARANCE'),
        MistCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              const SettingsRow(
                icon: Icons.palette_outlined,
                tint: MistColors.violet,
                title: 'Theme',
                subtitle: 'Fog density follows the system',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: MistSegmented(
                  options: const ['Mist', 'Glass', 'Paper'],
                  selected: 0,
                ),
              ),
              const MistDivider(),
              const SettingsRow(
                icon: Icons.blur_on_rounded,
                tint: MistColors.accent,
                title: 'Glass blur',
                subtitle: 'Only on search and small controls',
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: MistSlider(value: .62),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const MistSectionLabel(label: 'KERNEL'),
        MistCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              const SettingsRow(
                icon: Icons.memory_rounded,
                tint: MistColors.amber,
                title: 'Core',
                subtitle: 'mihomo',
                trailing: MistValue(text: 'v1.19.0'),
              ),
              const MistDivider(),
              const SettingsRow(
                icon: Icons.article_outlined,
                tint: MistColors.jade,
                title: 'Log level',
                subtitle: 'Written to console buffer',
                trailing: MistValue(text: 'info'),
              ),
              const MistDivider(),
              const SettingsRow(
                icon: Icons.storage_rounded,
                tint: MistColors.violet,
                title: 'Persist cache',
                subtitle: 'Keep profile snapshots',
                trailing: MistSwitch(value: true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const MistSectionLabel(label: 'ABOUT'),
        MistCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              const SettingsRow(
                icon: Icons.info_outline_rounded,
                tint: MistColors.violet,
                title: 'Version',
                trailing: MistValue(text: '1.0.0 (42)'),
              ),
              const MistDivider(),
              const SettingsRow(
                icon: Icons.code_rounded,
                tint: MistColors.jade,
                title: 'Open source licenses',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
