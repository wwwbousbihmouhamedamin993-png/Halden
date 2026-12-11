import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/clock.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Everything is calibrated for you": mix, baselines and priorities.
class SummaryStep extends ConsumerWidget {
  const SummaryStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(onboardingDraftProvider.select((s) => s.answers));
    final target = ref.watch(clockProvider)().dateOnly.add(const Duration(days: 89));
    final mix = a.goal.mix;
    final c = context.colors;
    return StepLayout(
      eyebrow: 'Your personal summary',
      title: 'Everything is calibrated for you.',
      subtitle: 'Your 90-day programme, built from your answers and stored privately on this device.',
      footer: HaldenButton(label: 'Continue to my trial', onPressed: ref.read(onboardingDraftProvider.notifier).next),
      children: [
        const Eyebrow('Your training mix'),
        const SizedBox(height: Insets.sm),
        Row(
          children: [
            Expanded(
              child: _MixTile(label: 'Release', percent: mix.release),
            ),
            const SizedBox(width: Insets.xs),
            Expanded(
              child: _MixTile(label: 'Strength', percent: mix.strength),
            ),
            const SizedBox(width: Insets.xs),
            Expanded(
              child: _MixTile(label: 'Control', percent: mix.control),
            ),
          ],
        ),
        const SizedBox(height: Insets.lg),
        HaldenCard(
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
          child: Column(
            children: [
              _Row('Training focus', a.goal.label),
              _Row('Starting level', a.level.label),
              _Row('Control baseline', '${a.baselineControl}/100'),
              _Row('Strength baseline', '${a.baselineStrength}/100'),
              _Row('Daily reminder', a.reminderEnabled ? Formatters.timeOfDay(a.reminderMinutes) : 'Off'),
              _Row('90-day target', Formatters.shortDate(target), last: true),
            ],
          ),
        ),
        const SizedBox(height: Insets.md),
        Wrap(
          spacing: Insets.xs,
          runSpacing: Insets.xs,
          children: [for (final o in a.outcomes) Pill(label: o)],
        ),
        if (a.doctorFirst) ...[
          const SizedBox(height: Insets.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.stethoscope, size: 16, color: c.textSecondary),
              const SizedBox(width: Insets.xs),
              Expanded(
                child: Text(
                  'Safety note: remember to check in with a doctor before you start.',
                  style: context.text.bodySmall!.copyWith(color: c.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MixTile extends StatelessWidget {
  const _MixTile({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      padding: const EdgeInsets.symmetric(vertical: Insets.md, horizontal: Insets.xs),
      child: Column(
        children: [
          Text(
            '$percent%',
            style: context.text.titleLarge!.copyWith(color: c.brand, fontFeatures: tabularFigures),
          ),
          const SizedBox(height: 2),
          Text(label, style: context.text.bodySmall!.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Insets.sm + 2),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
          ),
          Text(value, style: context.text.titleSmall!.copyWith(fontFeatures: tabularFigures)),
        ],
      ),
    );
  }
}
