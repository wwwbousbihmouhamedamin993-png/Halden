import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

enum HaldenButtonVariant {
  /// Forest fill (mint in dark mode). Main call to action.
  primary,

  /// Mint fill with deep forest label. Use on forest hero surfaces.
  accent,

  /// Outlined, transparent fill.
  secondary,

  /// Text-only, for tertiary actions such as "Skip video".
  ghost,

  /// Off-white fill on forest/night surfaces.
  inverse,
}

/// The single button component used across the app. Full-width by default,
/// 56 pt tall, with tactile press feedback and a blur-free label crossfade.
class HaldenButton extends StatelessWidget {
  const HaldenButton({
    required this.label,
    required this.onPressed,
    this.variant = HaldenButtonVariant.primary,
    this.icon,
    this.expand = true,
    this.height = 56,
    super.key,
  });

  const HaldenButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.height = 56,
    super.key,
  }) : variant = HaldenButtonVariant.secondary;

  const HaldenButton.ghost({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.height = 48,
    super.key,
  }) : variant = HaldenButtonVariant.ghost;

  final String label;
  final VoidCallback? onPressed;
  final HaldenButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null;

    final (Color bg, Color fg, Color? border) = switch (variant) {
      HaldenButtonVariant.primary => (c.brand, c.onBrand, null),
      HaldenButtonVariant.accent => (BrandColors.mint, BrandColors.forestDeep, null),
      HaldenButtonVariant.secondary => (Colors.transparent, c.textPrimary, c.textPrimary.withValues(alpha: 0.18)),
      HaldenButtonVariant.ghost => (Colors.transparent, c.textSecondary, null),
      HaldenButtonVariant.inverse => (BrandColors.offWhite, BrandColors.forest, null),
    };

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: Insets.xs)],
        Flexible(
          child: AnimatedSwitcher(
            duration: Motion.fast,
            switchInCurve: Motion.easeOut,
            switchOutCurve: Motion.easeOut,
            child: Text(
              label,
              key: ValueKey(label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelLarge!.copyWith(color: fg),
            ),
          ),
        ),
      ],
    );

    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: AnimatedOpacity(
        duration: Motion.fast,
        opacity: enabled ? 1 : 0.45,
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: Radii.button,
            border: border == null ? null : Border.all(color: border, width: 1.5),
          ),
          alignment: Alignment.center,
          child: ExcludeSemantics(child: content),
        ),
      ),
    );
  }
}
