import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// Baseline vs latest score, as two stacked bars with the change called out.
class ScoreCompareRow extends StatelessWidget {
  const ScoreCompareRow({required this.label, required this.start, required this.end, super.key});

  final String label;
  final int start;
  final int end;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final delta = end - start;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.text.titleMedium)),
            Text(
              delta > 0 ? '+$delta' : (delta == 0 ? 'Steady' : '$delta'),
              style: context.text.titleMedium!.copyWith(color: c.brand, fontFeatures: tabularFigures),
            ),
          ],
        ),
        const SizedBox(height: Insets.sm),
        _Bar(caption: 'Day 1', value: start, color: c.textSecondary.withValues(alpha: 0.45)),
        const SizedBox(height: Insets.xs),
        _Bar(caption: 'Now', value: end, color: c.brand),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.caption, required this.value, required this.color});

  final String caption;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = Motion.reduced(context);
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(caption, style: context.text.labelMedium!.copyWith(color: c.textSecondary)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.pill),
            child: SizedBox(
              height: 12,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: value / 100),
                duration: reduced ? Duration.zero : Motion.expressive,
                curve: Motion.easeOut,
                builder: (_, v, _) => Stack(
                  children: [
                    Positioned.fill(child: ColoredBox(color: c.surfaceMuted)),
                    FractionallySizedBox(
                      widthFactor: v,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Radii.pill)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.end,
            style: context.text.titleSmall!.copyWith(fontFeatures: tabularFigures),
          ),
        ),
      ],
    );
  }
}
