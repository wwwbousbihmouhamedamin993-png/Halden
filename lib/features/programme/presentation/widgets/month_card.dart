import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/programme/application/programme_view.dart';
import 'package:halden/features/programme/presentation/widgets/day_cell.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:material_ui/material_ui.dart';

/// A 30-day block: header with progress count and a 6 x 5 grid of days.
class MonthCard extends StatelessWidget {
  const MonthCard({required this.phase, required this.calendar, required this.onDayTap, super.key});

  final ProgrammePhase phase;
  final ProgrammeCalendar calendar;
  final ValueChanged<int> onDayTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final days = [for (var d = phase.firstDay; d <= phase.lastDay; d++) d];
    final done = days.where((d) => calendar.statusOf(d) == DayStatus.done).length;
    final current = calendar.currentDay >= phase.firstDay && calendar.currentDay <= phase.lastDay;

    return HaldenCard(
      padding: const EdgeInsets.all(Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow('${phase.title} · ${phase.rangeLabel}'),
                    const SizedBox(height: 2),
                    Semantics(header: true, child: Text(phase.name, style: context.text.titleLarge)),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$done', style: context.text.titleMedium),
                    TextSpan(
                      text: ' / 30',
                      style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
                style: const TextStyle(fontFeatures: tabularFigures),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(phase.focus, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
          const SizedBox(height: Insets.md),
          GridView.count(
            crossAxisCount: 6,
            mainAxisSpacing: Insets.xs,
            crossAxisSpacing: Insets.xs,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              for (final d in days)
                DayCell(
                  day: d,
                  status: calendar.statusOf(d),
                  isCheckIn: ProgrammeCalendar.isCheckInDay(d),
                  onTap: () => onDayTap(d),
                ),
            ],
          ),
          if (current) ...[
            const SizedBox(height: Insets.sm),
            Text('Tap any day to see its session.', style: context.text.bodySmall!.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}
