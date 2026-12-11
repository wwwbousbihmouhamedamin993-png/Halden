import 'package:halden/core/brand/halden_flame.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/features/reminders/domain/reminder_copy.dart';
import 'package:material_ui/material_ui.dart';

/// What the reminder looks like on the lock screen. Always discreet.
class NotificationPreview extends StatelessWidget {
  const NotificationPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      label: 'Notification preview. ${ReminderCopy.title}. ${ReminderCopy.body}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(Insets.sm + 2),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: BrandColors.forest, borderRadius: BorderRadius.circular(10)),
                child: const HaldenFlame.onDark(size: 24),
              ),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ReminderCopy.title, style: context.text.titleSmall),
                    const SizedBox(height: 2),
                    Text(ReminderCopy.body, style: context.text.bodyMedium!.copyWith(color: c.textPrimary)),
                  ],
                ),
              ),
              Text('now', style: context.text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
