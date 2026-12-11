import 'package:flutter/foundation.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/session/domain/session_timeline.dart';

enum SessionStage { preVideo, active, complete }

/// Immutable player state with pure transitions. The controller only adds
/// side effects (ticker, logging) around these.
@immutable
class SessionState {
  const SessionState({
    required this.exercises,
    required this.timelines,
    required this.seenIds,
    required this.minutes,
    required this.stage,
    required this.level,
    required this.length,
    this.index = 0,
    this.elapsed = 0,
    this.paused = false,
    this.fullVideo = false,
  });

  factory SessionState.start({
    required List<Exercise> exercises,
    required ExerciseLevel level,
    required ExerciseLength length,
    required Set<String> seenIds,
    required int minutes,
    required bool startActive,
  }) => SessionState(
    exercises: exercises,
    timelines: [for (final e in exercises) ExerciseTimeline(e.prescription(level: level, length: length))],
    seenIds: seenIds,
    minutes: minutes,
    stage: startActive ? SessionStage.active : SessionStage.preVideo,
    level: level,
    length: length,
  );

  final List<Exercise> exercises;
  final List<ExerciseTimeline> timelines;

  /// Exercises whose full video was already shown before this session.
  final Set<String> seenIds;

  /// Minutes logged when the session completes.
  final int minutes;
  final SessionStage stage;
  final ExerciseLevel level;
  final ExerciseLength length;
  final int index;

  /// Seconds elapsed in the current exercise's timeline.
  final int elapsed;
  final bool paused;

  /// The user asked for the full video although a quick reminder is available.
  final bool fullVideo;

  Exercise get exercise => exercises[index];
  ExerciseTimeline get timeline => timelines[index];
  bool get isLast => index == exercises.length - 1;
  Exercise? get nextExercise => isLast ? null : exercises[index + 1];
  bool get quickReminder => seenIds.contains(exercise.id) && !fullVideo;
  bool get isRunning => stage == SessionStage.active && !paused;
  TimerPosition? get position => stage == SessionStage.active ? timeline.at(elapsed) : null;

  SessionState _copy({SessionStage? stage, int? index, int? elapsed, bool? paused, bool? fullVideo}) => SessionState(
    exercises: exercises,
    timelines: timelines,
    seenIds: seenIds,
    minutes: minutes,
    level: level,
    length: length,
    stage: stage ?? this.stage,
    index: index ?? this.index,
    elapsed: elapsed ?? this.elapsed,
    paused: paused ?? this.paused,
    fullVideo: fullVideo ?? this.fullVideo,
  );

  SessionState watchFullVideo() => _copy(fullVideo: true);

  /// Pre-video -> timer.
  SessionState begin() => stage == SessionStage.preVideo ? _copy(stage: SessionStage.active, elapsed: 0) : this;

  SessionState setPaused({required bool value}) => stage == SessionStage.active ? _copy(paused: value) : this;

  /// One second of guided time. Moves on when the exercise finishes.
  SessionState tick() {
    if (!isRunning) return this;
    final next = elapsed + 1;
    if (next >= timeline.totalSeconds) return advance();
    return _copy(elapsed: next);
  }

  /// Next exercise's video, or the complete stage after the last one.
  SessionState advance() {
    if (stage == SessionStage.complete) return this;
    if (isLast) return _copy(stage: SessionStage.complete, paused: false);
    return _copy(index: index + 1, stage: SessionStage.preVideo, elapsed: 0, paused: false, fullVideo: false);
  }

  /// Previous exercise's video (or this one's, on the first exercise).
  SessionState previous() {
    if (stage == SessionStage.complete) return this;
    final target = index > 0 ? index - 1 : index;
    return _copy(index: target, stage: SessionStage.preVideo, elapsed: 0, paused: false, fullVideo: false);
  }
}
