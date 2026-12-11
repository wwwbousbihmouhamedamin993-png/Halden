import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/adaptive/settings_list.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/core/widgets/toast.dart';
import 'package:halden/features/onboarding/data/onboarding_repository.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Prototype tools: time travel, replay onboarding, demo data. Reachable from
/// Settings only in debug builds.
class DeveloperPage extends ConsumerWidget {
  const DeveloperPage({super.key});

  static const _days = [1, 7, 16, 30, 45, 60, 89, 90];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(programmeCalendarProvider.select((c) => c.currentDay));
    return DetailPage(
      title: 'Developer',
      slivers: [
        SettingsBody(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SettingsHeader('Jump to day'),
                SettingsInset(
                  child: HaldenCard(
                    child: Wrap(
                      spacing: Insets.xs,
                      runSpacing: Insets.xs,
                      children: [
                        for (final d in _days)
                          _DayChip(
                            day: d,
                            selected: d == current,
                            onTap: () {
                              ref.read(trainingControllerProvider.notifier).debugJumpToDay(d);
                              Toast.show(context, 'Jumped to Day $d');
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Insets.xs),
                SettingsCaption('Simulates a realistic history up to the chosen day. Currently Day $current.'),
              ],
            ),
            SettingsSection(
              title: 'Data',
              children: [
                SettingsTile.action(
                  title: 'Replay onboarding',
                  icon: LucideIcons.rotateCcw,
                  onTap: () async {
                    await ref.read(onboardingCompletedProvider.notifier).reset();
                    if (context.mounted) context.go(Routes.onboarding);
                  },
                ),
                SettingsTile.action(
                  title: 'Seed demo data',
                  subtitle: 'Day 16 history with a sample name',
                  icon: LucideIcons.sprout,
                  onTap: () {
                    final profile = ref.read(profileControllerProvider.notifier);
                    if (ref.read(profileControllerProvider).name.isEmpty) profile.setName('Adam');
                    ref.read(trainingControllerProvider.notifier).debugJumpToDay(16);
                    Toast.show(context, 'Demo data added');
                  },
                ),
                SettingsTile.action(
                  title: 'Clear training data',
                  icon: LucideIcons.eraser,
                  destructive: true,
                  onTap: () async {
                    await ref.read(trainingControllerProvider.notifier).clearAll();
                    if (context.mounted) Toast.show(context, 'Training data cleared');
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.selected, required this.onTap});

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Day $day',
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.easeOut,
          constraints: const BoxConstraints(minWidth: 64, minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: Insets.md),
          decoration: BoxDecoration(
            color: selected ? c.brand : c.surfaceMuted,
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
          child: ExcludeSemantics(
            child: Text(
              'Day $day',
              style: context.text.labelLarge!.copyWith(
                color: selected ? c.onBrand : c.textPrimary,
                fontFeatures: tabularFigures,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
