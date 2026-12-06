import 'dart:async';

import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Lightweight top toast: a forest pill that enters and exits from the top
/// (spatially consistent), auto-dismisses, and replaces any visible toast.
abstract final class Toast {
  static OverlayEntry? _current;
  static Timer? _timer;

  static void show(BuildContext context, String message, {IconData icon = LucideIcons.circleCheck}) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _dismiss();
    final key = GlobalKey<_ToastViewState>();
    final entry = OverlayEntry(
      builder: (_) => _ToastView(key: key, message: message, icon: icon),
    );
    _current = entry;
    overlay.insert(entry);
    _timer = Timer(const Duration(milliseconds: 2600), () async {
      await key.currentState?.hide();
      if (_current == entry) _dismiss();
    });
  }

  static void _dismiss() {
    _timer?.cancel();
    _current?.remove();
    _current = null;
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({required this.message, required this.icon, super.key});

  final String message;
  final IconData icon;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
    reverseDuration: const Duration(milliseconds: 280),
  )..forward();

  Future<void> hide() => _c.reverse();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final curved = CurvedAnimation(parent: _c, curve: Motion.easeOut);
    return Positioned(
      top: MediaQuery.paddingOf(context).top + Insets.xs,
      left: Insets.gutter,
      right: Insets.gutter,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: Offset(0, reduced ? 0 : -1.2), end: Offset.zero).animate(curved),
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: Material(
                  color: BrandColors.forest,
                  elevation: 6,
                  shadowColor: Colors.black26,
                  shape: const StadiumBorder(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.icon, size: 16, color: BrandColors.mint),
                        const SizedBox(width: Insets.xs),
                        Flexible(
                          child: Text(
                            widget.message,
                            style: context.text.bodySmall!.copyWith(
                              color: BrandColors.offWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
