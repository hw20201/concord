import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../common.dart';

/// Variant E - "Mist": the connection as a living thread in fog.
///
/// Identity: one soft thread from the device to the exit node, a bead of light
/// travelling along it, and everything else dissolving into drifting mist.
/// There are no hard cards - only a light source, a thread, and fog.
class MistHome extends StatefulWidget {
  const MistHome({super.key});

  @override
  State<MistHome> createState() => _MistHomeState();
}

class _MistHomeState extends State<MistHome> with TickerProviderStateMixin {
  static const _ink = Color(0xFF06070B);
  static const _jade = Color(0xFF7FE7C9);
  static const _indigo = Color(0xFF8294FF);
  static const _violet = Color(0xFFB79CFF);

  late final AnimationController _drift =
      AnimationController(vsync: this, duration: const Duration(seconds: 26))..repeat();
  late final AnimationController _breath =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);

  @override
  void dispose() {
    _drift.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ink,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _drift,
              builder: (context, _) => CustomPaint(painter: _FogPainter(_drift.value)),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _GrainPainter())),
          ),
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _ThreadPainter())),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _drift,
                builder: (context, _) => CustomPaint(painter: _BeadPainter(_drift.value)),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _TopRow(),
                  const Spacer(flex: 3),
                  _Core(breath: _breath, jade: _jade, indigo: _indigo),
                  const Spacer(flex: 3),
                  _Speeds(jade: _jade, violet: _violet),
                  const Spacer(flex: 2),
                  const _Dock(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'CONCORD',
          style: TextStyle(
            fontFamily: AppText.display,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 7,
            color: Colors.white.withValues(alpha: .55),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .035),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .05)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StatusDot(color: Color(0xFF7FE7C9), size: 4),
              const SizedBox(width: 6),
              Text(
                '42 ms',
                style: TextStyle(
                  fontFamily: AppText.mono,
                  fontSize: 9,
                  letterSpacing: .5,
                  color: Colors.white.withValues(alpha: .45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Core extends StatelessWidget {
  const _Core({required this.breath, required this.jade, required this.indigo});

  final Animation<double> breath;
  final Color jade;
  final Color indigo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 280,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: breath,
                builder: (context, child) {
                  final v = Curves.easeInOut.transform(breath.value);
                  return Transform.scale(
                    scale: 1 + .07 * v,
                    child: Opacity(opacity: .65 + .35 * v, child: child),
                  );
                },
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        jade.withValues(alpha: .20),
                        indigo.withValues(alpha: .10),
                        Colors.transparent,
                      ],
                      stops: const [0, .5, 1],
                    ),
                  ),
                ),
              ),
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: .10),
                      indigo.withValues(alpha: .08),
                      Colors.transparent,
                    ],
                    stops: const [0, .5, 1],
                  ),
                ),
              ),
              ClipOval(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    width: 104,
                    height: 104,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: .05),
                      border: Border.all(color: Colors.white.withValues(alpha: .12)),
                      boxShadow: [
                        BoxShadow(
                          color: jade.withValues(alpha: .20),
                          blurRadius: 60,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.power_settings_new_rounded,
                      size: 38,
                      color: Colors.white.withValues(alpha: .9),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'CONNECTED',
          style: TextStyle(
            fontFamily: AppText.display,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            letterSpacing: 9,
            color: Colors.white.withValues(alpha: .66),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'TOKYO EDGE · JP',
          style: TextStyle(
            fontFamily: AppText.mono,
            fontSize: 9,
            letterSpacing: 2.4,
            color: Colors.white.withValues(alpha: .28),
          ),
        ),
      ],
    );
  }
}

class _Speeds extends StatelessWidget {
  const _Speeds({required this.jade, required this.violet});

  final Color jade;
  final Color violet;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: _Speed(
            label: 'DOWN',
            value: '12.4',
            unit: 'MB/s',
            color: jade,
            alignEnd: false,
          ),
        ),
        Container(
          width: 1,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: .12),
                Colors.white.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        Expanded(
          child: _Speed(
            label: 'UP',
            value: '1.8',
            unit: 'MB/s',
            color: violet,
            alignEnd: true,
          ),
        ),
      ],
    );
  }
}

