import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Font families bundled with the lab.
abstract final class AppText {
  static const display = 'SpaceGrotesk';
  static const body = 'Inter';
  static const mono = 'JetBrainsMono';
}

/// A frosted panel built on [BackdropFilter] (reliable in every renderer).
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 24,
    this.blur = 18,
    this.tint = const Color(0x14FFFFFF),
    this.border = const Color(0x1FFFFFFF),
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final double radius;
  final double blur;
  final Color tint;
  final Color border;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Small status dot with a soft halo.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, this.color = const Color(0xFF58E0A8), this.size = 7});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color.withValues(alpha: .55), blurRadius: 8)],
      ),
    );
  }
}

/// Section title with an optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.color = Colors.white, this.actionColor});

  final String title;
  final String? action;
  final Color color;
  final Color? actionColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppText.display,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
            letterSpacing: .2,
          ),
        ),
        const Spacer(),
        if (action != null)
          Text(
            action!,
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 12.5,
              color: actionColor ?? color.withValues(alpha: .45),
            ),
          ),
      ],
    );
  }
}

/// Label + big number + unit, used for speed readouts.
class Metric extends StatelessWidget {
  const Metric({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.color = Colors.white,
    this.labelColor,
    this.align = CrossAxisAlignment.start,
    this.valueSize = 24,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;
  final Color? labelColor;
  final CrossAxisAlignment align;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppText.body,
            fontSize: 10.5,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w500,
            color: labelColor ?? color.withValues(alpha: .42),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: AppText.display,
                fontSize: valueSize,
                fontWeight: FontWeight.w500,
                color: color,
                height: 1,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: TextStyle(
                fontFamily: AppText.body,
                fontSize: 10.5,
                color: color.withValues(alpha: .45),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
