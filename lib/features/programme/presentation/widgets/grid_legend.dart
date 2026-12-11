import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Shape key for the day grid.
class GridLegend extends StatelessWidget {
  const GridLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: Insets.md,
      runSpacing: Insets.xs,
      children: [
        _Key(
          label: 'Done',
          mark: DecoratedBox(
            decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
            child: Icon(LucideIcons.check, size: 11, color: c.onBrand),
          ),
        ),
        _Key(
          label: 'Today',
          mark: DecoratedBox(
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: c.brand, width: 1.6),
            ),
          ),
        ),
        _Key(
          label: 'Missed',
          mark: DecoratedBox(
            decoration: BoxDecoration(color: c.surfaceMuted, shape: BoxShape.circle),
            child: Icon(LucideIcons.minus, size: 11, color: c.textSecondary),
          ),
        ),
        _Key(
          label: 'Check-in',
          mark: Transform.rotate(
            angle: 0.785398,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.accentSoft,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: c.brand, width: 1.4),
              ),
            ),
          ),
          inset: 2,
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.mark, this.inset = 0});

  final String label;
  final Widget mark;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 16,
          child: Padding(padding: EdgeInsets.all(inset), child: mark),
        ),
        const SizedBox(width: 6),
        Text(label, style: context.text.labelMedium!.copyWith(color: context.colors.textSecondary)),
      ],
    );
  }
}