class _Speed extends StatelessWidget {
  const _Speed({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.alignEnd,
  });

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
        Text(
          label,
          style: TextStyle(
            fontFamily: AppText.mono,
            fontSize: 8,
            letterSpacing: 3,
            color: Colors.white.withValues(alpha: .26),
          ),
        ),
        const SizedBox(height: 7),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: AppText.display,
                fontSize: 40,
                height: 1,
                fontWeight: FontWeight.w200,
                letterSpacing: .5,
                color: Colors.white,
                shadows: [Shadow(color: color.withValues(alpha: .5), blurRadius: 20)],
              ),
            ),
            const SizedBox(width: 5),
            Text(
              unit,
              style: TextStyle(
                fontFamily: AppText.mono,
                fontSize: 8.5,
                color: Colors.white.withValues(alpha: .3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Dock extends StatelessWidget {
  const _Dock();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .035),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: .055)),
          ),
          child: Row(
            children: const [
              _DockItem(icon: Icons.home_rounded, active: true),
              _DockItem(icon: Icons.layers_outlined),
              _DockItem(icon: Icons.cloud_outlined),
              _DockItem(icon: Icons.grid_view_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({required this.icon, this.active = false});

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 19,
            color: active ? Colors.white : Colors.white.withValues(alpha: .28),
            shadows: active
                ? [Shadow(color: const Color(0xFF7FE7C9).withValues(alpha: .7), blurRadius: 14)]
                : null,
          ),
          const SizedBox(height: 5),
          Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? const Color(0xFF7FE7C9)
                  : Colors.white.withValues(alpha: .0),
            ),
          ),
        ],
      ),
    );
  }
}

/// Drifting fog fields and a slow veil.
class _FogPainter extends CustomPainter {
  const _FogPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A0C14), Color(0xFF05060A)],
        ).createShader(rect),
    );

    final a = t * 2 * math.pi;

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

    blob(
      Offset(size.width * (.16 + .05 * math.sin(a)), size.height * (.18 + .03 * math.cos(a * .8))),
      size.width * .95,
      const Color(0x4A3D5BFF),
    );
    blob(
      Offset(size.width * (.94 + .04 * math.cos(a * .9)), size.height * (.38 + .05 * math.sin(a))),
      size.width * .80,
      const Color(0x3D7A4DFF),
    );
    blob(
      Offset(size.width * (.66 + .05 * math.cos(a * .7)), size.height * (.86 + .03 * math.sin(a * .9))),
      size.width * .85,
      const Color(0x332ED3B7),
    );
    blob(
      Offset(size.width * (.08 + .03 * math.sin(a * 1.1)), size.height * .94),
      size.width * .60,
      const Color(0x22FF8A4D),
    );

    // A slow veil of lighter fog crossing the screen.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment(-1 + .4 * math.sin(a), -.5),
          end: Alignment(1 + .4 * math.cos(a), .6),
          colors: const [Color(0x00000000), Color(0x0DFFFFFF), Color(0x00000000)],
          stops: const [0, .5, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _FogPainter oldDelegate) => oldDelegate.t != t;
}

/// Static grain and vignette: texture without per-frame cost.
class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final random = math.Random(7);
    final points = <Offset>[
      for (var i = 0; i < 2600; i++)
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
    ];
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = Colors.white.withValues(alpha: .02)
        ..strokeWidth = 1,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          radius: .95,
          colors: [Color(0x00000000), Color(0x7A000000)],
          stops: [.45, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _GrainPainter oldDelegate) => false;
}

/// The signature element: one thread from the local device to the exit node.
class _ThreadPainter extends CustomPainter {
  const _ThreadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _threadPath(size);
    const colors = [
      Color(0xFF7FE7C9),
      Color(0xFF8294FF),
      Color(0xFFB79CFF),
      Color(0xFFFFB27A),
    ];
    final shader = ui.Gradient.linear(
      Offset(size.width * .10, size.height * .78),
      Offset(size.width * .90, size.height * .15),
      colors,
      [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
    );

    // Wide, very soft aura.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    // Mid glow.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    // A faint crisp core.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: .22),
    );

    void anchor(Offset p, Color c) {
      canvas.drawCircle(
        p,
        7,
        Paint()
          ..color = c.withValues(alpha: .45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(p, 1.8, Paint()..color = Colors.white.withValues(alpha: .8));
    }

    anchor(Offset(size.width * .10, size.height * .78), colors.first);
    anchor(Offset(size.width * .90, size.height * .15), colors.last);
  }

  @override
  bool shouldRepaint(covariant _ThreadPainter oldDelegate) => false;
}

Path _threadPath(Size size) {
  return Path()
    ..moveTo(size.width * .10, size.height * .78)
    ..cubicTo(
      size.width * .30,
      size.height * .55,
      size.width * .62,
      size.height * .30,
      size.width * .90,
      size.height * .15,
    );
}

/// A bead of light travelling along the thread, device -> exit.
class _BeadPainter extends CustomPainter {
  const _BeadPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _threadPath(size);
    final metric = path.computeMetrics().first;
    final progress = (t * 1.6) % 1.0;
    final tangent = metric.getTangentForOffset(metric.length * progress);
    if (tangent == null) return;
    final p = tangent.position;
    final fade = math.sin(math.pi * progress).clamp(0.0, 1.0);
    canvas.drawCircle(
      p,
      10,
      Paint()
        ..color = const Color(0xFFBFF7E8).withValues(alpha: .35 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      p,
      2.4,
      Paint()..color = Colors.white.withValues(alpha: .9 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant _BeadPainter oldDelegate) => oldDelegate.t != t;
}
