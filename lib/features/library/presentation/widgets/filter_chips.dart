import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/features/library/application/library_filter.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontally scrolling filter pills.
class FilterChips extends StatelessWidget {
  const FilterChips({required this.selected, required this.onSelected, super.key});

  final LibraryFilter selected;
  final ValueChanged<LibraryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: Insets.page,
        itemCount: LibraryFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: Insets.xs),
        itemBuilder: (context, i) {
          final filter = LibraryFilter.values[i];
          final isSelected = filter == selected;
          return Semantics(
            selected: isSelected,
            child: Pressable(
              haptic: false,
              onTap: () {
                if (isSelected) return;
                Haptics.toggle();
                onSelected(filter);
              },
              child: AnimatedContainer(
                duration: Motion.fast,
                curve: Motion.easeOut,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: Insets.md),
                decoration: BoxDecoration(
                  color: isSelected ? c.brand : c.surface,
                  borderRadius: BorderRadius.circular(Radii.pill),
                  border: Border.all(color: isSelected ? c.brand : c.border),
                ),
                child: Text(
                  filter.label,
                  style: context.text.labelLarge!.copyWith(color: isSelected ? c.onBrand : c.textPrimary),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
