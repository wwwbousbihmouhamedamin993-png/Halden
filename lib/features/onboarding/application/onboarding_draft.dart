import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/onboarding/data/onboarding_repository.dart';
import 'package:halden/features/onboarding/domain/onboarding_answers.dart';
import 'package:halden/features/onboarding/domain/onboarding_flow.dart';
import 'package:halden/features/onboarding/domain/onboarding_step.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:halden/features/reminders/application/reminder_sync.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/subscription/application/subscription_controller.dart';
import 'package:halden/features/subscription/domain/subscription.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:halden/features/training/domain/check_in.dart';
import 'package:halden/features/training/domain/training_goal.dart';

@immutable
class OnboardingState {
  const OnboardingState({
    this.step = OnboardingStep.splash,
    this.answers = const OnboardingAnswers(),
    this.forward = true,
  });

  final OnboardingStep step;
  final OnboardingAnswers answers;

  /// Direction of the last transition, for the slide animation.
  final bool forward;

  bool get canGoBack => OnboardingFlow.previous(step, answers) != null;
  double get progress => OnboardingFlow.progress(step, answers);

  OnboardingState copyWith({OnboardingStep? step, OnboardingAnswers? answers, bool? forward}) =>
      OnboardingState(step: step ?? this.step, answers: answers ?? this.answers, forward: forward ?? this.forward);
}

/// Draft answers and position of the onboarding flow. Nothing is persisted
/// until [finish]; leaving the flow discards the draft.
class OnboardingDraft extends Notifier<OnboardingState> {
  /// How long a selected single-choice answer is shown before advancing.
  static const advanceDelay = Duration(milliseconds: 260);

  @override
  OnboardingState build() => const OnboardingState();

  void _answers(OnboardingAnswers a) => state = state.copyWith(answers: a);

  void _select(OnboardingAnswers a) {
    Haptics.toggle();
    _answers(a);
  }

  void next() {
    final to = OnboardingFlow.next(state.step, state.answers);
    if (to == null) return;
    Haptics.step();
    state = state.copyWith(step: to, forward: true);
  }

  void back() {
    final to = OnboardingFlow.previous(state.step, state.answers);
    if (to != null) state = state.copyWith(step: to, forward: false);
  }

  /// Advances after a short beat so the chosen option is seen selected.
  void _advanceSoon() {
    final from = state.step;
    unawaited(
      Future<void>.delayed(advanceDelay, () {
        if (ref.mounted && state.step == from) next();
      }),
    );
  }

  void setName(String name) => _answers(state.answers.copyWith(name: name));
  void setAvatar(AvatarPreset preset) => _answers(state.answers.copyWith(avatarPreset: preset));

  /// Toggles one of the two primary goals; at least one stays selected.
  void toggleGoal(TrainingGoal goal) {
    final next = {...state.answers.goals};
    if (!next.remove(goal)) {
      next.add(goal);
    } else if (next.isEmpty) {
      next.add(goal);
    }
    _select(state.answers.copyWith(goals: next));
  }

  void answerControl(ControlBaseline v) {
    _select(state.answers.copyWith(control: v));
    _advanceSoon();
  }

  void answerFirmness(FirmnessBaseline v) {
    _select(state.answers.copyWith(firmness: v));
    _advanceSoon();
  }

  void answerTension(TensionFrequency v) {
    _select(state.answers.copyWith(tension: v));
    _advanceSoon();
  }

  void answerLevel(ExerciseLevel v) {
    _select(state.answers.copyWith(level: v));
    _advanceSoon();
  }

  /// Safety question. A "yes" routes through the doctor advisory.
  void answerSafety({required bool suddenOnsetOrPain}) {
    _select(state.answers.copyWith(suddenOnsetOrPain: suddenOnsetOrPain, doctorFirst: false));
    _advanceSoon();
  }

  void acknowledgeAdvisory({required bool speakToDoctorFirst}) {
    _answers(state.answers.copyWith(doctorFirst: speakToDoctorFirst));
    next();
  }

  void answerAttribution(AttributionSource v) {
    _select(state.answers.copyWith(attribution: v));
    _advanceSoon();
  }

  void toggleOutcome(String outcome) {
    final next = {...state.answers.outcomes};
    if (!next.remove(outcome)) {
      next.add(outcome);
    } else if (next.isEmpty) {
      next.add(outcome);
    }
    _select(state.answers.copyWith(outcomes: next));
  }

  void setReminderMinutes(int minutes) =>
      _answers(state.answers.copyWith(reminderMinutes: minutes, reminderEnabled: true));

  /// Confirms the reminder time: asks for notification permission in
  /// context (right after the user chose a time), then moves on. A denied
  /// permission turns reminders off so nothing is scheduled silently.
  Future<void> confirmReminder() async {
    final granted = await ref.read(reminderPermissionProvider)();
    if (!ref.mounted) return;
    if (!granted) _answers(state.answers.copyWith(reminderEnabled: false));
    next();
  }

  void skipReminder() => _answers(state.answers.copyWith(reminderEnabled: false));
  void setRating(int stars) => _select(state.answers.copyWith(rating: stars));
  void setPlan(SubscriptionPlan plan) => _answers(state.answers.copyWith(plan: plan));

  /// Starts the trial for the chosen plan, then finishes onboarding.
  Future<void> purchaseAndFinish() async {
    await ref.read(subscriptionControllerProvider.notifier).purchase(state.answers.plan);
    await finish();
  }

  Future<void> restoreAndFinish() async {
    await ref.read(subscriptionControllerProvider.notifier).restore();
    await finish();
  }

  /// Writes the profile, reminder, programme start and completion flag. The
  /// router then sends the person to Today.
  Future<void> finish() async {
    final a = state.answers;
    final profile = ref.read(profileControllerProvider.notifier)
      ..setName(a.name)
      ..setAvatarPreset(a.avatarPreset)
      ..setStartingLevel(a.level)
      ..setDoctorAdvisoryNoted(noted: a.doctorFirst)
      ..setGoal(a.goal);
    // Replace the default priorities with the selection (add first, so the
    // "keep at least one" rule never blocks a removal).
    final current = ref.read(profileControllerProvider).priorities;
    a.outcomes.difference(current).forEach(profile.togglePriority);
    current.difference(a.outcomes).forEach(profile.togglePriority);

    final settings = ref.read(settingsControllerProvider.notifier);
    if (a.reminderEnabled) {
      settings
        ..setReminderEnabled(enabled: true)
        ..setReminderMinutes(a.reminderMinutes);
    } else {
      settings.setReminderEnabled(enabled: false);
    }

    ref
        .read(trainingControllerProvider.notifier)
        .startProgramme(baselineControl: a.baselineControl, baselineStrength: a.baselineStrength);

    Haptics.success();
    await ref.read(onboardingCompletedProvider.notifier).complete(a.toJson());
  }
}

final onboardingDraftProvider = NotifierProvider.autoDispose<OnboardingDraft, OnboardingState>(OnboardingDraft.new);
