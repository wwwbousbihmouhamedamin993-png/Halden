import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the Material theme for both platforms. Glass widgets on iOS pick
/// up `colorScheme.primary` through the Cupertino bridge in `app.dart`.
abstract final class AppTheme {
  static const fontFamily = 'Manrope';

  static ThemeData light() => _build(HaldenColors.light, Brightness.light);
  static ThemeData dark() => _build(HaldenColors.dark, Brightness.dark);

  static ThemeData _build(HaldenColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: c.onBrand,
      secondary: c.accent,
      onSecondary: c.onAccent,
      error: c.danger,
      onError: BrandColors.white,
      surface: c.background,
      onSurface: c.textPrimary,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceMuted,
      surfaceContainerHighest: c.surfaceMuted,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.border,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: c.textPrimary,
    );

    final text = _textTheme(c);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      splashFactory: InkSparkle.splashFactory,
      extensions: [c],
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: brightness == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.accentSoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: states.contains(WidgetState.selected) ? c.textPrimary : c.textSecondary,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) =>
              IconThemeData(size: 22, color: states.contains(WidgetState.selected) ? c.textPrimary : c.textSecondary),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: Radii.card),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onBrand : c.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.brand : c.surfaceMuted),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          side: WidgetStatePropertyAll(BorderSide(color: c.border)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.brand : c.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.onBrand : c.textPrimary,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        textColor: c.textPrimary,
        titleTextStyle: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
        subtitleTextStyle: text.bodySmall,
        contentPadding: const EdgeInsets.symmetric(horizontal: Insets.md),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceMuted,
        border: const OutlineInputBorder(borderRadius: Radii.button, borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.md),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.hero,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.onHero),
        shape: const RoundedRectangleBorder(borderRadius: Radii.button),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(HaldenColors c) {
    TextStyle style(double size, FontWeight weight, {double? height, double spacing = 0, Color? color}) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: color ?? c.textPrimary,
    );

    return TextTheme(
      displaySmall: style(34, FontWeight.w800, height: 1.1, spacing: -0.8),
      headlineLarge: style(30, FontWeight.w800, height: 1.15, spacing: -0.6),
      headlineMedium: style(26, FontWeight.w800, height: 1.15, spacing: -0.5),
      headlineSmall: style(22, FontWeight.w700, height: 1.2, spacing: -0.3),
      titleLarge: style(19, FontWeight.w700, height: 1.25, spacing: -0.2),
      titleMedium: style(16, FontWeight.w700, height: 1.3),
      titleSmall: style(14, FontWeight.w700, height: 1.3),
      bodyLarge: style(16, FontWeight.w500, height: 1.45),
      bodyMedium: style(14, FontWeight.w500, height: 1.45, color: c.textSecondary),
      bodySmall: style(12.5, FontWeight.w500, height: 1.4, color: c.textSecondary),
      labelLarge: style(15, FontWeight.w700, spacing: 0.1),
      labelMedium: style(12.5, FontWeight.w700, spacing: 0.2),
      labelSmall: style(11, FontWeight.w700, spacing: 0.8, color: c.textSecondary),
    );
  }
}
