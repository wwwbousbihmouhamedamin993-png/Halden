import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "What matters most": multi-select outcome chips.
class OutcomesStep extends ConsumerWidget {
  const OutcomesStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final selected = ref.watch(onboardingDraftProvider.select((s) => s.answers.outcomes));
    return StepLayout(
      eyebrow: 'Your priorities',
      title: 'What matters most over the next 90 days?',
      subtitle: 'Choose every outcome you want your daily 10 minutes to build toward.',
      footer: HaldenButton(label: 'Continue', onPressed: draft.next),
      children: [
        Wrap(
          spacing: Insets.xs,
          runSpacing: Insets.xs,
          children: [
            for (final outcome in personalOutcomeOptions)
              _OutcomeChip(
                label: outcome,
                selected: selected.contains(outcome),
                onTap: () => draft.toggleOutcome(outcome),
              ),
          ],
        ),
      ],
    );
  }
}

class _OutcomeChip extends StatelessWidget {
  const _OutcomeChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.easeOut,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
          decoration: BoxDecoration(
            color: selected ? c.brand : c.surface,
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: selected ? c.brand : c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSize(
                duration: Motion.fast,
                curve: Motion.easeOut,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(LucideIcons.check, size: 16, color: c.onBrand),
                      )
                    : const SizedBox.shrink(),
              ),
              Text(label, style: context.text.labelLarge!.copyWith(color: selected ? c.onBrand : c.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}
