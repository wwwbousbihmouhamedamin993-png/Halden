import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/option_card.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/domain/onboarding_answers.dart';
import 'package:halden/features/onboarding/presentation/widgets/choice_step.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:halden/features/training/domain/check_in.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Baseline: how long before finishing.
class ControlStep extends ConsumerWidget {
  const ControlStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChoiceStep<ControlBaseline>(
    eyebrow: 'Baseline',
    title: 'How long do you typically last before wanting to finish?',
    subtitle: 'Calibrates your starting Control score. Stays private on this device.',
    options: ControlBaseline.values,
    labelOf: (o) => o.label,
    selected: ref.watch(onboardingDraftProvider.select((s) => s.answers.control)),
    onSelect: ref.read(onboardingDraftProvider.notifier).answerControl,
  );
}

/// Baseline: how consistently firm.
class FirmnessStep extends ConsumerWidget {
  const FirmnessStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChoiceStep<FirmnessBaseline>(
    eyebrow: 'Baseline',
    title: 'How consistently are you satisfied with your firmness?',
    subtitle: 'There are no right answers. This sets your starting Strength score.',
    options: FirmnessBaseline.values,
    labelOf: (o) => o.label,
    selected: ref.watch(onboardingDraftProvider.select((s) => s.answers.firmness)),
    onSelect: ref.read(onboardingDraftProvider.notifier).answerFirmness,
  );
}

/// Awareness: tension and rushing.
class TensionStep extends ConsumerWidget {
  const TensionStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final selected = ref.watch(onboardingDraftProvider.select((s) => s.answers.tension));
    return StepLayout(
      eyebrow: 'Awareness',
      title: 'Do you notice yourself tensing your lower body or rushing when things get intense?',
      subtitle: 'Many men carry tension they are not aware of, and it shapes timing.',
      header: const Padding(
        padding: EdgeInsets.only(bottom: Insets.xs),
        child: Align(alignment: Alignment.centerLeft, child: HaldenLottie(HaldenAnimation.tension, size: 96)),
      ),
      children: [
        for (final option in TensionFrequency.values)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.sm),
            child: OptionCard(
              title: option.label,
              selected: option == selected,
              onTap: () => draft.answerTension(option),
            ),
          ),
      ],
    );
  }
}

/// Starting level.
class LevelStep extends ConsumerWidget {
  const LevelStep({super.key});

  static const _copy = {
    ExerciseLevel.easy: ('Starting fresh', 'Gentle introductions, shorter holds, clear floor cues'),
    ExerciseLevel.normal: ('Moderately active', 'Balanced sets and steady progression across 90 days'),
    ExerciseLevel.hard: ('Regularly train', 'Longer holds and more coordination from week one'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChoiceStep<ExerciseLevel>(
    eyebrow: 'Starting level',
    title: 'How comfortable are you with floor mobility and core exercises?',
    subtitle: 'Sets how your programme begins. It adapts as you go.',
    options: ExerciseLevel.values,
    labelOf: (o) => '${_copy[o]!.$1} · ${o.label}',
    subtitleOf: (o) => _copy[o]!.$2,
    selected: ref.watch(onboardingDraftProvider.select((s) => s.answers.level)),
    onSelect: ref.read(onboardingDraftProvider.notifier).answerLevel,
  );
}

/// Safety screening for sudden onset or pain.
class SafetyStep extends ConsumerWidget {
  const SafetyStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final answer = ref.watch(onboardingDraftProvider.select((s) => s.answers.suddenOnsetOrPain));
    return StepLayout(
      eyebrow: 'Safety check',
      title: 'Did erection difficulties start suddenly, or do you have pain or cardiovascular symptoms?',
      subtitle: 'We ask every member, to make sure physical training is the right first step.',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.sm),
          child: OptionCard(
            title: 'No, gradual or long-standing',
            subtitle: 'Continue building your 90-day programme',
            leading: LucideIcons.circleCheck,
            selected: answer == false,
            onTap: () => draft.answerSafety(suddenOnsetOrPain: false),
          ),
        ),
        OptionCard(
          title: 'Yes, sudden onset or pain',
          subtitle: 'We will point you to the right first step',
          leading: LucideIcons.stethoscope,
          selected: answer ?? false,
          onTap: () => draft.answerSafety(suddenOnsetOrPain: true),
        ),
      ],
    );
  }
}

/// Doctor advisory, shown only after a "yes" on the safety question.
class AdvisoryStep extends ConsumerWidget {
  const AdvisoryStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final c = context.colors;
    return StepLayout(
      eyebrow: 'Before you start',
      title: 'Check in with a doctor first.',
      subtitle: 'Halden is physical training. It never replaces medical care.',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HaldenButton(
            label: "I'll speak to a doctor first",
            onPressed: () => draft.acknowledgeAdvisory(speakToDoctorFirst: true),
          ),
          const SizedBox(height: Insets.xs),
          HaldenButton.secondary(
            label: "I've already been cleared",
            onPressed: () => draft.acknowledgeAdvisory(speakToDoctorFirst: false),
          ),
        ],
      ),
      children: [
        HaldenCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
                child: Icon(LucideIcons.heartPulse, size: 20, color: c.brand),
              ),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  'Sudden changes in erection quality, pelvic pain or cardiovascular symptoms can sometimes point to '
                  'something that deserves a proper evaluation.',
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Insets.sm),
        HaldenCard(
          child: Text(
            'A doctor or physiotherapist is the safest first step. You can start Halden once you are comfortable, '
            'and we will keep a note on your profile.',
            style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// "How did you hear about Halden?"
class AttributionStep extends ConsumerWidget {
  const AttributionStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChoiceStep<AttributionSource>(
    eyebrow: 'One last question',
    title: 'Where did you hear about Halden?',
    subtitle: 'Helps us keep our focus on practical, evidence-based training.',
    options: AttributionSource.values,
    labelOf: (o) => o.label,
    selected: ref.watch(onboardingDraftProvider.select((s) => s.answers.attribution)),
    onSelect: ref.read(onboardingDraftProvider.notifier).answerAttribution,
  );
}
