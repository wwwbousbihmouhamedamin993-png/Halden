import 'package:halden/features/exercises/domain/exercise.dart';

/// All route paths in one place. Use the helpers to build parameterised
/// locations: `context.push(Routes.exercise('glute_bridge'))`.
abstract final class Routes {
  static const onboarding = '/onboarding';

  // Tabs
  static const today = '/today';
  static const programme = '/programme';
  static const library = '/library';
  static const progress = '/progress';

  // Full-screen flows (root navigator, no tab bar)
  /// Opened from the avatar in the Today header (top right).
  static const profile = '/profile';
  static const sessionToday = '/session/today';
  static const checkIn = '/check-in';
  static const day90 = '/day-90';
  static const editProfile = '/profile/edit';

  static const settings = '/settings';
  static const settingsReminders = '/settings/reminders';
  static const settingsPrivacy = '/settings/privacy';
  static const settingsSubscription = '/settings/subscription';
  static const settingsAbout = '/settings/about';
  static const settingsDeveloper = '/settings/developer';

  static String exercise(String id) => '/exercise/$id';

  static String practice(
    String exerciseId, {
    required ExerciseLevel level,
    required ExerciseLength length,
    required bool followAlong,
  }) =>
      '/session/practice/$exerciseId?level=${level.name}&length=${length.name}&mode=${followAlong ? 'video' : 'guided'}';
}
