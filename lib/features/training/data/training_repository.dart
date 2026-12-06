import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/training/domain/training_progress.dart';

abstract interface class TrainingRepository {
  TrainingProgress load();
  Future<void> save(TrainingProgress progress);
  Future<void> clear();
}

class LocalTrainingRepository implements TrainingRepository {
  const LocalTrainingRepository(this._store);

  static const _key = 'training_progress_v1';
  final JsonPrefsStore _store;

  @override
  TrainingProgress load() {
    final json = _store.read(_key);
    return json == null ? const TrainingProgress() : TrainingProgress.fromJson(json);
  }

  @override
  Future<void> save(TrainingProgress progress) => _store.write(_key, progress.toJson());

  @override
  Future<void> clear() => _store.remove(_key);
}

final trainingRepositoryProvider = Provider<TrainingRepository>(
  (ref) => LocalTrainingRepository(ref.watch(jsonPrefsStoreProvider)),
);
