import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// Standard content card: white (night surface in dark), hairline border,
/// 20 pt radius. Tappable when [onTap] is set.
class HaldenCard extends StatelessWidget {
  const HaldenCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(Insets.md + 2),
    this.color,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: Radii.card,
        border: Border.all(color: c.border),
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return Pressable(onTap: onTap, semanticLabel: semanticLabel, child: card);
  }
}

/// Deep forest surface for the most important thing on a screen
/// (today's session, programme ring, next check-in).
class HeroCard extends StatelessWidget {
  const HeroCard({required this.child, this.padding = const EdgeInsets.all(Insets.lg), this.onTap, super.key});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: Radii.card,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.heroRaised, c.hero]),
        boxShadow: [
          BoxShadow(
            color: c.hero.withValues(alpha: context.isDark ? 0 : 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: padding,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: c.onHero),
          child: IconTheme.merge(
            data: IconThemeData(color: c.onHero),
            child: child,
          ),
        ),
      ),
    );
    if (onTap == null) return card;
    return Pressable(onTap: onTap, child: card);
  }
}

/// Small uppercase label above a title ("DAY 16 OF 90", "TODAY'S SESSION").
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {this.color, super.key});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(text.toUpperCase(), style: context.text.labelSmall!.copyWith(color: color));
  }
}

/// Section title row with an optional trailing widget (count, action).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: context.text.titleMedium)),
        ),
        ?trailing,
      ],
    );
  }
}

/// Rounded pill label (status chips, badges).
class Pill extends StatelessWidget {
  const Pill({required this.label, this.icon, this.background, this.foreground, super.key});

  final String label;
  final IconData? icon;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = foreground ?? c.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background ?? c.accentSoft, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Text(label, style: context.text.labelMedium!.copyWith(color: fg)),
        ],
      ),
    );
  }
}
