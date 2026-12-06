import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/features/settings/data/settings_repository.dart';
import 'package:halden/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';

/// App preferences. Side effects (scheduling reminders, enabling the app
/// lock) are handled by the features that listen to this state.
class SettingsController extends Notifier<AppSettings> {
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  AppSettings build() => _repo.load();

  void _update(AppSettings next) {
    state = next;
    unawaited(_repo.save(next));
  }

  void setThemeMode(ThemeMode mode) => _update(state.copyWith(themeMode: mode));
  void setReminderEnabled({required bool enabled}) => _update(state.copyWith(reminderEnabled: enabled));
  void setReminderMinutes(int minutes) => _update(state.copyWith(reminderMinutes: minutes, reminderEnabled: true));
  void setAppLock({required bool enabled}) => _update(state.copyWith(appLockEnabled: enabled));
  void setHideInSwitcher({required bool enabled}) => _update(state.copyWith(hideInSwitcher: enabled));
  void setSoundCues({required bool enabled}) => _update(state.copyWith(soundCues: enabled));
  void setHapticCues({required bool enabled}) => _update(state.copyWith(hapticCues: enabled));

  Future<void> clear() async {
    state = const AppSettings();
    await _repo.clear();
  }
}

final settingsControllerProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
