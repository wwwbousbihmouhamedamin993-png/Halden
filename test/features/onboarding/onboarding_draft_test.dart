import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/data/onboarding_repository.dart';
import 'package:halden/features/onboarding/domain/onboarding_answers.dart';
import 'package:halden/features/onboarding/domain/onboarding_flow.dart';
import 'package:halden/features/onboarding/domain/onboarding_step.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:halden/features/training/domain/check_in.dart';
import 'package:halden/features/training/domain/training_goal.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OnboardingFlow routing', () {
    test('advisory is only on the path after a "yes" to the safety question', () {
      const no = OnboardingAnswers(suddenOnsetOrPain: false);
      const yes = OnboardingAnswers(suddenOnsetOrPain: true);
      expect(OnboardingFlow.next(OnboardingStep.safety, no), OnboardingStep.attribution);
      expect(OnboardingFlow.next(OnboardingStep.safety, yes), OnboardingStep.advisory);
      expect(OnboardingFlow.previous(OnboardingStep.attribution, no), OnboardingStep.safety);
      expect(OnboardingFlow.previous(OnboardingStep.attribution, yes), OnboardingStep.advisory);
    });

    test('back skips the personalizing interlude and is unavailable on entry steps', () {
      const a = OnboardingAnswers();
      expect(OnboardingFlow.previous(OnboardingStep.rating, a), OnboardingStep.reminder);
      expect(OnboardingFlow.previous(OnboardingStep.personalizing, a), isNull);
      expect(OnboardingFlow.previous(OnboardingStep.welcome, a), isNull);
      expect(OnboardingFlow.next(OnboardingStep.paywall, a), isNull);
    });

    test('progress rises monotonically along the path', () {
      const a = OnboardingAnswers(suddenOnsetOrPain: false);
      var step = OnboardingStep.profile;
      var last = 0.0;
      while (step != OnboardingStep.summary) {
        final p = OnboardingFlow.progress(step, a);
        expect(p, greaterThan(last));
        last = p;
        step = OnboardingFlow.next(step, a)!;
        if (step == OnboardingStep.personalizing) step = OnboardingFlow.next(step, a)!;
      }
      expect(OnboardingFlow.progress(OnboardingStep.summary, a), 1);
    });
  });

  group('OnboardingDraft', () {
    test('keeps at least one goal and one outcome selected', () async {
      final c = await _container();
      final draft = c.read(onboardingDraftProvider.notifier)
        ..toggleGoal(TrainingGoal.lastLonger)
        ..toggleGoal(TrainingGoal.strongerErections);
      expect(c.read(onboardingDraftProvider).answers.goals, {TrainingGoal.strongerErections});
      [...c.read(onboardingDraftProvider).answers.outcomes].forEach(draft.toggleOutcome);
      expect(c.read(onboardingDraftProvider).answers.outcomes, hasLength(1));
    });

    test('finish writes profile, reminder, baseline and the completed flag', () async {
      final c = await _container();
      c.listen(onboardingDraftProvider, (_, _) {});
      c.read(onboardingDraftProvider.notifier)
        ..setName('Adam')
        ..toggleGoal(TrainingGoal.strongerErections)
        ..answerControl(ControlBaseline.fiveToTen)
        ..answerFirmness(FirmnessBaseline.sometimes)
        ..acknowledgeAdvisory(speakToDoctorFirst: true)
        ..setReminderMinutes(21 * 60);
      await c.read(onboardingDraftProvider.notifier).finish();

      final profile = c.read(profileControllerProvider);
      expect(profile.name, 'Adam');
      expect(profile.goal, TrainingGoal.lastLonger);
      expect(profile.doctorAdvisoryNoted, isTrue);
      expect(profile.priorities, {'Feel calm and in control', 'Build reliable stamina', 'Consistent 10-min habit'});
      expect(c.read(settingsControllerProvider).reminderMinutes, 21 * 60);
      final baseline = c.read(trainingControllerProvider).baseline!;
      expect((baseline.control, baseline.strength), (64, 44));
      expect(c.read(onboardingCompletedProvider), isTrue);
    });

    test('skipping reminders disables them', () async {
      final c = await _container();
      c.listen(onboardingDraftProvider, (_, _) {});
      final draft = c.read(onboardingDraftProvider.notifier)..skipReminder();
      await draft.finish();
      expect(c.read(settingsControllerProvider).reminderEnabled, isFalse);
    });
  });
}
