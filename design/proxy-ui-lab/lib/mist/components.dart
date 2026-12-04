import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../common.dart';

/// A quiet, HyperOS-flavoured dark palette: solid surfaces, one blue accent,
/// colour only where it carries meaning.
abstract final class MistColors {
  static const bg = Color(0xFF0B0C10);
  static const surface = Color(0xFF16181F);
  static const surfaceHigh = Color(0xFF1F222B);
  static const outline = Color(0xFF2A2E38);
  static const accent = Color(0xFF3482FF);
  static const jade = Color(0xFF4FD8A6);
  static const violet = Color(0xFFB49CFF);
  static const amber = Color(0xFFFFB86B);
  static const rose = Color(0xFFFF7A8A);
}

/// Solid, rounded surface - the base of every panel. No blur.
class MistCard extends StatelessWidget {
  const MistCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 18,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? MistColors.surface,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Small glass accent: search fields and icon buttons only.
class GlassAccent extends StatelessWidget {
  const GlassAccent({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.height = 42,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .06),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: .10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Section label, HyperOS style: small, quiet, no rule line.
class MistSectionLabel extends StatelessWidget {
  const MistSectionLabel({super.key, required this.label, this.action});

  final String label;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              letterSpacing: .3,
              color: Colors.white.withValues(alpha: .42),
            ),
          ),
          const Spacer(),
          if (action != null)
            Text(
              action!,
              style: TextStyle(
                fontFamily: AppText.body,
                fontSize: 11,
                color: MistColors.accent.withValues(alpha: .9),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tinted glyph tile that leads a row or a tool card.
class MistGlyph extends StatelessWidget {
  const MistGlyph({
    super.key,
    required this.icon,
    required this.tint,
    this.size = 32,
  });

  final IconData icon;
  final Color tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .34),
        color: tint.withValues(alpha: .14),
      ),
      child: Icon(icon, size: size * .52, color: tint),
    );
  }
}

class MistDivider extends StatelessWidget {
  const MistDivider({super.key, this.indent = 56});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: indent, right: 14),
      child: Container(
        height: .7,
        color: MistColors.outline.withValues(alpha: .7),
      ),
    );
  }
}

/// One settings line: glyph, title, optional summary and a trailing control.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.tint,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            MistGlyph(icon: icon, tint: tint, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppText.body,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: .92),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: AppText.body,
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: .38),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class MistValue extends StatelessWidget {
  const MistValue({super.key, required this.text, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: TextStyle(
            fontFamily: AppText.body,
            fontSize: 12,
            color: color ?? Colors.white.withValues(alpha: .42),
          ),
        ),
        const SizedBox(width: 6),
        Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: Colors.white.withValues(alpha: .25),
        ),
      ],
    );
  }
}

/// HyperOS-style switch: 49 x 28 track, white thumb, blue when on.
class MistSwitch extends StatelessWidget {
  const MistSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.accent = MistColors.accent,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 49,
        height: 28,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: value ? accent : MistColors.surfaceHigh,
          border: Border.all(color: value ? accent : MistColors.outline),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .35),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chunky slider with a white thumb, HyperOS style.
class MistSlider extends StatelessWidget {
  const MistSlider({
    super.key,
    required this.value,
    this.accent = MistColors.accent,
  });

  final double value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final x = (width - 24) * value.clamp(0.0, 1.0);
        return SizedBox(
          height: 28,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: MistColors.surfaceHigh,
                ),
              ),
              Container(
                width: x + 12,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: accent,
                ),
              ),
              Positioned(
                left: x,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .35),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Capsule segmented control with a solid selected pill.
class MistSegmented extends StatelessWidget {
  const MistSegmented({
    super.key,
    required this.options,
    required this.selected,
    this.onChanged,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        color: MistColors.surfaceHigh,
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: onChanged == null ? null : () => onChanged!(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.center,
                  decoration: i == selected
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: MistColors.accent,
                        )
                      : null,
                  child: Text(
                    options[i],
                    style: TextStyle(
                      fontFamily: AppText.body,
                      fontSize: 11.5,
                      fontWeight: i == selected
                          ? FontWeight.w500
                          : FontWeight.w400,
                      color: Colors.white.withValues(
                        alpha: i == selected ? .96 : .45,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Four-bar signal glyph coloured by latency.
class LatencyBars extends StatelessWidget {
  const LatencyBars({super.key, required this.latency, this.height = 12});

  final int latency;
  final double height;

  Color get color {
    if (latency < 80) return MistColors.jade;
    if (latency < 200) return MistColors.amber;
    return MistColors.rose;
  }

  int get level {
    if (latency < 80) return 4;
    if (latency < 150) return 3;
    if (latency < 250) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              width: 2.5,
              height: height * (.3 + .23 * i),
              margin: const EdgeInsets.only(right: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1),
                color: i < level ? color : Colors.white.withValues(alpha: .10),
              ),
            ),
        ],
      ),
    );
  }
}

/// One node line inside a proxy group.
class NodeRow extends StatelessWidget {
  const NodeRow({
    super.key,
    required this.name,
    required this.protocol,
    required this.latency,
    this.selected = false,
  });

  final String name;
  final String protocol;
  final int latency;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: selected
            ? MistColors.accent.withValues(alpha: .14)
            : Colors.transparent,
      ),
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 17,
            color: selected
                ? MistColors.accent
                : Colors.white.withValues(alpha: .20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: AppText.body,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: selected ? .95 : .78),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '$protocol · TLS',
                  style: TextStyle(
                    fontFamily: AppText.body,
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: .32),
                  ),
                ),
              ],
            ),
          ),
          LatencyBars(latency: latency),
          const SizedBox(width: 8),
          Text(
            '$latency ms',
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 11,
              color: Colors.white.withValues(alpha: .45),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tool entry with an oversized faint glyph watermark.
class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    this.height = 108,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: MistCard(
        radius: 18,
        padding: const EdgeInsets.all(13),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: -12,
              child: Icon(
                icon,
                size: height * .62,
                color: tint.withValues(alpha: .06),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MistGlyph(icon: icon, tint: tint, size: 30),
                const Spacer(),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppText.body,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: .90),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: AppText.body,
                    fontSize: 9.5,
                    letterSpacing: .3,
                    color: Colors.white.withValues(alpha: .34),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Solid primary action button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: MistColors.accent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppText.body,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom dock: glass bar so page content never looks cut off behind it,
/// blue active item.
class MistDock extends StatelessWidget {
  const MistDock({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.layers_outlined, 'Proxies'),
    (Icons.grid_view_rounded, 'Tools'),
    (Icons.tune_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: MistColors.surface.withValues(alpha: .62),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .08)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: GestureDetector(
                    key: Key('dock-$i'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _items[i].$1,
                          size: 20,
                          color: i == index
                              ? MistColors.accent
                              : Colors.white.withValues(alpha: .35),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _items[i].$2,
                          style: TextStyle(
                            fontFamily: AppText.body,
                            fontSize: 9,
                            color: i == index
                                ? MistColors.accent
                                : Colors.white.withValues(alpha: .35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Large page heading.
class MistPageHeader extends StatelessWidget {
  const MistPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppText.display,
              fontSize: 26,
              fontWeight: FontWeight.w500,
              letterSpacing: .2,
              color: Colors.white.withValues(alpha: .94),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 11,
              color: Colors.white.withValues(alpha: .36),
            ),
          ),
        ],
      ),
    );
  }
}
