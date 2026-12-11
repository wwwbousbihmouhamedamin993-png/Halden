import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/progress/domain/progress_insights.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 2 x 2 tiles: sessions, minutes, streak, completion.
class StatsGrid extends StatelessWidget {
  const StatsGrid({required this.insights, super.key});

  final ProgressInsights insights;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _Tile(icon: LucideIcons.dumbbell, value: '${insights.totalSessions}', label: 'Sessions'),
      _Tile(icon: LucideIcons.timer, value: '${insights.totalMinutes}', label: 'Minutes trained'),
      _Tile(icon: LucideIcons.flame, value: '${insights.streak}', label: 'Day streak'),
      _Tile(icon: LucideIcons.circleCheck, value: '${insights.completionPercent}%', label: 'Days completed'),
    ];
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: tiles[0]),
            const SizedBox(width: Insets.sm + 2),
            Expanded(child: tiles[1]),
          ],
        ),
        const SizedBox(height: Insets.sm + 2),
        Row(
          children: [
            Expanded(child: tiles[2]),
            const SizedBox(width: Insets.sm + 2),
            Expanded(child: tiles[3]),
          ],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: HaldenCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
              child: Icon(icon, size: 16, color: c.brand),
            ),
            const SizedBox(height: Insets.md),
            Text(value, style: context.text.headlineMedium!.copyWith(fontFeatures: tabularFigures)),
            Text(label, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}
