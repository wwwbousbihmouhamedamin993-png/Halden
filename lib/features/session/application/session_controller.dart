import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/features/exercises/data/exercise_catalog.dart';
import 'package:halden/features/session/domain/session_request.dart';
import 'package:halden/features/session/domain/session_state.dart';
import 'package:halden/features/training/application/training_controller.dart';

/// Source of one-second ticks. Overridden in tests.
final sessionTickerProvider = Provider<Stream<void> Function()>(
  (ref) =>
      () => Stream<void>.periodic(const Duration(seconds: 1)),
);

/// Drives the session player. Keyed by the request, disposed with the page.
class SessionController extends Notifier<SessionState> {
  SessionController(this.request);

  final SessionRequest request;

  StreamSubscription<void>? _ticks;
  int? _programmeDay;
  bool _logged = false;

  @override
  SessionState build() {
    ref.onDispose(() => unawaited(_ticks?.cancel()));
    final seen = ref.read(trainingControllerProvider).seenExerciseIds;
    final initial = switch (request) {
      ProgrammeSessionRequest() => _programme(seen),
      final PracticeSessionRequest r => _practice(r, seen),
    };
    if (initial.isRunning) unawaited(Future<void>.microtask(_sync));
    return initial;
  }

  SessionState _programme(Set<String> seen) {
    final plan = ref.read(todaySessionProvider);
    _programmeDay = plan.day;
    return SessionState.start(
      exercises: plan.exercises,
      level: plan.level,
      length: plan.length,
      seenIds: seen,
      minutes: plan.estimatedMinutes,
      startActive: false,
    );
  }

  SessionState _practice(PracticeSessionRequest r, Set<String> seen) {
    final exercise = ref.read(exerciseRepositoryProvider).byId(r.exerciseId)!;
    final p = exercise.prescription(level: r.level, length: r.length);
    return SessionState.start(
      exercises: [exercise],
      level: r.level,
      length: r.length,
      seenIds: seen,
      minutes: (p.totalSeconds / 60).ceil().clamp(1, 99),
      startActive: !r.followAlong,
    );
  }

  void _set(SessionState next) {
    final completed = next.stage == SessionStage.complete && state.stage != SessionStage.complete;
    state = next;
    if (completed) _log();
    _sync();
  }

  void _sync() {
    if (state.isRunning) {
      _ticks ??= ref.read(sessionTickerProvider)().listen((_) => tick());
    } else {
      unawaited(_ticks?.cancel());
      _ticks = null;
    }
  }

  /// Records the finished session once.
  void _log() {
    if (_logged) return;
    _logged = true;
    ref
        .read(trainingControllerProvider.notifier)
        .completeSession(
          minutes: state.minutes,
          exerciseIds: [for (final e in state.exercises) e.id],
          programmeDay: _programmeDay,
        );
  }

  void tick() => _set(state.tick());
  void begin() => _set(state.begin());
  void next() => _set(state.advance());
  void previous() => _set(state.previous());
  void watchFullVideo() => _set(state.watchFullVideo());
  void setPaused({required bool value}) => _set(state.setPaused(value: value));
  void togglePause() => setPaused(value: !state.paused);
}

final sessionControllerProvider = NotifierProvider.autoDispose.family<SessionController, SessionState, SessionRequest>(
  SessionController.new,
);
