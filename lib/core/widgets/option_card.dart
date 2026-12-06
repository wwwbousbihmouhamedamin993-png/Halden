import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Selectable answer card used by onboarding questions, the check-in and
/// settings pickers. Shows a check (multi-select) or radio (single-select).
class OptionCard extends StatelessWidget {
  const OptionCard({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.multiSelect = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final IconData? leading;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: !multiSelect,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.easeOut,
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm + 2),
          decoration: BoxDecoration(
            color: selected ? c.accentSoft : c.surface,
            borderRadius: BorderRadius.circular(Radii.md + 2),
            border: Border.all(color: selected ? c.brand : c.border, width: selected ? 1.6 : 1),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                Icon(leading, size: 20, color: selected ? c.brand : c.textSecondary),
                const SizedBox(width: Insets.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: context.text.titleSmall!.copyWith(fontSize: 15)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: context.text.bodySmall),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Insets.sm),
              _Indicator(selected: selected, square: multiSelect),
            ],
          ),
        ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.selected, required this.square});

  final bool selected;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: Motion.fast,
      curve: Motion.easeOut,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: selected ? c.brand : Colors.transparent,
        borderRadius: BorderRadius.circular(square ? 7 : 11),
        border: Border.all(color: selected ? c.brand : c.textSecondary.withValues(alpha: 0.4), width: 1.6),
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0.6,
        duration: Motion.fast,
        curve: Motion.easeOut,
        child: AnimatedOpacity(
          opacity: selected ? 1 : 0,
          duration: Motion.fast,
          child: Icon(LucideIcons.check, size: 14, color: c.onBrand),
        ),
      ),
    );
  }
}
