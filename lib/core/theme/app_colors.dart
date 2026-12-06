import 'package:material_ui/material_ui.dart';

/// Raw Halden brand palette. Widgets should read semantic colours from
/// [HaldenColors] (via `context.colors`) rather than these constants, so
/// light and dark mode stay consistent.
abstract final class BrandColors {
  static const forest = Color(0xFF16423C);
  static const forestDeep = Color(0xFF0F312C);
  static const forestRaised = Color(0xFF1D5149);
  static const sage = Color(0xFF4F6F68);
  static const mist = Color(0xFFE2E6E1);
  static const mint = Color(0xFF5FBF8F);
  static const offWhite = Color(0xFFF5F6F2);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF14201D);
  static const nightForest = Color(0xFF0E1A18);
  static const nightSurface = Color(0xFF15241F);
  static const nightRaised = Color(0xFF1C2E29);
  static const nightBorder = Color(0xFF263A34);
  static const danger = Color(0xFFC4523E);
}

/// Semantic colour roles for the app. Exposed as a [ThemeExtension] so both
/// Material and glass widgets can share one source of truth.
@immutable
class HaldenColors extends ThemeExtension<HaldenColors> {
  const HaldenColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.brand,
    required this.onBrand,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.hero,
    required this.heroRaised,
    required this.onHero,
    required this.onHeroMuted,
    required this.danger,
  });

  /// Page background.
  final Color background;

  /// Cards and grouped sections.
  final Color surface;

  /// Inactive chips, tracks, empty grid cells.
  final Color surfaceMuted;

  /// Hairlines and card outlines.
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  /// Primary actions and headings (forest).
  final Color brand;
  final Color onBrand;

  /// Progress, highlights (mint). Never used for text on light backgrounds.
  final Color accent;
  final Color onAccent;
  final Color accentSoft;

  /// Deep forest "hero" surfaces: today's session, session player.
  final Color hero;
  final Color heroRaised;
  final Color onHero;
  final Color onHeroMuted;
  final Color danger;

  static const light = HaldenColors(
    background: BrandColors.offWhite,
    surface: BrandColors.white,
    surfaceMuted: BrandColors.mist,
    border: Color(0xFFE6E9E4),
    textPrimary: BrandColors.ink,
    textSecondary: BrandColors.sage,
    brand: BrandColors.forest,
    onBrand: BrandColors.white,
    accent: BrandColors.mint,
    onAccent: BrandColors.forestDeep,
    accentSoft: Color(0xFFDDF1E6),
    hero: BrandColors.forest,
    heroRaised: BrandColors.forestRaised,
    onHero: BrandColors.offWhite,
    onHeroMuted: Color(0xFFA9C4BC),
    danger: BrandColors.danger,
  );

  static const dark = HaldenColors(
    background: BrandColors.nightForest,
    surface: BrandColors.nightSurface,
    surfaceMuted: BrandColors.nightRaised,
    border: BrandColors.nightBorder,
    textPrimary: Color(0xFFEEF2EE),
    textSecondary: Color(0xFF93AAA3),
    brand: BrandColors.mint,
    onBrand: BrandColors.forestDeep,
    accent: BrandColors.mint,
    onAccent: BrandColors.forestDeep,
    accentSoft: Color(0xFF1E3B31),
    hero: BrandColors.forest,
    heroRaised: BrandColors.forestRaised,
    onHero: BrandColors.offWhite,
    onHeroMuted: Color(0xFFA9C4BC),
    danger: Color(0xFFE27762),
  );

  @override
  HaldenColors copyWith() => this;

  @override
  HaldenColors lerp(HaldenColors? other, double t) {
    if (other == null) return this;
    return HaldenColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      heroRaised: Color.lerp(heroRaised, other.heroRaised, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      onHeroMuted: Color.lerp(onHeroMuted, other.onHeroMuted, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}
