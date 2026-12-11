import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/settings/application/plan_summary.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:halden/features/subscription/domain/subscription.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Forest card summarising the current plan.
class PlanHero extends StatelessWidget {
  const PlanHero({required this.summary, required this.status, super.key});

  final PlanSummary summary;
  final SubscriptionStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final plan = status.plan;
    final badge = switch (summary.state) {
      PlanState.none => 'Not active',
      PlanState.trial => 'Free trial',
      PlanState.active => 'Active',
      PlanState.cancelled => 'Ending',
    };
    return SettingsInset(
      child: HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Eyebrow('Your plan', color: BrandColors.mint),
                const Spacer(),
                Pill(
                  label: badge,
                  icon: summary.state == PlanState.none ? LucideIcons.circleDashed : LucideIcons.circleCheck,
                  background: Colors.white.withValues(alpha: 0.14),
                  foreground: c.onHero,
                ),
              ],
            ),
            const SizedBox(height: Insets.md),
            Text(
              summary.state == PlanState.none ? 'No active plan' : '${plan?.title ?? ''} plan',
              style: context.text.headlineMedium!.copyWith(color: c.onHero),
            ),
            const SizedBox(height: Insets.xxs),
            Text(summary.detail, style: context.text.bodyLarge!.copyWith(color: c.onHeroMuted)),
            if (plan != null && summary.state != PlanState.none) ...[
              const SizedBox(height: Insets.md),
              Text(
                plan.price,
                style: context.text.bodyMedium!.copyWith(color: c.onHero, fontFeatures: tabularFigures),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
