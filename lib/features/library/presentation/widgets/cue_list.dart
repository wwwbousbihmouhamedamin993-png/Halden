import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// Numbered technique cues in one card.
class CueList extends StatelessWidget {
  const CueList({required this.cues, super.key});

  final List<String> cues;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      child: Column(
        children: [
          for (var i = 0; i < cues.length; i++) ...[
            if (i > 0) const SizedBox(height: Insets.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
                  child: Text(
                    '${i + 1}',
                    style: context.text.labelMedium!.copyWith(color: c.brand, fontFeatures: tabularFigures),
                  ),
                ),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(cues[i], style: context.text.bodyLarge!.copyWith(height: 1.4)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
