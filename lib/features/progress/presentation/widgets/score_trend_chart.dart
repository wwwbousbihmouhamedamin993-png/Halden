import 'dart:ui' as ui;

import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/features/progress/domain/progress_insights.dart';
import 'package:material_ui/material_ui.dart';

/// Control (solid) and Strength (dashed) over check-ins. Day 0 is the
/// onboarding baseline. Lines draw in once; markers differ by shape too.
class ScoreTrendChart extends StatelessWidget {
  const ScoreTrendChart({required this.control, required this.strength, this.height = 190, super.key});

  final List<ScorePoint> control;
  final List<ScorePoint> strength;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = Motion.reduced(context);
    final dark = context.isDark;
    final style = _ChartStyle(
      grid: c.border,
      label: c.textSecondary,
      controlColor: dark ? c.accent : c.brand,
      strengthColor: dark ? BrandColors.mint.withValues(alpha: 0.55) : BrandColors.mint,
      surface: c.surface,
      labelStyle: context.text.labelSmall!.copyWith(
        color: c.textSecondary,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
        fontFeatures: tabularFigures,
      ),
    );
    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduced ? 1 : 0, end: 1),
        duration: reduced ? Duration.zero : Motion.expressive + const Duration(milliseconds: 300),
        curve: Motion.easeOut,
        builder: (_, t, _) => CustomPaint(painter: _TrendPainter(control, strength, style, t)),
      ),
    );
  }
}

class _ChartStyle {
  const _ChartStyle({
    required this.grid,
    required this.label,
    required this.controlColor,
    required this.strengthColor,
    required this.surface,
    required this.labelStyle,
  });

  final Color grid;
  final Color label;
  final Color controlColor;
  final Color strengthColor;
  final Color surface;
  final TextStyle labelStyle;
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.control, this.strength, this.style, this.t);

  final List<ScorePoint> control;
  final List<ScorePoint> strength;
  final _ChartStyle style;
  final double t;

  static const _left = 30.0;
  static const _bottom = 26.0;
  static const _pad = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(_left, 8, size.width - _pad, size.height - _bottom);
    final maxDay = [...control, ...strength].fold<int>(30, (m, p) => p.day > m ? p.day : m);
    double x(int day) => plot.left + (maxDay == 0 ? 0 : day / maxDay) * plot.width;
    double y(int v) => plot.bottom - (v.clamp(0, 100) / 100) * plot.height;

    final grid = Paint()
      ..color = style.grid
      ..strokeWidth = 1;
    for (final v in const [0, 50, 100]) {
      canvas.drawLine(Offset(plot.left, y(v)), Offset(plot.right, y(v)), grid);
      _text(canvas, '$v', Offset(0, y(v) - 7), width: _left - 8, align: TextAlign.right);
    }

    final days = {0, ...control.map((p) => p.day), ...strength.map((p) => p.day)}.toList()..sort();
    for (final d in days) {
      _text(
        canvas,
        d == 0 ? 'Start' : 'Day $d',
        Offset(x(d) - 24, plot.bottom + 6),
        width: 48,
        align: TextAlign.center,
      );
    }

    _series(canvas, strength, style.strengthColor, x, y, dashed: true, square: true);
    _series(canvas, control, style.controlColor, x, y, dashed: false, square: false);
  }

  void _series(
    Canvas canvas,
    List<ScorePoint> pts,
    Color color,
    double Function(int) x,
    double Function(int) y, {
    required bool dashed,
    required bool square,
  }) {
    if (pts.isEmpty) return;
    final offsets = [for (final p in pts) Offset(x(p.day), y(p.value))];
    final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 1; i < offsets.length; i++) {
      final a = offsets[i - 1];
      final b = offsets[i];
      final mx = (a.dx + b.dx) / 2;
      path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      final end = metric.length * t;
      if (!dashed) {
        canvas.drawPath(metric.extractPath(0, end), line);
        continue;
      }
      for (var d = 0.0; d < end; d += 11) {
        canvas.drawPath(metric.extractPath(d, (d + 6).clamp(0, end)), line);
      }
    }
    final fill = Paint()..color = style.surface;
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (var i = 0; i < offsets.length; i++) {
      final reveal = ((t * (offsets.length - 1)) - (i - 0.4)).clamp(0.0, 1.0);
      if (reveal <= 0 && i > 0) continue;
      final o = offsets[i];
      final last = i == offsets.length - 1;
      final r = (last ? 6.0 : 4.5) * (i == 0 ? 1 : reveal);
      if (square) {
        final rr = RRect.fromRectAndRadius(
          Rect.fromCenter(center: o, width: r * 2, height: r * 2),
          const Radius.circular(3),
        );
        canvas
          ..drawRRect(rr, last ? (Paint()..color = color) : fill)
          ..drawRRect(rr, ring);
      } else {
        canvas
          ..drawCircle(o, r, last ? (Paint()..color = color) : fill)
          ..drawCircle(o, r, ring);
      }
    }
  }

  void _text(Canvas canvas, String s, Offset at, {required double width, required TextAlign align}) {
    final tp = ui.ParagraphBuilder(ui.ParagraphStyle(textAlign: align, maxLines: 1))
      ..pushStyle(
        ui.TextStyle(
          color: style.label,
          fontSize: style.labelStyle.fontSize,
          fontWeight: FontWeight.w600,
          fontFamily: style.labelStyle.fontFamily,
          fontFeatures: const [ui.FontFeature.tabularFigures()],
        ),
      )
      ..addText(s);
    final p = tp.build()..layout(ui.ParagraphConstraints(width: width));
    canvas.drawParagraph(p, at);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.t != t || old.control != control || old.strength != strength || old.style.controlColor != style.controlColor;
}
