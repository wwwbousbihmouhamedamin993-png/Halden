import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:material_ui/material_ui.dart';

/// Sets, reps, hold and total time for the chosen level and length.
class PrescriptionCard extends StatelessWidget {
  const PrescriptionCard({required this.exercise, required this.level, required this.length, super.key});

  final Exercise exercise;
  final ExerciseLevel level;
  final ExerciseLength length;

  @override
  Widget build(BuildContext context) {
    final p = exercise.prescription(level: level, length: length);
    final release = exercise.category == ExerciseCategory.release;
    final minutes = (p.totalSeconds / 60).ceil();
    return HaldenCard(
      padding: const EdgeInsets.symmetric(vertical: Insets.md, horizontal: Insets.sm),
      child: Row(
        children: [
          _Stat(value: '${p.sets}', label: p.sets == 1 ? 'set' : 'sets'),
          _Stat(value: '${p.reps}', label: release ? 'cycles' : 'reps'),
          _Stat(value: '${p.holdSeconds}s', label: release ? 'release' : 'hold'),
          _Stat(value: '~$minutes', label: 'min'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: context.text.titleLarge!.copyWith(fontFeatures: tabularFigures)),
          const SizedBox(height: 2),
          Text(label, style: context.text.bodySmall),
        ],
      ),
    );
  }
}
