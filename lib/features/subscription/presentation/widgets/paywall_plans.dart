import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/subscription/domain/subscription.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The annual / monthly plan picker. Reused by onboarding and by the
/// subscription settings screen.
class PaywallPlans extends StatelessWidget {
  const PaywallPlans({required this.selected, required this.onChanged, super.key});

  final SubscriptionPlan selected;
  final ValueChanged<SubscriptionPlan> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final plan in SubscriptionPlan.values)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.sm),
            child: PlanCard(plan: plan, selected: plan == selected, onTap: () => onChanged(plan)),
          ),
      ],
    );
  }
}

class PlanCard extends StatelessWidget {
  const PlanCard({required this.plan, required this.selected, required this.onTap, super.key});

  final SubscriptionPlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Pressable(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: Motion.fast,
              curve: Motion.easeOut,
              padding: EdgeInsets.fromLTRB(Insets.md, plan.badge == null ? Insets.md : Insets.lg, Insets.md, Insets.md),
              decoration: BoxDecoration(
                color: selected ? c.accentSoft : c.surface,
                borderRadius: Radii.card,
                border: Border.all(color: selected ? c.brand : c.border, width: selected ? 1.8 : 1),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(plan.title, style: text.titleMedium),
                            if (plan.anchorPrice != null) ...[
                              const SizedBox(width: Insets.xs),
                              Text(
                                plan.anchorPrice!,
                                style: text.bodySmall!.copyWith(
                                  color: c.textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                  fontFeatures: tabularFigures,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(plan.subtitle, style: text.bodyMedium!.copyWith(fontFeatures: tabularFigures)),
                        const SizedBox(height: 2),
                        Text(
                          plan.price,
                          style: text.bodySmall!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Insets.sm),
                  AnimatedContainer(
                    duration: Motion.fast,
                    curve: Motion.easeOut,
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? c.brand : Colors.transparent,
                      border: Border.all(
                        color: selected ? c.brand : c.textSecondary.withValues(alpha: 0.4),
                        width: 1.6,
                      ),
                    ),
                    child: selected ? Icon(LucideIcons.check, size: 15, color: c.onBrand) : null,
                  ),
                ],
              ),
            ),
            if (plan.badge != null)
              Positioned(
                top: -10,
                left: Insets.md,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: BrandColors.forest, borderRadius: BorderRadius.circular(Radii.pill)),
                  child: Text(plan.badge!, style: text.labelSmall!.copyWith(color: BrandColors.offWhite, fontSize: 10)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
