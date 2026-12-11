import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// Day, sessions, minutes and streak in one quiet row.
class ProfileStats extends StatelessWidget {
  const ProfileStats({
    required this.day,
    required this.sessions,
    required this.minutes,
    required this.streak,
    super.key,
  });

  final int day;
  final int sessions;
  final int minutes;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = [('Day', '$day'), ('Sessions', '$sessions'), ('Minutes', '$minutes'), ('Streak', '${streak}d')];
    return HaldenCard(
      padding: const EdgeInsets.symmetric(vertical: Insets.md),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) VerticalDivider(width: 1, thickness: 1, color: c.border),
              Expanded(
                child: Semantics(
                  label: '${items[i].$1} ${items[i].$2}',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(
                        items[i].$2,
                        style: context.text.titleLarge!.copyWith(fontSize: 22, fontFeatures: tabularFigures),
                      ),
                      const SizedBox(height: 2),
                      Text(items[i].$1, style: context.text.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
