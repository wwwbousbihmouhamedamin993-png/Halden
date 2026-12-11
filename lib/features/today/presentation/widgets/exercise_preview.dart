import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/training/domain/session_planner.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Today's exercises at a glance, in session order.
class ExercisePreview extends StatelessWidget {
  const ExercisePreview({required this.plan, required this.done, super.key});

  final SessionPlan plan;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          "In today's session",
          trailing: Text(
            '${plan.estimatedMinutes} min',
            style: context.text.labelMedium!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
          ),
        ),
        const SizedBox(height: Insets.sm),
        HaldenCard(
          padding: const EdgeInsets.symmetric(vertical: Insets.xs),
          child: Column(
            children: [
              for (var i = 0; i < plan.exercises.length; i++) ...[
                _Row(exercise: plan.exercises[i], plan: plan, done: done),
                if (i < plan.exercises.length - 1)
                  Divider(height: 1, indent: 80, endIndent: Insets.md, color: c.border),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.exercise, required this.plan, required this.done});

  final Exercise exercise;
  final SessionPlan plan;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(Radii.md)),
            child: HaldenLottie(exercise.posture.animation, size: 52),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: context.text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  '${exercise.category.label} · ${exercise.durationMinutes} min',
                  style: context.text.bodyMedium!.copyWith(fontFeatures: tabularFigures),
                ),
              ],
            ),
          ),
          if (done) Icon(LucideIcons.circleCheck, size: 20, color: c.brand),
        ],
      ),
    );
  }
}
