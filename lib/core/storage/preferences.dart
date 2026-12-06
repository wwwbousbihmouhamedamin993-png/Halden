import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` with the loaded instance so reads are synchronous.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Small helper for JSON documents stored in [SharedPreferences]. Local-only
/// persistence for now; each feature wraps it behind its own repository
/// interface so it can be swapped for Supabase later.
class JsonPrefsStore {
  const JsonPrefsStore(this._prefs);

  final SharedPreferences _prefs;

  Map<String, Object?>? read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as Map).cast<String, Object?>();
    } on FormatException {
      return null;
    }
  }

  Future<void> write(String key, Map<String, Object?> json) => _prefs.setString(key, jsonEncode(json));

  Future<void> remove(String key) => _prefs.remove(key);
}

final jsonPrefsStoreProvider = Provider<JsonPrefsStore>((ref) => JsonPrefsStore(ref.watch(sharedPreferencesProvider)));
