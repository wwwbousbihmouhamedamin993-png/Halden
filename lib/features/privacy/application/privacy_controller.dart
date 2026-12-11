import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/features/privacy/data/device_authenticator.dart';
import 'package:halden/features/settings/application/settings_controller.dart';

@immutable
class PrivacyState {
  const PrivacyState({this.locked = false, this.shielded = false, this.authenticating = false});

  /// The lock screen is covering the app until the user authenticates.
  final bool locked;

  /// A neutral cover hides the app contents (app switcher, inactive).
  final bool shielded;
  final bool authenticating;

  PrivacyState copyWith({bool? locked, bool? shielded, bool? authenticating}) => PrivacyState(
    locked: locked ?? this.locked,
    shielded: shielded ?? this.shielded,
    authenticating: authenticating ?? this.authenticating,
  );
}

/// App lock + app-switcher shield state machine, driven by lifecycle events
/// forwarded from `PrivacyGuard`.
///
/// * Cold start with app lock on: locked.
/// * Going to the background (hidden/paused) with app lock on: locked on return.
/// * `inactive`/`hidden` with "hide in switcher" on: shielded until resumed.
/// * Lifecycle noise while the system auth prompt is up is ignored.
class PrivacyController extends Notifier<PrivacyState> {
  @override
  PrivacyState build() {
    // Turning the lock off (or deleting data) releases it immediately. Turning
    // it on does not lock: the user just authenticated to enable it.
    ref.listen(settingsControllerProvider.select((s) => s.appLockEnabled), (_, enabled) {
      if (!enabled && state.locked) state = state.copyWith(locked: false);
    });
    return PrivacyState(locked: ref.read(settingsControllerProvider).appLockEnabled);
  }

  /// App moved away from the foreground without being fully backgrounded.
  void onInactive() {
    if (state.authenticating) return;
    if (ref.read(settingsControllerProvider).hideInSwitcher && !state.shielded) {
      state = state.copyWith(shielded: true);
    }
  }

  /// App is no longer visible (backgrounded).
  void onBackgrounded() {
    if (state.authenticating) return;
    final settings = ref.read(settingsControllerProvider);
    state = state.copyWith(
      locked: state.locked || settings.appLockEnabled,
      shielded: state.shielded || settings.hideInSwitcher,
    );
  }

  /// App is foreground and interactive again.
  void onResumed() {
    if (state.shielded) state = state.copyWith(shielded: false);
  }

  /// Prompts for device authentication. Returns true when unlocked.
  Future<bool> unlock() async {
    if (!state.locked) return true;
    if (state.authenticating) return false;
    final auth = ref.read(deviceAuthenticatorProvider);
    // With no passcode or biometrics on the device there is nothing to
    // authenticate with; never trap the user outside their own app.
    if (!await auth.isAvailable()) {
      state = state.copyWith(locked: false);
      return true;
    }
    state = state.copyWith(authenticating: true);
    final ok = await auth.authenticate('Unlock Halden');
    state = state.copyWith(authenticating: false, locked: !ok);
    return ok;
  }

  /// Verifies the user before turning the app lock on.
  Future<bool> confirmDeviceOwner() async {
    final auth = ref.read(deviceAuthenticatorProvider);
    if (!await auth.isAvailable()) return false;
    state = state.copyWith(authenticating: true);
    final ok = await auth.authenticate('Turn on app lock');
    state = state.copyWith(authenticating: false);
    return ok;
  }
}

final privacyControllerProvider = NotifierProvider<PrivacyController, PrivacyState>(PrivacyController.new);
