
import 'package:fluid_glass/fluid_glass.dart';
import 'package:material_ui/material_ui.dart';

import '../common.dart';

/// Variant D — "Glass": liquid-glass dock and controls over a colour mesh,
/// built with the real `fluid_glass` package.
class GlassHome extends StatefulWidget {
  const GlassHome({super.key});

  @override
  State<GlassHome> createState() => _GlassHomeState();
}

class _GlassHomeState extends State<GlassHome> {
  final LayerBackdrop _backdrop = LayerBackdrop();
  int _tab = 0;

  Widget _glass({
    required Widget child,
    required RoundedRectangularShape shape,
    Color tint = const Color(0x1AFFFFFF),
    EdgeInsetsGeometry padding = const EdgeInsets.all(12),
  }) {
    return DrawBackdrop(
      backdrop: _backdrop,
      shape: () => shape,
      effects: (scope) => scope
        ..vibrancy()
        ..blur(2)
        ..lens(shape is Capsule ? 14 : 10, 18),
      onDrawSurface: (canvas, size) => canvas.drawRect(
        Offset.zero & size,
        Paint()..color = tint,
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080F),
      body: Stack(
        children: [
          Positioned.fill(
            child: BackdropLayer(
              backdrop: _backdrop,
              child: const CustomPaint(painter: _MeshPainter()),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _glass(
                        shape: const Capsule(),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const StatusDot(),
                            const SizedBox(width: 7),
                            Text(
                              'Connected',
                              style: TextStyle(
                                fontFamily: AppText.body,
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: .9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _glass(
                        shape: const RoundedRectangle(22),
                        padding: const EdgeInsets.all(11),
                        child: Icon(
                          Icons.settings_outlined,
                          size: 19,
                          color: Colors.white.withValues(alpha: .8),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(flex: 4),
                  Center(
                    child: _glass(
                      shape: const Capsule(),
                      padding: const EdgeInsets.all(30),
                      tint: const Color(0x24FFFFFF),
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF8FA8FF), Color(0xFFB48CFF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF8FA8FF).withValues(alpha: .35),
                              blurRadius: 50,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.power_settings_new_rounded,
                          size: 44,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Text(
                      'Tokyo Edge · JP',
                      style: TextStyle(
                        fontFamily: AppText.display,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: .95),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      '42 ms · Japan',
                      style: TextStyle(
                        fontFamily: AppText.body,
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: .45),
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  Row(
                    children: [
                      Expanded(
                        child: _glass(
                          shape: const RoundedRectangle(24),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                          child: Metric(
                            label: 'DOWNLOAD',
                            value: '12.4',
                            unit: 'MB/s',
                            color: Colors.white,
                            valueSize: 21,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _glass(
                          shape: const RoundedRectangle(24),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                          child: Metric(
                            label: 'UPLOAD',
                            value: '1.8',
                            unit: 'MB/s',
                            color: Colors.white,
                            valueSize: 21,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(flex: 3),
                  LiquidBottomTabs(
                    selectedTabIndex: _tab,
                    onTabSelected: (index) => setState(() => _tab = index),
                    backdrop: _backdrop,
                    tabsCount: 4,
                    children: [
                      _tabItem(Icons.home_rounded, 'Home'),
                      _tabItem(Icons.layers_outlined, 'Proxies'),
                      _tabItem(Icons.cloud_outlined, 'Profiles'),
                      _tabItem(Icons.grid_view_rounded, 'Tools'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(IconData icon, String label) {
    return LiquidBottomTab(
      onPressed: () {},
      children: [
        Icon(icon, size: 20, color: Colors.white.withValues(alpha: .85)),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppText.body,
            fontSize: 9.5,
            color: Colors.white.withValues(alpha: .7),
          ),
        ),
      ],
    );
  }
}

class _MeshPainter extends CustomPainter {
  const _MeshPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B0A16), Color(0xFF06070C)],
        ).createShader(Offset.zero & size),
    );

    void blob(Offset center, double radius, Color color) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    blob(Offset(size.width * .12, size.height * .18), size.width * .75, const Color(0x8C6B3DFF));
    blob(Offset(size.width * .95, size.height * .28), size.width * .6, const Color(0x6621C9B5));
    blob(Offset(size.width * .78, size.height * .72), size.width * .7, const Color(0x73FF7A45));
    blob(Offset(size.width * .12, size.height * .88), size.width * .65, const Color(0x5CFF4D9D));

    // Fine grain-ish diagonal lines for texture.
    final line = Paint()..color = Colors.white.withValues(alpha: .018);
    for (var i = -size.height; i < size.width; i += 9) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height * .55, size.height),
        line,
      );
    }
    // Vignette.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          radius: .85,
          colors: [const Color(0x00000000), const Color(0x66000000)],
          stops: const [.55, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
