import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The matte terracotta reserved for the two drawback screens.
const drawbackTerracotta = Color(0xFF9E2A2B);

/// Terracotta lightened enough to read as text on the dark canvas.
const _drawbackOnDark = Color(0xFFE59A98);

/// "The cost of guessing" and "Why random advice stalls".
class DrawbacksStep extends ConsumerWidget {
  const DrawbacksStep({required this.second, super.key});

  final bool second;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tension = ref.watch(onboardingDraftProvider.select((s) => s.answers.tension));
    final insight = (tension?.isFrequent ?? false)
        ? 'You noted tensing up "${tension!.label.toLowerCase()}". When tension stays locked in, control drops '
              'right when you want it most.'
        : 'Without deliberate release training, hidden lower-body tension quietly builds under pressure and '
              'narrows your window of control.';
    final text = second
        ? [
            insight,
            'Squeezing blindly, without learning to fully release, can leave the pelvic floor overly tight.',
            'Without a clear daily structure, consistency fades after a few days.',
          ]
        : const [
            'The loop of overthinking before intimacy.',
            'Guessing at random exercises that only add more tension.',
            'Relying on temporary fixes instead of building lasting physical control.',
          ];
    final accent = context.isDark ? _drawbackOnDark : drawbackTerracotta;
    return StepLayout(
      header: const Center(
        child: Padding(
          padding: EdgeInsets.only(bottom: Insets.xs),
          child: HaldenLottie(HaldenAnimation.tension, size: 140),
        ),
      ),
      eyebrow: second ? 'Why random advice stalls' : 'The cost of guessing',
      eyebrowColor: accent,
      title: second
          ? 'Most quick tips add more tension instead of real control.'
          : 'Waiting for things to change on their own rarely works.',
      footer: _TerracottaButton(label: 'Continue', onPressed: ref.read(onboardingDraftProvider.notifier).next),
      children: [
        for (final point in text)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.sm),
            child: _DrawbackPoint(text: point, accent: accent),
          ),
      ],
    );
  }
}

class _DrawbackPoint extends StatelessWidget {
  const _DrawbackPoint({required this.text, required this.accent});

  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: Radii.card,
        border: Border.all(color: drawbackTerracotta.withValues(alpha: context.isDark ? 0.5 : 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: drawbackTerracotta.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(LucideIcons.x, size: 15, color: accent),
            ),
            const SizedBox(width: Insets.sm),
            Expanded(child: Text(text, style: context.text.bodyLarge)),
          ],
        ),
      ),
    );
  }
}

class _TerracottaButton extends StatelessWidget {
  const _TerracottaButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: const BoxDecoration(color: drawbackTerracotta, borderRadius: Radii.button),
        alignment: Alignment.center,
        child: ExcludeSemantics(
          child: Text(label, style: context.text.labelLarge!.copyWith(color: BrandColors.offWhite)),
        ),
      ),
    );
  }
}

/// "The Halden method" and "Grounded in research".
class BenefitsStep extends ConsumerWidget {
  const BenefitsStep({required this.second, super.key});

  final bool second;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return StepLayout(
      header: Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: Insets.xs),
          child: HaldenLottie(second ? HaldenAnimation.ninetyDayCurve : HaldenAnimation.harmonic, size: 140),
        ),
      ),
      eyebrow: second ? 'Grounded in research' : 'The Halden method',
      title: second
          ? 'Consistent physical training builds measurable progress.'
          : 'Strength plus release, trained like any other muscle.',
      footer: HaldenButton(label: 'Continue', onPressed: ref.read(onboardingDraftProvider.notifier).next),
      children: second
          ? [
              HaldenCard(
                padding: const EdgeInsets.all(Insets.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _StatBar(
                      value: 0.745,
                      label: '74.5%',
                      description:
                          'of men in pelvic-floor training studies saw measurable improvement or returned to normal '
                          'function',
                    ),
                    const SizedBox(height: Insets.lg),
                    const _StatBar(
                      value: 0.56,
                      label: '56%',
                      description: 'of men with lifelong timing challenges kept their improved control 3 years later',
                    ),
                    const SizedBox(height: Insets.md),
                    Divider(height: 1, color: c.border),
                    const SizedBox(height: Insets.sm),
                    Text(
                      'Results vary, and no programme works for everyone. Consistent training can help many men build '
                      'steady, measurable progress over 90 days.',
                      style: context.text.bodySmall!.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ]
          : [
              HeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '10 minutes a day. No pills. No awkwardness. Just physical training.',
                      style: context.text.titleLarge!.copyWith(color: c.onHero),
                    ),
                    const SizedBox(height: Insets.sm),
                    Text(
                      'Whole-body movements teach the pelvic floor to contract cleanly for support, and to fully '
                      'release for steadier control.',
                      style: context.text.bodyMedium!.copyWith(color: c.onHeroMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Insets.sm),
              HaldenCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(LucideIcons.lock, size: 20, color: c.brand),
                    const SizedBox(width: Insets.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Built for real privacy', style: context.text.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            'Every session runs quietly at home on a mat, with clear cues and no equipment.',
                            style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.value, required this.label, required this.description});

  final double value;
  final String label;
  final String description;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.headlineMedium!.copyWith(fontFeatures: tabularFigures)),
        const SizedBox(height: Insets.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.pill),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: Motion.reduced(context) ? Duration.zero : const Duration(milliseconds: 900),
            curve: Motion.easeOut,
            builder: (context, v, _) =>
                LinearProgressIndicator(value: v, minHeight: 8, backgroundColor: c.surfaceMuted, color: c.brand),
          ),
        ),
        const SizedBox(height: Insets.xs),
        Text(description, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
