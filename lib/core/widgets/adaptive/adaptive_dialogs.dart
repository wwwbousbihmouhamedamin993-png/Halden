import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassDialog, GlassDialogAction, GlassModalSheet, GlassSheetDetent, GlassSurfaceStyle;
import 'package:material_ui/material_ui.dart';

/// Bottom sheet sized to its content. Liquid Glass sheet on iOS, Material 3
/// modal sheet on Android. [builder] should return a `Column` with
/// `mainAxisSize: MainAxisSize.min` (scroll views must be wrapped in
/// `Flexible`).
Future<T?> showAdaptiveSheet<T>({required BuildContext context, required WidgetBuilder builder}) {
  Widget body(BuildContext ctx) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        Insets.gutter,
        ctx.useGlass ? Insets.xl : 0,
        Insets.gutter,
        Insets.md + MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: builder(ctx),
    ),
  );

  if (context.useGlass) {
    return GlassModalSheet.show<T>(
      context: context,
      useRootNavigator: true,
      detents: const {GlassSheetDetent.fitted},
      surfaceStyle: GlassSurfaceStyle.solid,
      expandedColor: context.colors.surface,
      expandedDarkColor: context.colors.surface,
      builder: (ctx) => Material(type: MaterialType.transparency, child: body(ctx)),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: body,
  );
}

/// Confirmation dialog. Returns `true` when the confirm action is chosen.
Future<bool> showAdaptiveConfirm({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  if (context.useGlass) {
    final result = await GlassDialog.show<bool>(
      context: context,
      title: title,
      message: message,
      barrierDismissible: true,
      actions: [
        GlassDialogAction(label: cancelLabel, onPressed: () => Navigator.of(context, rootNavigator: true).pop(false)),
        GlassDialogAction(
          label: confirmLabel,
          isPrimary: !destructive,
          isDestructive: destructive,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );
    return result ?? false;
  }
  final c = context.colors;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel, style: TextStyle(color: c.textSecondary)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel, style: TextStyle(color: destructive ? c.danger : c.brand)),
        ),
      ],
    ),
  );
  return result ?? false;
}
