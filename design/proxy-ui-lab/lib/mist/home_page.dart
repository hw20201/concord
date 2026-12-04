import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../common.dart';
import 'components.dart';

/// Home: the connection as one living thread, on a quiet field.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.drift, required this.breath});

  final Animation<double> drift;
  final Animation<double> breath;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: _ThreadPainter())),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: drift,
              builder: (context, _) => CustomPaint(painter: _BeadPainter(drift.value)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _TopRow(),
              const Spacer(flex: 3),
              _Core(breath: breath),
              const Spacer(flex: 3),
              const _Speeds(),
            ],
          ),
        ),
      ],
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
            color: MistColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: MistColors.outline.withValues(alpha: .7)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StatusDot(color: MistColors.jade, size: 4),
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
  const _Core({required this.breath});

  final Animation<double> breath;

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
                    scale: 1 + .05 * v,
                    child: Opacity(opacity: .55 + .45 * v, child: child),
                  );
                },
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        MistColors.accent.withValues(alpha: .16),
                        MistColors.accent.withValues(alpha: .03),
                        Colors.transparent,
                      ],
                      stops: const [0, .55, 1],
                    ),
                  ),
                ),
              ),
              Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: MistColors.accent.withValues(alpha: .18)),
                ),
              ),
              Container(
                width: 104,
                height: 104,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MistColors.surface,
                  border: Border.all(color: MistColors.outline),
                  boxShadow: [
                    BoxShadow(
                      color: MistColors.accent.withValues(alpha: .18),
                      blurRadius: 48,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.power_settings_new_rounded,
                  size: 36,
                  color: Colors.white.withValues(alpha: .92),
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
  const _Speeds();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: _Speed(
            label: 'DOWN',
            value: '12.4',
            unit: 'MB/s',
            color: MistColors.accent,
            alignEnd: false,
          ),
        ),
        Container(
          width: 1,
          height: 44,
          color: MistColors.outline,
        ),
        const Expanded(
          child: _Speed(
            label: 'UP',
            value: '1.8',
            unit: 'MB/s',
            color: MistColors.jade,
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
                shadows: [Shadow(color: color.withValues(alpha: .45), blurRadius: 18)],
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

/// The signature element: one thread from the local device to the exit node.
class _ThreadPainter extends CustomPainter {
  const _ThreadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _threadPath(size);
    const colors = [Color(0xFF8FB8FF), MistColors.accent, MistColors.jade];
    final shader = ui.Gradient.linear(
      Offset(size.width * .10, size.height * .78),
      Offset(size.width * .90, size.height * .15),
      colors,
      [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: .20),
    );

    void anchor(Offset p, Color c) {
      canvas.drawCircle(
        p,
        7,
        Paint()
          ..color = c.withValues(alpha: .40)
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
        ..color = const Color(0xFFC7DCFF).withValues(alpha: .32 * fade)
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
