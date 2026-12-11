import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/onboarding/data/onboarding_repository.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/profile/data/profile_repository.dart';
import 'package:halden/features/reminders/data/reminder_scheduler.dart';
import 'package:halden/features/settings/application/data_reset_service.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/subscription/application/subscription_controller.dart';
import 'package:halden/features/subscription/domain/subscription.dart';
import 'package:halden/features/training/application/training_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryProfileRepository extends LocalProfileRepository {
  const _MemoryProfileRepository(super._store);

  @override
  Future<void> deleteAvatars() async {}
}

void main() {
  late SharedPreferences prefs;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'favourite_exercises_v1': '{"ids":["a"]}', 'unrelated': 'keep'});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        reminderSchedulerProvider.overrideWithValue(const NoopReminderScheduler()),
        profileRepositoryProvider.overrideWithValue(_MemoryProfileRepository(JsonPrefsStore(prefs))),
      ],
    );
    addTearDown(container.dispose);
  });

  void seed() {
    container.read(trainingControllerProvider.notifier).debugJumpToDay(20);
    container.read(profileControllerProvider.notifier).setName('Adam');
    container.read(settingsControllerProvider.notifier).setAppLock(enabled: true);
  }

  test('deleteAllData wipes every store and returns to onboarding', () async {
    await container.read(onboardingCompletedProvider.notifier).complete({});
    await container.read(subscriptionControllerProvider.notifier).purchase(SubscriptionPlan.annual);
    seed();

    await container.read(dataResetServiceProvider).deleteAllData();

    expect(container.read(trainingControllerProvider).startDate, isNull);
    expect(container.read(profileControllerProvider).name, isEmpty);
    expect(container.read(settingsControllerProvider).appLockEnabled, isFalse);
    expect(container.read(subscriptionControllerProvider).active, isFalse);
    expect(container.read(onboardingCompletedProvider), isFalse);
    expect(prefs.getString('favourite_exercises_v1'), isNull);
    expect(prefs.getString('unrelated'), 'keep');
    expect(prefs.getString('training_progress_v1'), isNull);
    expect(prefs.getString('user_profile_v1'), isNull);
    expect(prefs.getString('subscription_v1'), isNull);
    expect(prefs.getString('onboarding_v1'), isNull);
  });

  test('resetProgress restarts at day 1 and keeps profile and settings', () {
    seed();
    container.read(dataResetServiceProvider).resetProgress();

    expect(container.read(trainingControllerProvider).completedDays, isEmpty);
    expect(container.read(profileControllerProvider).name, 'Adam');
    expect(container.read(settingsControllerProvider).appLockEnabled, isTrue);
  });
}
