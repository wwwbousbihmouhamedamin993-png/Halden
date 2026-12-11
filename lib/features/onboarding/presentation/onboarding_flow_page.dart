import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/domain/onboarding_step.dart';
import 'package:halden/features/onboarding/presentation/steps/anchor_step.dart';
import 'package:halden/features/onboarding/presentation/steps/arc_steps.dart';
import 'package:halden/features/onboarding/presentation/steps/goal_step.dart';
import 'package:halden/features/onboarding/presentation/steps/outcomes_step.dart';
import 'package:halden/features/onboarding/presentation/steps/paywall_step.dart';
import 'package:halden/features/onboarding/presentation/steps/personalizing_step.dart';
import 'package:halden/features/onboarding/presentation/steps/profile_step.dart';
import 'package:halden/features/onboarding/presentation/steps/questions.dart';
import 'package:halden/features/onboarding/presentation/steps/rating_step.dart';
import 'package:halden/features/onboarding/presentation/steps/reminder_step.dart';
import 'package:halden/features/onboarding/presentation/steps/splash_step.dart';
import 'package:halden/features/onboarding/presentation/steps/summary_step.dart';
import 'package:halden/features/onboarding/presentation/steps/welcome_step.dart';
import 'package:halden/features/onboarding/presentation/widgets/progress_header.dart';
import 'package:material_ui/material_ui.dart';

/// The whole first-run experience, one step at a time. The step's answers
/// live in [onboardingDraftProvider]; finishing hands over to Today via the
/// router's onboarding redirect.
class OnboardingFlowPage extends ConsumerWidget {
  const OnboardingFlowPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingDraftProvider);
    final draft = ref.read(onboardingDraftProvider.notifier);
    final step = state.step;
    final onForest = step == OnboardingStep.splash || step == OnboardingStep.welcome;
    final isDrawback = step == OnboardingStep.drawbacksCost || step == OnboardingStep.drawbacksStall;
    final c = context.colors;

    return PopScope(
      canPop: !state.canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) draft.back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (onForest || context.isDark) ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: AnimatedContainer(
          duration: Motion.expressive,
          curve: Motion.easeOut,
          color: onForest ? BrandColors.forest : c.background,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              bottom: step != OnboardingStep.welcome,
              child: Column(
                children: [
                  if (step.showsProgress)
                    ProgressHeader(
                      progress: state.progress,
                      canGoBack: state.canGoBack,
                      onBack: draft.back,
                      accent: isDrawback ? drawbackTerracotta : null,
                    )
                  else if (!step.isEntry)
                    ProgressHeader(progress: 1, canGoBack: state.canGoBack, onBack: draft.back),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: Motion.expressive,
                      reverseDuration: Motion.standard,
                      switchInCurve: Motion.easeOut,
                      switchOutCurve: Motion.easeOut,
                      transitionBuilder: (child, animation) =>
                          _StepTransition(animation: animation, forward: state.forward, child: child),
                      child: KeyedSubtree(key: ValueKey(step), child: _stepFor(step, draft)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepFor(OnboardingStep step, OnboardingDraft draft) => switch (step) {
    OnboardingStep.splash => SplashStep(onDone: draft.next),
    OnboardingStep.welcome => WelcomeStep(onStart: draft.next),
    OnboardingStep.profile => const ProfileStep(),
    OnboardingStep.goal => const GoalStep(),
    OnboardingStep.control => const ControlStep(),
    OnboardingStep.firmness => const FirmnessStep(),
    OnboardingStep.tension => const TensionStep(),
    OnboardingStep.level => const LevelStep(),
    OnboardingStep.safety => const SafetyStep(),
    OnboardingStep.advisory => const AdvisoryStep(),
    OnboardingStep.attribution => const AttributionStep(),
    OnboardingStep.drawbacksCost => const DrawbacksStep(second: false),
    OnboardingStep.drawbacksStall => const DrawbacksStep(second: true),
    OnboardingStep.benefitsMethod => const BenefitsStep(second: false),
    OnboardingStep.benefitsResearch => const BenefitsStep(second: true),
    OnboardingStep.outcomes => const OutcomesStep(),
    OnboardingStep.reminder => const ReminderStep(),
    OnboardingStep.personalizing => const PersonalizingStep(),
    OnboardingStep.rating => const RatingStep(),
    OnboardingStep.anchor => const AnchorStep(),
    OnboardingStep.summary => const SummaryStep(),
    OnboardingStep.paywall => const PaywallStep(),
  };
}

/// Fade with a short horizontal drift in the direction of travel. Incoming
/// and outgoing children share this builder; the outgoing one runs reversed.
class _StepTransition extends StatelessWidget {
  const _StepTransition({required this.animation, required this.forward, required this.child});

  final Animation<double> animation;
  final bool forward;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.2, 1, curve: Motion.easeOut),
    );
    if (Motion.reduced(context)) return FadeTransition(opacity: fade, child: child);
    final dx = forward ? 0.06 : -0.06;
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: Tween(begin: Offset(dx, 0), end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }
}
