import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/core/widgets/video_placeholder.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/session/application/session_controller.dart';
import 'package:halden/features/session/domain/session_request.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Technique video (or an 8 second reminder for exercises seen before),
/// key cues and the start button.
class PreVideoStage extends ConsumerWidget {
  const PreVideoStage({required this.request, super.key});

  final SessionRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = sessionControllerProvider(request);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final exercise = state.exercise;
    final quick = state.quickReminder;
    final seconds = quick ? Exercise.reminderClipSeconds : exercise.videoSeconds;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.sm, Insets.gutter, Insets.md),
            children: [
              VideoPlaceholder(
                label: '${quick ? 'Quick reminder' : 'Technique video'} · ${Formatters.seconds(seconds)}',
                onPlay: Haptics.tap,
                borderRadius: BorderRadius.circular(Radii.xl),
              ),
              const SizedBox(height: Insets.lg),
              Eyebrow(exercise.category.label, color: BrandColors.mint),
              const SizedBox(height: Insets.xxs),
              Text(exercise.name, style: context.text.headlineMedium!.copyWith(color: BrandColors.offWhite)),
              const SizedBox(height: Insets.xs),
              Text(
                exercise.prescriptionLabel(level: state.level, length: state.length),
                style: context.text.bodyMedium!.copyWith(
                  color: BrandColors.offWhite.withValues(alpha: 0.7),
                  fontFeatures: tabularFigures,
                ),
              ),
              const SizedBox(height: Insets.lg),
              for (final cue in exercise.keyCues) _Cue(text: cue),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, 0, Insets.gutter, Insets.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HaldenButton(
                label: 'Start exercise',
                variant: HaldenButtonVariant.accent,
                icon: LucideIcons.play,
                onPressed: () {
                  Haptics.impact();
                  controller.begin();
                },
              ),
              SizedBox(
                height: 52,
                child: quick
                    ? HaldenButton.ghost(label: 'Watch full video', onPressed: controller.watchFullVideo)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Cue extends StatelessWidget {
  const _Cue({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(LucideIcons.circleCheck, size: 18, color: BrandColors.mint),
          ),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(text, style: context.text.bodyLarge!.copyWith(color: BrandColors.offWhite, height: 1.35)),
          ),
        ],
      ),
    );
  }
}
