import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/core/widgets/adaptive/settings_list.dart';
import 'package:halden/core/widgets/toast.dart';
import 'package:halden/features/reminders/application/reminder_sync.dart';
import 'package:halden/features/settings/application/settings_controller.dart';
import 'package:halden/features/settings/presentation/widgets/notification_preview.dart';
import 'package:halden/features/settings/presentation/widgets/reminder_time_picker.dart';
import 'package:halden/features/settings/presentation/widgets/settings_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Daily reminder: on/off, time, and a preview of the (discreet) notification.
class ReminderSettingsPage extends ConsumerWidget {
  const ReminderSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsControllerProvider);
    final use24h = MediaQuery.alwaysUse24HourFormatOf(context);
    return DetailPage(
      title: 'Daily reminder',
      slivers: [
        SettingsBody(
          children: [
            SettingsSection(
              footer: 'One quiet nudge a day, at a time that suits you. You can pause it whenever you like.',
              children: [
                SettingsTile.toggle(
                  title: 'Remind me daily',
                  icon: LucideIcons.bell,
                  value: s.reminderEnabled,
                  onChanged: (v) => _toggle(context, ref, enabled: v),
                ),
                if (s.reminderEnabled)
                  SettingsTile.navigation(
                    title: 'Time',
                    icon: LucideIcons.clock,
                    value: Formatters.timeOfDay(s.reminderMinutes, use24h: use24h),
                    onTap: () => _pickTime(context, ref, s.reminderMinutes),
                  ),
              ],
            ),
            AnimatedSize(
              duration: Motion.standard,
              curve: Motion.easeOut,
              alignment: Alignment.topCenter,
              child: s.reminderEnabled
                  ? const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SettingsHeader('Preview'),
                        SettingsInset(child: NotificationPreview()),
                        SizedBox(height: Insets.sm),
                        SettingsCaption(
                          'Notifications never mention what you’re training for, and stay hidden on the lock screen.',
                        ),
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, {required bool enabled}) async {
    final settings = ref.read(settingsControllerProvider.notifier);
    if (!enabled) {
      settings.setReminderEnabled(enabled: false);
      return;
    }
    final granted = await ref.read(reminderPermissionProvider)();
    if (granted) {
      settings.setReminderEnabled(enabled: true);
    } else if (context.mounted) {
      Toast.show(context, 'Allow notifications for Halden in system settings.', icon: LucideIcons.bellOff);
    }
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref, int current) async {
    final picked = await pickReminderTime(context, initialMinutes: current);
    if (picked != null) ref.read(settingsControllerProvider.notifier).setReminderMinutes(picked);
  }
}
