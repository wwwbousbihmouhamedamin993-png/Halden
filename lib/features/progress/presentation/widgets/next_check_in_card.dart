import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/progress_ring.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Next check-in: a countdown ring, or a call to start when it is due.
class NextCheckInCard extends StatelessWidget {
  const NextCheckInCard({required this.calendar, required this.onStart, super.key});

  final ProgrammeCalendar calendar;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (calendar.checkInDue) {
      return HeroCard(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow('Day ${calendar.nextCheckInDay} check-in', color: c.onHeroMuted),
            const SizedBox(height: Insets.xs),
            Text('Your check-in is ready', style: context.text.headlineMedium!.copyWith(color: c.onHero)),
            const SizedBox(height: Insets.xs),
            Text(
              'Four quick ratings, about two minutes. See how your scores have moved.',
              style: context.text.bodyLarge!.copyWith(color: c.onHeroMuted),
            ),
            const SizedBox(height: Insets.lg),
            HaldenButton(
              label: 'Start check-in',
              variant: HaldenButtonVariant.accent,
              icon: LucideIcons.flag,
              onPressed: onStart,
            ),
          ],
        ),
      );
    }
    const span = ProgrammeCalendar.checkInInterval;
    final left = calendar.daysUntilNextCheckIn;
    return HaldenCard(
      padding: const EdgeInsets.all(Insets.lg),
      child: Row(
        children: [
          ProgressRing(
            progress: 1 - left / span,
            color: c.accent,
            trackColor: c.surfaceMuted,
            size: 64,
            strokeWidth: 6,
            child: Text('$left', style: context.text.titleLarge!.copyWith(fontFeatures: tabularFigures)),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Next check-in'),
                const SizedBox(height: 2),
                Text('Day ${calendar.nextCheckInDay}', style: context.text.titleLarge),
                Text(
                  left == 1 ? 'Tomorrow · takes 2 minutes' : '$left days to go · takes 2 minutes',
                  style: context.text.bodyMedium!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
