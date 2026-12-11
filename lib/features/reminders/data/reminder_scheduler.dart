import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:halden/features/reminders/domain/reminder_copy.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Boundary around the platform notification plugin so scheduling can be
/// swapped (push, tests) and silently disabled on web.
abstract interface class ReminderScheduler {
  /// Asks the OS for notification permission. Returns whether it is granted.
  Future<bool> requestPermission();

  /// Schedules (replacing any existing) a daily reminder at [minutesAfterMidnight] local time.
  Future<void> scheduleDaily(int minutesAfterMidnight);

  /// Removes the scheduled reminder.
  Future<void> cancel();
}

/// Used on web (preview harness), in tests and wherever notifications are unavailable.
class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily(int minutesAfterMidnight) async {}

  @override
  Future<void> cancel() async {}
}

/// `flutter_local_notifications` implementation: one repeating, discreet
/// notification (id [_notificationId]) matched on time of day.
class LocalNotificationsReminderScheduler implements ReminderScheduler {
  LocalNotificationsReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _notificationId = 1001;
  static const _channelId = 'daily_reminder';

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _ready;

  Future<void> _ensureInitialized() => _ready ??= _initialize();

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Object {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is requested when the user enables reminders, not at launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        return await android?.requestNotificationsPermission() ?? true;
      case TargetPlatform.iOS:
        final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        return await ios?.requestPermissions(alert: true, sound: true) ?? false;
      case TargetPlatform.macOS:
        final mac = _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
        return await mac?.requestPermissions(alert: true, sound: true) ?? false;
      case TargetPlatform.fuchsia || TargetPlatform.linux || TargetPlatform.windows:
        return true;
    }
  }

  @override
  Future<void> scheduleDaily(int minutesAfterMidnight) async {
    await _ensureInitialized();
    await _plugin.cancel(id: _notificationId);
    await _plugin.zonedSchedule(
      id: _notificationId,
      title: ReminderCopy.title,
      body: ReminderCopy.body,
      scheduledDate: nextOccurrence(tz.TZDateTime.now(tz.local), minutesAfterMidnight),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Daily reminder',
          channelDescription: 'A discreet daily nudge for your session.',
          // Keeps the text off the lock screen.
          visibility: NotificationVisibility.secret,
        ),
        iOS: DarwinNotificationDetails(presentBadge: false),
      ),
      // Inexact is plenty for a daily nudge and avoids the exact-alarm permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel() async {
    await _ensureInitialized();
    await _plugin.cancel(id: _notificationId);
  }
}

/// The next moment at [minutesAfterMidnight] strictly after [now] (today or tomorrow).
@visibleForTesting
tz.TZDateTime nextOccurrence(tz.TZDateTime now, int minutesAfterMidnight) {
  final today = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day,
    minutesAfterMidnight ~/ 60,
    minutesAfterMidnight % 60,
  );
  return today.isAfter(now) ? today : today.add(const Duration(days: 1));
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => kIsWeb ? const NoopReminderScheduler() : LocalNotificationsReminderScheduler(),
);
