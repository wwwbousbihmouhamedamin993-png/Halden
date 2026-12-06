import 'package:material_ui/material_ui.dart';

/// 4-pt spacing scale. Use these instead of magic numbers.
abstract final class Insets {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal page gutter.
  static const double gutter = 20;
  static const page = EdgeInsets.symmetric(horizontal: gutter);
}

/// Corner radii. Cards use continuous-feeling large radii to match iOS.
abstract final class Radii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;

  static const card = BorderRadius.all(Radius.circular(lg));
  static const button = BorderRadius.all(Radius.circular(md + 2));
}
