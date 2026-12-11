import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/clock.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/progress/application/progress_providers.dart';
import 'package:halden/features/progress/presentation/widgets/next_check_in_card.dart';
import 'package:halden/features/progress/presentation/widgets/recent_sessions.dart';
import 'package:halden/features/progress/presentation/widgets/score_summary_card.dart';
import 'package:halden/features/progress/presentation/widgets/stats_grid.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Progress tab: check-in status, score trends, totals, recent sessions.
class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(progressInsightsProvider);
    final calendar = ref.watch(programmeCalendarProvider);
    final now = ref.watch(clockProvider)();
    final reduced = Motion.reduced(context);

    Widget stagger(int i, Widget child) => reduced
        ? child
        : child
              .animate(delay: Motion.staggerAt(i))
              .fadeIn(duration: Motion.standard, curve: Motion.easeOut)
              .moveY(begin: 8, end: 0, duration: Motion.standard, curve: Motion.easeOut);

    return TabPage(
      title: 'Progress',
      eyebrow: 'Day ${calendar.currentDay}',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xs, Insets.gutter, 0),
          sliver: SliverList.list(
            children: [
              stagger(0, NextCheckInCard(calendar: calendar, onStart: () => context.push(Routes.checkIn))),
              const SizedBox(height: Insets.md),
              stagger(1, ScoreSummaryCard(insights: insights)),
              const SizedBox(height: Insets.md),
              if (!insights.hasData)
                stagger(2, const _EmptyState())
              else ...[
                stagger(2, StatsGrid(insights: insights)),
                if (insights.recentSessions.isNotEmpty) ...[
                  const SizedBox(height: Insets.xl),
                  const SectionHeader('Recent sessions'),
                  const SizedBox(height: Insets.sm),
                  stagger(3, RecentSessions(sessions: insights.recentSessions, now: now)),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      padding: const EdgeInsets.symmetric(vertical: Insets.xl, horizontal: Insets.lg),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const HaldenLottie(HaldenAnimation.emptyState, size: 140),
            const SizedBox(height: Insets.sm),
            Text('Your progress starts here', style: context.text.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Finish your first session and your streak, minutes and trends will appear.',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
