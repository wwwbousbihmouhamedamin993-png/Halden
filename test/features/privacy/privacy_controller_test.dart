import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halden/core/storage/preferences.dart';
import 'package:halden/features/privacy/application/privacy_controller.dart';
import 'package:halden/features/privacy/data/device_authenticator.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuth implements DeviceAuthenticator {
  bool available = true;
  bool succeeds = true;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return succeeds;
  }
}

void main() {
  late _FakeAuth auth;

  Future<ProviderContainer> make({bool lock = false, bool hide = true}) async {
    SharedPreferences.setMockInitialValues({'app_settings_v1': '{"appLockEnabled":$lock,"hideInSwitcher":$hide}'});
    auth = _FakeAuth();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        deviceAuthenticatorProvider.overrideWithValue(auth),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('starts locked on a cold start only when app lock is on', () async {
    expect((await make()).read(privacyControllerProvider).locked, isFalse);
    expect((await make(lock: true)).read(privacyControllerProvider).locked, isTrue);
  });

  test('backgrounding locks and shields; resume removes the shield but keeps the lock', () async {
    final c = await make(lock: true);
    c.read(privacyControllerProvider.notifier).onBackgrounded();
    expect(c.read(privacyControllerProvider).locked, isTrue);
    expect(c.read(privacyControllerProvider).shielded, isTrue);
    c.read(privacyControllerProvider.notifier).onResumed();
    expect(c.read(privacyControllerProvider).shielded, isFalse);
    expect(c.read(privacyControllerProvider).locked, isTrue);
  });

  test('inactive shields only when hide-in-switcher is on', () async {
    final off = await make(hide: false);
    off.read(privacyControllerProvider.notifier).onInactive();
    expect(off.read(privacyControllerProvider).shielded, isFalse);

    final on = await make();
    on.read(privacyControllerProvider.notifier).onInactive();
    expect(on.read(privacyControllerProvider).shielded, isTrue);
  });

  test('failed authentication stays locked, success unlocks', () async {
    final c = await make(lock: true);
    auth.succeeds = false;
    expect(await c.read(privacyControllerProvider.notifier).unlock(), isFalse);
    expect(c.read(privacyControllerProvider).locked, isTrue);
    auth.succeeds = true;
    expect(await c.read(privacyControllerProvider.notifier).unlock(), isTrue);
    expect(c.read(privacyControllerProvider).locked, isFalse);
  });

  test('never traps the user when the device has no credentials', () async {
    final c = await make(lock: true);
    auth.available = false;
    expect(await c.read(privacyControllerProvider.notifier).unlock(), isTrue);
    expect(auth.prompts, 0);
  });

  test('turning app lock off releases the lock', () async {
    final c = await make(lock: true);
    c.read(privacyControllerProvider);
    c.read(settingsControllerProvider.notifier).setAppLock(enabled: false);
    expect(c.read(privacyControllerProvider).locked, isFalse);
  });
}
