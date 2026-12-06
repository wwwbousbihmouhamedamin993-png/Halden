import 'package:flutter/foundation.dart';

/// Plans shown on the paywall. Prices are display copy until RevenueCat
/// offerings provide localized store prices.
enum SubscriptionPlan {
  annual(
    title: 'Annual',
    subtitle: r'7 days free, then $59.99/year',
    price: r'$59.99/yr · Just $1.15/week',
    anchorPrice: r'$179.88',
    badge: 'SAVE 67% · BEST FOR 90 DAYS',
    trialDays: 7,
  ),
  monthly(title: 'Monthly', subtitle: r'$14.99/month', price: r'$44.97 over your 90-day programme');

  const SubscriptionPlan({
    required this.title,
    required this.subtitle,
    required this.price,
    this.anchorPrice,
    this.badge,
    this.trialDays = 0,
  });

  final String title;
  final String subtitle;
  final String price;
  final String? anchorPrice;
  final String? badge;
  final int trialDays;
}

@immutable
class SubscriptionStatus {
  const SubscriptionStatus({this.plan, this.active = false, this.startedAt, this.cancelled = false});

  factory SubscriptionStatus.fromJson(Map<String, Object?> json) => SubscriptionStatus(
    plan: SubscriptionPlan.values.asNameMap()[json['plan']],
    active: json['active'] as bool? ?? false,
    startedAt: json['startedAt'] == null ? null : DateTime.parse(json['startedAt']! as String),
    cancelled: json['cancelled'] as bool? ?? false,
  );

  final SubscriptionPlan? plan;
  final bool active;
  final DateTime? startedAt;

  /// Auto-renew turned off; access continues until the period ends.
  final bool cancelled;

  bool get inTrial =>
      active &&
      plan != null &&
      plan!.trialDays > 0 &&
      startedAt != null &&
      DateTime.now().difference(startedAt!).inDays < plan!.trialDays;

  DateTime? get renewsOn => startedAt == null || plan == null
      ? null
      : startedAt!.add(Duration(days: plan!.trialDays > 0 ? plan!.trialDays : 30));

  Map<String, Object?> toJson() => {
    'plan': plan?.name,
    'active': active,
    'startedAt': startedAt?.toIso8601String(),
    'cancelled': cancelled,
  };
}
