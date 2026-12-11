import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/progress/domain/progress_insights.dart';
import 'package:halden/features/progress/presentation/widgets/score_trend_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Current Control and Strength with change since the baseline, and the
/// trend over check-ins.
class ScoreSummaryCard extends StatelessWidget {
  const ScoreSummaryCard({required this.insights, super.key});

  final ProgressInsights insights;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      padding: const EdgeInsets.all(Insets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Your scores'),
          const SizedBox(height: Insets.md),
          Row(
            children: [
              Expanded(
                child: _Score(
                  label: 'Control',
                  value: insights.latestControl,
                  delta: insights.controlDelta,
                  marker: _Marker.line,
                ),
              ),
              Expanded(
                child: _Score(
                  label: 'Strength',
                  value: insights.latestStrength,
                  delta: insights.strengthDelta,
                  marker: _Marker.dashed,
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          ScoreTrendChart(control: insights.controlSeries, strength: insights.strengthSeries),
          if (insights.controlSeries.length < 2) ...[
            const SizedBox(height: Insets.sm),
            Text(
              'Your first check-in on Day 30 adds the next point.',
              style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

enum _Marker { line, dashed }

class _Score extends StatelessWidget {
  const _Score({required this.label, required this.value, required this.delta, required this.marker});

  final String label;
  final int? value;
  final int? delta;
  final _Marker marker;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = context.isDark ? c.accent : c.brand;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 18,
              height: 4,
              child: marker == _Marker.line
                  ? DecoratedBox(
                      decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2)),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 2; i++)
                          Container(
                            width: 7,
                            decoration: BoxDecoration(
                              color: context.isDark ? c.accent.withValues(alpha: 0.55) : c.accent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(width: Insets.xs),
            Text(label, style: context.text.bodyMedium!.copyWith(color: c.textSecondary)),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value == null ? '–' : '$value',
              style: context.text.headlineLarge!.copyWith(fontSize: 36, fontFeatures: tabularFigures),
            ),
            if (delta != null) ...[
              const SizedBox(width: Insets.xs),
              Text(
                delta! > 0 ? '+$delta' : (delta == 0 ? 'steady' : '$delta'),
                style: context.text.labelLarge!.copyWith(color: accent, fontFeatures: tabularFigures),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
