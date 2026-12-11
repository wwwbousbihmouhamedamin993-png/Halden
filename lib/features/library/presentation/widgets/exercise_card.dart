import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/library/presentation/widgets/exercise_thumbnail.dart';
import 'package:halden/features/library/presentation/widgets/favourite_button.dart';
import 'package:material_ui/material_ui.dart';

/// Grid card: posture thumbnail with heart, then name and "Category · N min".
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    required this.exercise,
    required this.saved,
    required this.onTap,
    required this.onToggleSaved,
    super.key,
  });

  final Exercise exercise;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: '${exercise.name}, ${exercise.category.label}, ${exercise.durationMinutes} minutes',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: Radii.card,
          border: Border.all(color: c.border),
        ),
        child: ClipRRect(
          borderRadius: Radii.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExerciseThumbnail(
                exercise: exercise,
                overlay: Positioned(
                  top: 2,
                  right: 2,
                  child: FavouriteButton(saved: saved, onToggle: onToggleSaved),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.sm + 2, Insets.sm, Insets.sm + 2, Insets.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall!.copyWith(fontSize: 14.5, height: 1.2),
                      ),
                      const Spacer(),
                      Text(
                        '${exercise.category.label} · ${exercise.durationMinutes} min',
                        style: context.text.bodySmall!.copyWith(fontFeatures: tabularFigures),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
