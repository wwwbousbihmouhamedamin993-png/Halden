import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:halden/app/router/routes.dart';
import 'package:halden/core/brand/halden_flame.dart';
import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/adaptive/settings_list.dart';
import 'package:halden/core/widgets/toast.dart';
import 'package:halden/features/settings/application/app_info.dart';
import 'package:halden/features/settings/application/data_reset_service.dart';
import 'package:halden/features/settings/application/external_links.dart';
import 'package:halden/features/settings/application/plan_summary.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/settings/presentation/widgets/account_header.dart';
import 'package:halden/features/settings/presentation/widgets/appearance_section.dart';
import 'package:halden/features/settings/presentation/widgets/delete_data_sheet.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Settings hub. Sections link to focused sub-pages; quick toggles live inline.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DetailPage(
      title: 'Settings',
      slivers: [
        SettingsBody(
          children: [
            AccountHeader(onTap: () => context.push(Routes.settingsSubscription)),
            const _TrainingSection(),
            const _FeedbackSection(),
            const AppearanceSection(),
            const _PrivacySection(),
            const _PlanSection(),
            const _SupportSection(),
            if (kDebugMode) const _DeveloperSection(),
            const _DangerSection(),
            const _VersionFooter(),
          ],
        ),
      ],
    );
  }
}

class _TrainingSection extends ConsumerWidget {
  const _TrainingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsControllerProvider);
    return SettingsSection(
      title: 'Training',
      children: [
        SettingsTile.navigation(
          title: 'Daily reminder',
          icon: LucideIcons.bell,
          value: s.reminderEnabled ? Formatters.timeOfDay(s.reminderMinutes) : 'Off',
          onTap: () => context.push(Routes.settingsReminders),
        ),
      ],
    );
  }
}

class _FeedbackSection extends ConsumerWidget {
  const _FeedbackSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsControllerProvider);
    final notifier = ref.read(settingsControllerProvider.notifier);
    return SettingsSection(
      title: 'Sound & haptics',
      children: [
        SettingsTile.toggle(
          title: 'Haptics',
          subtitle: 'Vibration feedback across the app',
          icon: LucideIcons.vibrate,
          value: s.hapticCues,
          onChanged: (v) {
            notifier.setHapticCues(enabled: v);
            // Preview the feel when turning on (the global flag syncs a frame later).
            if (v) {
              Haptics.enabled = true;
              Haptics.toggle();
            }
          },
        ),
        SettingsTile.toggle(
          title: 'Sound cues',
          subtitle: 'Audio cues during sessions',
          icon: LucideIcons.volume2,
          value: s.soundCues,
          onChanged: (v) => notifier.setSoundCues(enabled: v),
        ),
      ],
    );
  }
}

class _PrivacySection extends ConsumerWidget {
  const _PrivacySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsControllerProvider);
    return SettingsSection(
      title: 'Privacy & security',
      footer: 'Halden never shows training content in notifications or the app switcher.',
      children: [
        SettingsTile.navigation(
          title: 'App lock',
          icon: LucideIcons.lock,
          value: s.appLockEnabled ? 'On' : 'Off',
          onTap: () => context.push(Routes.settingsPrivacy),
        ),
        SettingsTile.toggle(
          title: 'Hide in app switcher',
          icon: LucideIcons.eyeOff,
          value: s.hideInSwitcher,
          onChanged: (v) => ref.read(settingsControllerProvider.notifier).setHideInSwitcher(enabled: v),
        ),
      ],
    );
  }
}

class _PlanSection extends ConsumerWidget {
  const _PlanSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planSummaryProvider);
    return SettingsSection(
      title: 'Subscription',
      children: [
        SettingsTile.navigation(
          title: 'Halden plan',
          icon: LucideIcons.badgeCheck,
          value: plan.state == PlanState.none ? 'None' : plan.headline,
          onTap: () => context.push(Routes.settingsSubscription),
        ),
      ],
    );
  }
}

class _SupportSection extends StatelessWidget {
  const _SupportSection();

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Support',
      children: [
        SettingsTile.navigation(
          title: 'About Halden',
          icon: LucideIcons.info,
          onTap: () => context.push(Routes.settingsAbout),
        ),
        SettingsTile.navigation(
          title: 'Rate Halden',
          icon: LucideIcons.star,
          onTap: () => launchOrToast(context, ExternalLinks.rate),
        ),
        SettingsTile.navigation(
          title: 'Contact support',
          icon: LucideIcons.mail,
          onTap: () =>
              launchOrToast(context, ExternalLinks.support, failure: 'No mail app found. Write to support@halden.app.'),
        ),
      ],
    );
  }
}

class _DeveloperSection extends StatelessWidget {
  const _DeveloperSection();

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Developer',
      children: [
        SettingsTile.navigation(
          title: 'Developer tools',
          icon: LucideIcons.code,
          onTap: () => context.push(Routes.settingsDeveloper),
        ),
      ],
    );
  }
}

class _DangerSection extends ConsumerWidget {
  const _DangerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSection(
      title: 'Danger zone',
      footer: 'Resetting keeps your profile and starts again at Day 1. Deleting removes everything from this device.',
      children: [
        SettingsTile.action(
          title: 'Reset progress',
          icon: LucideIcons.rotateCcw,
          destructive: true,
          onTap: () => _resetProgress(context, ref),
        ),
        SettingsTile.action(
          title: 'Delete all data',
          icon: LucideIcons.trash2,
          destructive: true,
          onTap: () => _deleteAll(context, ref),
        ),
      ],
    );
  }

  Future<void> _resetProgress(BuildContext context, WidgetRef ref) async {
    Haptics.warning();
    final ok = await showAdaptiveConfirm(
      context: context,
      title: 'Reset progress?',
      message: 'Your sessions and check-ins will be cleared and you’ll start again at Day 1. Your profile stays.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    ref.read(dataResetServiceProvider).resetProgress();
    Haptics.success();
    Toast.show(context, 'Progress reset to Day 1');
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    Haptics.warning();
    final ok = await confirmDeleteAllData(context);
    if (!ok) return;
    // Resetting onboarding flips the router redirect, which leaves this page.
    await ref.read(dataResetServiceProvider).deleteAllData();
    Haptics.success();
  }
}

class _VersionFooter extends ConsumerWidget {
  const _VersionFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionLabelProvider).value ?? '';
    return Column(
      children: [
        Opacity(
          opacity: 0.55,
          child: context.isDark ? const HaldenFlame.onDark(size: 28) : const HaldenFlame(size: 28),
        ),
        const SizedBox(height: Insets.xs),
        Text(version.isEmpty ? 'Halden' : 'Halden $version', style: context.text.bodySmall),
      ],
    );
  }
}
