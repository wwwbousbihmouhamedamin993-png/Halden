# Halden — Architecture

Flutter app for iOS and Android. Feature-first, layered inside each feature,
Riverpod for state, go_router for navigation, local persistence behind
repository interfaces so Supabase / RevenueCat / PostHog can be plugged in
without touching UI.

## Stack

| Concern | Choice |
| --- | --- |
| UI toolkit | Flutter 3.50 with `material_ui` (Material is decoupled from the SDK since 3.47) |
| iOS chrome | `liquid_glass_widgets`: Liquid Glass tab bar, nav bars, sheets, dialogs, switches, segmented controls |
| Android chrome | Material 3 following Samsung **One UI** patterns (extended app bars, rounded grouped lists, controls in thumb reach) |
| State | `flutter_riverpod` 3 (`Notifier` / `Provider`, no code generation) |
| Navigation | `go_router` 18: `StatefulShellRoute.indexedStack` for tabs, root-navigator routes for full-screen flows |
| Persistence | `shared_preferences` JSON documents behind per-feature repositories |
| Icons | `lucide_icons_flutter` (Lucide only; no Material/Cupertino icons) |
| Illustrations | `lottie` with hand-built JSON (`tool/lottie/generate_lottie.py`) |
| Fonts | Manrope bundled (static 400–800), never fetched at runtime |
| Lints | `very_good_analysis` (see `analysis_options.yaml`), formatter width 120 |

## Folder layout

```
lib/
  main.dart                 bootstrap: prefs, glass shaders, ProviderScope
  app/
    app.dart                MaterialApp.router, themes, PrivacyGuard, reminder sync
    router/                 routes.dart (all paths) + app_router.dart (GoRouter)
    shell/app_shell.dart    adaptive bottom navigation (glass on iOS, M3 on Android)
  core/                     feature-agnostic building blocks
    brand/                  HaldenFlame (vector logo)
    theme/                  colours (HaldenColors extension), typography, spacing, motion
    storage/                SharedPreferences provider + JsonPrefsStore
    utils/                  clock, formatters
    widgets/                design-system components (+ adaptive/ platform split)
  features/<feature>/
    domain/                 pure Dart models + rules (no Flutter widgets, testable)
    data/                   repository interface + local implementation + provider
    application/            Riverpod notifiers / derived providers (use cases)
    presentation/           pages and feature-private widgets (presentation/widgets/)
```

Features: `onboarding`, `today`, `session` (player), `programme` (90-day calendar, Day 90),
`library`, `progress` (scores, check-in), `profile`, `settings`, `privacy` (app lock,
switcher shield), `reminders` (local notifications), `subscription` (paywall/plan),
`training` (shared programme state: sessions, check-ins, calendar, planner),
`exercises` (catalog).

### Dependency rules

1. `core` never imports from `features` (exception: none).
2. A feature may import another feature's **domain** and **application** layers. It never
   imports another feature's `presentation/` except the shared widgets that are
   explicitly designed for reuse (e.g. `profile/presentation/widgets/profile_avatar.dart`).
3. `domain/` is plain Dart: no Flutter widgets, no Riverpod, no I/O.
4. UI reads state through providers; it never touches repositories or SharedPreferences.
5. Only `app/router` knows about all pages. Navigate with `context.push(Routes.x)` /
   `context.go(...)` using `Routes` constants — never hard-coded strings.

## State

* Each persisted document has one `Notifier` (`trainingControllerProvider`,
  `profileControllerProvider`, `settingsControllerProvider`, `subscriptionControllerProvider`,
  `onboardingCompletedProvider`). Notifiers load synchronously from the already-initialised
  `SharedPreferences` and write through (fire-and-forget) on every change.
* Derived state is plain `Provider`s: `programmeCalendarProvider` (current day, statuses,
  next check-in, streak, week activity), `todaySessionProvider`, `sessionPlanProvider(day)`,
  `trainingGoalProvider`.
* Time comes from `clockProvider`, so date logic is testable.
* Screen-local, short-lived state (session player timer, onboarding draft) lives in an
  `autoDispose` notifier inside the feature.

## Navigation

```
/onboarding                       (redirect target until onboarding completes)
StatefulShell (4 tabs): /today /programme /library /progress
Root navigator (no tab bar):
  /profile                        opened from the avatar, top right of Today
  /exercise/:id                   library detail
  /session/today                  programme session (modal)
  /session/practice/:id?level&length&mode   library practice (modal)
  /check-in  /day-90              (modal)
  /profile/edit
  /settings  /settings/{reminders,privacy,subscription,about,developer}
```

The router redirects to `/onboarding` while `onboardingCompletedProvider` is false.

## Platform adaptation

`context.useGlass` (iOS/macOS) selects the Liquid Glass implementation. Platform-specific
code lives only in `core/widgets/adaptive/` and `app/shell/`; features compose these
adaptive widgets (`TabPage`, `DetailPage`, `SettingsSection`, `AdaptiveSwitch`,
`AdaptiveSegmented`, `AdaptiveIconButton`, `showAdaptiveSheet`, `showAdaptiveConfirm`).

Flutter 3.50 note: `liquid_glass_widgets` still reads the legacy `flutter/cupertino`
theme, so `app.dart` wraps the tree in `CupertinoUiCompatibilityBridge`. Remove it once the
package migrates to `cupertino_ui`.

## Integrations planned (not yet wired)

| Integration | Where it plugs in |
| --- | --- |
| Supabase (auth, sync, CMS for exercises/videos) | New `data/` implementations of `TrainingRepository`, `ProfileRepository`, `ExerciseRepository`; override providers. |
| RevenueCat | `SubscriptionRepository` (`features/subscription/data`). The paywall already calls `purchase/restore/cancel`. |
| PostHog | Add an `AnalyticsService` in `core/` and call it from application notifiers. Onboarding answers (attribution etc.) are already stored for it. Never send health answers. |
| Videos | `VideoPlaceholder` marks every spot; `Exercise.videoUrl` is ready. |

## Testing

Tests guard behaviour, not implementation: domain rules (calendar, planner, scoring,
serialisation round-trips) and asset integrity (Lottie). Avoid widget tests that only
assert a widget exists. Run `flutter analyze && flutter test`.
