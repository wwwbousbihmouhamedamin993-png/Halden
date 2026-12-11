import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:material_ui/material_ui.dart';

/// Picks a time of day. iOS: wheel in a sheet. Android: Material time picker.
/// Returns minutes after midnight, or null when dismissed.
Future<int?> pickReminderTime(BuildContext context, {required int initialMinutes}) {
  if (context.useGlass) {
    return showAdaptiveSheet<int>(
      context: context,
      builder: (_) => _WheelSheet(initialMinutes: initialMinutes),
    );
  }
  return showTimePicker(
    context: context,
    helpText: 'Reminder time',
    initialTime: TimeOfDay(hour: initialMinutes ~/ 60, minute: initialMinutes % 60),
  ).then((t) => t == null ? null : t.hour * 60 + t.minute);
}

class _WheelSheet extends StatefulWidget {
  const _WheelSheet({required this.initialMinutes});

  final int initialMinutes;

  @override
  State<_WheelSheet> createState() => _WheelSheetState();
}

class _WheelSheetState extends State<_WheelSheet> {
  late int _minutes = widget.initialMinutes;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reminder time', style: context.text.titleLarge),
        const SizedBox(height: Insets.xs),
        SizedBox(
          height: 200,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.time,
            use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
            initialDateTime: DateTime(2024, 1, 1, widget.initialMinutes ~/ 60, widget.initialMinutes % 60),
            onDateTimeChanged: (d) => _minutes = d.hour * 60 + d.minute,
          ),
        ),
        const SizedBox(height: Insets.sm),
        HaldenButton(label: 'Save', onPressed: () => Navigator.of(context, rootNavigator: true).pop(_minutes)),
      ],
    );
  }
}
