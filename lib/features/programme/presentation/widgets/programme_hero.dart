import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/progress_ring.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/programme/application/programme_view.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Forest hero: day ring, days remaining and the upcoming check-in.
class ProgrammeHero extends StatelessWidget {
  const ProgrammeHero({required this.calendar, required this.onCheckIn, super.key});

  final ProgrammeCalendar calendar;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final day = calendar.currentDay;
    final beyond = calendar.isBeyondProgramme;
    final phase = ProgrammePhase.of(day);
    final headline = beyond
        ? 'Programme complete'
        : (calendar.daysRemaining == 0 ? 'Final day' : '${calendar.daysRemaining} days to go');
    final sub = beyond ? 'Ongoing sessions keep rotating.' : '${phase.title} · ${phase.name}';

    return HeroCard(
      padding: const EdgeInsets.all(Insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                progress: (day / ProgrammeCalendar.programmeLength).clamp(0, 1),
                color: c.accent,
                trackColor: c.onHero.withValues(alpha: 0.14),
                size: 112,
                strokeWidth: 9,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('DAY', style: context.text.labelSmall!.copyWith(color: c.onHeroMuted)),
                    Text(
                      '$day',
                      style: context.text.headlineLarge!.copyWith(
                        color: c.onHero,
                        height: 1.05,
                        fontFeatures: tabularFigures,
                      ),
                    ),
                    Text(beyond ? 'of 90+' : 'of 90', style: context.text.bodySmall!.copyWith(color: c.onHeroMuted)),
                  ],
                ),
              ),
              const SizedBox(width: Insets.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: context.text.titleLarge!.copyWith(color: c.onHero, fontFeatures: tabularFigures),
                    ),
                    const SizedBox(height: Insets.xxs),
                    Text(sub, style: context.text.bodyMedium!.copyWith(color: c.onHeroMuted)),
                    const SizedBox(height: Insets.sm),
                    _StatusLine(done: calendar.todayCompleted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          Divider(height: 1, color: c.onHero.withValues(alpha: 0.14)),
          const SizedBox(height: Insets.md),
          _CheckInRow(calendar: calendar, onCheckIn: onCheckIn),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Icon(done ? LucideIcons.circleCheck : LucideIcons.circle, size: 16, color: c.accent),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            done ? "Today's session done" : "Today's session ready",
            style: context.text.labelMedium!.copyWith(color: c.onHero),
          ),
        ),
      ],
    );
  }
}

class _CheckInRow extends StatelessWidget {
  const _CheckInRow({required this.calendar, required this.onCheckIn});

  final ProgrammeCalendar calendar;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (calendar.checkInDue) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Day ${calendar.nextCheckInDay} check-in is ready',
            style: context.text.titleMedium!.copyWith(color: c.onHero),
          ),
          const SizedBox(height: 2),
          Text(
            'Two minutes to update your Control and Strength scores.',
            style: context.text.bodyMedium!.copyWith(color: c.onHeroMuted),
          ),
          const SizedBox(height: Insets.md),
          HaldenButton(
            label: 'Start check-in',
            variant: HaldenButtonVariant.accent,
            icon: LucideIcons.flag,
            onPressed: onCheckIn,
          ),
        ],
      );
    }
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: c.onHero.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(LucideIcons.flag, size: 16, color: c.accent),
        ),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Next check-in', style: context.text.labelMedium!.copyWith(color: c.onHeroMuted)),
              Text(
                'Day ${calendar.nextCheckInDay} · ${daysUntilLabel(calendar.daysUntilNextCheckIn)}',
                style: context.text.titleSmall!.copyWith(color: c.onHero, fontFeatures: tabularFigures),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
