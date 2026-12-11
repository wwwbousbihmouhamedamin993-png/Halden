import 'package:flutter_test/flutter_test.dart';
import 'package:halden/features/training/domain/training_progress.dart';

void main() {
  test('survives a JSON round trip', () {
    final progress = TrainingProgress(
      startDate: DateTime(2026, 3, 2),
      completedDays: const {1, 2, 5},
      sessions: [
        SessionLog(completedAt: DateTime(2026, 3, 2, 8), minutes: 11, exerciseCount: 5, programmeDay: 1),
        SessionLog(completedAt: DateTime(2026, 3, 3, 8), minutes: 3, exerciseCount: 1),
      ],
      seenExerciseIds: const {'glute_bridge'},
      checkIns: [CheckInResult(day: 0, control: 38, strength: 44, recordedAt: DateTime(2026, 3, 2))],
    );

    final restored = TrainingProgress.fromJson(progress.toJson());

    expect(restored.startDate, progress.startDate);
    expect(restored.completedDays, progress.completedDays);
    expect(restored.totalMinutes, 14);
    expect(restored.sessions.last.isLibraryPractice, isTrue);
    expect(restored.seenExerciseIds, {'glute_bridge'});
    expect(restored.baseline?.control, 38);
  });

  test('an empty document reads as a fresh programme', () {
    final progress = TrainingProgress.fromJson(const {});
    expect(progress.startDate, isNull);
    expect(progress.totalSessions, 0);
  });
}
