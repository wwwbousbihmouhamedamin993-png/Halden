import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Boundary around device authentication (biometrics or passcode).
abstract interface class DeviceAuthenticator {
  /// Whether the device has biometrics or a passcode that can be used.
  Future<bool> isAvailable();

  /// Prompts the user. Returns true only on success.
  Future<bool> authenticate(String reason);
}

class LocalAuthDeviceAuthenticator implements DeviceAuthenticator {
  LocalAuthDeviceAuthenticator([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      // biometricOnly: false falls back to the device passcode.
      return await _auth.authenticate(localizedReason: reason);
    } on Object {
      return false;
    }
  }
}

/// No device authentication (web, tests).
class UnavailableDeviceAuthenticator implements DeviceAuthenticator {
  const UnavailableDeviceAuthenticator();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<bool> authenticate(String reason) async => false;
}

final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>(
  (ref) => kIsWeb ? const UnavailableDeviceAuthenticator() : LocalAuthDeviceAuthenticator(),
);

/// Whether the app lock can be offered on this device.
final appLockAvailableProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(deviceAuthenticatorProvider).isAvailable(),
);
