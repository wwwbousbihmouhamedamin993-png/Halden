import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/toast.dart';
import 'package:halden/features/settings/application/external_links.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Vertical stack of settings blocks with consistent section spacing, as a
/// single sliver for `DetailPage`.
class SettingsBody extends StatelessWidget {
  const SettingsBody({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: children.length,
      itemBuilder: (_, i) => children[i],
      separatorBuilder: (_, _) => const SizedBox(height: Insets.xl),
    );
  }
}

/// Opens [uri] externally, with a calm fallback toast.
Future<void> launchOrToast(BuildContext context, Uri uri, {String failure = 'Couldn’t open that right now.'}) async {
  final ok = await openExternal(uri);
  if (!ok && context.mounted) Toast.show(context, failure, icon: LucideIcons.info);
}

/// Small caption paragraph used under sections.
class SettingsCaption extends StatelessWidget {
  const SettingsCaption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.gutter + Insets.xs),
      child: Text(text, style: context.text.bodySmall),
    );
  }
}

/// Section title row for custom (non-tile) sections, matching the grouped
/// list header typography.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(_inset(context) + Insets.md, 0, Insets.gutter, Insets.xs),
      child: Semantics(header: true, child: Text(title.toUpperCase(), style: context.text.labelSmall)),
    );
  }
}

/// Horizontal inset matching `SettingsSection` (glass sections sit further in).
double _inset(BuildContext context) => context.useGlass ? Insets.xxl : Insets.md;

/// Aligns custom (non-tile) blocks with the grouped sections.
class SettingsInset extends StatelessWidget {
  const SettingsInset({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: _inset(context)),
    child: child,
  );
}
