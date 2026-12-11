import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassAppBar, GlassIconButton, GlassScaffold;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom space a tab page must leave so content clears the navigation bar.
/// Provided by the app shell; zero outside it.
class ShellInsets extends InheritedWidget {
  const ShellInsets({required this.bottom, required super.child, super.key});

  final double bottom;

  static double bottomOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellInsets>()?.bottom ?? 0;

  @override
  bool updateShouldNotify(ShellInsets old) => old.bottom != bottom;
}

/// Root page of a bottom tab.
///
/// * iOS: large title header that scrolls with content; the floating glass
///   tab bar sits on top of the content.
/// * Android (One UI): extended app bar — the title lives in the upper third
///   of the screen and collapses into a compact toolbar while scrolling, so
///   content and actions stay in thumb reach.
class TabPage extends StatelessWidget {
  const TabPage({
    required this.title,
    required this.slivers,
    this.eyebrow,
    this.actions = const [],
    this.controller,
    super.key,
  });

  final String title;
  final String? eyebrow;
  final List<Widget> actions;
  final List<Widget> slivers;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final bottom = ShellInsets.bottomOf(context) + Insets.xl;
    final content = [...slivers, SliverToBoxAdapter(child: SizedBox(height: bottom))];

    if (context.useGlass) {
      // Material (not ColoredBox) so text fields and ink work under glass chrome.
      return Material(
        color: context.colors.background,
        child: CustomScrollView(
          controller: controller,
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverToBoxAdapter(
                child: _LargeTitle(title: title, eyebrow: eyebrow, actions: actions),
              ),
            ),
            ...content,
          ],
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        controller: controller,
        slivers: [
          OneUiAppBar(title: title, eyebrow: eyebrow, actions: actions),
          ...content,
        ],
      ),
    );
  }
}

class _LargeTitle extends StatelessWidget {
  const _LargeTitle({required this.title, this.eyebrow, this.actions = const []});

  final String title;
  final String? eyebrow;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.md, Insets.gutter, Insets.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[Text(eyebrow!, style: context.text.labelSmall), const SizedBox(height: 4)],
                Semantics(header: true, child: Text(title, style: context.text.headlineLarge)),
              ],
            ),
          ),
          for (final a in actions)
            Padding(
              padding: const EdgeInsets.only(left: Insets.xs),
              child: a,
            ),
        ],
      ),
    );
  }
}

/// One UI style extended app bar: tall expanded area with a large title,
/// collapsing to a regular toolbar title.
class OneUiAppBar extends StatelessWidget {
  const OneUiAppBar({required this.title, this.eyebrow, this.actions = const [], this.leading, super.key});

  final String title;
  final String? eyebrow;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final expanded = (height * 0.3).clamp(200.0, 300.0);
    final c = context.colors;
    return SliverAppBar(
      pinned: true,
      expandedHeight: expanded,
      leading: leading,
      automaticallyImplyLeading: leading == null,
      backgroundColor: c.background,
      actions: [
        ...actions,
        const SizedBox(width: Insets.xs),
      ],
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final top = MediaQuery.paddingOf(context).top;
          final t = ((constraints.maxHeight - top - kToolbarHeight) / (expanded - kToolbarHeight)).clamp(0.0, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              // Expanded large title, centred like One UI.
              Opacity(
                opacity: Curves.easeOut.transform(t),
                child: Padding(
                  padding: EdgeInsets.only(top: top, left: Insets.xl, right: Insets.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: context.text.headlineLarge!.copyWith(fontSize: 32),
                        ),
                      ),
                      if (eyebrow != null) ...[
                        const SizedBox(height: Insets.xs),
                        Text(eyebrow!, style: context.text.bodyMedium, textAlign: TextAlign.center),
                      ],
                    ],
                  ),
                ),
              ),
              // Collapsed toolbar title.
              Positioned(
                left: leading == null && !Navigator.of(context).canPop() ? Insets.gutter : 72,
                right: 120,
                top: top,
                height: kToolbarHeight,
                child: Opacity(
                  opacity: (1 - t * 2.5).clamp(0, 1),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(title, style: context.text.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Pushed (non-tab) page with a back button.
///
/// * iOS: [GlassScaffold] with a floating glass navigation bar; content
///   scrolls beneath it.
/// * Android: One UI extended app bar.
class DetailPage extends StatelessWidget {
  const DetailPage({
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.largeTitle = true,
    super.key,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;

  /// When false (e.g. media-led pages) the title only shows in the bar.
  final bool largeTitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomPad = MediaQuery.paddingOf(context).bottom + Insets.xl;

    if (context.useGlass) {
      final top = MediaQuery.paddingOf(context).top + 44 + Insets.xs;
      return GlassScaffold(
        backgroundColor: c.background,
        appBar: GlassAppBar(
          title: Text(title, style: context.text.titleMedium),
          leading: Navigator.of(context).canPop()
              ? GlassIconButton(
                  icon: Icon(LucideIcons.chevronLeft, color: c.textPrimary),
                  onPressed: () => Navigator.of(context).maybePop(),
                  semanticLabel: 'Back',
                )
              : null,
          actions: actions,
        ),
        // GlassScaffold has no Material; text fields and ink need one.
        body: Material(
          type: MaterialType.transparency,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: SizedBox(height: top)),
              if (largeTitle)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Insets.gutter, Insets.xs, Insets.gutter, Insets.lg),
                    child: Semantics(header: true, child: Text(title, style: context.text.headlineMedium)),
                  ),
                ),
              ...slivers,
              SliverToBoxAdapter(child: SizedBox(height: bottomPad)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          if (largeTitle)
            OneUiAppBar(title: title, actions: actions)
          else
            SliverAppBar(pinned: true, title: Text(title), actions: actions),
          ...slivers,
          SliverToBoxAdapter(child: SizedBox(height: bottomPad)),
        ],
      ),
    );
  }
}
