import 'package:flutter/foundation.dart';

import 'package:halden/features/exercises/domain/exercise.dart';

/// What the session player should run. Encoded in the route so sessions are
/// deep-linkable (e.g. from a reminder notification).
@immutable
sealed class SessionRequest {
  const SessionRequest();
}

/// Today's programme session. Counts toward programme progress.
final class ProgrammeSessionRequest extends SessionRequest {
  const ProgrammeSessionRequest();

  @override
  bool operator ==(Object other) => other is ProgrammeSessionRequest;

  @override
  int get hashCode => (ProgrammeSessionRequest).hashCode;
}

/// A single library exercise. Counts toward consistency only.
final class PracticeSessionRequest extends SessionRequest {
  const PracticeSessionRequest({
    required this.exerciseId,
    required this.level,
    required this.length,
    required this.followAlong,
  });

  final String exerciseId;
  final ExerciseLevel level;
  final ExerciseLength length;

  /// Follow along with the video (starts on the technique video) vs guided
  /// practice (starts straight on the timer).
  final bool followAlong;

  @override
  bool operator ==(Object other) =>
      other is PracticeSessionRequest &&
      other.exerciseId == exerciseId &&
      other.level == level &&
      other.length == length &&
      other.followAlong == followAlong;

  @override
  int get hashCode => Object.hash(exerciseId, level, length, followAlong);
}
