import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/adaptive_dialogs.dart';
import 'package:halden/core/widgets/halden_button.dart';
import 'package:halden/core/widgets/hold_to_confirm_button.dart';
import 'package:material_ui/material_ui.dart';

/// Sheet that asks the user to press and hold before everything is erased.
/// Resolves to true once confirmed.
Future<bool> confirmDeleteAllData(BuildContext context) async {
  final result = await showAdaptiveSheet<bool>(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Delete all data?', style: ctx.text.titleLarge),
        const SizedBox(height: Insets.xs),
        Text(
          'This erases your progress, check-ins, profile, photo and preferences from this device, then returns you to '
          'the start. It can’t be undone.',
          style: ctx.text.bodyMedium,
        ),
        const SizedBox(height: Insets.lg),
        HoldToConfirmButton(
          label: 'Hold to delete everything',
          holdingLabel: 'Deleting…',
          onConfirmed: () => Navigator.of(ctx, rootNavigator: true).pop(true),
        ),
        const SizedBox(height: Insets.xs),
        HaldenButton.ghost(label: 'Keep my data', onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(false)),
      ],
    ),
  );
  return result ?? false;
}
