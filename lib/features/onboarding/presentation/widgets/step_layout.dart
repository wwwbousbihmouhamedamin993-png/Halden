import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/surfaces.dart';
import 'package:halden/features/onboarding/presentation/widgets/enter.dart';
import 'package:material_ui/material_ui.dart';

/// Standard onboarding screen: staggered header + scrollable body with a
/// pinned footer. The footer rides above the keyboard, the body scrolls when
/// the keyboard or large text leaves too little room.
class StepLayout extends StatelessWidget {
  const StepLayout({
    required this.children,
    this.eyebrow,
    this.title,
    this.subtitle,
    this.eyebrowColor,
    this.footer,
    this.header,
    super.key,
  });

  final String? eyebrow;
  final String? title;
  final String? subtitle;
  final Color? eyebrowColor;

  /// Shown above the eyebrow (illustrations).
  final Widget? header;
  final List<Widget> children;

  /// Pinned bottom actions.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    var i = 0;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xs, Insets.gutter, Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (header != null) Enter(index: i++, child: header!),
                if (eyebrow != null) ...[
                  Enter(
                    index: i++,
                    child: Eyebrow(eyebrow!, color: eyebrowColor ?? context.colors.textSecondary),
                  ),
                  const SizedBox(height: Insets.xs),
                ],
                if (title != null)
                  Enter(
                    index: i++,
                    child: Semantics(header: true, child: Text(title!, style: context.text.headlineMedium)),
                  ),
                if (subtitle != null) ...[
                  const SizedBox(height: Insets.xs + 2),
                  Enter(
                    index: i++,
                    child: Text(
                      subtitle!,
                      style: context.text.bodyLarge!.copyWith(color: context.colors.textSecondary),
                    ),
                  ),
                ],
                if (title != null || subtitle != null) const SizedBox(height: Insets.xl),
                for (final child in children) Enter(index: i++, child: child),
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xs, Insets.gutter, Insets.md),
            child: footer,
          ),
      ],
    );
  }
}
