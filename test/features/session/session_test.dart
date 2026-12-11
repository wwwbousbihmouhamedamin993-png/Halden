import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halden/core/utils/clock.dart';
import 'package:halden/features/exercises/data/exercise_catalog.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/profile/data/profile_repository.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:halden/features/session/application/session_controller.dart';
import 'package:halden/features/session/domain/session_request.dart';
import 'package:halden/features/session/domain/session_state.dart';
import 'package:halden/features/session/domain/session_timeline.dart';
import 'package:halden/features/training/data/training_repository.dart';
import 'package:halden/features/training/domain/training_progress.dart';

class _MemoryTraining implements TrainingRepository {
  _MemoryTraining(this.progress);
  TrainingProgress progress;

  @override
  TrainingProgress load() => progress;
  @override
  Future<void> save(TrainingProgress p) async => progress = p;
  @override
  Future<void> clear() async => progress = const TrainingProgress();
}

class _MemoryProfile implements ProfileRepository {
  @override
  UserProfile load() => const UserProfile();
  @override
  Future<void> save(UserProfile profile) async {}
  @override
  Future<void> clear() async {}
  @override
  Future<String> storeAvatar(String sourcePath) async => sourcePath;
  @override
  Future<void> deleteAvatars() async {}
}

const _prescription = Prescription(sets: 2, reps: 2, holdSeconds: 3, relaxSeconds: 2, restSeconds: 5);

ProviderContainer _container(_MemoryTraining training) {
  final c = ProviderContainer(
    overrides: [
      trainingRepositoryProvider.overrideWithValue(training),
      profileRepositoryProvider.overrideWithValue(_MemoryProfile()),
      clockProvider.overrideWithValue(() => DateTime(2027, 3, 4, 9)),
      sessionTickerProvider.overrideWithValue(() => const Stream<void>.empty()),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('ExerciseTimeline', () {
    final timeline = ExerciseTimeline(_prescription);

    test('total matches prescription and rest only sits between sets', () {
      expect(timeline.totalSeconds, _prescription.totalSeconds);
      final phases = timeline.steps.map((s) => s.phase).toList();
      expect(phases.where((p) => p == TimerPhase.rest).length, 1);
      expect(phases.last, TimerPhase.relax);
    });

    test('progresses hold -> relax -> next rep -> rest -> next set', () {
      expect(timeline.at(0)!.phase, TimerPhase.hold);
      expect(timeline.at(0)!.remaining, 3);
      expect(timeline.at(2)!.remaining, 1);
      expect(timeline.at(3)!.phase, TimerPhase.relax);
      final secondRep = timeline.at(5)!;
      expect((secondRep.phase, secondRep.step.rep, secondRep.step.set), (TimerPhase.hold, 2, 1));
      final rest = timeline.at(10)!;
      expect((rest.phase, rest.remaining), (TimerPhase.rest, 5));
      final nextSet = timeline.at(15)!;
      expect((nextSet.phase, nextSet.step.set, nextSet.step.rep), (TimerPhase.hold, 2, 1));
      expect(timeline.at(timeline.totalSeconds), isNull);
    });
  });

  group('SessionState', () {
    SessionState fresh({bool active = false}) => SessionState.start(
      exercises: exerciseCatalog.take(2).toList(),
      level: ExerciseLevel.normal,
      length: ExerciseLength.short,
      seenIds: {exerciseCatalog.first.id},
      minutes: 4,
      startActive: active,
    );

    test('does not tick before begin or while paused', () {
      var s = fresh();
      expect(s.tick().elapsed, 0);
      s = s.begin().setPaused(value: true);
      expect(s.tick().elapsed, 0);
      s = s.setPaused(value: false).tick();
      expect(s.elapsed, 1);
    });

    test('finishing an exercise moves to the next exercise video, then complete', () {
      var s = fresh(active: true);
      for (var i = 0; i < s.timeline.totalSeconds; i++) {
        s = s.tick();
      }
      expect((s.index, s.stage, s.elapsed), (1, SessionStage.preVideo, 0));
      s = s.begin();
      for (var i = 0; i < s.timeline.totalSeconds; i++) {
        s = s.tick();
      }
      expect(s.stage, SessionStage.complete);
    });

    test('skip and previous change exercise and reset the timer', () {
      var s = fresh(active: true).tick().tick();
      s = s.advance();
      expect((s.index, s.stage), (1, SessionStage.preVideo));
      s = s.previous();
      expect((s.index, s.elapsed), (0, 0));
      expect(s.previous().index, 0);
    });

    test('quick reminder only for seen exercises until full video is requested', () {
      var s = fresh();
      expect(s.quickReminder, isTrue);
      s = s.watchFullVideo();
      expect(s.quickReminder, isFalse);
      expect(s.advance().quickReminder, isFalse);
    });
  });

  group('SessionController', () {
    test("programme session logs once on completion with today's day", () {
      final training = _MemoryTraining(TrainingProgress(startDate: DateTime(2027, 3, 4)));
      final c = _container(training);
      const request = ProgrammeSessionRequest();
      final sub = c.listen(sessionControllerProvider(request), (_, _) {});
      final notifier = c.read(sessionControllerProvider(request).notifier);
      final count = sub.read().exercises.length;
      for (var i = 0; i < count; i++) {
        notifier
          ..begin()
          ..next();
      }
      notifier.next();
      expect(sub.read().stage, SessionStage.complete);
      final progress = c.read(trainingRepositoryProvider).load();
      expect(progress.sessions, hasLength(1));
      expect(progress.sessions.single.programmeDay, 1);
      expect(progress.sessions.single.exerciseCount, count);
      expect(progress.completedDays, {1});
      expect(progress.seenExerciseIds, hasLength(count));
    });

    test('library practice starts on the timer when guided and logs without a programme day', () {
      final training = _MemoryTraining(const TrainingProgress());
      final c = _container(training);
      const request = PracticeSessionRequest(
        exerciseId: 'glute_bridge',
        level: ExerciseLevel.normal,
        length: ExerciseLength.short,
        followAlong: false,
      );
      final sub = c.listen(sessionControllerProvider(request), (_, _) {});
      expect(sub.read().stage, SessionStage.active);
      final notifier = c.read(sessionControllerProvider(request).notifier);
      final total = sub.read().timeline.totalSeconds;
      for (var i = 0; i < total; i++) {
        notifier.tick();
      }
      expect(sub.read().stage, SessionStage.complete);
      final log = training.progress.sessions.single;
      expect(log.programmeDay, isNull);
      expect(training.progress.completedDays, isEmpty);
    });
  });
}
