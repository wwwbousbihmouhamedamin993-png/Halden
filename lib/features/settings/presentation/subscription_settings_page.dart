import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/adaptive/settings_list.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/toast.dart';
import 'package:halden/features/settings/application/external_links.dart';
import 'package:halden/features/settings/application/plan_summary.dart';
import 'package:halden/features/settings/presentation/widgets/plan_hero.dart';
import 'package:halden/features/settings/presentation/widgets/plan_sheet.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:halden/features/subscription/application/subscription_controller.dart';
import 'package:halden/features/subscription/domain/subscription.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Current plan, renewal, change / cancel / restore.
// TODO(revenuecat): store-backed management; "Manage in store" should open the
// platform subscription screen.
class SubscriptionSettingsPage extends ConsumerWidget {
  const SubscriptionSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(subscriptionControllerProvider);
    final summary = ref.watch(planSummaryProvider);
    final active = summary.state != PlanState.none;
    final canCancel = active && summary.state != PlanState.cancelled;
    return DetailPage(
      title: 'Subscription',
      slivers: [
        SettingsBody(
          children: [
            PlanHero(summary: summary, status: status),
            if (active) _Facts(summary: summary, status: status),
            _PrimaryAction(active: active, status: status),
            SettingsSection(
              footer: 'Purchases are managed by the App Store or Google Play. Cancelling keeps access until the end of the period.',
              children: [
                SettingsTile.action(
                  title: 'Restore purchases',
                  icon: LucideIcons.refreshCw,
                  onTap: () => _restore(context, ref),
                ),
                SettingsTile.navigation(
                  title: 'Manage in store',
                  icon: LucideIcons.externalLink,
                  onTap: () => launchOrToast(context, ExternalLinks.manageSubscription),
                ),
                if (canCancel)
                  SettingsTile.action(
                    title: 'Cancel subscription',
                    icon: LucideIcons.circleX,
                    destructive: true,
                    onTap: () => _cancel(context, ref),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    await ref.read(subscriptionControllerProvider.notifier).restore();
    Haptics.success();
    if (context.mounted) Toast.show(context, 'Purchases restored');
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final summary = ref.read(planSummaryProvider);
    final until = summary.renewal;
    Haptics.warning();
    final ok = await showAdaptiveConfirm(
      context: context,
      title: 'Cancel subscription?',
      message: until == null
          ? 'You’ll keep access until the end of your current period.'
          : 'You’ll keep full access until $until. After that your programme pauses.',
      confirmLabel: 'Cancel subscription',
      cancelLabel: 'Keep plan',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await ref.read(subscriptionControllerProvider.notifier).cancel();
    if (context.mounted) Toast.show(context, 'Auto-renew turned off');
  }
}

class _PrimaryAction extends ConsumerWidget {
  const _PrimaryAction({required this.active, required this.status});

  final bool active;
  final SubscriptionStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: Insets.page,
      child: active
          ? HaldenButton.secondary(
              label: 'Change plan',
              icon: LucideIcons.arrowLeftRight,
              onPressed: () => _choose(context, ref, action: 'Switch plan'),
            )
          : HaldenButton(
              label: 'Start free trial',
              onPressed: () => _choose(context, ref, action: 'Start free trial'),
            ),
    );
  }

  Future<void> _choose(BuildContext context, WidgetRef ref, {required String action}) async {
    final plan = await pickPlan(context, current: status.plan, action: action);
    if (plan == null) return;
    await ref.read(subscriptionControllerProvider.notifier).purchase(plan);
    if (context.mounted) Toast.show(context, '${plan.title} plan selected');
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.summary, required this.status});

  final PlanSummary summary;
  final SubscriptionStatus status;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Plan', status.plan?.title ?? '—'),
      ('Started', status.startedAt == null ? '—' : Formatters.date(status.startedAt!)),
      (summary.state == PlanState.cancelled ? 'Access until' : 'Renews', summary.renewal ?? '—'),
    ];
    final c = context.colors;
    return SettingsInset(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: c.border),
        ),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: Insets.md, endIndent: Insets.md, color: c.border),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm + 2),
                child: Row(
                  children: [
                    Text(rows[i].$1, style: context.text.bodyMedium),
                    const Spacer(),
                    Text(
                      rows[i].$2,
                      style: context.text.bodyMedium!.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
