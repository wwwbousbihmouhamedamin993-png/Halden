import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The member's chosen priorities.
class FocusCard extends StatelessWidget {
  const FocusCard({required this.priorities, super.key});

  final List<String> priorities;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Your focus'),
          const SizedBox(height: Insets.sm),
          for (final p in priorities)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(LucideIcons.circleCheck, size: 18, color: c.brand),
                  const SizedBox(width: Insets.sm),
                  Expanded(child: Text(p, style: context.text.bodyLarge)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
