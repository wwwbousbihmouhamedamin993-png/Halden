import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/widgets/adaptive/adaptive_controls.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:material_ui/material_ui.dart';

/// Theme picker: System / Light / Dark.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  static const _modes = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];
  static const _labels = ['System', 'Light', 'Dark'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsControllerProvider.select((s) => s.themeMode));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsHeader('Appearance'),
        SettingsInset(
          child: HaldenCard(
            padding: const EdgeInsets.all(Insets.sm),
            child: AdaptiveSegmented(
              labels: _labels,
              selectedIndex: _modes.indexOf(mode),
              onChanged: (i) => ref.read(settingsControllerProvider.notifier).setThemeMode(_modes[i]),
            ),
          ),
        ),
      ],
    );
  }
}
