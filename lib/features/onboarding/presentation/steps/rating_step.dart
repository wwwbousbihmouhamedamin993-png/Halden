import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A gentle, skippable ask for an early rating.
class RatingStep extends ConsumerWidget {
  const RatingStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final rating = ref.watch(onboardingDraftProvider.select((s) => s.answers.rating));
    final c = context.colors;
    return StepLayout(
      header: const Center(child: HaldenLottie(HaldenAnimation.starBurst, size: 160, repeat: false)),
      eyebrow: 'Built on honest training',
      title: 'Help other men find a real physical method.',
      subtitle: 'Halden is built on honest training, not hype. An early rating helps more men discover it.',
      footer: HaldenButton(label: rating > 0 ? 'Continue' : 'Continue without rating', onPressed: draft.next),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var star = 1; star <= 5; star++)
              Semantics(
                label: 'Rate $star ${star == 1 ? 'star' : 'stars'}',
                button: true,
                child: Pressable(
                  onTap: () => draft.setRating(star),
                  child: SizedBox.square(
                    dimension: 56,
                    child: Center(
                      child: AnimatedScale(
                        scale: star <= rating ? 1.08 : 1,
                        duration: Motion.fast,
                        curve: Motion.easeOut,
                        child: Icon(
                          LucideIcons.star,
                          size: 38,
                          color: star <= rating ? c.brand : c.textSecondary.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Insets.sm),
        Center(
          child: AnimatedSwitcher(
            duration: Motion.fast,
            child: Text(
              rating > 0 ? 'Thank you for supporting Halden.' : 'Tap a star to rate',
              key: ValueKey(rating > 0),
              style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
