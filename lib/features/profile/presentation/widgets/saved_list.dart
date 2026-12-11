import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Favourite exercises as compact rows.
class SavedList extends StatelessWidget {
  const SavedList({required this.exercises, super.key});

  final List<Exercise> exercises;

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Insets.md),
        child: Column(
          children: [
            const HaldenLottie(HaldenAnimation.emptyState, size: 120),
            Text(
              'Tap the heart on any movement in the Library to keep it here.',
              style: context.text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final e in exercises)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.xs),
            child: HaldenCard(
              onTap: () => context.push(Routes.exercise(e.id)),
              padding: const EdgeInsets.all(Insets.sm),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.md),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: BrandColors.forestDeep,
                      padding: const EdgeInsets.all(4),
                      child: HaldenLottie(e.posture.animation, size: 44, onDarkSurface: true),
                    ),
                  ),
                  const SizedBox(width: Insets.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.name, style: context.text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text('${e.category.label} · ${e.durationMinutes} min', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Icon(LucideIcons.chevronRight, size: 18, color: context.colors.textSecondary),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
