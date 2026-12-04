import 'package:material_ui/material_ui.dart';

import '../common.dart';

/// Variant A — "Aurora": one orb, one state, almost nothing else.
class MinimalHome extends StatelessWidget {
  const MinimalHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05060A),
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _AuroraPainter())),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        'CONCORD',
                        style: TextStyle(
                          fontFamily: AppText.display,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 5.5,
                          color: Colors.white.withValues(alpha: .9),
                        ),
                      ),
                      const Spacer(),
                      _RoundIcon(icon: Icons.settings_outlined),
                    ],
                  ),
                  const Spacer(flex: 4),
                  const Center(child: _PowerOrb()),
                  const SizedBox(height: 34),
                  Center(
                    child: Text(
                      'Connected',
                      style: TextStyle(
                        fontFamily: AppText.display,
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const StatusDot(),
                        const SizedBox(width: 8),
                        Text(
                          'Tokyo Edge · JP',
                          style: TextStyle(
                            fontFamily: AppText.body,
                            fontSize: 13.5,
                            color: Colors.white.withValues(alpha: .5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 3),
                  const _SpeedStrip(),
                  const Spacer(flex: 3),
                  const _MinimalNav(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PowerOrb extends StatelessWidget {
  const _PowerOrb();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 280,
            height: 280,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x2E6C8CFF), Color(0x0005060A)],
                stops: [0, .72],
              ),
            ),
          ),
          Container(
            width: 214,
            height: 214,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .06)),
            ),
          ),
          Container(
            width: 172,
            height: 172,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .1)),
            ),
          ),
          Container(
            width: 136,
            height: 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7C9BFF), Color(0xFF9A6BFF)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C8CFF).withValues(alpha: .45),
                  blurRadius: 70,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: const Icon(Icons.power_settings_new_rounded, size: 54, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _SpeedStrip extends StatelessWidget {
  const _SpeedStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: Colors.white.withValues(alpha: .06)),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _SpeedValue(
              icon: Icons.arrow_downward_rounded,
              label: 'DOWNLOAD',
              value: '12.4',
              unit: 'MB/s',
              color: Color(0xFF6C8CFF),
            ),
          ),
          SizedBox(width: 1, height: 38, child: ColoredBox(color: Color(0x14FFFFFF))),
          Expanded(
            child: _SpeedValue(
              icon: Icons.arrow_upward_rounded,
              label: 'UPLOAD',
              value: '1.8',
              unit: 'MB/s',
              color: Color(0xFF58E0A8),
              alignEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedValue extends StatelessWidget {
  const _SpeedValue({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.alignEnd = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppText.body,
                fontSize: 10,
                letterSpacing: 1.5,
                color: Colors.white.withValues(alpha: .38),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: AppText.display,
                fontSize: 26,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: TextStyle(
                fontFamily: AppText.body,
                fontSize: 10.5,
                color: Colors.white.withValues(alpha: .4),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MinimalNav extends StatelessWidget {
  const _MinimalNav();

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 32,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      tint: Colors.white.withValues(alpha: .045),
      blur: 24,
      child: Row(
        children: const [
          _NavItem(icon: Icons.home_rounded, label: 'Home', active: true),
          _NavItem(icon: Icons.layers_outlined, label: 'Proxies'),
          _NavItem(icon: Icons.cloud_outlined, label: 'Profiles'),
          _NavItem(icon: Icons.grid_view_rounded, label: 'Tools'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, this.active = false});

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : Colors.white.withValues(alpha: .38);
    return Expanded(
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: active ? Colors.white.withValues(alpha: .09) : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(fontFamily: AppText.body, fontSize: 9.5, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: .05),
        border: Border.all(color: Colors.white.withValues(alpha: .07)),
      ),
      child: Icon(icon, size: 18, color: Colors.white.withValues(alpha: .7)),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter();

  @override
  void paint(Canvas canvas, Size size) {
    void blob(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    blob(Offset(size.width * .18, size.height * .16), size.width * .95, const Color(0x33466BFF));
    blob(Offset(size.width * 1.02, size.height * .44), size.width * .85, const Color(0x2A8B4DFF));
    blob(Offset(size.width * .08, size.height * .88), size.width * .8, const Color(0x1F2ED3B7));
    blob(Offset(size.width * .62, size.height * .70), size.width * .55, const Color(0x14FF6B9B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
