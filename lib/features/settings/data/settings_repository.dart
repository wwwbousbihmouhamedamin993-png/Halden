import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/settings/domain/app_settings.dart';

abstract interface class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
  Future<void> clear();
}

class LocalSettingsRepository implements SettingsRepository {
  const LocalSettingsRepository(this._store);

  static const _key = 'app_settings_v1';
  final JsonPrefsStore _store;

  @override
  AppSettings load() {
    final json = _store.read(_key);
    return json == null ? const AppSettings() : AppSettings.fromJson(json);
  }

  @override
  Future<void> save(AppSettings settings) => _store.write(_key, settings.toJson());

  @override
  Future<void> clear() => _store.remove(_key);
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(ref.watch(jsonPrefsStoreProvider)),
);
