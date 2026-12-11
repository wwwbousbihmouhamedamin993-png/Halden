/// Every screen of the onboarding flow, in order.
enum OnboardingStep {
  splash,
  welcome,
  profile,
  goal,
  control,
  firmness,
  tension,
  level,
  safety,

  /// Only shown after a "yes" on the safety question.
  advisory,
  attribution,
  drawbacksCost,
  drawbacksStall,
  benefitsMethod,
  benefitsResearch,
  outcomes,
  reminder,
  personalizing,
  rating,
  anchor,
  summary,
  paywall;

  /// Steps that carry the slim progress indicator.
  bool get showsProgress => index >= profile.index && index <= summary.index && this != personalizing;

  /// Steps with no back button (nothing meaningful to go back to).
  bool get isEntry => this == splash || this == welcome || this == personalizing;
}
