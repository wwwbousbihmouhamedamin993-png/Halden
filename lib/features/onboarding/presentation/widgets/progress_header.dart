import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Back button + slim progress bar that sit above every question screen.
class ProgressHeader extends StatelessWidget {
  const ProgressHeader({required this.progress, required this.canGoBack, required this.onBack, this.accent, super.key});

  final double progress;
  final bool canGoBack;
  final VoidCallback onBack;

  /// Bar fill; defaults to the brand colour.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: Insets.xs),
          SizedBox.square(
            dimension: 44,
            child: AnimatedOpacity(
              duration: Motion.fast,
              opacity: canGoBack ? 1 : 0,
              child: IgnorePointer(
                ignoring: !canGoBack,
                child: Pressable(
                  onTap: onBack,
                  semanticLabel: 'Back',
                  child: Center(child: Icon(LucideIcons.chevronLeft, size: 24, color: c.textPrimary)),
                ),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              label: 'Progress',
              value: '${(progress * 100).round()} percent',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.pill),
                child: SizedBox(
                  height: 4,
                  child: Stack(
                    children: [
                      ColoredBox(color: c.surfaceMuted, child: const SizedBox.expand()),
                      AnimatedFractionallySizedBox(
                        duration: Motion.expressive,
                        curve: Motion.easeOut,
                        widthFactor: progress.clamp(0.0, 1.0),
                        child: ColoredBox(color: accent ?? c.brand, child: const SizedBox.expand()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: Insets.xs + 44),
        ],
      ),
    );
  }
}
