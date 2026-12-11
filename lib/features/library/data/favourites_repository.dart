import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/storage/preferences.dart';

/// Persists the exercise ids a member has saved.
abstract interface class FavouritesRepository {
  Set<String> load();
  Future<void> save(Set<String> ids);
  Future<void> clear();
}

class LocalFavouritesRepository implements FavouritesRepository {
  const LocalFavouritesRepository(this._store);

  static const _key = 'favourite_exercises_v1';

  final JsonPrefsStore _store;

  @override
  Set<String> load() => {...(_store.read(_key)?['ids'] as List? ?? const []).cast<String>()};

  @override
  Future<void> save(Set<String> ids) => _store.write(_key, {'ids': ids.toList()..sort()});

  @override
  Future<void> clear() => _store.remove(_key);
}

final favouritesRepositoryProvider = Provider<FavouritesRepository>(
  (ref) => LocalFavouritesRepository(ref.watch(jsonPrefsStoreProvider)),
);
