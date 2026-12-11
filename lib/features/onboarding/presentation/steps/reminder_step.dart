import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:halden/core/brand/halden_flame.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/utils/formatters.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/onboarding/application/onboarding_draft.dart';
import 'package:halden/features/onboarding/presentation/widgets/step_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Pick a quiet daily time, with a live preview of the discreet notification.
class ReminderStep extends ConsumerWidget {
  const ReminderStep({super.key});

  static const _presets = [7 * 60, 8 * 60, 9 * 60, 18 * 60 + 30, 21 * 60, 22 * 60];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.read(onboardingDraftProvider.notifier);
    final answers = ref.watch(onboardingDraftProvider.select((s) => s.answers));
    final minutes = answers.reminderMinutes;
    final isCustom = !_presets.contains(minutes);
    final c = context.colors;

    Future<void> pickCustom() async {
      final t = await showTimePicker(
        context: context,
        helpText: 'Reminder time',
        initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      );
      if (t != null) draft.setReminderMinutes(t.hour * 60 + t.minute);
    }

    return StepLayout(
      eyebrow: 'Daily consistency',
      title: 'Pick a quiet time for your 10 minutes.',
      subtitle: 'Most members train after waking up or before an evening shower.',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HaldenButton(label: 'Build my programme', onPressed: () => unawaited(draft.confirmReminder())),
          HaldenButton.ghost(
            label: 'No reminders for now',
            onPressed: () {
              draft
                ..skipReminder()
                ..next();
            },
          ),
        ],
      ),
      children: [
        _NotificationPreview(time: answers.reminderEnabled ? Formatters.timeOfDay(minutes) : 'Off'),
        const SizedBox(height: Insets.xs),
        Row(
          children: [
            Icon(LucideIcons.eyeOff, size: 14, color: c.textSecondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                "Notifications never reveal what you're training for.",
                style: context.text.bodySmall!.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: Insets.xl),
        const Eyebrow('Reminder time'),
        const SizedBox(height: Insets.sm),
        Wrap(
          spacing: Insets.xs,
          runSpacing: Insets.xs,
          children: [
            for (final m in _presets)
              _TimeChip(
                label: Formatters.timeOfDay(m),
                selected: answers.reminderEnabled && m == minutes,
                onTap: () => draft.setReminderMinutes(m),
              ),
            _TimeChip(
              label: isCustom && answers.reminderEnabled ? Formatters.timeOfDay(minutes) : 'Other time',
              icon: LucideIcons.clock,
              selected: isCustom && answers.reminderEnabled,
              onTap: pickCustom,
            ),
          ],
        ),
      ],
    );
  }
}

class _NotificationPreview extends StatelessWidget {
  const _NotificationPreview({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HaldenCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: BrandColors.forest, borderRadius: BorderRadius.circular(Radii.md)),
            alignment: Alignment.center,
            child: const HaldenFlame.onDark(size: 24),
          ),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Halden', style: context.text.titleSmall),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: Motion.fast,
                      child: Text(
                        time,
                        key: ValueKey(time),
                        style: context.text.bodySmall!.copyWith(color: c.textSecondary, fontFeatures: tabularFigures),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('Your 10 minutes are ready.', style: context.text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.onBrand : c.textPrimary;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.easeOut,
          constraints: const BoxConstraints(minHeight: 48, minWidth: 96),
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
          decoration: BoxDecoration(
            color: selected ? c.brand : c.surface,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: selected ? c.brand : c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 15, color: fg), const SizedBox(width: 6)],
              Text(
                label,
                style: context.text.labelLarge!.copyWith(color: fg, fontFeatures: tabularFigures),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
