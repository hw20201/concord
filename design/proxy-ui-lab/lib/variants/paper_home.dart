import 'package:material_ui/material_ui.dart';

import '../common.dart';

/// Variant C — "Paper": warm light theme, ink card, card deck of policy groups.
class PaperHome extends StatelessWidget {
  const PaperHome({super.key});

  static const _paper = Color(0xFFF4EEE3);
  static const _ink = Color(0xFF1B1A17);
  static const _muted = Color(0xFF7A7264);
  static const _accent = Color(0xFFC05A2E);
  static const _green = Color(0xFF2E7D5B);
  static const _amber = Color(0xFFB07A1F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'CONCORD',
                    style: TextStyle(
                      fontFamily: AppText.display,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 5,
                      color: _ink.withValues(alpha: .82),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Thu, Dec 4',
                    style: TextStyle(fontFamily: AppText.body, fontSize: 11.5, color: _muted.withValues(alpha: .9)),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _ink,
                    ),
                    child: const Icon(Icons.person_outline_rounded, size: 17, color: _paper),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Good evening,',
                style: TextStyle(fontFamily: AppText.body, fontSize: 13, color: _muted),
              ),
              const SizedBox(height: 2),
              Text(
                'Connected.',
                style: TextStyle(
                  fontFamily: AppText.display,
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 18),
              const _ConnectionCard(
                ink: _ink,
                paper: _paper,
                green: _green,
              ),
              const SizedBox(height: 24),
              SectionHeader(title: 'Policy Groups', action: 'MANAGE', color: _ink, actionColor: _muted),
              const SizedBox(height: 10),
              _PolicyCard(
                icon: Icons.bolt_rounded,
                iconColor: _accent,
                group: 'Proxy',
                node: 'Tokyo Edge · JP',
                delay: '42 ms',
                delayColor: _green,
              ),
              const SizedBox(height: 9),
              _PolicyCard(
                icon: Icons.play_circle_outline_rounded,
                iconColor: _amber,
                group: 'Streaming',
                node: 'HK Media · HK',
                delay: '86 ms',
                delayColor: _amber,
              ),
              const SizedBox(height: 9),
              _PolicyCard(
                icon: Icons.auto_awesome_rounded,
                iconColor: const Color(0xFF6B5BD2),
                group: 'AI',
                node: 'US West · US',
                delay: '132 ms',
                delayColor: const Color(0xFFB04A3C),
              ),
              const SizedBox(height: 18),
              _SubscriptionCard(accent: _accent, ink: _ink, muted: _muted),
              const Spacer(),
              _PaperNav(ink: _ink, paper: _paper),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({required this.ink, required this.paper, required this.green});

  final Color ink;
  final Color paper;
  final Color green;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: ink.withValues(alpha: .22), blurRadius: 30, offset: const Offset(0, 14)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatusDot(color: Color(0xFF6FE3B0)),
              const SizedBox(width: 8),
              Text(
                'CONNECTED',
                style: TextStyle(
                  fontFamily: AppText.mono,
                  fontSize: 9.5,
                  letterSpacing: 1.6,
                  color: paper.withValues(alpha: .5),
                ),
              ),
              const Spacer(),
              const _BigSwitch(),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Tokyo Edge · JP',
            style: TextStyle(
              fontFamily: AppText.display,
              fontSize: 21,
              fontWeight: FontWeight.w500,
              color: paper,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Japan · 42 ms · stack.network',
            style: TextStyle(fontFamily: AppText.body, fontSize: 11.5, color: paper.withValues(alpha: .42)),
          ),
          const SizedBox(height: 16),
          Divider(color: paper.withValues(alpha: .12), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Metric(
                  label: 'DOWNLOAD',
                  value: '12.4',
                  unit: 'MB/s',
                  color: paper,
                  valueSize: 21,
                ),
              ),
              Expanded(
                child: Metric(
                  label: 'UPLOAD',
                  value: '1.8',
                  unit: 'MB/s',
                  color: paper,
                  valueSize: 21,
                ),
              ),
              Expanded(
                child: Metric(
                  label: 'SESSION',
                  value: '24',
                  unit: 'min',
                  color: paper,
                  valueSize: 21,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BigSwitch extends StatelessWidget {
  const _BigSwitch();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 30,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF6FE3B0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({
    required this.icon,
    required this.iconColor,
    required this.group,
    required this.node,
    required this.delay,
    required this.delayColor,
  });

  final IconData icon;
  final Color iconColor;
  final String group;
  final String node;
  final String delay;
  final Color delayColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1B1A17).withValues(alpha: .06)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group,
                  style: const TextStyle(
                    fontFamily: AppText.body,
                    fontSize: 11,
                    color: Color(0xFF7A7264),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  node,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppText.body,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1B1A17),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: delayColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              delay,
              style: TextStyle(fontFamily: AppText.mono, fontSize: 9.5, color: delayColor),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0x667A7264)),
        ],
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.accent, required this.ink, required this.muted});

  final Color accent;
  final Color ink;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE0CE),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium_outlined, size: 17, color: accent),
              const SizedBox(width: 7),
              Text(
                'Subscription',
                style: TextStyle(
                  fontFamily: AppText.display,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const Spacer(),
              Text(
                '23 days left',
                style: TextStyle(fontFamily: AppText.body, fontSize: 11, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: .72,
              minHeight: 5,
              backgroundColor: ink.withValues(alpha: .09),
              valueColor: AlwaysStoppedAnimation(accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaperNav extends StatelessWidget {
  const _PaperNav({required this.ink, required this.paper});

  final Color ink;
  final Color paper;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .8),
        borderRadius: BorderRadius.circular(31),
        border: Border.all(color: ink.withValues(alpha: .06)),
        boxShadow: [
          BoxShadow(color: ink.withValues(alpha: .08), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          _PaperNavItem(icon: Icons.home_rounded, label: 'Home', active: true, ink: ink, paper: paper),
          _PaperNavItem(icon: Icons.layers_outlined, label: 'Proxies', active: false, ink: ink, paper: paper),
          _PaperNavItem(icon: Icons.cloud_outlined, label: 'Profiles', active: false, ink: ink, paper: paper),
          _PaperNavItem(icon: Icons.grid_view_rounded, label: 'Tools', active: false, ink: ink, paper: paper),
        ],
      ),
    );
  }
}

class _PaperNavItem extends StatelessWidget {
  const _PaperNavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.ink,
    required this.paper,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color ink;
  final Color paper;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 26,
            decoration: BoxDecoration(
              color: active ? ink : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 17, color: active ? paper : ink.withValues(alpha: .4)),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 8.5,
              color: active ? ink : ink.withValues(alpha: .4),
            ),
          ),
        ],
      ),
    );
  }
}
