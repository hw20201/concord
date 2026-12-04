import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common.dart';

/// Variant B — "Instrument": a small network dashboard.
class InstrumentHome extends StatelessWidget {
  const InstrumentHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF04070E),
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _GridPainter())),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _TopBar(),
                  const SizedBox(height: 18),
                  const _HeroCard(),
                  const SizedBox(height: 14),
                  const _StatChips(),
                  const SizedBox(height: 22),
                  const SectionHeader(
                    title: 'Policy Groups',
                    action: 'MANAGE',
                    actionColor: Color(0xFF63E2FF),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Expanded(
                        child: _GroupCard(
                          icon: Icons.bolt_rounded,
                          group: 'PROXY',
                          node: 'Tokyo Edge',
                          delay: '42',
                          color: Color(0xFF63E2FF),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _GroupCard(
                          icon: Icons.play_circle_outline_rounded,
                          group: 'STREAMING',
                          node: 'HK Media',
                          delay: '86',
                          color: Color(0xFFFFB35C),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _GroupCard(
                          icon: Icons.auto_awesome_rounded,
                          group: 'AI',
                          node: 'US West',
                          delay: '132',
                          color: Color(0xFFB18CFF),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const _QuickActions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const StatusDot(color: Color(0xFF58E0A8)),
        const SizedBox(width: 8),
        Text(
          'CONNECTED',
          style: TextStyle(
            fontFamily: AppText.mono,
            fontSize: 10.5,
            letterSpacing: 1.8,
            color: Colors.white.withValues(alpha: .62),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF0B1422),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .07)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.public_rounded, size: 13, color: Color(0xFF63E2FF)),
              const SizedBox(width: 6),
              Text(
                'Tokyo Edge · JP',
                style: TextStyle(
                  fontFamily: AppText.body,
                  fontSize: 11.5,
                  color: Colors.white.withValues(alpha: .8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.settings_outlined, size: 20, color: Colors.white.withValues(alpha: .45)),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1322), Color(0xFF080D18)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: .07)),
        boxShadow: [
          BoxShadow(color: const Color(0xFF2E6BFF).withValues(alpha: .08), blurRadius: 40, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'LATENCY',
                style: TextStyle(
                  fontFamily: AppText.mono,
                  fontSize: 9.5,
                  letterSpacing: 2,
                  color: Colors.white.withValues(alpha: .38),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF58E0A8).withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'STABLE',
                  style: TextStyle(
                    fontFamily: AppText.mono,
                    fontSize: 8.5,
                    letterSpacing: 1,
                    color: const Color(0xFF58E0A8).withValues(alpha: .9),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 170,
            child: CustomPaint(
              painter: const _GaugePainter(progress: 42 / 200),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '42',
                          style: TextStyle(
                            fontFamily: AppText.display,
                            fontSize: 54,
                            fontWeight: FontWeight.w500,
                            height: 1,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'ms',
                          style: TextStyle(
                            fontFamily: AppText.body,
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: .4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tokyo Edge · JP',
                      style: TextStyle(
                        fontFamily: AppText.body,
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: .38),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: .06), height: 18),
          Row(
            children: [
              Text(
                'THROUGHPUT',
                style: TextStyle(
                  fontFamily: AppText.mono,
                  fontSize: 9.5,
                  letterSpacing: 2,
                  color: Colors.white.withValues(alpha: .38),
                ),
              ),
              const Spacer(),
              _LegendDot(color: const Color(0xFF63E2FF), label: 'DOWN'),
              const SizedBox(width: 10),
              _LegendDot(color: const Color(0xFFFF7AB8), label: 'UP'),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: CustomPaint(painter: const _WavePainter()),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppText.mono,
            fontSize: 8.5,
            letterSpacing: .8,
            color: Colors.white.withValues(alpha: .35),
          ),
        ),
      ],
    );
  }
}

class _StatChips extends StatelessWidget {
  const _StatChips();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _StatChip(
            icon: Icons.arrow_downward_rounded,
            label: 'DOWN',
            value: '12.4',
            unit: 'MB/s',
            color: Color(0xFF63E2FF),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatChip(
            icon: Icons.arrow_upward_rounded,
            label: 'UP',
            value: '1.8',
            unit: 'MB/s',
            color: Color(0xFFFF7AB8),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatChip(
            icon: Icons.data_usage_rounded,
            label: 'TODAY',
            value: '1.24',
            unit: 'GB',
            color: Color(0xFFB18CFF),
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: const Color(0xFF0A101B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppText.mono,
                  fontSize: 8.5,
                  letterSpacing: 1.2,
                  color: Colors.white.withValues(alpha: .34),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppText.display,
                    fontSize: 19,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: TextStyle(
                  fontFamily: AppText.body,
                  fontSize: 8.5,
                  color: Colors.white.withValues(alpha: .35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.icon,
    required this.group,
    required this.node,
    required this.delay,
    required this.color,
  });

  final IconData icon;
  final String group;
  final String node;
  final String delay;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A101B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 5),
              Text(
                group,
                style: TextStyle(
                  fontFamily: AppText.mono,
                  fontSize: 8,
                  letterSpacing: 1,
                  color: Colors.white.withValues(alpha: .34),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            node,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 11.5,
              color: Colors.white.withValues(alpha: .85),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$delay ms',
                  style: TextStyle(fontFamily: AppText.mono, fontSize: 8.5, color: color),
                ),
              ),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, size: 15, color: Colors.white.withValues(alpha: .22)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _QuickAction(icon: Icons.speed_rounded, label: 'Speed Test')),
        SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.rule_rounded, label: 'Rules')),
        SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.receipt_long_rounded, label: 'Logs')),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: const Color(0xFF0A101B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .06)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: Colors.white.withValues(alpha: .55)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 11,
              color: Colors.white.withValues(alpha: .55),
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .58);
    final radius = math.min(size.width * .40, size.height * .62);
    const start = math.pi * .78;
    const sweep = math.pi * 1.44;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: .05);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep, false, track);

    final ticks = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i <= 44; i++) {
      final t = i / 44;
      final angle = start + sweep * t;
      final active = t <= progress;
      ticks.color = active
          ? const Color(0xFF63E2FF).withValues(alpha: .35)
          : Colors.white.withValues(alpha: .07);
      final outer = center + Offset(math.cos(angle), math.sin(angle)) * (radius + 16);
      final inner = center + Offset(math.cos(angle), math.sin(angle)) * (radius + (i % 4 == 0 ? 9 : 12));
      canvas.drawLine(inner, outer, ticks);
    }

    final rect = Rect.fromCircle(center: center, radius: radius);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
      ..shader = const SweepGradient(
        startAngle: start,
        endAngle: start + sweep,
        colors: [Color(0xFF63E2FF), Color(0xFF6C8CFF), Color(0xFFB18CFF)],
      ).createShader(rect);
    canvas.save();
    canvas.clipRect(rect.inflate(20));
    canvas.drawArc(rect, start, sweep * progress, false, glow);
    canvas.restore();

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: start,
        endAngle: start + sweep,
        colors: [Color(0xFF63E2FF), Color(0xFF6C8CFF), Color(0xFFB18CFF)],
      ).createShader(rect);
    canvas.drawArc(rect, start, sweep * progress, false, progressPaint);

    final tipAngle = start + sweep * progress;
    final tip = center + Offset(math.cos(tipAngle), math.sin(tipAngle)) * radius;
    canvas.drawCircle(tip, 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(
      tip,
      10,
      Paint()
        ..color = const Color(0xFF63E2FF).withValues(alpha: .28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) => oldDelegate.progress != progress;
}

class _WavePainter extends CustomPainter {
  const _WavePainter();

  static const _down = [.22, .30, .26, .42, .38, .52, .47, .62, .55, .72, .66, .78, .70, .84, .74, .68, .80, .72, .88, .76, .82, .70, .86, .78];
  static const _up = [.12, .10, .14, .11, .16, .13, .19, .15, .22, .18, .24, .20, .17, .21, .25, .19, .23, .27, .22, .26, .20, .24, .18, .22];

  Path _path(List<double> data, Size size) {
    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final x = size.width * i / (data.length - 1);
      final y = size.height * (1 - data[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final px = size.width * (i - 1) / (data.length - 1);
        final py = size.height * (1 - data[i - 1]);
        final cx = (px + x) / 2;
        path.cubicTo(cx, py, cx, y, x, y);
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    void drawSeries(List<double> data, Color color) {
      final line = _path(data, size);
      final fill = Path.from(line)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: .26), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    // Horizontal grid.
    final grid = Paint()..color = Colors.white.withValues(alpha: .05);
    for (var i = 1; i < 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    drawSeries(_down, const Color(0xFF63E2FF));
    drawSeries(_up, const Color(0xFFFF7AB8));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .022);
    const step = 28.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x222E6BFF), Color(0x0004070E)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * .5, size.height * .18), radius: size.width * .9));
    canvas.drawRect(Offset.zero & size, glow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
