import 'dart:math' as math;

import 'package:halden/core/theme/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Animated circular progress ring with rounded caps. Progress changes are
/// tweened with the brand ease-out (instant under Reduced Motion).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    required this.progress,
    required this.color,
    required this.trackColor,
    this.size = 72,
    this.strokeWidth = 7,
    this.child,
    this.duration = Motion.standard,
    super.key,
  });

  /// 0..1
  final double progress;
  final Color color;
  final Color trackColor;
  final double size;
  final double strokeWidth;
  final Widget? child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress.clamp(0, 1)),
        duration: reduced ? Duration.zero : duration,
        curve: Motion.easeOut,
        builder: (context, value, child) =>
            CustomPaint(painter: _RingPainter(value, color, trackColor, strokeWidth), child: child),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress, this.color, this.track, this.stroke);

  final double progress;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(inset, 0, math.pi * 2, false, base..color = track);
    if (progress <= 0) return;
    canvas.drawArc(inset, -math.pi / 2, math.pi * 2 * progress, false, base..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}
