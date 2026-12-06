import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/core/utils/clock.dart';
import 'package:halden/features/exercises/data/exercise_catalog.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:halden/features/training/data/training_repository.dart';
import 'package:halden/features/training/domain/check_in.dart';
import 'package:halden/features/training/domain/programme_calendar.dart';
import 'package:halden/features/training/domain/session_planner.dart';
import 'package:halden/features/training/domain/training_goal.dart';
import 'package:halden/features/training/domain/training_progress.dart';

/// Owns [TrainingProgress]: session completion, check-ins, resets.
class TrainingController extends Notifier<TrainingProgress> {
  TrainingRepository get _repo => ref.read(trainingRepositoryProvider);
  DateTime get _now => ref.read(clockProvider)();

  @override
  TrainingProgress build() => _repo.load();

  void _update(TrainingProgress next) {
    state = next;
    unawaited(_repo.save(next));
  }

  /// Starts day 1 today and records the onboarding baseline (day 0).
  void startProgramme({required int baselineControl, required int baselineStrength}) {
    final now = _now;
    _update(
      TrainingProgress(
        startDate: now.dateOnly,
        checkIns: [CheckInResult(day: 0, control: baselineControl, strength: baselineStrength, recordedAt: now)],
      ),
    );
  }

  /// Logs a finished session. [programmeDay] is null for library practice.
  void completeSession({required int minutes, required List<String> exerciseIds, int? programmeDay}) {
    _update(
      state.copyWith(
        completedDays: programmeDay == null ? null : {...state.completedDays, programmeDay},
        seenExerciseIds: {...state.seenExerciseIds, ...exerciseIds},
        sessions: [
          ...state.sessions,
          SessionLog(
            completedAt: _now,
            minutes: minutes,
            exerciseCount: exerciseIds.length,
            programmeDay: programmeDay,
          ),
        ],
      ),
    );
  }

  /// Records a check-in for the next due check-in day.
  CheckInResult submitCheckIn(Map<CheckInQuestion, int> ratings) {
    final calendar = ProgrammeCalendar(progress: state, now: _now);
    final scores = CheckInScoring.score(ratings);
    final result = CheckInResult(
      day: calendar.nextCheckInDay,
      control: scores.control,
      strength: scores.strength,
      recordedAt: _now,
    );
    _update(state.copyWith(checkIns: [...state.checkIns.where((c) => c.day != result.day), result]));
    return result;
  }

  /// Back to day 1 today, keeping only the onboarding baseline.
  void resetProgress() {
    final baseline = state.baseline;
    _update(TrainingProgress(startDate: _now.dateOnly, checkIns: [?baseline]));
  }

  Future<void> clearAll() async {
    state = const TrainingProgress();
    await _repo.clear();
  }

  /// Developer tool: simulates being on [day] with a realistic history
  /// (mostly consistent, a few missed days, check-ins recorded).
  void debugJumpToDay(int day) {
    final now = _now;
    final start = now.dateOnly.subtract(Duration(days: day - 1));
    final baseline = state.baseline ?? CheckInResult(day: 0, control: 46, strength: 52, recordedAt: start);
    final done = {
      for (var d = 1; d < day; d++)
        if (d % 7 != 0 && d % 11 != 0) d,
    };
    final sessions = [
      for (final d in done.toList()..sort())
        SessionLog(
          completedAt: start.add(Duration(days: d - 1, hours: 8)),
          minutes: 10,
          exerciseCount: 5,
          programmeDay: d,
        ),
    ];
    final checkIns = [
      baseline,
      for (var d = 30; d < day; d += 30)
        CheckInResult(
          day: d,
          control: (baseline.control + d ~/ 30 * 13).clamp(25, 97),
          strength: (baseline.strength + d ~/ 30 * 11).clamp(25, 97),
          recordedAt: start.add(Duration(days: d - 1)),
        ),
    ];
    _update(
      TrainingProgress(
        startDate: start,
        completedDays: done,
        sessions: sessions,
        seenExerciseIds: day > 1
            ? {for (final e in ref.read(exerciseRepositoryProvider).all().take(6)) e.id}
            : const {},
        checkIns: checkIns,
      ),
    );
  }
}

final trainingControllerProvider = NotifierProvider<TrainingController, TrainingProgress>(TrainingController.new);

/// Calendar view of the progress for "now".
final programmeCalendarProvider = Provider<ProgrammeCalendar>(
  (ref) => ProgrammeCalendar(progress: ref.watch(trainingControllerProvider), now: ref.watch(clockProvider)()),
);

/// The user's resolved training goal.
final trainingGoalProvider = Provider<TrainingGoal>(
  (ref) => TrainingGoal.resolve(ref.watch(profileControllerProvider.select((p) => p.goals))),
);

/// Session plan for any programme day.
final sessionPlanProvider = Provider.family<SessionPlan, int>((ref, day) {
  final profile = ref.watch(profileControllerProvider);
  return SessionPlanner(ref.watch(exerciseRepositoryProvider).all())
      .planFor(day: day, goal: TrainingGoal.resolve(profile.goals), startingLevel: profile.startingLevel);
});

/// Today's session plan.
final todaySessionProvider = Provider<SessionPlan>(
  (ref) => ref.watch(sessionPlanProvider(ref.watch(programmeCalendarProvider).currentDay)),
);
