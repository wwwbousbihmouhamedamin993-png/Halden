// The Cupertino bridge is intentionally used until liquid_glass_widgets
// migrates to package:cupertino_ui (see ARCHITECTURE.md).
// ignore_for_file: deprecated_member_use

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoUiCompatibilityBridge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/app/router/app_router.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_theme.dart';
import 'package:halden/features/privacy/presentation/privacy_guard.dart';
import 'package:halden/features/reminders/application/reminder_sync.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:material_ui/material_ui.dart';

class HaldenApp extends ConsumerWidget {
  const HaldenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(settingsControllerProvider.select((s) => s.themeMode));
    Haptics.enabled = ref.watch(settingsControllerProvider.select((s) => s.hapticCues));
    // Keeps the scheduled daily reminder in sync with settings.
    ref.watch(reminderSyncProvider);

    return MaterialApp.router(
      title: 'Halden',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        // liquid_glass_widgets still reads the legacy `flutter/cupertino`
        // theme; the bridge maps our Material-derived Cupertino theme into it
        // so glass controls pick up the brand colours.
        return CupertinoUiCompatibilityBridge(child: PrivacyGuard(child: child!));
      },
    );
  }
}
