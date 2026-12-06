import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/subscription/domain/subscription.dart';

/// Purchase backend boundary.
///
// TODO(revenuecat): implement with `purchases_flutter` (offerings, purchase,
/// restore, customer info stream). The local implementation simulates a
/// successful trial so the full flow can be designed and tested.
abstract interface class SubscriptionRepository {
  SubscriptionStatus load();
  Future<SubscriptionStatus> purchase(SubscriptionPlan plan);
  Future<SubscriptionStatus> restore();
  Future<SubscriptionStatus> cancel();
  Future<void> clear();
}

class LocalSubscriptionRepository implements SubscriptionRepository {
  const LocalSubscriptionRepository(this._store);

  static const _key = 'subscription_v1';
  final JsonPrefsStore _store;

  @override
  SubscriptionStatus load() {
    final json = _store.read(_key);
    return json == null ? const SubscriptionStatus() : SubscriptionStatus.fromJson(json);
  }

  Future<SubscriptionStatus> _save(SubscriptionStatus s) async {
    await _store.write(_key, s.toJson());
    return s;
  }

  @override
  Future<SubscriptionStatus> purchase(SubscriptionPlan plan) =>
      _save(SubscriptionStatus(plan: plan, active: true, startedAt: DateTime.now()));

  @override
  Future<SubscriptionStatus> restore() {
    final current = load();
    return _save(
      SubscriptionStatus(
        plan: current.plan ?? SubscriptionPlan.annual,
        active: true,
        startedAt: current.startedAt ?? DateTime.now(),
      ),
    );
  }

  @override
  Future<SubscriptionStatus> cancel() {
    final current = load();
    return _save(
      SubscriptionStatus(plan: current.plan, active: current.active, startedAt: current.startedAt, cancelled: true),
    );
  }

  @override
  Future<void> clear() => _store.remove(_key);
}

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => LocalSubscriptionRepository(ref.watch(jsonPrefsStoreProvider)),
);
