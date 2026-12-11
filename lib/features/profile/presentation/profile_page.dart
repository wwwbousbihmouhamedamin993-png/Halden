import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/library/application/library_filter.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/profile/presentation/widgets/activity_timeline.dart';
import 'package:halden/features/profile/presentation/widgets/focus_card.dart';
import 'package:halden/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:halden/features/profile/presentation/widgets/profile_stats.dart';
import 'package:halden/features/profile/presentation/widgets/saved_list.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Personal page opened from the Today header: who you are, how you are
/// doing, what you saved.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider);
    final calendar = ref.watch(programmeCalendarProvider);
    final progress = ref.watch(trainingControllerProvider);
    final saved = ref.watch(savedExercisesProvider);
    final recent = (progress.sessions.toList()..sort((a, b) => b.completedAt.compareTo(a.completedAt)))
        .take(8)
        .toList();
    final c = context.colors;

    return DetailPage(
      title: 'Profile',
      largeTitle: false,
      actions: [
        AdaptiveIconButton(
          icon: LucideIcons.settings,
          tooltip: 'Settings',
          onPressed: () => context.push(Routes.settings),
        ),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.md, Insets.gutter, 0),
          sliver: SliverList.list(
            children: [
              Center(child: ProfileAvatar(size: 108, ring: c.accent)),
              const SizedBox(height: Insets.md),
              Text(profile.displayName, style: context.text.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: Insets.xs),
              Center(child: Pill(label: profile.goal.label)),
              const SizedBox(height: Insets.md),
              Center(
                child: SizedBox(
                  width: 180,
                  child: HaldenButton.secondary(
                    label: 'Edit profile',
                    height: 44,
                    onPressed: () => context.push(Routes.editProfile),
                  ),
                ),
              ),
              const SizedBox(height: Insets.xl),
              ProfileStats(
                day: calendar.currentDay,
                sessions: progress.totalSessions,
                minutes: progress.totalMinutes,
                streak: calendar.streak,
              ),
              const SizedBox(height: Insets.xl),
              AdaptiveSegmented(
                labels: const ['Activity', 'Saved'],
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              const SizedBox(height: Insets.lg),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(
                  key: ValueKey(_tab),
                  child: _tab == 0 ? ActivityTimeline(sessions: recent) : SavedList(exercises: saved),
                ),
              ),
              const SizedBox(height: Insets.lg),
              FocusCard(priorities: profile.priorities.toList()),
            ],
          ),
        ),
      ],
    );
  }
}
