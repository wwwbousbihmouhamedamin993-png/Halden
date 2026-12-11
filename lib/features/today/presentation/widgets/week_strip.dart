import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Monday-first week. Trained = filled check, today = ring, otherwise a
/// quiet dot, so state never relies on colour alone.
class WeekStrip extends StatelessWidget {
  const WeekStrip({required this.activity, required this.todayIndex, required this.streak, super.key});

  final List<bool> activity;
  final int todayIndex;
  final int streak;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final trained = activity.where((d) => d).length;
    return HaldenCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            'This week',
            trailing: streak > 0
                ? Pill(
                    label: '$streak day${streak == 1 ? '' : 's'} streak',
                    icon: LucideIcons.flame,
                    foreground: c.textPrimary,
                  )
                : Text(
                    '$trained of 7',
                    style: context.text.labelMedium!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
                  ),
          ),
          const SizedBox(height: Insets.md),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _Day(
                    letter: _letters[i],
                    semantics:
                        '${_names[i]}, ${activity[i]
                            ? 'trained'
                            : i == todayIndex
                            ? 'today'
                            : 'rest'}',
                    done: activity[i],
                    today: i == todayIndex,
                    future: i > todayIndex,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.letter,
    required this.semantics,
    required this.done,
    required this.today,
    required this.future,
  });

  final String letter;
  final String semantics;
  final bool done;
  final bool today;
  final bool future;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Widget marker;
    if (done) {
      marker = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
        child: Icon(LucideIcons.check, size: 16, color: c.onBrand),
      );
    } else if (today) {
      marker = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.brand, width: 2),
        ),
        child: Center(
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
          ),
        ),
      );
    } else {
      marker = SizedBox(
        width: 32,
        height: 32,
        child: Center(
          child: Container(
            width: future ? 6 : 10,
            height: 6,
            decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(Radii.pill)),
          ),
        ),
      );
    }
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            letter,
            style: context.text.labelMedium!.copyWith(
              color: today ? c.textPrimary : c.textSecondary,
              fontWeight: today ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: Insets.xs),
          marker,
        ],
      ),
    );
  }
}
