import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halden/features/progress/application/check_in_draft.dart';
import 'package:halden/features/progress/domain/progress_insights.dart';
import 'package:halden/features/training/domain/check_in.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:halden/features/training/domain/training_progress.dart';

void main() {
  final start = DateTime(2027);
  CheckInResult ci(int day, int c, int s) => CheckInResult(
    day: day,
    control: c,
    strength: s,
    recordedAt: start.add(Duration(days: day)),
  );

  test('completion counts finished days over elapsed days, today only once done', () {
    final progress = TrainingProgress(startDate: start, completedDays: const {1, 2, 4});
    final now = DateTime(2027, 1, 5); // day 5, today not done
    final calendar = ProgrammeCalendar(progress: progress, now: now);
    expect(ProgressInsights.computeCompletion(progress, calendar), 75);

    final withToday = progress.copyWith(completedDays: {1, 2, 4, 5});
    expect(ProgressInsights.computeCompletion(withToday, ProgrammeCalendar(progress: withToday, now: now)), 80);
  });

  test('day one has no completion rate yet', () {
    final progress = TrainingProgress(startDate: start);
    final calendar = ProgrammeCalendar(progress: progress, now: start);
    expect(ProgressInsights.computeCompletion(progress, calendar), 0);
  });

  test('series are sorted by day and deltas compare baseline with latest', () {
    final progress = TrainingProgress(startDate: start, checkIns: [ci(30, 60, 55), ci(0, 40, 50)]);
    final insights = ProgressInsights.from(progress, ProgrammeCalendar(progress: progress, now: DateTime(2027, 2, 5)));
    expect(insights.controlSeries.map((p) => p.day), [0, 30]);
    expect(insights.controlDelta, 20);
    expect(insights.strengthDelta, 5);
    expect(insights.hasData, isTrue);
  });

  test('delta is null with only a baseline', () {
    final progress = TrainingProgress(startDate: start, checkIns: [ci(0, 40, 50)]);
    final insights = ProgressInsights.from(progress, ProgrammeCalendar(progress: progress, now: start));
    expect(insights.controlDelta, isNull);
    expect(insights.hasData, isFalse);
  });

  test('check-in draft needs a rating before advancing and completes after four', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final draft = container.read(checkInDraftProvider.notifier)..next();
    expect(container.read(checkInDraftProvider).index, 0);

    for (var i = 0; i < CheckInQuestion.values.length; i++) {
      draft.rate(4);
      if (i < CheckInQuestion.values.length - 1) draft.next();
    }
    final state = container.read(checkInDraftProvider);
    expect(state.isLast, isTrue);
    expect(state.isComplete, isTrue);

    draft.back();
    expect(container.read(checkInDraftProvider).index, 2);
  });
}
