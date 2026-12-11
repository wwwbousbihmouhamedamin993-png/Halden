import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:halden/features/settings/application/plan_summary.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Top card of Settings: avatar, name and plan status. Opens the plan page.
class AccountHeader extends ConsumerWidget {
  const AccountHeader({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final name = ref.watch(profileControllerProvider.select((p) => p.displayName));
    final plan = ref.watch(planSummaryProvider);
    return Padding(
      padding: Insets.page,
      child: HaldenCard(
        onTap: onTap,
        semanticLabel: '$name, ${plan.headline}. Open plan.',
        child: Row(
          children: [
            const ProfileAvatar(size: 56),
            const SizedBox(width: Insets.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: context.text.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      _PlanDot(state: plan.state),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          plan.headline,
                          style: context.text.bodyMedium!.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(plan.detail, style: context.text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 20, color: c.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _PlanDot extends StatelessWidget {
  const _PlanDot({required this.state});

  final PlanState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (state) {
      PlanState.none => c.textSecondary,
      PlanState.cancelled => c.danger,
      PlanState.trial || PlanState.active => c.accent,
    };
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
