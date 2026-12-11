# Halden

A guided 90-day home training programme for the muscles behind control and performance.
About ten minutes a day. Flutter app for iOS and Android.

* **iOS:** native-feeling Liquid Glass chrome (`liquid_glass_widgets`): tab bar, nav bars, sheets, dialogs, switches.
* **Android:** Material 3 following Samsung One UI patterns: extended app bars, rounded grouped lists, controls in thumb reach.
* Lucide icons, Manrope, hand-built Lottie illustrations, video placeholders until footage exists.

## Getting started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.50+ (Dart 3.14). Material and Cupertino come from the `material_ui` / `cupertino_ui` packages.

```bash
flutter analyze   # very_good_analysis, must be clean
flutter test      # domain + state-machine + asset tests
```

Regenerate brand assets after changing `assets/brand/`:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Lottie JSON is generated from code: `python3 tool/lottie/generate_lottie.py`.

## Project layout

Feature-first, layered per feature (`domain` → `data` → `application` → `presentation`), Riverpod 3 for
state and go_router for navigation. See:

* [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md): stack, folders, dependency rules, navigation map, integration seams.
* [`docs/DESIGN.md`](docs/DESIGN.md): colour, type, spacing, motion, platform chrome, voice, accessibility.
* [`docs/ROADMAP.md`](docs/ROADMAP.md): what's next (Supabase, RevenueCat, PostHog, video).

## Developer tools

Debug builds show **Settings → Developer**: jump to any programme day, replay onboarding, seed or clear data.

## Privacy

Everything is stored on the device today. App lock (biometrics / passcode) and a shield in the app switcher are
available in Settings → Privacy. Reminder notifications never mention the subject.
