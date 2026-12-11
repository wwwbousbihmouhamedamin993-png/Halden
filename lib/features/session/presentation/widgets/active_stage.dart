import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/core/widgets/progress_ring.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/session/application/session_controller.dart';
import 'package:halden/features/session/domain/session_request.dart';
import 'package:halden/features/session/domain/session_timeline.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Guided timer: hold / relax / rest phases with live cues and counters.
class ActiveStage extends ConsumerWidget {
  const ActiveStage({required this.request, super.key});

  final SessionRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = sessionControllerProvider(request);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final position = state.position;
    if (position == null) return const SizedBox.shrink();

    final exercise = state.exercise;
    final prescription = state.timeline.prescription;
    final step = position.step;
    final next = state.nextExercise;
    final multi = state.exercises.length > 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final ring = (constraints.maxHeight * 0.4).clamp(180.0, 270.0);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.gutter),
          child: Column(
            children: [
              _Header(
                exercise: exercise,
                label: exercise.prescriptionLabel(level: state.level, length: state.length),
              ),
              const Spacer(),
              _TimerRing(position: position, exercise: exercise, size: ring, paused: state.paused),
              const SizedBox(height: Insets.lg),
              _CueText(text: _cue(exercise, step.phase)),
              const SizedBox(height: Insets.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Counter(label: 'Set', value: step.set, total: prescription.sets),
                  const SizedBox(width: Insets.sm),
                  _Counter(
                    label: exercise.category == ExerciseCategory.release ? 'Cycle' : 'Rep',
                    value: step.rep,
                    total: prescription.reps,
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AdaptiveIconButton(
                    icon: LucideIcons.skipBack,
                    tooltip: 'Previous exercise',
                    onDarkSurface: true,
                    size: 56,
                    onPressed: () {
                      Haptics.step();
                      controller.previous();
                    },
                  ),
                  const SizedBox(width: Insets.xl),
                  _PauseButton(
                    paused: state.paused,
                    onTap: () {
                      Haptics.toggle();
                      controller.togglePause();
                    },
                  ),
                  const SizedBox(width: Insets.xl),
                  AdaptiveIconButton(
                    icon: LucideIcons.skipForward,
                    tooltip: multi && !state.isLast ? 'Next exercise' : 'Finish',
                    onDarkSurface: true,
                    size: 56,
                    onPressed: () {
                      Haptics.step();
                      controller.next();
                    },
                  ),
                ],
              ),
              const SizedBox(height: Insets.md),
              Text(
                next != null ? 'Next: ${next.name}' : 'Final exercise in this session',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: Insets.lg),
            ],
          ),
        );
      },
    );
  }

  static String _cue(Exercise e, TimerPhase phase) => switch (phase) {
    TimerPhase.hold => e.holdCue,
    TimerPhase.relax => e.relaxCue,
    TimerPhase.rest => 'Pause and let the hips and lower body soften completely.',
  };
}

class _Header extends StatelessWidget {
  const _Header({required this.exercise, required this.label});

  final Exercise exercise;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        HaldenLottie(exercise.posture.animation, size: 72, onDarkSurface: true),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge!.copyWith(color: BrandColors.offWhite),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                style: context.text.bodyMedium!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.64)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimerRing extends StatelessWidget {
  const _TimerRing({required this.position, required this.exercise, required this.size, required this.paused});

  final TimerPosition position;
  final Exercise exercise;
  final double size;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final phase = position.phase;
    final color = switch (phase) {
      TimerPhase.hold => BrandColors.mint,
      TimerPhase.relax => BrandColors.offWhite,
      TimerPhase.rest => const Color(0xFF93AAA3),
    };
    final label = paused ? 'Paused' : _label(exercise.category, phase);
    final fraction = position.remaining / position.step.seconds;
    return Semantics(
      liveRegion: true,
      label: '$label, ${position.remaining} seconds',
      child: ExcludeSemantics(
        child: ProgressRing(
          progress: fraction,
          size: size,
          strokeWidth: 10,
          duration: const Duration(milliseconds: 900),
          color: color,
          trackColor: BrandColors.offWhite.withValues(alpha: 0.1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: Motion.fast,
                child: Text(
                  label.toUpperCase(),
                  key: ValueKey(label),
                  style: context.text.labelSmall!.copyWith(color: color, letterSpacing: 1.2),
                ),
              ),
              Text(
                '${position.remaining}',
                style: TextStyle(
                  fontSize: size * 0.34,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  color: BrandColors.offWhite,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _label(ExerciseCategory category, TimerPhase phase) => switch (phase) {
    TimerPhase.hold => category == ExerciseCategory.release ? 'Settle in' : 'Engage and hold',
    TimerPhase.relax => 'Lower and relax',
    TimerPhase.rest => 'Rest between sets',
  };
}

class _CueText extends StatelessWidget {
  const _CueText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: AnimatedSwitcher(
        duration: Motion.standard,
        switchInCurve: Motion.easeOut,
        child: Text(
          text,
          key: ValueKey(text),
          textAlign: TextAlign.center,
          maxLines: 2,
          style: context.text.bodyLarge!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.86), height: 1.35),
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.value, required this.total});

  final String label;
  final int value;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: BrandColors.offWhite.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        '$label $value / $total',
        style: context.text.labelLarge!.copyWith(color: BrandColors.offWhite, fontFeatures: tabularFigures),
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  const _PauseButton({required this.paused, required this.onTap});

  final bool paused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: paused ? 'Resume' : 'Pause',
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: BrandColors.mint,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: BrandColors.mint.withValues(alpha: 0.3), blurRadius: 24)],
        ),
        child: Icon(paused ? LucideIcons.play : LucideIcons.pause, size: 30, color: BrandColors.forestDeep),
      ),
    );
  }
}
