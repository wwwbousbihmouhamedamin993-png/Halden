import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/core/widgets/video_placeholder.dart';
import 'package:halden/features/exercises/data/exercise_catalog.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/library/application/favourites_controller.dart';
import 'package:halden/features/library/presentation/widgets/cue_list.dart';
import 'package:halden/features/library/presentation/widgets/prescription_card.dart';
import 'package:halden/features/profile/application/profile_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One movement: technique video, cues, prescription and ways to practise it.
class ExerciseDetailPage extends ConsumerStatefulWidget {
  const ExerciseDetailPage({required this.exerciseId, super.key});

  final String exerciseId;

  @override
  ConsumerState<ExerciseDetailPage> createState() => _ExerciseDetailPageState();
}

class _ExerciseDetailPageState extends ConsumerState<ExerciseDetailPage> {
  late ExerciseLevel _level = ref.read(profileControllerProvider).startingLevel;
  ExerciseLength _length = ExerciseLength.full;

  void _practise(Exercise e, {required bool followAlong}) {
    unawaited(context.push<void>(Routes.practice(e.id, level: _level, length: _length, followAlong: followAlong)));
  }

  @override
  Widget build(BuildContext context) {
    final exercise = ref.watch(exerciseRepositoryProvider).byId(widget.exerciseId);
    if (exercise == null) {
      return DetailPage(
        title: 'Movement',
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: Insets.page,
              child: Text('This movement is no longer available.', style: context.text.bodyLarge),
            ),
          ),
        ],
      );
    }
    final saved = ref.watch(favouritesControllerProvider.select((s) => s.contains(exercise.id)));

    return DetailPage(
      title: exercise.name,
      largeTitle: false,
      actions: [
        AdaptiveIconButton(
          icon: LucideIcons.heart,
          tooltip: saved ? 'Remove from saved' : 'Save exercise',
          iconColor: saved ? context.colors.accent : null,
          onPressed: () {
            Haptics.toggle();
            ref.read(favouritesControllerProvider.notifier).toggle(exercise.id);
          },
        ),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xs, Insets.gutter, 0),
          sliver: SliverList.list(
            children: [
              VideoPlaceholder(label: 'Technique video · ${Formatters.seconds(exercise.videoSeconds)}'),
              const SizedBox(height: Insets.lg),
              Text(exercise.name, style: context.text.headlineMedium),
              const SizedBox(height: Insets.xs),
              Row(
                children: [
                  Pill(label: exercise.category.label),
                  const SizedBox(width: Insets.xs),
                  Text(
                    '${exercise.durationMinutes} min',
                    style: context.text.bodyMedium!.copyWith(fontFeatures: tabularFigures),
                  ),
                ],
              ),
              const SizedBox(height: Insets.md),
              Text(exercise.description, style: context.text.bodyLarge!.copyWith(height: 1.5)),
              const SizedBox(height: Insets.xl),
              const SectionHeader('Key cues'),
              const SizedBox(height: Insets.sm),
              CueList(cues: exercise.keyCues),
              const SizedBox(height: Insets.xl),
              const SectionHeader('Your practice'),
              const SizedBox(height: Insets.sm),
              AdaptiveSegmented(
                labels: [for (final l in ExerciseLevel.values) l.label],
                selectedIndex: _level.index,
                onChanged: (i) => setState(() => _level = ExerciseLevel.values[i]),
              ),
              const SizedBox(height: Insets.sm),
              AdaptiveSegmented(
                labels: const ['Short', 'Full'],
                selectedIndex: _length.index,
                onChanged: (i) => setState(() => _length = ExerciseLength.values[i]),
              ),
              const SizedBox(height: Insets.sm),
              PrescriptionCard(exercise: exercise, level: _level, length: _length),
              const SizedBox(height: Insets.lg),
              HaldenButton(
                label: 'Train along',
                icon: LucideIcons.play,
                onPressed: () => _practise(exercise, followAlong: true),
              ),
              const SizedBox(height: Insets.xs),
              HaldenButton.secondary(
                label: 'Guided',
                icon: LucideIcons.timer,
                onPressed: () => _practise(exercise, followAlong: false),
              ),
              const SizedBox(height: Insets.md),
              Text(
                'Library practice counts towards your weekly consistency, not your 90-day programme.',
                style: context.text.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
