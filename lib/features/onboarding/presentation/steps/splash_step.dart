import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Forest splash: the steady flame breathes, then the flow moves on by itself.
class SplashStep extends StatefulWidget {
  const SplashStep({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  State<SplashStep> createState() => _SplashStepState();
}

class _SplashStepState extends State<SplashStep> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2600), widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HaldenLottie(HaldenAnimation.splashFlame, size: 220, onDarkSurface: true),
          const SizedBox(height: 12),
          Text(
            'Strength that holds.',
            style: context.text.titleMedium!.copyWith(color: BrandColors.offWhite.withValues(alpha: 0.82)),
          ).animate().fadeIn(delay: 700.ms, duration: Motion.expressive, curve: Motion.easeOut),
        ],
      ),
    );
  }
}
