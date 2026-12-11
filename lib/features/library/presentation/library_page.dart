import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/features/library/application/favourites_controller.dart';
import 'package:halden/features/library/application/library_filter.dart';
import 'package:halden/features/library/presentation/widgets/exercise_card.dart';
import 'package:halden/features/library/presentation/widgets/filter_chips.dart';
import 'package:material_ui/material_ui.dart';

/// Browse every movement, filter by focus, or jump to saved ones.
class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(libraryFilterProvider);
    final exercises = ref.watch(visibleExercisesProvider);
    final favourites = ref.watch(favouritesControllerProvider);
    final total = ref.watch(visibleExercisesProvider.select((e) => e.length));

    return TabPage(
      title: 'Library',
      eyebrow: filter == LibraryFilter.saved ? '$total saved' : '$total movements',
      slivers: [
        SliverToBoxAdapter(
          child: FilterChips(selected: filter, onSelected: ref.read(libraryFilterProvider.notifier).select),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Insets.md)),
        if (exercises.isEmpty)
          SliverToBoxAdapter(
            child: _EmptySaved(onBrowse: () => ref.read(libraryFilterProvider.notifier).select(LibraryFilter.all)),
          )
        else
          SliverPadding(
            padding: Insets.page,
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: Insets.sm,
                crossAxisSpacing: Insets.sm,
                mainAxisExtent: 218,
              ),
              itemCount: exercises.length,
              itemBuilder: (context, i) {
                final e = exercises[i];
                final card = ExerciseCard(
                  key: ValueKey(e.id),
                  exercise: e,
                  saved: favourites.contains(e.id),
                  onTap: () => context.push(Routes.exercise(e.id)),
                  onToggleSaved: () => ref.read(favouritesControllerProvider.notifier).toggle(e.id),
                );
                if (Motion.reduced(context)) return card;
                return card
                    .animate(key: ValueKey('${filter.name}-${e.id}'), delay: Motion.staggerAt(i))
                    .fadeIn(duration: Motion.standard, curve: Motion.easeOut)
                    .moveY(begin: 8, end: 0, duration: Motion.standard, curve: Motion.easeOut);
              },
            ),
          ),
      ],
    );
  }
}

class _EmptySaved extends StatelessWidget {
  const _EmptySaved({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.xl, Insets.xl, 0),
      child: Column(
        children: [
          const HaldenLottie(HaldenAnimation.emptyState, size: 168),
          const SizedBox(height: Insets.md),
          Text('Nothing saved yet', style: context.text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: Insets.xs),
          Text(
            'Tap the heart on any movement to keep it here.',
            style: context.text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Insets.lg),
          HaldenButton.secondary(label: 'Browse all movements', expand: false, onPressed: onBrowse),
        ],
      ),
    );
  }
}
