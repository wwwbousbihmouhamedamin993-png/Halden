import 'package:flutter/foundation.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:halden/features/subscription/domain/subscription.dart';
import 'package:halden/features/training/domain/check_in.dart';
import 'package:halden/features/training/domain/training_goal.dart';

enum TensionFrequency {
  everyTime('Every time'),
  mostOfTheTime('Most of the time'),
  aboutHalf('About half the time'),
  occasionally('Occasionally'),
  never('Never');

  const TensionFrequency(this.label);
  final String label;

  /// Frequent tension earns a personalised line on the drawback screen.
  bool get isFrequent => this == everyTime || this == mostOfTheTime;
}

enum AttributionSource {
  therapist('A therapist'),
  physio('A physio or doctor'),
  reddit('Reddit'),
  youtube('YouTube'),
  search('Search'),
  friend('A friend');

  const AttributionSource(this.label);
  final String label;
}

/// Everything the person has told us so far. Lives only in the onboarding
/// draft until the flow finishes.
@immutable
class OnboardingAnswers {
  const OnboardingAnswers({
    this.name = '',
    this.avatarPreset = AvatarPreset.nordicPine,
    this.goals = const {TrainingGoal.lastLonger, TrainingGoal.strongerErections},
    this.control,
    this.firmness,
    this.tension,
    this.level = ExerciseLevel.normal,
    this.suddenOnsetOrPain,
    this.doctorFirst = false,
    this.attribution,
    this.outcomes = const {'Feel calm and in control', 'Build reliable stamina', 'Consistent 10-min habit'},
    this.reminderMinutes = 8 * 60,
    this.reminderEnabled = true,
    this.rating = 0,
    this.plan = SubscriptionPlan.annual,
  });

  final String name;
  final AvatarPreset avatarPreset;
  final Set<TrainingGoal> goals;
  final ControlBaseline? control;
  final FirmnessBaseline? firmness;
  final TensionFrequency? tension;
  final ExerciseLevel level;
  final bool? suddenOnsetOrPain;
  final bool doctorFirst;
  final AttributionSource? attribution;
  final Set<String> outcomes;
  final int reminderMinutes;
  final bool reminderEnabled;
  final int rating;
  final SubscriptionPlan plan;

  TrainingGoal get goal => TrainingGoal.resolve(goals);

  /// Starting scores, with sensible mid-range defaults if a question was skipped.
  int get baselineControl => (control ?? ControlBaseline.twoToFive).score;
  int get baselineStrength => (firmness ?? FirmnessBaseline.often).score;

  OnboardingAnswers copyWith({
    String? name,
    AvatarPreset? avatarPreset,
    Set<TrainingGoal>? goals,
    ControlBaseline? control,
    FirmnessBaseline? firmness,
    TensionFrequency? tension,
    ExerciseLevel? level,
    bool? suddenOnsetOrPain,
    bool? doctorFirst,
    AttributionSource? attribution,
    Set<String>? outcomes,
    int? reminderMinutes,
    bool? reminderEnabled,
    int? rating,
    SubscriptionPlan? plan,
  }) => OnboardingAnswers(
    name: name ?? this.name,
    avatarPreset: avatarPreset ?? this.avatarPreset,
    goals: goals ?? this.goals,
    control: control ?? this.control,
    firmness: firmness ?? this.firmness,
    tension: tension ?? this.tension,
    level: level ?? this.level,
    suddenOnsetOrPain: suddenOnsetOrPain ?? this.suddenOnsetOrPain,
    doctorFirst: doctorFirst ?? this.doctorFirst,
    attribution: attribution ?? this.attribution,
    outcomes: outcomes ?? this.outcomes,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    rating: rating ?? this.rating,
    plan: plan ?? this.plan,
  );

  /// Stored with the "onboarding completed" flag, for product analytics later.
  Map<String, Object?> toJson() => {
    'goal': goal.name,
    'control': control?.name,
    'firmness': firmness?.name,
    'tension': tension?.name,
    'level': level.name,
    'suddenOnsetOrPain': suddenOnsetOrPain,
    'doctorFirst': doctorFirst,
    'attribution': attribution?.name,
    'outcomes': outcomes.toList(),
    'reminderMinutes': reminderMinutes,
    'reminderEnabled': reminderEnabled,
    'rating': rating,
    'plan': plan.name,
  };
}
