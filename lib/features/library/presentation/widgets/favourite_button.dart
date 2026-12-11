import 'package:halden/core/haptics/haptics.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Round heart toggle that sits on top of an exercise thumbnail. Saved state
/// is carried by a mint fill (not colour alone: the heart also turns solid).
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({required this.saved, required this.onToggle, this.size = 36, super.key});

  final bool saved;
  final VoidCallback onToggle;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: saved,
      label: saved ? 'Remove from saved' : 'Save exercise',
      excludeSemantics: true,
      button: true,
      child: Pressable(
        haptic: false,
        onTap: () {
          Haptics.toggle();
          onToggle();
        },
        // Keep a 44 pt touch target around the visual circle.
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedContainer(
              duration: Motion.fast,
              curve: Motion.easeOut,
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: saved ? BrandColors.mint : Colors.black.withValues(alpha: 0.28),
              ),
              child: AnimatedSwitcher(
                duration: Motion.fast,
                switchInCurve: Motion.easeOut,
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: Tween<double>(begin: 0.7, end: 1).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  LucideIcons.heart,
                  key: ValueKey(saved),
                  size: size * 0.5,
                  color: saved ? BrandColors.forestDeep : BrandColors.offWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
