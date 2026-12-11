import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/utils/clock.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/today/presentation/widgets/exercise_preview.dart';
import 'package:halden/features/today/presentation/widgets/milestone_cards.dart';
import 'package:halden/features/today/presentation/widgets/profile_button.dart';
import 'package:halden/features/today/presentation/widgets/today_hero.dart';
import 'package:halden/features/today/presentation/widgets/week_strip.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Home tab: today's session, week at a glance and what is coming up.
class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final name = ref.watch(profileControllerProvider.select((p) => p.name)).trim();
    final calendar = ref.watch(programmeCalendarProvider);
    final plan = ref.watch(todaySessionProvider);

    final greeting = _greeting(now.hour);
    final sections = <Widget>[
      TodayHero(calendar: calendar, plan: plan),
      if (calendar.checkInDue) CheckInCard(day: calendar.nextCheckInDay),
      if (calendar.isBeyondProgramme) const Day90Card(),
      WeekStrip(activity: calendar.weekActivity, todayIndex: calendar.todayWeekIndex, streak: calendar.streak),
      ExercisePreview(plan: plan, done: calendar.todayCompleted),
    ];

    return TabPage(
      title: name.isEmpty ? greeting : '$greeting, $name',
      eyebrow: '${_weekdays[now.weekday - 1]} · ${Formatters.shortDate(now)}',
      actions: const [ProfileButton()],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.gutter),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              for (var i = 0; i < sections.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.md),
                  child: Animate(
                    effects: Motion.reduced(context)
                        ? [FadeEffect(duration: Motion.standard, curve: Motion.easeOut, delay: Motion.staggerAt(i))]
                        : [
                            FadeEffect(duration: Motion.standard, curve: Motion.easeOut, delay: Motion.staggerAt(i)),
                            MoveEffect(
                              begin: const Offset(0, 8),
                              end: Offset.zero,
                              duration: Motion.standard,
                              curve: Motion.easeOut,
                              delay: Motion.staggerAt(i),
                            ),
                          ],
                    child: sections[i],
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }

  static const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  static String _greeting(int hour) => switch (hour) {
    < 5 => 'Good evening',
    < 12 => 'Good morning',
    < 18 => 'Good afternoon',
    _ => 'Good evening',
  };
}
