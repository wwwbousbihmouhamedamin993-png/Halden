import 'package:flutter_animate/flutter_animate.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Staggered entrance: fade + 8 pt rise, fade only under Reduced Motion.
class Enter extends StatelessWidget {
  const Enter({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = Motion.staggerAt(index) + const Duration(milliseconds: 60);
    final animated = child.animate().fadeIn(delay: delay, duration: Motion.standard, curve: Motion.easeOut);
    if (Motion.reduced(context)) return animated;
    return animated.moveY(begin: 8, end: 0, delay: delay, duration: Motion.standard, curve: Motion.easeOut);
  }
}
