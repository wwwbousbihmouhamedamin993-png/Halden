import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The app's haptic vocabulary. Call the *meaning*, not the motor:
/// `Haptics.toggle()` rather than `HapticFeedback.lightImpact()`, so the feel
/// stays consistent and the "Haptic cues" setting can switch it all off.
///
/// Guidelines (keep haptics rare enough to stay meaningful):
/// * [tap]: custom tappable surfaces, chips, list rows, tab changes.
/// * [toggle]: switches, segmented controls, favourites, selecting an option.
/// * [step]: moving forward in a flow (next onboarding step, next exercise).
/// * [phase]: a guided-timer phase change (hold, relax, rest).
/// * [impact]: a deliberate, weighty moment (start session, hold-to-confirm fired).
/// * [success]: something finished (session, check-in, purchase, profile saved).
/// * [warning]: destructive confirmation shown, or an action failed.
abstract final class Haptics {
  /// Synced from settings in `app.dart`. Defaults on.
  static bool enabled = true;

  static void tap() => _play(HapticFeedback.selectionClick);
  static void toggle() => _play(HapticFeedback.lightImpact);
  static void step() => _play(HapticFeedback.lightImpact);
  static void phase() => _play(HapticFeedback.mediumImpact);
  static void impact() => _play(HapticFeedback.heavyImpact);

  /// Two soft pulses: reads as "done" without being loud.
  static void success() {
    _play(HapticFeedback.mediumImpact);
    if (enabled) {
      unawaited(Future<void>.delayed(const Duration(milliseconds: 110), () => _play(HapticFeedback.lightImpact)));
    }
  }

  static void warning() => _play(HapticFeedback.heavyImpact);

  static void _play(Future<void> Function() effect) {
    if (!enabled || kIsWeb) return;
    unawaited(effect());
  }
}
