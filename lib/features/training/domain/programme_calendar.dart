import 'package:halden/core/utils/clock.dart';
import 'package:halden/features/training/domain/training_progress.dart';

enum DayStatus { done, missed, today, upcoming }

/// Pure date maths for the 90-day programme. Training continues after day
/// 90 with check-ins every 30 days, so nothing here is capped at 90.
class ProgrammeCalendar {
  const ProgrammeCalendar({required this.progress, required this.now});

  static const programmeLength = 90;
  static const checkInInterval = 30;

  final TrainingProgress progress;
  final DateTime now;

  /// 1-based programme day for [now]. Day 1 before a start date exists.
  int get currentDay {
    final start = progress.startDate;
    if (start == null) return 1;
    return (now.daysSince(start) + 1).clamp(1, 1 << 20);
  }

  bool get isBeyondProgramme => currentDay > programmeLength;
  int get daysRemaining => (programmeLength - currentDay).clamp(0, programmeLength);

  bool get todayCompleted => progress.completedDays.contains(currentDay);

  static bool isCheckInDay(int day) => day > 0 && day % checkInInterval == 0;

  DayStatus statusOf(int day) {
    if (progress.completedDays.contains(day)) return DayStatus.done;
    if (day == currentDay) return DayStatus.today;
    if (day < currentDay) return DayStatus.missed;
    return DayStatus.upcoming;
  }

  /// The next check-in day that has not been recorded yet (30, 60, 90, 120…).
  /// A check-in whose day has passed stays pending until the next one is
  /// reached, so opening the app on day 32 still offers the day-30 check-in.
  int get nextCheckInDay {
    final lastReached = (currentDay ~/ checkInInterval) * checkInInterval;
    var day = lastReached >= checkInInterval && progress.checkInFor(lastReached) == null
        ? lastReached
        : lastReached + checkInInterval;
    while (progress.checkInFor(day) != null) {
      day += checkInInterval;
    }
    return day;
  }

  int get daysUntilNextCheckIn => (nextCheckInDay - currentDay).clamp(0, 1 << 20);

  /// A check-in is due when its day has arrived and it is not recorded.
  /// [daysUntilNextCheckIn] is clamped, so overdue check-ins read as 0.
  bool get checkInDue => daysUntilNextCheckIn == 0;

  /// Monday-first flags for the current calendar week: did the user train
  /// (programme or library) on that date?
  List<bool> get weekActivity {
    final today = now.dateOnly;
    final monday = DateTime(today.year, today.month, today.day - (today.weekday - 1));
    final trained = {for (final s in progress.sessions) s.completedAt.dateOnly};
    return [for (var i = 0; i < 7; i++) trained.contains(DateTime(monday.year, monday.month, monday.day + i))];
  }

  /// Index (0 = Monday) of today in [weekActivity].
  int get todayWeekIndex => now.weekday - 1;

  /// Consecutive days with any training, ending today (or yesterday, so a
  /// streak is not lost before today's session).
  int get streak {
    final trained = {for (final s in progress.sessions) s.completedAt.dateOnly};
    var day = now.dateOnly;
    if (!trained.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (trained.contains(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }
}
