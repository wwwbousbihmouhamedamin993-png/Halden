import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/option_card.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:halden/features/training/domain/training_goal.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Primary goal: one or both of the two programme directions.
class GoalStep extends ConsumerWidget {
  const GoalStep({super.key});

  static const _options = [TrainingGoal.lastLonger, TrainingGoal.strongerErections];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final goals = ref.watch(onboardingDraftProvider.select((s) => s.answers.goals));
    final resolved = TrainingGoal.resolve(goals);
    final note = switch (resolved) {
      TrainingGoal.both => 'Both selected: your sessions balance release and strength work.',
      TrainingGoal.lastLonger => 'Focused on release and control to help build steadier timing.',
      TrainingGoal.strongerErections => 'Focused on strength and activation to support firmness.',
    };
    return StepLayout(
      eyebrow: 'Your goal',
      title: 'What would you like to train for?',
      subtitle: 'Choose one or both. You can change this any time in Profile.',
      footer: HaldenButton(label: 'Continue', onPressed: draft.next),
      children: [
        for (final goal in _options)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.sm),
            child: OptionCard(
              title: goal.label,
              subtitle: goal.subtitle,
              leading: goal == TrainingGoal.lastLonger ? LucideIcons.timer : LucideIcons.activity,
              multiSelect: true,
              selected: goals.contains(goal),
              onTap: () => draft.toggleGoal(goal),
            ),
          ),
        const SizedBox(height: Insets.xs),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            note,
            key: ValueKey(note),
            style: context.text.bodyMedium!.copyWith(color: context.colors.textSecondary),
          ),
        ),
      ],
    );
  }
}
