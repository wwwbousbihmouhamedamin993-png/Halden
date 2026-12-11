import 'package:flutter_test/flutter_test.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:halden/features/training/domain/training_progress.dart';

void main() {
  final start = DateTime(2026, 3, 2); // a Monday

  ProgrammeCalendar calendarOn(DateTime now, {TrainingProgress? progress}) => ProgrammeCalendar(
    progress: progress ?? TrainingProgress(startDate: start),
    now: now,
  );

  CheckInResult checkIn(int day) => CheckInResult(day: day, control: 50, strength: 50, recordedAt: start);

  SessionLog sessionOn(DateTime at) => SessionLog(completedAt: at, minutes: 10, exerciseCount: 5, programmeDay: 1);

  group('currentDay', () {
    test('is 1 on the start date and counts calendar days, not 24 h blocks', () {
      expect(calendarOn(start.add(const Duration(hours: 23))).currentDay, 1);
      expect(calendarOn(DateTime(2026, 3, 3, 0, 5)).currentDay, 2);
    });

    test('is not shifted by a daylight-saving change', () {
      // Spans the late-March DST change in most European zones.
      expect(calendarOn(DateTime(2026, 4, 2)).currentDay, 32);
    });

    test('keeps counting after day 90', () {
      final calendar = calendarOn(DateTime(2026, 3, 2).add(const Duration(days: 100)));
      expect(calendar.currentDay, 101);
      expect(calendar.isBeyondProgramme, isTrue);
      expect(calendar.daysRemaining, 0);
    });
  });

  group('check-ins', () {
    test('the first one is day 30', () {
      final calendar = calendarOn(DateTime(2026, 3, 11)); // day 10
      expect(calendar.nextCheckInDay, 30);
      expect(calendar.daysUntilNextCheckIn, 20);
      expect(calendar.checkInDue, isFalse);
    });

    test('is due on its day and stays due after it passes unrecorded', () {
      expect(calendarOn(DateTime(2026, 3, 31)).checkInDue, isTrue); // day 30
      final late = calendarOn(DateTime(2026, 4, 3)); // day 33
      expect(late.nextCheckInDay, 30);
      expect(late.checkInDue, isTrue);
    });

    test('moves on once recorded', () {
      final calendar = calendarOn(
        DateTime(2026, 4, 3),
        progress: TrainingProgress(startDate: start, checkIns: [checkIn(0), checkIn(30)]),
      );
      expect(calendar.nextCheckInDay, 60);
      expect(calendar.checkInDue, isFalse);
    });
  });

  test('statusOf distinguishes done, missed, today and upcoming', () {
    final calendar = calendarOn(
      DateTime(2026, 3, 6), // day 5
      progress: TrainingProgress(startDate: start, completedDays: const {1, 2, 4}),
    );
    expect(calendar.statusOf(1), DayStatus.done);
    expect(calendar.statusOf(3), DayStatus.missed);
    expect(calendar.statusOf(5), DayStatus.today);
    expect(calendar.statusOf(6), DayStatus.upcoming);
  });

  group('streak', () {
    test('survives until today is trained, counting from yesterday', () {
      final progress = TrainingProgress(
        startDate: start,
        sessions: [sessionOn(DateTime(2026, 3, 3, 8)), sessionOn(DateTime(2026, 3, 4, 21))],
      );
      expect(calendarOn(DateTime(2026, 3, 5, 9), progress: progress).streak, 2);
    });

    test('breaks after a missed day and counts each day once', () {
      final progress = TrainingProgress(
        startDate: start,
        sessions: [
          sessionOn(DateTime(2026, 3, 2, 8)),
          sessionOn(DateTime(2026, 3, 4, 8)),
          sessionOn(DateTime(2026, 3, 4, 20)),
        ],
      );
      expect(calendarOn(DateTime(2026, 3, 4, 22), progress: progress).streak, 1);
    });
  });

  test('weekActivity is Monday-first for the current week', () {
    final progress = TrainingProgress(
      startDate: start,
      sessions: [sessionOn(DateTime(2026, 3, 9, 7)), sessionOn(DateTime(2026, 3, 11, 7))],
    );
    final calendar = calendarOn(DateTime(2026, 3, 12), progress: progress); // Thursday
    expect(calendar.weekActivity, [true, false, true, false, false, false, false]);
    expect(calendar.todayWeekIndex, 3);
  });
}
