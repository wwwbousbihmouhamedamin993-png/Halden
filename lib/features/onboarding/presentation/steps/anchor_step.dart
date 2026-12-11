import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/clock.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The 90-day horizon: a concrete date and the milestones on the way.
class AnchorStep extends ConsumerWidget {
  const AnchorStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = ref.watch(clockProvider)().dateOnly.add(const Duration(days: 89));
    final c = context.colors;
    return StepLayout(
      eyebrow: 'Your 90-day horizon',
      title: 'Complete your first 90-day cycle by ${Formatters.date(target)}.',
      subtitle: 'Ten-minute daily sessions, with a two-minute check-in at days 30, 60 and 90.',
      footer: HaldenButton(label: 'Review my summary', onPressed: ref.read(onboardingDraftProvider.notifier).next),
      children: [
        HeroCard(
          padding: const EdgeInsets.fromLTRB(Insets.md, Insets.md, Insets.md, Insets.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PROGRESSIVE MILESTONES', style: context.text.labelSmall!.copyWith(color: c.onHeroMuted)),
              const Center(child: HaldenLottie(HaldenAnimation.ninetyDayCurve, size: 220, onDarkSurface: true)),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Milestone(day: 'Day 1', caption: 'Baseline'),
                  _Milestone(day: 'Day 30', caption: 'Check-in 1'),
                  _Milestone(day: 'Day 60', caption: 'Check-in 2'),
                  _Milestone(day: 'Day 90', caption: 'Full review'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Milestone extends StatelessWidget {
  const _Milestone({required this.day, required this.caption});

  final String day;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Text(day, style: context.text.labelLarge!.copyWith(color: BrandColors.offWhite)),
        const SizedBox(height: 2),
        Text(caption, style: context.text.bodySmall!.copyWith(color: c.onHeroMuted, fontSize: 11)),
      ],
    );
  }
}
