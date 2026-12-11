import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/adaptive/settings_list.dart';
import 'package:halden/core/widgets/toast.dart';
import 'package:halden/features/privacy/application/privacy_controller.dart';
import 'package:halden/features/privacy/data/device_authenticator.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/settings/presentation/widgets/privacy_promises.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// App lock (device biometrics or passcode), app-switcher shield and
/// the privacy explanation.
class PrivacySettingsPage extends ConsumerWidget {
  const PrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsControllerProvider);
    // While loading, assume available so the switch doesn't flicker.
    final available = ref.watch(appLockAvailableProvider).value ?? true;
    final notifier = ref.read(settingsControllerProvider.notifier);
    return DetailPage(
      title: 'Privacy & security',
      slivers: [
        SettingsBody(
          children: [
            SettingsSection(
              footer: available
                  ? 'Asks for Face ID, fingerprint or your device passcode each time you open Halden.'
                  : 'Set up a passcode or biometrics in your device settings to use app lock.',
              children: [
                SettingsTile.toggle(
                  title: 'App lock',
                  icon: LucideIcons.lock,
                  value: s.appLockEnabled,
                  onChanged: available || s.appLockEnabled ? (v) => _toggleLock(context, ref, enabled: v) : null,
                ),
                SettingsTile.toggle(
                  title: 'Hide in app switcher',
                  icon: LucideIcons.eyeOff,
                  value: s.hideInSwitcher,
                  onChanged: (v) => notifier.setHideInSwitcher(enabled: v),
                ),
              ],
            ),
            const PrivacyPromises(),
          ],
        ),
      ],
    );
  }

  Future<void> _toggleLock(BuildContext context, WidgetRef ref, {required bool enabled}) async {
    final notifier = ref.read(settingsControllerProvider.notifier);
    if (!enabled) {
      notifier.setAppLock(enabled: false);
      return;
    }
    final ok = await ref.read(privacyControllerProvider.notifier).confirmDeviceOwner();
    if (ok) {
      notifier.setAppLock(enabled: true);
    } else if (context.mounted) {
      Toast.show(context, 'App lock wasn’t turned on.', icon: LucideIcons.lockOpen);
    }
  }
}
