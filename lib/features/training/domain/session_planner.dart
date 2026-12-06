import 'package:flutter/foundation.dart';

import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/training/domain/training_goal.dart';

/// A day's guided session.
@immutable
class SessionPlan {
  const SessionPlan({
    required this.day,
    required this.title,
    required this.exercises,
    required this.level,
    this.length = ExerciseLength.full,
  });

  final int day;
  final String title;
  final List<Exercise> exercises;
  final ExerciseLevel level;
  final ExerciseLength length;

  int get estimatedMinutes => exercises.fold(0, (sum, e) => sum + e.durationMinutes);
}

/// Builds the daily 5-exercise session. The category order follows the
/// goal's mix (release-heavy for timing, strength-heavy for firmness), and
/// the exercise picked within each category rotates weekly so sessions
/// gradually vary. Difficulty steps up every 30 days after the starting
/// level, and keeps rising after day 90.
class SessionPlanner {
  const SessionPlanner(this.catalog);

  final List<Exercise> catalog;

  static const Map<TrainingGoal, List<ExerciseCategory>> _slots = {
    TrainingGoal.lastLonger: [
      ExerciseCategory.control,
      ExerciseCategory.strength,
      ExerciseCategory.release,
      ExerciseCategory.control,
      ExerciseCategory.release,
    ],
    TrainingGoal.strongerErections: [
      ExerciseCategory.control,
      ExerciseCategory.strength,
      ExerciseCategory.strength,
      ExerciseCategory.control,
      ExerciseCategory.release,
    ],
    TrainingGoal.both: [
      ExerciseCategory.control,
      ExerciseCategory.strength,
      ExerciseCategory.release,
      ExerciseCategory.control,
      ExerciseCategory.release,
    ],
  };

  /// Day-1 anchors so the first week matches the designed session:
  /// Pelvic Tilts, Glute Bridge, Supine Butterfly, Heel Slides, Child's Pose.
  static const Map<ExerciseCategory, List<String>> _anchors = {
    ExerciseCategory.control: ['pelvic_tilts', 'heel_slides', 'cat_cow', 'coordinated_bridge', 'dead_bug_control'],
    ExerciseCategory.strength: ['glute_bridge', 'glute_bridge_hold', 'seated_pelvic_lift', 'single_leg_bridge'],
    ExerciseCategory.release: ['supine_butterfly', 'childs_pose', 'happy_baby', 'supported_deep_squat', 'legs_up_wall'],
  };

  SessionPlan planFor({required int day, required TrainingGoal goal, required ExerciseLevel startingLevel}) {
    final week = (day - 1) ~/ 7;
    final used = <String>{};
    final picked = <Exercise>[];
    final seen = <ExerciseCategory, int>{};

    for (final category in _slots[goal]!) {
      final order = _anchors[category]!;
      final occurrence = seen.update(category, (v) => v + 1, ifAbsent: () => 0);
      for (var i = 0; i < order.length; i++) {
        final id = order[(week + occurrence + i) % order.length];
        if (used.add(id)) {
          final exercise = catalog.where((e) => e.id == id).firstOrNull;
          if (exercise != null) picked.add(exercise);
          break;
        }
      }
    }

    return SessionPlan(
      day: day,
      title: goal.sessionTitle,
      exercises: picked,
      level: levelFor(day: day, startingLevel: startingLevel),
    );
  }

  /// Starting level, raised one step at each 30-day block (capped at hard).
  static ExerciseLevel levelFor({required int day, required ExerciseLevel startingLevel}) {
    final steps = (day - 1) ~/ 30;
    final index = (startingLevel.index + steps).clamp(0, ExerciseLevel.values.length - 1);
    return ExerciseLevel.values[index];
  }
}
