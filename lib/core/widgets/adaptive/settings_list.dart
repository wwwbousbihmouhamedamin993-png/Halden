import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassGroupedSection, GlassListTile, GlassSurfaceStyle;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A titled group of [SettingsTile]s.
///
/// iOS: inset-grouped Liquid Glass section (solid surface, native dividers).
/// Android: One UI rounded container (26 pt radius) with inset dividers.
class SettingsSection extends StatelessWidget {
  const SettingsSection({required this.children, this.title, this.footer, super.key});

  final String? title;
  final String? footer;
  final List<SettingsTile> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final header = title == null ? null : Text(title!.toUpperCase(), style: context.text.labelSmall);
    final footerText = footer == null ? null : Text(footer!, style: context.text.bodySmall);

    if (context.useGlass) {
      // Aligned to the page gutter, like every other card on the page.
      return GlassGroupedSection(
        surfaceStyle: GlassSurfaceStyle.solid,
        color: c.surface,
        margin: const EdgeInsets.symmetric(horizontal: Insets.gutter, vertical: 6),
        header: header,
        footer: footerText,
        dividerIndent: 60,
        children: [for (final t in children) t._glass(context)],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.xs), child: header),
          Material(
            color: c.surface,
            borderRadius: BorderRadius.circular(26),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) Divider(indent: 64, endIndent: Insets.lg, height: 1, color: c.border),
                  children[i]._material(context),
                ],
              ],
            ),
          ),
          if (footerText != null)
            Padding(padding: const EdgeInsets.fromLTRB(Insets.md, Insets.xs, Insets.md, 0), child: footerText),
        ],
      ),
    );
  }
}

/// A single settings row. Use the named constructors for the common kinds.
class SettingsTile {
  const SettingsTile.navigation({
    required this.title,
    required this.icon,
    required VoidCallback this.onTap,
    this.subtitle,
    this.value,
    this.iconColor,
    this.destructive = false,
  }) : toggleValue = null,
       onToggle = null;

  const SettingsTile.toggle({
    required this.title,
    required this.icon,
    required bool value,
    required ValueChanged<bool>? onChanged,
    this.subtitle,
    this.iconColor,
  }) : toggleValue = value,
       onToggle = onChanged,
       onTap = null,
       value = null,
       destructive = false;

  const SettingsTile.action({
    required this.title,
    required this.icon,
    required VoidCallback this.onTap,
    this.subtitle,
    this.destructive = false,
    this.iconColor,
  }) : toggleValue = null,
       onToggle = null,
       value = null;

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;

  /// Trailing value text for navigation rows ("08:00", "System").
  final String? value;
  final VoidCallback? onTap;
  final bool? toggleValue;
  final ValueChanged<bool>? onToggle;
  final bool destructive;

  bool get _isToggle => toggleValue != null;

  Widget _leading(BuildContext context) {
    final c = context.colors;
    final color = destructive ? c.danger : (iconColor ?? c.brand);
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(icon, size: 17, color: color),
    );
  }

  Widget? _trailing(BuildContext context) {
    final c = context.colors;
    if (_isToggle) {
      return AdaptiveSwitch(value: toggleValue!, onChanged: onToggle, semanticLabel: title);
    }
    if (onTap == null || (value == null && destructive)) return null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null) Text(value!, style: context.text.bodyMedium),
        if (value == null || context.useGlass) ...[
          const SizedBox(width: 4),
          Icon(LucideIcons.chevronRight, size: 18, color: c.textSecondary.withValues(alpha: 0.7)),
        ],
      ],
    );
  }

  TextStyle _titleStyle(BuildContext context) => context.text.bodyLarge!.copyWith(
    fontWeight: FontWeight.w600,
    color: destructive ? context.colors.danger : context.colors.textPrimary,
  );

  Widget _glass(BuildContext context) => GlassListTile(
    leading: _leading(context),
    title: Text(title, style: _titleStyle(context)),
    subtitle: subtitle == null ? null : Text(subtitle!, style: context.text.bodySmall),
    trailing: _trailing(context),
    onTap: _isToggle ? () => onToggle?.call(!toggleValue!) : onTap,
  );

  Widget _material(BuildContext context) => ListTile(
    minTileHeight: 64,
    contentPadding: const EdgeInsets.symmetric(horizontal: Insets.md + 2),
    leading: _leading(context),
    title: Text(title, style: _titleStyle(context)),
    subtitle: subtitle == null
        ? (value != null && !_isToggle
              ? Text(value!, style: context.text.bodySmall!.copyWith(color: context.colors.brand))
              : null)
        : Text(subtitle!, style: context.text.bodySmall),
    trailing: _isToggle ? _trailing(context) : (value == null ? _trailing(context) : null),
    onTap: _isToggle ? () => onToggle?.call(!toggleValue!) : onTap,
  );
}
