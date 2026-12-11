import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/features/library/data/favourites_repository.dart';

/// Ids of the exercises the member has saved.
class FavouritesController extends Notifier<Set<String>> {
  FavouritesRepository get _repo => ref.read(favouritesRepositoryProvider);

  @override
  Set<String> build() => _repo.load();

  void toggle(String exerciseId) {
    final next = {...state};
    if (!next.remove(exerciseId)) next.add(exerciseId);
    state = next;
    unawaited(_repo.save(next));
  }
}

final favouritesControllerProvider = NotifierProvider<FavouritesController, Set<String>>(FavouritesController.new);
