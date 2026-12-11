import 'package:halden/features/onboarding/domain/onboarding_answers.dart';
import 'package:halden/features/onboarding/domain/onboarding_step.dart';

/// Pure routing rules for the onboarding flow.
abstract final class OnboardingFlow {
  /// The step after [step], given what has been answered.
  static OnboardingStep? next(OnboardingStep step, OnboardingAnswers answers) => switch (step) {
    OnboardingStep.safety => answers.suddenOnsetOrPain ?? false ? OnboardingStep.advisory : OnboardingStep.attribution,
    OnboardingStep.paywall => null,
    _ => OnboardingStep.values[step.index + 1],
  };

  /// The step to return to from [step]. Null where going back makes no sense.
  static OnboardingStep? previous(OnboardingStep step, OnboardingAnswers answers) {
    if (step.isEntry) return null;
    return switch (step) {
      OnboardingStep.attribution =>
        answers.suddenOnsetOrPain ?? false ? OnboardingStep.advisory : OnboardingStep.safety,
      // The "personalizing" interlude is never revisited.
      OnboardingStep.rating => OnboardingStep.reminder,
      _ => OnboardingStep.values[step.index - 1],
    };
  }

  /// Position of [step] among the steps that show progress, as 0..1.
  static double progress(OnboardingStep step, OnboardingAnswers answers) {
    final counted = [
      for (final s in OnboardingStep.values)
        if (s.showsProgress && (s != OnboardingStep.advisory || (answers.suddenOnsetOrPain ?? false))) s,
    ];
    final i = counted.indexOf(step);
    if (i < 0) return 0;
    return (i + 1) / counted.length;
  }
}
