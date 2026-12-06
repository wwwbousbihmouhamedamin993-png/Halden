import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/features/subscription/data/subscription_repository.dart';
import 'package:halden/features/subscription/domain/subscription.dart';

class SubscriptionController extends Notifier<SubscriptionStatus> {
  SubscriptionRepository get _repo => ref.read(subscriptionRepositoryProvider);

  @override
  SubscriptionStatus build() => _repo.load();

  Future<void> purchase(SubscriptionPlan plan) async => state = await _repo.purchase(plan);
  Future<void> restore() async => state = await _repo.restore();
  Future<void> cancel() async => state = await _repo.cancel();

  Future<void> clear() async {
    state = const SubscriptionStatus();
    await _repo.clear();
  }
}

final subscriptionControllerProvider = NotifierProvider<SubscriptionController, SubscriptionStatus>(
  SubscriptionController.new,
);
