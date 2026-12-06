import 'package:material_ui/material_ui.dart';

/// Motion system. Exits are faster than entries; UI feedback stays under
/// 300 ms; expressive timing is reserved for rare moments (onboarding,
/// session complete, Day 90).
abstract final class Motion {
  /// Entering, exiting and UI feedback.
  static const Curve easeOut = Cubic(0.23, 1, 0.32, 1);

  /// On-screen movement and morphing.
  static const Curve easeInOut = Cubic(0.77, 0, 0.175, 1);

  /// iOS-like sheets and drawers.
  static const Curve drawer = Cubic(0.32, 0.72, 0, 1);

  static const press = Duration(milliseconds: 160);
  static const fast = Duration(milliseconds: 180);
  static const standard = Duration(milliseconds: 240);
  static const sheet = Duration(milliseconds: 360);
  static const expressive = Duration(milliseconds: 520);

  /// Stagger offsets for list entrances (non-uniform on purpose).
  static const stagger = [0, 45, 85, 120, 150, 175, 195, 210];

  static Duration staggerAt(int index) => Duration(milliseconds: stagger[index.clamp(0, stagger.length - 1)]);

  /// True when the OS asks for reduced motion.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
