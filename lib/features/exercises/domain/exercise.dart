import 'package:flutter/foundation.dart';

import 'package:halden/core/widgets/halden_lottie.dart';

enum ExerciseCategory {
  release('Release'),
  strength('Strength'),
  control('Control');

  const ExerciseCategory(this.label);
  final String label;
}

enum ExerciseLevel {
  easy('Easy'),
  normal('Normal'),
  hard('Hard');

  const ExerciseLevel(this.label);
  final String label;
}

enum ExerciseLength {
  short('Short · 1 set', 1),
  full('Full · 3 sets', 3);

  const ExerciseLength(this.label, this.sets);
  final String label;
  final int sets;
}

/// Body position shown in illustrations until technique videos exist.
enum ExercisePosture {
  pelvicTilts(HaldenAnimation.posturePelvicTilts),
  gluteBridge(HaldenAnimation.postureGluteBridge),
  supineButterfly(HaldenAnimation.postureSupineButterfly),
  heelSlides(HaldenAnimation.postureHeelSlides),
  childsPose(HaldenAnimation.postureChildsPose);

  const ExercisePosture(this.animation);
  final HaldenAnimation animation;
}

/// Sets, reps and timings for one exercise at a given level and length.
@immutable
class Prescription {
  const Prescription({
    required this.sets,
    required this.reps,
    required this.holdSeconds,
    required this.relaxSeconds,
    required this.restSeconds,
  });

  final int sets;
  final int reps;
  final int holdSeconds;
  final int relaxSeconds;
  final int restSeconds;

  /// Total guided time in seconds (holds, relaxes and rests between sets).
  int get totalSeconds => sets * reps * (holdSeconds + relaxSeconds) + (sets - 1) * restSeconds;
}

@immutable
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMinutes,
    required this.videoSeconds,
    required this.description,
    required this.defaultSets,
    required this.defaultReps,
    required this.holdSeconds,
    required this.relaxSeconds,
    required this.restSeconds,
    required this.keyCues,
    required this.holdCue,
    required this.relaxCue,
    required this.posture,
    this.videoUrl,
  });

  final String id;
  final String name;
  final ExerciseCategory category;
  final int durationMinutes;

  /// Length of the full technique video.
  final int videoSeconds;
  final String description;
  final int defaultSets;
  final int defaultReps;
  final int holdSeconds;
  final int relaxSeconds;
  final int restSeconds;
  final List<String> keyCues;

  /// Live cue while engaging / holding.
  final String holdCue;

  /// Live cue while releasing.
  final String relaxCue;
  final ExercisePosture posture;

  /// Remote technique video. `null` until production footage is uploaded.
  final String? videoUrl;

  /// Short reminder clip length shown after the first time.
  static const reminderClipSeconds = 8;

  Prescription prescription({ExerciseLevel level = ExerciseLevel.normal, ExerciseLength length = ExerciseLength.full}) {
    final reps = switch (level) {
      ExerciseLevel.easy => (defaultReps - 2).clamp(4, 99),
      ExerciseLevel.normal => defaultReps,
      ExerciseLevel.hard => defaultReps + 2,
    };
    final hold = switch (level) {
      ExerciseLevel.easy => (holdSeconds - 1).clamp(2, 99),
      ExerciseLevel.normal => holdSeconds,
      ExerciseLevel.hard => holdSeconds + 2,
    };
    return Prescription(
      sets: length.sets,
      reps: reps,
      holdSeconds: hold,
      relaxSeconds: relaxSeconds,
      restSeconds: restSeconds,
    );
  }

  /// "3 sets · 10 reps · 3s hold" (release work counts slow cycles).
  String prescriptionLabel({ExerciseLevel level = ExerciseLevel.normal, ExerciseLength length = ExerciseLength.full}) {
    final p = prescription(level: level, length: length);
    final sets = '${p.sets} ${p.sets == 1 ? 'set' : 'sets'}';
    return category == ExerciseCategory.release
        ? '$sets · ${p.reps} slow cycles · ${p.holdSeconds}s release'
        : '$sets · ${p.reps} reps · ${p.holdSeconds}s hold';
  }
}
