import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Plain-language explanation of how Halden keeps things private.
class PrivacyPromises extends StatelessWidget {
  const PrivacyPromises({super.key});

  static const _items = [
    (
      LucideIcons.smartphone,
      'Stays on your device',
      'Your progress, check-ins and profile are stored on this phone only.',
    ),
    (LucideIcons.bellRing, 'Discreet by design', 'Reminders say “Your 10 minutes are ready.” and nothing more.'),
    (
      LucideIcons.layers,
      'Nothing in the switcher',
      'With the shield on, recent apps shows a plain forest screen instead of your session.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SettingsInset(
      child: HaldenCard(
        child: Column(
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              if (i > 0) const SizedBox(height: Insets.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_items[i].$1, size: 20, color: c.brand),
                  const SizedBox(width: Insets.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_items[i].$2, style: context.text.titleSmall),
                        const SizedBox(height: 2),
                        Text(_items[i].$3, style: context.text.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
