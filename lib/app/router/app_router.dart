import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/app/shell/app_shell.dart';
import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/library/presentation/exercise_detail_page.dart';
import 'package:halden/features/library/presentation/library_page.dart';
import 'package:halden/features/onboarding/data/onboarding_repository.dart';
import 'package:halden/features/onboarding/presentation/onboarding_flow_page.dart';
import 'package:halden/features/profile/presentation/edit_profile_page.dart';
import 'package:halden/features/profile/presentation/profile_page.dart';
import 'package:halden/features/programme/presentation/day90_summary_page.dart';
import 'package:halden/features/programme/presentation/programme_page.dart';
import 'package:halden/features/progress/presentation/check_in_page.dart';
import 'package:halden/features/progress/presentation/progress_page.dart';
import 'package:halden/features/session/domain/session_request.dart';
import 'package:halden/features/session/presentation/session_player_page.dart';
import 'package:halden/features/settings/presentation/about_page.dart';
import 'package:halden/features/settings/presentation/developer_page.dart';
import 'package:halden/features/settings/presentation/privacy_settings_page.dart';
import 'package:halden/features/settings/presentation/reminder_settings_page.dart';
import 'package:halden/features/settings/presentation/settings_page.dart';
import 'package:halden/features/settings/presentation/subscription_settings_page.dart';
import 'package:halden/features/today/presentation/today_page.dart';
import 'package:material_ui/material_ui.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Bridges a Riverpod value into a [Listenable] for `refreshListenable`.
class _RefreshOnChange extends ChangeNotifier {
  _RefreshOnChange(Ref ref) {
    ref.listen(onboardingCompletedProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RefreshOnChange(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.today,
    refreshListenable: refresh,
    redirect: (context, state) {
      final onboarded = ref.read(onboardingCompletedProvider);
      final inOnboarding = state.matchedLocation == Routes.onboarding;
      if (!onboarded && !inOnboarding) return Routes.onboarding;
      if (onboarded && inOnboarding) return Routes.today;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (context, state) => const NoTransitionPage(child: OnboardingFlowPage()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          _branch(Routes.today, const TodayPage()),
          _branch(Routes.programme, const ProgrammePage()),
          _branch(Routes.library, const LibraryPage()),
          _branch(Routes.progress, const ProgressPage()),
        ],
      ),
      _page(Routes.profile, (_) => const ProfilePage()),
      _page(Routes.editProfile, (_) => const EditProfilePage()),
      _page('/exercise/:id', (s) => ExerciseDetailPage(exerciseId: s.pathParameters['id']!)),
      _modal(Routes.sessionToday, (_) => const SessionPlayerPage(request: ProgrammeSessionRequest())),
      _modal('/session/practice/:id', (s) {
        final q = s.uri.queryParameters;
        return SessionPlayerPage(
          request: PracticeSessionRequest(
            exerciseId: s.pathParameters['id']!,
            level: ExerciseLevel.values.asNameMap()[q['level']] ?? ExerciseLevel.normal,
            length: ExerciseLength.values.asNameMap()[q['length']] ?? ExerciseLength.full,
            followAlong: q['mode'] != 'guided',
          ),
        );
      }),
      _modal(Routes.checkIn, (_) => const CheckInPage()),
      _modal(Routes.day90, (_) => const Day90SummaryPage()),
      _page(Routes.settings, (_) => const SettingsPage()),
      _page(Routes.settingsReminders, (_) => const ReminderSettingsPage()),
      _page(Routes.settingsPrivacy, (_) => const PrivacySettingsPage()),
      _page(Routes.settingsSubscription, (_) => const SubscriptionSettingsPage()),
      _page(Routes.settingsAbout, (_) => const AboutPage()),
      _page(Routes.settingsDeveloper, (_) => const DeveloperPage()),
    ],
  );
});

StatefulShellBranch _branch(String path, Widget page) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (_, _) => NoTransitionPage(child: page),
    ),
  ],
);

/// Pushed page above the tab bar (platform push transition).
GoRoute _page(String path, Widget Function(GoRouterState) build) =>
    GoRoute(path: path, parentNavigatorKey: rootNavigatorKey, builder: (_, state) => build(state));

/// Full-screen modal flow (slides up, iOS sheet-like curve).
GoRoute _modal(String path, Widget Function(GoRouterState) build) => GoRoute(
  path: path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, state) => MaterialPage(key: state.pageKey, fullscreenDialog: true, child: build(state)),
);
