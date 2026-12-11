import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/library/application/favourites_controller.dart';
import 'package:halden/features/library/application/library_filter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container() async {
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('toggling a favourite adds then removes it and persists', () async {
    final container = await _container();
    final notifier = container.read(favouritesControllerProvider.notifier)..toggle('glute_bridge');
    expect(container.read(favouritesControllerProvider), {'glute_bridge'});

    final reloaded = await _container();
    expect(reloaded.read(favouritesControllerProvider), {'glute_bridge'});

    notifier.toggle('glute_bridge');
    expect(container.read(favouritesControllerProvider), isEmpty);
  });

  test('filters narrow the catalogue; Saved shows only favourites', () async {
    final container = await _container();
    expect(container.read(visibleExercisesProvider), hasLength(14));

    container.read(libraryFilterProvider.notifier).select(LibraryFilter.release);
    expect(container.read(visibleExercisesProvider), hasLength(5));

    container.read(libraryFilterProvider.notifier).select(LibraryFilter.saved);
    expect(container.read(visibleExercisesProvider), isEmpty);

    container.read(favouritesControllerProvider.notifier).toggle('cat_cow');
    expect(container.read(visibleExercisesProvider).map((e) => e.id), ['cat_cow']);
  });
}
