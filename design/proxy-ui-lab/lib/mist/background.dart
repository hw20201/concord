import 'package:material_ui/material_ui.dart';

import 'components.dart';

/// A quiet backdrop: one soft blue tint behind the core, a vignette at the
/// edges. No fog fields and no colour blobs - the components carry the
/// identity now.
class MistBackground extends StatelessWidget {
  const MistBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF10131A), MistColors.bg],
          stops: [0, .6],
        ),
      ),
      child: IgnorePointer(child: CustomPaint(painter: _QuietPainter())),
    );
  }
}

class _QuietPainter extends CustomPainter {
  const _QuietPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -.55),
          radius: .95,
          colors: [MistColors.accent.withValues(alpha: .07), Colors.transparent],
        ).createShader(rect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          radius: .95,
          colors: [Color(0x00000000), Color(0x59000000)],
          stops: [.45, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _QuietPainter oldDelegate) => false;
}
