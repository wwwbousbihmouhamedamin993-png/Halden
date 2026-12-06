import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/app/app.dart';
import 'package:halden/core/storage/preferences.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show LiquidGlassWidgets;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final (prefs, _) = await (SharedPreferences.getInstance(), LiquidGlassWidgets.initialize()).wait;

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: LiquidGlassWidgets.wrap(brightnessResolver: Theme.maybeBrightnessOf, child: const HaldenApp()),
    ),
  );
}
