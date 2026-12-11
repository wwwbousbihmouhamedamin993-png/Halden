# Roadmap

The app is fully functional offline today. Backend work plugs into the existing repository
interfaces, so screens don't change.

## 1. Supabase (accounts, sync, content)

* Auth: Sign in with Apple / Google + email OTP. Add `features/auth/` with an `AuthRepository`, and an
  onboarding step after the plan summary ("Save your progress").
* Sync: implement `TrainingRepository`, `ProfileRepository`, `SettingsRepository` against Supabase tables;
  keep the local stores as an offline cache and override the providers in `main.dart`.
* Content: move the exercise catalog (`exercises/data/exercise_catalog.dart`) to a table and serve videos
  from Supabase Storage. `Exercise.videoUrl` is already in the model.
* Avatar photos: upload to a private bucket; today they live in the app documents directory.

## 2. RevenueCat (payments)

* Implement `SubscriptionRepository` with `purchases_flutter`: offerings → `SubscriptionPlan`,
  `purchase`, `restore`, `cancel` (deep link to store subscription management).
* Gate premium content via `subscriptionControllerProvider`. Paywall UI already exists (onboarding last step
  and Settings → Subscription).

## 3. PostHog (analytics)

* Add `core/analytics/analytics_service.dart` (interface + PostHog implementation + no-op for tests).
* Call it from application notifiers only (onboarding step completed, session started/completed,
  check-in submitted, paywall viewed/purchased).
* **Never** send health answers (baselines, check-in ratings) or free-text names. Attribution answers are fine.

## 4. Video

* Replace `VideoPlaceholder` with a `video_player`-backed widget (HLS from Supabase Storage / CDN),
  keeping the same aspect ratio and overlay API.

## Later

* Home-screen widget with today's session, Apple Health / Health Connect mindful minutes.
* Localisation (`flutter_localizations` + ARB files). Copy is centralised per feature already.
