import 'package:material_ui/material_ui.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.reminderEnabled = true,
    this.reminderMinutes = 8 * 60,
    this.appLockEnabled = false,
    this.hideInSwitcher = true,
    this.soundCues = true,
    this.hapticCues = true,
  });

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    themeMode: ThemeMode.values.asNameMap()[json['themeMode']] ?? ThemeMode.system,
    reminderEnabled: json['reminderEnabled'] as bool? ?? true,
    reminderMinutes: json['reminderMinutes'] as int? ?? 8 * 60,
    appLockEnabled: json['appLockEnabled'] as bool? ?? false,
    hideInSwitcher: json['hideInSwitcher'] as bool? ?? true,
    soundCues: json['soundCues'] as bool? ?? true,
    hapticCues: json['hapticCues'] as bool? ?? true,
  );

  final ThemeMode themeMode;
  final bool reminderEnabled;

  /// Daily reminder time, minutes after midnight (local).
  final int reminderMinutes;
  final bool appLockEnabled;

  /// Shows a neutral cover in the app switcher.
  final bool hideInSwitcher;

  /// Sound and vibration cues in the session player.
  final bool soundCues;
  final bool hapticCues;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? reminderEnabled,
    int? reminderMinutes,
    bool? appLockEnabled,
    bool? hideInSwitcher,
    bool? soundCues,
    bool? hapticCues,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    appLockEnabled: appLockEnabled ?? this.appLockEnabled,
    hideInSwitcher: hideInSwitcher ?? this.hideInSwitcher,
    soundCues: soundCues ?? this.soundCues,
    hapticCues: hapticCues ?? this.hapticCues,
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'reminderEnabled': reminderEnabled,
    'reminderMinutes': reminderMinutes,
    'appLockEnabled': appLockEnabled,
    'hideInSwitcher': hideInSwitcher,
    'soundCues': soundCues,
    'hapticCues': hapticCues,
  };
}
