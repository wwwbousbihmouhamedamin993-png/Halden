import 'package:flutter/foundation.dart';

/// One finished session, programme or library practice.
@immutable
class SessionLog {
  const SessionLog({required this.completedAt, required this.minutes, required this.exerciseCount, this.programmeDay});

  factory SessionLog.fromJson(Map<String, Object?> json) => SessionLog(
    completedAt: DateTime.parse(json['completedAt']! as String),
    minutes: json['minutes']! as int,
    exerciseCount: json['exerciseCount']! as int,
    programmeDay: json['programmeDay'] as int?,
  );

  final DateTime completedAt;
  final int minutes;
  final int exerciseCount;

  /// Programme day this session completed; `null` for library practice,
  /// which counts toward consistency but not programme progress.
  final int? programmeDay;

  bool get isLibraryPractice => programmeDay == null;

  Map<String, Object?> toJson() => {
    'completedAt': completedAt.toIso8601String(),
    'minutes': minutes,
    'exerciseCount': exerciseCount,
    'programmeDay': programmeDay,
  };
}

/// Control and Strength scores (0–100) from one check-in.
/// Day 0 is the onboarding baseline.
@immutable
class CheckInResult {
  const CheckInResult({required this.day, required this.control, required this.strength, required this.recordedAt});

  factory CheckInResult.fromJson(Map<String, Object?> json) => CheckInResult(
    day: json['day']! as int,
    control: json['control']! as int,
    strength: json['strength']! as int,
    recordedAt: DateTime.parse(json['recordedAt']! as String),
  );

  final int day;
  final int control;
  final int strength;
  final DateTime recordedAt;

  Map<String, Object?> toJson() => {
    'day': day,
    'control': control,
    'strength': strength,
    'recordedAt': recordedAt.toIso8601String(),
  };
}

/// Everything the user has done in the programme. Persisted as one document.
@immutable
class TrainingProgress {
  const TrainingProgress({
    this.startDate,
    this.completedDays = const {},
    this.sessions = const [],
    this.seenExerciseIds = const {},
    this.checkIns = const [],
  });

  factory TrainingProgress.fromJson(Map<String, Object?> json) => TrainingProgress(
    startDate: json['startDate'] == null ? null : DateTime.parse(json['startDate']! as String),
    completedDays: {...(json['completedDays'] as List? ?? const []).cast<int>()},
    sessions: [
      for (final s in (json['sessions'] as List? ?? const []).cast<Map<String, Object?>>()) SessionLog.fromJson(s),
    ],
    seenExerciseIds: {...(json['seenExerciseIds'] as List? ?? const []).cast<String>()},
    checkIns: [
      for (final c in (json['checkIns'] as List? ?? const []).cast<Map<String, Object?>>()) CheckInResult.fromJson(c),
    ],
  );

  /// Day 1 of the programme. `null` before onboarding completes.
  final DateTime? startDate;
  final Set<int> completedDays;
  final List<SessionLog> sessions;

  /// Exercises whose full technique video has been shown at least once.
  final Set<String> seenExerciseIds;
  final List<CheckInResult> checkIns;

  CheckInResult? get baseline => checkIns.where((c) => c.day == 0).firstOrNull;

  CheckInResult? checkInFor(int day) => checkIns.where((c) => c.day == day).firstOrNull;

  int get totalSessions => sessions.length;
  int get totalMinutes => sessions.fold(0, (sum, s) => sum + s.minutes);

  TrainingProgress copyWith({
    DateTime? startDate,
    Set<int>? completedDays,
    List<SessionLog>? sessions,
    Set<String>? seenExerciseIds,
    List<CheckInResult>? checkIns,
  }) => TrainingProgress(
    startDate: startDate ?? this.startDate,
    completedDays: completedDays ?? this.completedDays,
    sessions: sessions ?? this.sessions,
    seenExerciseIds: seenExerciseIds ?? this.seenExerciseIds,
    checkIns: checkIns ?? this.checkIns,
  );

  Map<String, Object?> toJson() => {
    'startDate': startDate?.toIso8601String(),
    'completedDays': completedDays.toList()..sort(),
    'sessions': [for (final s in sessions) s.toJson()],
    'seenExerciseIds': seenExerciseIds.toList(),
    'checkIns': [for (final c in checkIns) c.toJson()],
  };
}
