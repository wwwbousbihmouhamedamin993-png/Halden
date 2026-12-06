import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/core/storage/preferences.dart';

/// Persists whether onboarding finished, plus answers that only matter for
/// product analytics later (attribution, tension, rating).
abstract interface class OnboardingRepository {
  bool get isCompleted;
  Future<void> complete(Map<String, Object?> answers);
  Future<void> reset();
}

class LocalOnboardingRepository implements OnboardingRepository {
  const LocalOnboardingRepository(this._store);

  static const _key = 'onboarding_v1';
  final JsonPrefsStore _store;

  @override
  bool get isCompleted => _store.read(_key)?['completed'] == true;

  @override
  Future<void> complete(Map<String, Object?> answers) => _store.write(_key, {'completed': true, 'answers': answers});

  @override
  Future<void> reset() => _store.remove(_key);
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => LocalOnboardingRepository(ref.watch(jsonPrefsStoreProvider)),
);

/// Router gate. Invalidate after completing or resetting onboarding.
final onboardingCompletedProvider = NotifierProvider<OnboardingStatus, bool>(OnboardingStatus.new);

class OnboardingStatus extends Notifier<bool> {
  @override
  bool build() => ref.read(onboardingRepositoryProvider).isCompleted;

  Future<void> complete(Map<String, Object?> answers) async {
    await ref.read(onboardingRepositoryProvider).complete(answers);
    state = true;
  }

  Future<void> reset() async {
    await ref.read(onboardingRepositoryProvider).reset();
    state = false;
  }
}
