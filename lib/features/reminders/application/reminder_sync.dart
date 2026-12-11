import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/features/reminders/data/reminder_scheduler.dart';
import 'package:halden/features/settings/application/settings_controller.dart';

/// Keeps the scheduled daily reminder in sync with the reminder settings:
/// (re)schedules at the chosen time while enabled, cancels when disabled.
/// Watched once from `HaldenApp`.
final reminderSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider);
  final enabled = ref.watch(settingsControllerProvider.select((s) => s.reminderEnabled));
  final minutes = ref.watch(settingsControllerProvider.select((s) => s.reminderMinutes));

  unawaited(_apply(scheduler, enabled: enabled, minutes: minutes));
});

Future<void> _apply(ReminderScheduler scheduler, {required bool enabled, required int minutes}) async {
  try {
    if (enabled) {
      await scheduler.scheduleDaily(minutes);
    } else {
      await scheduler.cancel();
    }
  } on Object {
    // Scheduling is best effort (permission revoked, OS limits); the next
    // settings change retries.
  }
}

/// Asks for notification permission when the user turns reminders on.
final reminderPermissionProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    try {
      return await ref.read(reminderSchedulerProvider).requestPermission();
    } on Object {
      return false;
    }
  },
);
