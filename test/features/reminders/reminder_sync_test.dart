import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/reminders/application/reminder_sync.dart';
import 'package:halden/features/reminders/data/reminder_scheduler.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _FakeScheduler implements ReminderScheduler {
  final calls = <String>[];

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily(int minutesAfterMidnight) async => calls.add('schedule:$minutesAfterMidnight');

  @override
  Future<void> cancel() async => calls.add('cancel');
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _FakeScheduler scheduler;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    scheduler = _FakeScheduler();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
    )..listen(reminderSyncProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  test('schedules at the stored time on start, reschedules on change, cancels when disabled', () async {
    await _settle();
    expect(scheduler.calls, ['schedule:480']);

    container.read(settingsControllerProvider.notifier).setReminderMinutes(19 * 60 + 30);
    await _settle();
    expect(scheduler.calls.last, 'schedule:1170');

    container.read(settingsControllerProvider.notifier).setReminderEnabled(enabled: false);
    await _settle();
    expect(scheduler.calls.last, 'cancel');
  });

  test('unrelated settings changes do not reschedule', () async {
    await _settle();
    scheduler.calls.clear();
    container.read(settingsControllerProvider.notifier).setSoundCues(enabled: false);
    await _settle();
    expect(scheduler.calls, isEmpty);
  });

  group('nextOccurrence', () {
    setUpAll(tz_data.initializeTimeZones);

    test('is today when the time is still ahead, tomorrow once passed', () {
      final loc = tz.getLocation('Europe/Oslo');
      final now = tz.TZDateTime(loc, 2026, 3, 10, 9);
      expect(nextOccurrence(now, 18 * 60), tz.TZDateTime(loc, 2026, 3, 10, 18));
      expect(nextOccurrence(now, 8 * 60), tz.TZDateTime(loc, 2026, 3, 11, 8));
      expect(nextOccurrence(now, 9 * 60), tz.TZDateTime(loc, 2026, 3, 11, 9));
    });
  });
}
