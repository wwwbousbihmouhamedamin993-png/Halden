import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:halden/features/training/domain/session_planner.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The one forest surface on the page: today's session, or the
/// "done for today" state.
class TodayHero extends StatelessWidget {
  const TodayHero({required this.calendar, required this.plan, super.key});

  final ProgrammeCalendar calendar;
  final SessionPlan plan;

  @override
  Widget build(BuildContext context) {
    return calendar.todayCompleted ? _Done(day: plan.day) : _Pending(calendar: calendar, plan: plan);
  }
}

class _Pending extends StatelessWidget {
  const _Pending({required this.calendar, required this.plan});

  final ProgrammeCalendar calendar;
  final SessionPlan plan;

  @override
  Widget build(BuildContext context) {
    final day = plan.day;
    final beyond = calendar.isBeyondProgramme;
    final muted = BrandColors.offWhite.withValues(alpha: 0.72);
    final count = plan.exercises.length;
    return HeroCard(
      padding: const EdgeInsets.all(Insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Eyebrow(beyond ? 'Day $day' : 'Day $day of 90', color: BrandColors.mint)),
              const HaldenLottie(HaldenAnimation.splashFlame, size: 44, onDarkSurface: true),
            ],
          ),
          const SizedBox(height: Insets.xs),
          Text(plan.title, style: context.text.headlineMedium!.copyWith(color: BrandColors.offWhite, height: 1.15)),
          const SizedBox(height: Insets.sm),
          Row(
            children: [
              Icon(LucideIcons.clock, size: 15, color: muted),
              const SizedBox(width: 6),
              Text(
                '${plan.estimatedMinutes} min',
                style: context.text.bodyMedium!.copyWith(color: muted, fontFeatures: tabularFigures),
              ),
              const SizedBox(width: Insets.md),
              Icon(LucideIcons.layers, size: 15, color: muted),
              const SizedBox(width: 6),
              Text(
                '$count ${count == 1 ? 'exercise' : 'exercises'}',
                style: context.text.bodyMedium!.copyWith(color: muted, fontFeatures: tabularFigures),
              ),
            ],
          ),
          if (!beyond) ...[const SizedBox(height: Insets.lg), _DayBar(day: day)],
          const SizedBox(height: Insets.xl),
          HaldenButton(
            label: 'Start session',
            variant: HaldenButtonVariant.accent,
            icon: LucideIcons.play,
            onPressed: () {
              Haptics.impact();
              unawaited(context.push(Routes.sessionToday));
            },
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Day $day of 90',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.pill),
        child: LinearProgressIndicator(
          value: (day / 90).clamp(0, 1),
          minHeight: 5,
          backgroundColor: BrandColors.offWhite.withValues(alpha: 0.14),
          valueColor: const AlwaysStoppedAnimation(BrandColors.mint),
        ),
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) {
    final muted = BrandColors.offWhite.withValues(alpha: 0.72);
    return HeroCard(
      padding: const EdgeInsets.all(Insets.xl),
      child: Column(
        children: [
          const HaldenLottie(HaldenAnimation.celebration, size: 132, repeat: false, onDarkSurface: true),
          const SizedBox(height: Insets.xs),
          Text(
            'Today is done.',
            textAlign: TextAlign.center,
            style: context.text.headlineMedium!.copyWith(color: BrandColors.offWhite),
          ),
          const SizedBox(height: Insets.xxs + 2),
          Text(
            'Day $day complete. Rest well and come back tomorrow.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge!.copyWith(color: muted),
          ),
          const SizedBox(height: Insets.lg),
          HaldenButton(
            label: "Repeat today's session",
            variant: HaldenButtonVariant.inverse,
            onPressed: () => context.push(Routes.sessionToday),
          ),
        ],
      ),
    );
  }
}
