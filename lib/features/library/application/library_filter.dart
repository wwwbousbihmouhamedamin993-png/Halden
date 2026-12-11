import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/features/exercises/data/exercise_catalog.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/library/application/favourites_controller.dart';

enum LibraryFilter {
  all('All'),
  release('Release'),
  strength('Strength'),
  control('Control'),
  saved('Saved');

  const LibraryFilter(this.label);

  final String label;

  /// Whether [exercise] belongs to this filter.
  bool matches(Exercise exercise, Set<String> favourites) => switch (this) {
    LibraryFilter.all => true,
    LibraryFilter.release => exercise.category == ExerciseCategory.release,
    LibraryFilter.strength => exercise.category == ExerciseCategory.strength,
    LibraryFilter.control => exercise.category == ExerciseCategory.control,
    LibraryFilter.saved => favourites.contains(exercise.id),
  };
}

class LibraryFilterController extends Notifier<LibraryFilter> {
  @override
  LibraryFilter build() => LibraryFilter.all;

  // ignore: use_setters_to_change_properties, a named command reads better at call sites.
  void select(LibraryFilter filter) => state = filter;
}

final libraryFilterProvider = NotifierProvider<LibraryFilterController, LibraryFilter>(LibraryFilterController.new);

/// Exercises matching the selected filter, in catalogue order.
final visibleExercisesProvider = Provider<List<Exercise>>((ref) {
  final filter = ref.watch(libraryFilterProvider);
  final favourites = ref.watch(favouritesControllerProvider);
  return [
    for (final e in ref.watch(exerciseRepositoryProvider).all())
      if (filter.matches(e, favourites)) e,
  ];
});

/// Saved exercises in catalogue order (used by the Profile "Saved" tab).
final savedExercisesProvider = Provider<List<Exercise>>((ref) {
  final favourites = ref.watch(favouritesControllerProvider);
  return [
    for (final e in ref.watch(exerciseRepositoryProvider).all())
      if (favourites.contains(e.id)) e,
  ];
});
