import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showDaySheet(BuildContext context, int day) => showAdaptiveSheet<void>(
  context: context,
  builder: (_) => DaySheet(day: day),
);

/// A single day's plan: status, exercises, minutes, and the next step.
class DaySheet extends ConsumerWidget {
  const DaySheet({required this.day, super.key});

  final int day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final calendar = ref.watch(programmeCalendarProvider);
    final plan = ref.watch(sessionPlanProvider(day));
    final status = calendar.statusOf(day);
    final checkIn = ProgrammeCalendar.isCheckInDay(day);
    final recorded = ref.watch(trainingControllerProvider).checkInFor(day) != null;

    final (String label, IconData icon, Color bg, Color fg) = switch (status) {
      DayStatus.done => ('Completed', LucideIcons.circleCheck, c.brand, c.onBrand),
      DayStatus.today => ('Today', LucideIcons.sun, c.accent, c.onAccent),
      DayStatus.missed => ('Missed', LucideIcons.minus, c.surfaceMuted, c.textSecondary),
      DayStatus.upcoming => ('Upcoming', LucideIcons.calendar, c.surfaceMuted, c.textSecondary),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm),
          child: Row(
            children: [
              Expanded(child: Eyebrow('Day $day of ${ProgrammeCalendar.programmeLength}')),
              Pill(label: label, icon: icon, background: bg, foreground: fg),
            ],
          ),
        ),
        const SizedBox(height: Insets.xs),
        Semantics(header: true, child: Text(plan.title, style: context.text.headlineMedium)),
        const SizedBox(height: 4),
        Text(
          '${plan.exercises.length} exercises · ${plan.estimatedMinutes} min · ${plan.level.label} level',
          style: context.text.bodyMedium!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
        ),
        if (status == DayStatus.missed) ...[
          const SizedBox(height: Insets.xs),
          Text('Consistency beats perfection. Pick up with today.', style: context.text.bodyMedium),
        ],
        const SizedBox(height: Insets.md),
        Flexible(
          child: SingleChildScrollView(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: BorderRadius.circular(Radii.md + 2),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < plan.exercises.length; i++) ...[
                    if (i > 0) Divider(height: 1, indent: Insets.md, endIndent: Insets.md, color: c.border),
                    _ExerciseRow(
                      index: i + 1,
                      name: plan.exercises[i].name,
                      category: plan.exercises[i].category.label,
                      minutes: plan.exercises[i].durationMinutes,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (checkIn) ...[
          const SizedBox(height: Insets.sm),
          Row(
            children: [
              Icon(LucideIcons.flag, size: 16, color: c.brand),
              const SizedBox(width: Insets.xs),
              Expanded(
                child: Text(
                  recorded ? 'Check-in recorded for this day.' : 'Includes a 2-minute check-in to update your scores.',
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: Insets.lg),
        if (status == DayStatus.today && !calendar.todayCompleted)
          HaldenButton(
            label: "Start today's session",
            icon: LucideIcons.play,
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              unawaited(router.push(Routes.sessionToday));
            },
          )
        else
          HaldenButton.secondary(label: 'Close', onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.index, required this.name, required this.category, required this.minutes});

  final int index;
  final String name;
  final String category;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$index',
              style: context.text.labelLarge!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.text.titleSmall),
                Text(category, style: context.text.bodySmall!.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          Text(
            '$minutes min',
            style: context.text.labelMedium!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
          ),
        ],
      ),
    );
  }
}
