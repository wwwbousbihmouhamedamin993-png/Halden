import 'package:halden/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

extension ThemeContext on BuildContext {
  HaldenColors get colors => Theme.of(this).extension<HaldenColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// iOS gets native-feeling Liquid Glass chrome; Android gets Material 3.
  bool get useGlass => switch (Theme.of(this).platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };
}

/// Tabular figures for timers, counters and prices.
const tabularFigures = [FontFeature.tabularFigures()];
