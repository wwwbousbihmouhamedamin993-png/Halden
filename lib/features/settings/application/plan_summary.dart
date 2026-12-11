import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/features/subscription/application/subscription_controller.dart';
import 'package:halden/features/subscription/domain/subscription.dart';

enum PlanState { none, trial, active, cancelled }

/// Human summary of the subscription for Settings.
@immutable
class PlanSummary {
  const PlanSummary({required this.state, required this.headline, required this.detail, this.renewal});

  factory PlanSummary.from(SubscriptionStatus s) {
    if (!s.active || s.plan == null) {
      return const PlanSummary(state: PlanState.none, headline: 'No active plan', detail: 'Start your free trial.');
    }
    final date = s.renewsOn;
    final dateText = date == null ? null : Formatters.date(date);
    if (s.cancelled) {
      return PlanSummary(
        state: PlanState.cancelled,
        headline: '${s.plan!.title} plan',
        detail: dateText == null ? 'Access continues until the period ends.' : 'Access until $dateText',
        renewal: dateText,
      );
    }
    if (s.inTrial) {
      return PlanSummary(
        state: PlanState.trial,
        headline: 'Free trial',
        detail: dateText == null ? s.plan!.subtitle : 'Trial ends $dateText',
        renewal: dateText,
      );
    }
    return PlanSummary(
      state: PlanState.active,
      headline: '${s.plan!.title} plan',
      detail: dateText == null ? 'Active' : 'Renews $dateText',
      renewal: dateText,
    );
  }

  final PlanState state;
  final String headline;
  final String detail;
  final String? renewal;
}

final planSummaryProvider = Provider<PlanSummary>((ref) => PlanSummary.from(ref.watch(subscriptionControllerProvider)));
