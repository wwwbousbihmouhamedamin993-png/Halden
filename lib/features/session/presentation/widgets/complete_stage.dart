import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/features/session/application/session_controller.dart';
import 'package:halden/features/session/domain/session_request.dart';
import 'package:material_ui/material_ui.dart';

/// Celebration, minutes and exercises done. The session is already logged
/// by the controller when this stage appears.
class CompleteStage extends ConsumerWidget {
  const CompleteStage({required this.request, required this.onDone, super.key});

  final SessionRequest request;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionControllerProvider(request));
    final practice = request is PracticeSessionRequest;
    final count = state.exercises.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xl, Insets.gutter, Insets.lg),
      child: Column(
        children: [
          const Spacer(),
          const HaldenLottie(HaldenAnimation.celebration, size: 220, repeat: false, onDarkSurface: true),
          const SizedBox(height: Insets.md),
          Text(
            practice ? 'Practice complete.' : 'Session complete.',
            textAlign: TextAlign.center,
            style: context.text.headlineMedium!.copyWith(color: BrandColors.offWhite),
          ).animate().fadeIn(duration: Motion.expressive, curve: Motion.easeOut, delay: 200.ms).moveY(begin: 8, end: 0),
          const SizedBox(height: Insets.xs),
          Text(
            practice
                ? 'Your weekly consistency and minutes trained have been updated.'
                : 'Steady daily repetitions are what build reliable control over 90 days.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.72)),
          ).animate().fadeIn(duration: Motion.expressive, curve: Motion.easeOut, delay: 320.ms),
          const SizedBox(height: Insets.xl),
          Row(
            children: [
              Expanded(
                child: _Stat(value: '${state.minutes}', label: state.minutes == 1 ? 'Minute' : 'Minutes'),
              ),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: _Stat(value: '$count', label: count == 1 ? 'Exercise done' : 'Exercises done'),
              ),
            ],
          ).animate().fadeIn(duration: Motion.expressive, curve: Motion.easeOut, delay: 440.ms).moveY(begin: 8, end: 0),
          const Spacer(),
          HaldenButton(
            label: practice ? 'Done' : 'Back to Today',
            variant: HaldenButtonVariant.accent,
            onPressed: onDone,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Insets.lg),
      decoration: BoxDecoration(
        color: BrandColors.offWhite.withValues(alpha: 0.08),
        borderRadius: Radii.card,
        border: Border.all(color: BrandColors.offWhite.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: context.text.headlineLarge!.copyWith(color: BrandColors.offWhite, fontFeatures: tabularFigures),
          ),
          const SizedBox(height: 2),
          Text(label, style: context.text.bodyMedium!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.64))),
        ],
      ),
    );
  }
}
