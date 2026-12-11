import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/programme/presentation/widgets/score_compare_row.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Day 90 review: baseline vs latest scores, totals, and what comes next.
class Day90SummaryPage extends ConsumerStatefulWidget {
  const Day90SummaryPage({super.key});

  @override
  ConsumerState<Day90SummaryPage> createState() => _Day90SummaryPageState();
}

class _Day90SummaryPageState extends ConsumerState<Day90SummaryPage> {
  @override
  void initState() {
    super.initState();
    Haptics.success();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final progress = ref.watch(trainingControllerProvider);
    final calendar = ref.watch(programmeCalendarProvider);
    final baseline = progress.baseline;
    final final90 = progress.checkInFor(ProgrammeCalendar.programmeLength);
    final latest = final90 ?? (progress.checkIns.length > 1 ? progress.checkIns.last : null);
    final reached = calendar.currentDay >= ProgrammeCalendar.programmeLength;

    return DetailPage(
      title: 'Day 90 review',
      largeTitle: false,
      slivers: [
        SliverPadding(
          padding: Insets.page,
          sliver: SliverList.list(
            children: [
              _CelebrationHero(reached: reached),
              const SizedBox(height: Insets.md),
              if (baseline != null && latest != null)
                HaldenCard(
                  padding: const EdgeInsets.all(Insets.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Where you started, where you are'),
                      const SizedBox(height: Insets.md),
                      ScoreCompareRow(label: 'Control', start: baseline.control, end: latest.control),
                      const SizedBox(height: Insets.lg),
                      ScoreCompareRow(label: 'Strength', start: baseline.strength, end: latest.strength),
                    ],
                  ),
                )
              else
                HaldenCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your Day 90 check-in is waiting', style: context.text.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Two minutes to see how your scores compare with Day 1.',
                        style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
                      ),
                      const SizedBox(height: Insets.md),
                      HaldenButton(
                        label: 'Start check-in',
                        icon: LucideIcons.flag,
                        onPressed: () => context.push(Routes.checkIn),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: Insets.md),
              Row(
                children: [
                  Expanded(
                    child: _TotalTile(
                      value: '${progress.totalSessions}',
                      label: 'Sessions',
                      icon: LucideIcons.dumbbell,
                    ),
                  ),
                  const SizedBox(width: Insets.md),
                  Expanded(
                    child: _TotalTile(
                      value: '${progress.totalMinutes}',
                      label: 'Minutes trained',
                      icon: LucideIcons.timer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.md),
              _WhatNext(nextCheckInDay: calendar.nextCheckInDay),
              const SizedBox(height: Insets.lg),
              HaldenButton(label: 'Continue training', onPressed: () => context.go(Routes.today)),
              const SizedBox(height: Insets.xs),
              HaldenButton.ghost(label: 'Start the programme again', onPressed: () => _restart(context)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _restart(BuildContext context) async {
    final ok = await showAdaptiveConfirm(
      context: context,
      title: 'Start again from Day 1?',
      message: 'Your programme days reset to today. Your Day 1 baseline stays as your starting point.',
      confirmLabel: 'Start again',
    );
    if (!ok || !context.mounted) return;
    ref.read(trainingControllerProvider.notifier).resetProgress();
    context.go(Routes.today);
  }
}

class _CelebrationHero extends StatelessWidget {
  const _CelebrationHero({required this.reached});

  final bool reached;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HeroCard(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.xl),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const HaldenLottie(HaldenAnimation.celebration, size: 180, repeat: false, onDarkSurface: true),
            const SizedBox(height: Insets.xs),
            Text(
              reached ? 'Ninety days.' : 'Almost there.',
              style: context.text.headlineMedium!.copyWith(color: c.onHero),
            ),
            const SizedBox(height: Insets.xs),
            Text(
              reached
                  ? 'You showed up, day after day. That steadiness is what builds control.'
                  : 'Your full review unlocks on Day 90. This is a preview of what it will show.',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge!.copyWith(color: c.onHeroMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalTile extends StatelessWidget {
  const _TotalTile({required this.value, required this.label, required this.icon});

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c.textSecondary),
          const SizedBox(height: Insets.sm),
          Text(value, style: context.text.headlineLarge!.copyWith(fontFeatures: tabularFigures)),
          Text(label, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _WhatNext extends StatelessWidget {
  const _WhatNext({required this.nextCheckInDay});

  final int nextCheckInDay;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = [
      (LucideIcons.refreshCw, 'Rotating sessions', 'Fresh exercise mixes keep each day interesting.'),
      (LucideIcons.trendingUp, 'Gradual progression', 'Longer holds and steadier variations over time.'),
      (LucideIcons.flag, 'Check-ins every 30 days', 'Day $nextCheckInDay is next. Your scores keep updating.'),
    ];
    return HaldenCard(
      padding: const EdgeInsets.all(Insets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Keep it going', style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text('Training continues after Day 90.', style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
          const SizedBox(height: Insets.md),
          for (final (icon, title, body) in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Insets.sm + 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
                    child: Icon(icon, size: 16, color: c.brand),
                  ),
                  const SizedBox(width: Insets.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.text.titleSmall),
                        Text(body, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
