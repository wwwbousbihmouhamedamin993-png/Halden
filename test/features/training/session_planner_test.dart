import 'package:flutter_test/flutter_test.dart';
import 'package:halden/features/exercises/data/exercise_catalog.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/training/domain/session_planner.dart';
import 'package:halden/features/training/domain/training_goal.dart';

void main() {
  const planner = SessionPlanner(exerciseCatalog);

  test('day 1 is the designed first session', () {
    final plan = planner.planFor(day: 1, goal: TrainingGoal.both, startingLevel: ExerciseLevel.easy);
    expect(plan.exercises.map((e) => e.id), [
      'pelvic_tilts',
      'glute_bridge',
      'supine_butterfly',
      'heel_slides',
      'childs_pose',
    ]);
  });

  test('every day of the programme has five distinct exercises for every goal', () {
    for (final goal in TrainingGoal.values) {
      for (var day = 1; day <= 120; day++) {
        final ids = planner
            .planFor(day: day, goal: goal, startingLevel: ExerciseLevel.normal)
            .exercises
            .map((e) => e.id);
        expect(ids.toSet(), hasLength(5), reason: '$goal day $day');
      }
    }
  });

  test('sessions vary week to week', () {
    List<String> idsFor(int day) => planner
        .planFor(day: day, goal: TrainingGoal.lastLonger, startingLevel: ExerciseLevel.easy)
        .exercises
        .map((e) => e.id)
        .toList();
    expect(idsFor(1), idsFor(7));
    expect(idsFor(8), isNot(idsFor(1)));
  });

  test('strength goal gets more strength work', () {
    int strengthCount(TrainingGoal goal) => planner
        .planFor(day: 1, goal: goal, startingLevel: ExerciseLevel.easy)
        .exercises
        .where((e) => e.category == ExerciseCategory.strength)
        .length;
    expect(strengthCount(TrainingGoal.strongerErections), greaterThan(strengthCount(TrainingGoal.lastLonger)));
  });

  test('level steps up every 30 days and caps at hard', () {
    ExerciseLevel at(int day, ExerciseLevel start) => SessionPlanner.levelFor(day: day, startingLevel: start);
    expect(at(30, ExerciseLevel.easy), ExerciseLevel.easy);
    expect(at(31, ExerciseLevel.easy), ExerciseLevel.normal);
    expect(at(61, ExerciseLevel.easy), ExerciseLevel.hard);
    expect(at(200, ExerciseLevel.normal), ExerciseLevel.hard);
  });
}
