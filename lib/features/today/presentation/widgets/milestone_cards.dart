import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Your day-30 check-in is ready."
class CheckInCard extends StatelessWidget {
  const CheckInCard({required this.day, super.key});

  final int day;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      onTap: () => context.push(Routes.checkIn),
      semanticLabel: 'Day $day check-in',
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
            child: Icon(LucideIcons.clipboardCheck, size: 20, color: c.brand),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Day $day check-in', style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text('A minute to see how far you have come.', style: context.text.bodyMedium),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 20, color: c.textSecondary),
        ],
      ),
    );
  }
}

/// Shown once the 90 days are behind you.
class Day90Card extends StatelessWidget {
  const Day90Card({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      onTap: () => context.push(Routes.day90),
      semanticLabel: 'Your 90 days',
      child: Row(
        children: [
          const HaldenLottie(HaldenAnimation.ninetyDayCurve, size: 64),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('You completed 90 days', style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text('See your journey and keep going.', style: context.text.bodyMedium),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 20, color: c.textSecondary),
        ],
      ),
    );
  }
}
