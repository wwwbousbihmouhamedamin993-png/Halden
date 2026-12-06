import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:path_provider/path_provider.dart';

abstract interface class ProfileRepository {
  UserProfile load();
  Future<void> save(UserProfile profile);
  Future<void> clear();

  /// Copies a picked image into app storage and returns its path.
  Future<String> storeAvatar(String sourcePath);
  Future<void> deleteAvatars();
}

class LocalProfileRepository implements ProfileRepository {
  const LocalProfileRepository(this._store);

  static const _key = 'user_profile_v1';
  static const _avatarPrefix = 'halden_avatar_';
  final JsonPrefsStore _store;

  @override
  UserProfile load() {
    final json = _store.read(_key);
    return json == null ? const UserProfile() : UserProfile.fromJson(json);
  }

  @override
  Future<void> save(UserProfile profile) => _store.write(_key, profile.toJson());

  @override
  Future<void> clear() async {
    await _store.remove(_key);
    await deleteAvatars();
  }

  @override
  Future<String> storeAvatar(String sourcePath) async {
    await deleteAvatars();
    final dir = await getApplicationDocumentsDirectory();
    final target = File('${dir.path}/$_avatarPrefix${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(sourcePath).copy(target.path);
    return target.path;
  }

  @override
  Future<void> deleteAvatars() async {
    final dir = await getApplicationDocumentsDirectory();
    await for (final f in dir.list()) {
      if (f is File && f.uri.pathSegments.last.startsWith(_avatarPrefix)) await f.delete();
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => LocalProfileRepository(ref.watch(jsonPrefsStoreProvider)),
);
