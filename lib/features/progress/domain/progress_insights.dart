import 'package:flutter/foundation.dart';

import 'package:halden/core/utils/clock.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:halden/features/training/domain/training_progress.dart';

/// One point on a score trend (day 0 is the onboarding baseline).
@immutable
class ScorePoint {
  const ScorePoint({required this.day, required this.value});

  final int day;
  final int value;
}

/// Derived, display-ready numbers for the Progress tab and the Day 90 review.
@immutable
class ProgressInsights {
  const ProgressInsights({
    required this.controlSeries,
    required this.strengthSeries,
    required this.totalSessions,
    required this.totalMinutes,
    required this.streak,
    required this.completionPercent,
    required this.recentSessions,
  });

  factory ProgressInsights.from(TrainingProgress progress, ProgrammeCalendar calendar, {int recentCount = 5}) {
    final sorted = [...progress.checkIns]..sort((a, b) => a.day.compareTo(b.day));
    final recent = [...progress.sessions]..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return ProgressInsights(
      controlSeries: [for (final c in sorted) ScorePoint(day: c.day, value: c.control)],
      strengthSeries: [for (final c in sorted) ScorePoint(day: c.day, value: c.strength)],
      totalSessions: progress.totalSessions,
      totalMinutes: progress.totalMinutes,
      streak: calendar.streak,
      completionPercent: computeCompletion(progress, calendar),
      recentSessions: recent.take(recentCount).toList(),
    );
  }

  final List<ScorePoint> controlSeries;
  final List<ScorePoint> strengthSeries;
  final int totalSessions;
  final int totalMinutes;
  final int streak;

  /// Share of elapsed programme days that were completed (0–100).
  final int completionPercent;
  final List<SessionLog> recentSessions;

  bool get hasData => totalSessions > 0 || controlSeries.length > 1;

  int? get latestControl => controlSeries.lastOrNull?.value;
  int? get latestStrength => strengthSeries.lastOrNull?.value;
  int? get baselineControl => _baseline(controlSeries);
  int? get baselineStrength => _baseline(strengthSeries);

  /// Change from the baseline to the latest check-in; `null` until a second
  /// point exists.
  int? get controlDelta => _delta(controlSeries);
  int? get strengthDelta => _delta(strengthSeries);

  static int? _baseline(List<ScorePoint> s) => s.firstOrNull?.day == 0 ? s.first.value : null;

  static int? _delta(List<ScorePoint> s) {
    if (s.length < 2 || s.first.day != 0) return null;
    return s.last.value - s.first.value;
  }

  /// Completed programme days divided by the days that have already
  /// happened (today counts only once it is completed).
  static int computeCompletion(TrainingProgress progress, ProgrammeCalendar calendar) {
    final elapsed = calendar.todayCompleted ? calendar.currentDay : calendar.currentDay - 1;
    if (elapsed <= 0) return 0;
    final done = progress.completedDays.where((d) => d <= elapsed).length;
    return (done / elapsed * 100).round().clamp(0, 100);
  }

  /// "Today", "Yesterday", "3 days ago", else "Mar 4".
  static String relativeDay(DateTime when, DateTime now, String Function(DateTime) fallback) {
    final days = now.daysSince(when);
    return switch (days) {
      0 => 'Today',
      1 => 'Yesterday',
      < 7 => '$days days ago',
      _ => fallback(when),
    };
  }
}
