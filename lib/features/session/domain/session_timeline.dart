import 'package:flutter/foundation.dart';
import 'package:halden/features/exercises/domain/exercise.dart';

enum TimerPhase { hold, relax, rest }

/// One timed block inside an exercise: a hold, a relax or a rest between sets.
@immutable
class TimerStep {
  const TimerStep({
    required this.phase,
    required this.set,
    required this.rep,
    required this.seconds,
    required this.startsAt,
  });

  final TimerPhase phase;

  /// 1-based set number.
  final int set;

  /// 1-based rep number (for a rest: the rep that just finished the set).
  final int rep;
  final int seconds;

  /// Seconds from the start of the exercise to the start of this step.
  final int startsAt;

  int get endsAt => startsAt + seconds;
}

/// Where the timer is right now.
@immutable
class TimerPosition {
  const TimerPosition({required this.step, required this.remaining});

  final TimerStep step;

  /// Whole seconds left in the step, at least 1.
  final int remaining;

  TimerPhase get phase => step.phase;
}

/// Pure schedule of hold / relax / rest steps for one [Prescription].
/// Rest happens only between sets.
class ExerciseTimeline {
  factory ExerciseTimeline(Prescription p) {
    final steps = <TimerStep>[];
    var t = 0;
    void add(TimerPhase phase, int set, int rep, int seconds) {
      if (seconds <= 0) return;
      steps.add(TimerStep(phase: phase, set: set, rep: rep, seconds: seconds, startsAt: t));
      t += seconds;
    }

    for (var set = 1; set <= p.sets; set++) {
      for (var rep = 1; rep <= p.reps; rep++) {
        add(TimerPhase.hold, set, rep, p.holdSeconds);
        add(TimerPhase.relax, set, rep, p.relaxSeconds);
      }
      if (set < p.sets) add(TimerPhase.rest, set, p.reps, p.restSeconds);
    }
    return ExerciseTimeline._(p, steps, t);
  }

  const ExerciseTimeline._(this.prescription, this.steps, this.totalSeconds);

  final Prescription prescription;
  final List<TimerStep> steps;
  final int totalSeconds;

  /// Position after [elapsed] seconds, or `null` once the exercise is done.
  TimerPosition? at(int elapsed) {
    if (elapsed < 0 || elapsed >= totalSeconds) return null;
    for (final step in steps) {
      if (elapsed < step.endsAt) return TimerPosition(step: step, remaining: step.endsAt - elapsed);
    }
    return null;
  }
}
