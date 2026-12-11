import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/features/library/application/favourites_controller.dart';
import 'package:halden/features/library/data/favourites_repository.dart';
import 'package:halden/features/onboarding/data/onboarding_repository.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/reminders/data/reminder_scheduler.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/subscription/application/subscription_controller.dart';
import 'package:halden/features/training/application/training_controller.dart';

/// Destructive use cases behind Settings → Danger zone.
class DataResetService {
  const DataResetService(this._ref);

  final Ref _ref;

  /// Back to day 1 today. Keeps the profile, settings and onboarding baseline.
  void resetProgress() => _ref.read(trainingControllerProvider.notifier).resetProgress();

  /// Removes everything stored on the device and returns to onboarding. The
  /// router redirects once the onboarding flag flips.
  Future<void> deleteAllData() async {
    await _ref.read(trainingControllerProvider.notifier).clearAll();
    await _ref.read(profileControllerProvider.notifier).clear(); // includes avatar files
    await _ref.read(settingsControllerProvider.notifier).clear();
    await _ref.read(subscriptionControllerProvider.notifier).clear();
    await _ref.read(favouritesRepositoryProvider).clear();
    _ref.invalidate(favouritesControllerProvider);
    // Defaults would otherwise leave a reminder scheduled for a wiped account.
    _ref.read(settingsControllerProvider.notifier).setReminderEnabled(enabled: false);
    await _ref.read(reminderSchedulerProvider).cancel();
    await _ref.read(onboardingCompletedProvider.notifier).reset();
  }
}

final dataResetServiceProvider = Provider<DataResetService>(DataResetService.new);
