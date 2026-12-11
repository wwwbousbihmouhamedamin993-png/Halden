import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:material_ui/material_ui.dart';

/// Forest tile with the exercise's posture illustration, standing in for a
/// video thumbnail.
class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail({required this.exercise, this.overlay, this.aspectRatio = 1.25, super.key});

  final Exercise exercise;
  final Widget? overlay;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [BrandColors.forestRaised, BrandColors.forestDeep],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: LayoutBuilder(
              builder: (context, c) => Center(
                child: HaldenLottie(exercise.posture.animation, size: c.biggest.shortestSide, onDarkSurface: true),
              ),
            ),
          ),
          ?overlay,
        ],
      ),
    );
  }
}
