import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:halden/features/subscription/presentation/widgets/paywall_plans.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Final step: free-trial paywall. Purchasing, restoring or "not now" all
/// finish onboarding and hand over to Today.
class PaywallStep extends ConsumerStatefulWidget {
  const PaywallStep({super.key});

  @override
  ConsumerState<PaywallStep> createState() => _PaywallStepState();
}

class _PaywallStepState extends ConsumerState<PaywallStep> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final plan = ref.watch(onboardingDraftProvider.select((s) => s.answers.plan));
    final c = context.colors;
    final trial = plan.trialDays > 0;
    return StepLayout(
      eyebrow: '7-day free trial',
      title: 'Start your 7-day free trial.',
      subtitle: 'Full access to your 90-day programme, every technique guide and private progress tracking.',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HaldenButton(
            label: _busy ? 'One moment…' : (trial ? 'Start 7-day free trial' : 'Start programme'),
            onPressed: _busy ? null : () => _run(draft.purchaseAndFinish),
          ),
          const SizedBox(height: Insets.xxs),
          Text(
            trial ? 'Cancel anytime in 2 taps. Nothing is due today.' : 'Cancel anytime.',
            style: context.text.bodySmall!.copyWith(color: c.textSecondary),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HaldenButton.ghost(
                label: 'Restore',
                expand: false,
                onPressed: _busy ? null : () => _run(draft.restoreAndFinish),
              ),
              HaldenButton.ghost(label: 'Not now', expand: false, onPressed: _busy ? null : () => _run(draft.finish)),
              HaldenButton.ghost(label: 'Terms', expand: false, onPressed: () => _showTerms(context)),
            ],
          ),
        ],
      ),
      children: [
        HaldenCard(
          child: Column(
            children: [
              const _TimelineRow(icon: LucideIcons.lockOpen, title: 'Today', body: 'Your full 90-day plan unlocks.'),
              _TimelineRow(
                icon: LucideIcons.bell,
                title: 'Day 5',
                body: 'A discreet reminder before your trial ends.',
                dim: !trial,
              ),
              _TimelineRow(
                icon: LucideIcons.calendarCheck,
                title: 'Day 7',
                body: 'Your subscription begins. Cancel before then to pay nothing.',
                last: true,
                dim: !trial,
              ),
            ],
          ),
        ),
        const SizedBox(height: Insets.lg),
        PaywallPlans(selected: plan, onChanged: draft.setPlan),
      ],
    );
  }

  void _showTerms(BuildContext context) {
    unawaited(
      showAdaptiveSheet<void>(
        context: context,
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Terms & privacy', style: ctx.text.titleLarge),
            const SizedBox(height: Insets.sm),
            const _TermsBlock(
              'Private on-device storage',
              'Your answers, scores and training history stay on your device. No account is needed and nothing is sold '
                  'or shared with advertisers.',
            ),
            const _TermsBlock(
              'Trial & cancellation',
              'The 7-day trial unlocks the full programme at no cost today. Cancel any time in Settings before day 7 to '
                  'avoid renewal.',
            ),
            const _TermsBlock(
              'Physical training notice',
              'Halden provides structured exercise guidance and is not a medical service. Speak to a doctor or '
                  'physiotherapist about sudden symptoms or pain.',
            ),
            const SizedBox(height: Insets.xs),
            HaldenButton(label: 'Got it', onPressed: () => Navigator.of(ctx, rootNavigator: true).pop()),
          ],
        ),
      ),
    );
  }
}

class _TermsBlock extends StatelessWidget {
  const _TermsBlock(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleSmall),
          const SizedBox(height: 2),
          Text(body, style: context.text.bodyMedium!.copyWith(color: context.colors.textSecondary)),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.title,
    required this.body,
    this.last = false,
    this.dim = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool last;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Opacity(
      opacity: dim ? 0.5 : 1,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
                  child: Icon(icon, size: 16, color: c.brand),
                ),
                if (!last) Expanded(child: Container(width: 2, color: c.border)),
              ],
            ),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : Insets.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleSmall),
                    Text(body, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
