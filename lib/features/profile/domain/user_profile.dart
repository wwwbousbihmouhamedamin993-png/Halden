import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/training/domain/training_goal.dart';
import 'package:material_ui/material_ui.dart';

/// Calm colour avatars for people who don't want a photo.
enum AvatarPreset {
  nordicPine('Nordic Pine', BrandColors.forest, BrandColors.forestDeep, BrandColors.mint),
  morningSage('Morning Sage', Color(0xFF397E67), BrandColors.forest, BrandColors.offWhite),
  mintMist('Mint Mist', BrandColors.mint, Color(0xFF397E67), BrandColors.ink),
  warmSlate('Warm Slate', Color(0xFF334946), Color(0xFF1D2C2A), BrandColors.offWhite),
  cedarBark('Cedar Bark', Color(0xFF7B5041), Color(0xFF4F3127), BrandColors.offWhite);

  const AvatarPreset(this.label, this.top, this.bottom, this.foreground);
  final String label;
  final Color top;
  final Color bottom;
  final Color foreground;
}

/// Personal outcomes picked during onboarding.
const personalOutcomeOptions = [
  'Feel calm and in control',
  'Build reliable stamina',
  'Stronger natural firmness',
  'Consistent 10-min habit',
  'No pills or side effects',
  'Track measurable scores',
];

/// Stored on device only. Nothing here leaves the phone today.
@immutable
class UserProfile {
  const UserProfile({
    this.name = '',
    this.avatarPath,
    this.avatarPreset = AvatarPreset.nordicPine,
    this.goals = const {TrainingGoal.lastLonger, TrainingGoal.strongerErections},
    this.startingLevel = ExerciseLevel.normal,
    this.priorities = const {'Feel calm and in control', 'Build reliable stamina', 'Consistent 10-min habit'},
    this.doctorAdvisoryNoted = false,
  });

  factory UserProfile.fromJson(Map<String, Object?> json) => UserProfile(
    name: json['name'] as String? ?? '',
    avatarPath: json['avatarPath'] as String?,
    avatarPreset: AvatarPreset.values.asNameMap()[json['avatarPreset']] ?? AvatarPreset.nordicPine,
    goals: {for (final g in (json['goals'] as List? ?? const []).cast<String>()) ?TrainingGoal.values.asNameMap()[g]},
    startingLevel: ExerciseLevel.values.asNameMap()[json['startingLevel']] ?? ExerciseLevel.normal,
    priorities: {...(json['priorities'] as List? ?? const []).cast<String>()},
    doctorAdvisoryNoted: json['doctorAdvisoryNoted'] as bool? ?? false,
  );

  /// First name or nickname. Optional.
  final String name;

  /// Local file path of a picked photo.
  final String? avatarPath;
  final AvatarPreset avatarPreset;

  /// Primary goals (one or both of lastLonger / strongerErections).
  final Set<TrainingGoal> goals;
  final ExerciseLevel startingLevel;
  final Set<String> priorities;

  /// The user said they'd check in with a doctor before training.
  final bool doctorAdvisoryNoted;

  TrainingGoal get goal => TrainingGoal.resolve(goals);

  String get displayName => name.trim().isEmpty ? 'Private member' : name.trim();

  String get initial => name.trim().isEmpty ? '' : String.fromCharCode(name.trim().runes.first).toUpperCase();

  UserProfile copyWith({
    String? name,
    String? Function()? avatarPath,
    AvatarPreset? avatarPreset,
    Set<TrainingGoal>? goals,
    ExerciseLevel? startingLevel,
    Set<String>? priorities,
    bool? doctorAdvisoryNoted,
  }) => UserProfile(
    name: name ?? this.name,
    avatarPath: avatarPath == null ? this.avatarPath : avatarPath(),
    avatarPreset: avatarPreset ?? this.avatarPreset,
    goals: goals ?? this.goals,
    startingLevel: startingLevel ?? this.startingLevel,
    priorities: priorities ?? this.priorities,
    doctorAdvisoryNoted: doctorAdvisoryNoted ?? this.doctorAdvisoryNoted,
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'avatarPath': avatarPath,
    'avatarPreset': avatarPreset.name,
    'goals': [for (final g in goals) g.name],
    'startingLevel': startingLevel.name,
    'priorities': priorities.toList(),
    'doctorAdvisoryNoted': doctorAdvisoryNoted,
  };
}
