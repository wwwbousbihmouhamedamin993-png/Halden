# Halden — Design System

Calm, clear, confident, discreet. A premium Scandinavian training product: lots of
air, one strong forest surface per screen, mint used sparingly as light.

## Brand

* **Logo** — the steady flame (`HaldenFlame`), symbol only, never with a wordmark.
  Forest flame + mint core on light; off-white flame + mint core on forest.
* **Tagline (proposed)** — "Strength that holds."

## Colour (`context.colors`, `HaldenColors`)

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| background | Off-white `#F5F6F2` | Night forest `#0E1A18` | Page canvas |
| surface | White | `#15241F` | Cards, grouped lists |
| surfaceMuted | Mist `#E2E6E1` | `#1C2E29` | Tracks, empty cells, inactive chips |
| border | `#E6E9E4` | `#263A34` | Hairlines |
| textPrimary | Ink `#14201D` | `#EEF2EE` | Body and titles |
| textSecondary | Sage `#4F6F68` | `#93AAA3` | Secondary text, inactive icons |
| brand | Forest `#16423C` | Mint `#5FBF8F` | Primary buttons, selected states |
| accent | Mint `#5FBF8F` | Mint | Progress, highlights, logo core |
| hero / heroRaised | Forest gradient | Forest gradient | The one key surface per screen |
| danger | `#C4523E` | `#E27762` | Destructive actions only |

Rules: **mint is never text on light backgrounds.** Drawback onboarding screens may use
the matte terracotta `#9E2A2B` — nowhere else.

## Typography

Manrope only. Headings ExtraBold/Bold with slight negative tracking; body Medium.
All timers, counters, prices and scores use tabular figures (`tabularFigures`).

| Style | Size / weight |
| --- | --- |
| headlineLarge | 30 / 800 — tab titles |
| headlineMedium | 26 / 800 — page titles |
| titleLarge | 19 / 700 |
| titleMedium | 16 / 700 — card titles |
| bodyLarge | 16 / 500 |
| bodyMedium | 14 / 500 secondary |
| labelSmall | 11 / 700, +0.8 tracking, UPPERCASE eyebrows |

## Layout

4-pt grid (`Insets`): 4, 8, 12, 16, 20, 24, 32, 48. Page gutter 20. Card radius 20,
button radius 16, chips are pills. One UI on Android: grouped containers radius 26.

## Components (`lib/core/widgets`)

| Component | Notes |
| --- | --- |
| `HaldenButton` | primary / accent (on forest) / secondary / ghost / inverse, 56 pt, press-scale |
| `HaldenCard`, `HeroCard` | surface card / forest hero card |
| `Eyebrow`, `SectionHeader`, `Pill` | text hierarchy helpers |
| `OptionCard` | single/multi-select answer card |
| `ProgressRing` | animated ring for day/timer progress |
| `VideoPlaceholder` | every video slot until footage exists |
| `HoldToConfirmButton` | deliberate destructive actions |
| `Toast.show` | top forest pill feedback |
| `HaldenLottie` | Lottie illustrations (`HaldenAnimation` enum) |
| adaptive/* | `TabPage`, `DetailPage`, `SettingsSection/Tile`, `AdaptiveSwitch`, `AdaptiveSegmented`, `AdaptiveIconButton`, `showAdaptiveSheet`, `showAdaptiveConfirm` |

## Navigation

Four tabs: Today, Programme, Library, Progress. Profile is not a tab; the user's
avatar sits top right of Today (the natural place for an account) and pushes the
profile, which holds the settings gear. This keeps the tab bar uncrowded.

## Platform chrome

* **iOS** — Liquid Glass for floating chrome only: tab bar, navigation bar, sheets,
  dialogs, switches, segmented controls, round chrome buttons over media. Content cards
  stay opaque (glass is a platter, not a wrapper). Large titles scroll with content.
* **Android (One UI)** — extended app bar: large centred title in the top third that
  collapses on scroll; content in rounded grouped containers; Material 3 navigation
  bar; primary actions low on screen.

## Motion (`Motion`)

* Curves: `easeOut` (0.23, 1, 0.32, 1) for enter/exit/feedback, `easeInOut` for
  on-screen movement, `drawer` for sheets. Never ease-in.
* Durations: press 160 ms, UI 180–240 ms, sheets ~360 ms, expressive 520 ms for rare
  moments (onboarding, session complete, Day 90). Exits faster than entries.
* Every tappable custom surface uses `Pressable` (scale 0.97 + selection haptic).
* Never animate from scale 0; enter from 0.95 + fade. Stagger lists with
  `Motion.staggerAt(i)` (non-uniform 0–210 ms).
* Respect Reduced Motion (`Motion.reduced(context)`): no movement, fades only;
  Lottie freezes on a meaningful frame.

## Haptics (`Haptics`)

Use the meaning, never the motor (`lib/core/haptics/haptics.dart`). All of it is off when
the user disables "Haptic cues".

| Call | When |
| --- | --- |
| `tap` | Custom tappables (built into `Pressable`), tab changes |
| `toggle` | Switches, segmented controls, favourites, choosing an option or rating |
| `step` | Advancing a flow: next onboarding step, next/previous exercise |
| `phase` | Guided timer changes between hold, relax and rest |
| `impact` | Weighty moments: start a session, hold-to-confirm fires |
| `success` | Something finished: session, check-in, purchase, unlock, profile saved |
| `warning` | A destructive confirmation appears |

Keep them rare enough to stay meaningful: no haptics on scroll, on page load, or on every
timer tick (only the last three seconds of a hold).

## Illustrations

`HaldenLottie(HaldenAnimation.x)` — calm, abstract, flat shapes in forest/mint/mist,
recoloured for dark mode and forest surfaces. Use them at the emotional moments:
splash, lock screen, onboarding (tension, harmonic, personalizing, ninety-day curve,
star burst), empty states, session complete (celebration), saved check-in (success), and
exercise postures where a video would go but a small illustration helps (cards, rest).

## Voice

Calm coach, never a doctor's office, gym bro, or miracle ad. Never: "Kegel", cure, fix,
treat, guaranteed, clinically proven, embarrassing, failure, "real man", hype words,
anything explicit. Notifications never mention the subject ("Your 10 minutes are ready.").

## Accessibility

Minimum 44 pt targets, semantic labels on icon buttons, headers marked with
`Semantics(header: true)`, text scales without truncating key labels, colour is never the
only signal (done/missed/today also differ by shape/icon).
