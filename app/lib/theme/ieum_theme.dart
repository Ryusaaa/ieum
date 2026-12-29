import 'package:flutter/material.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class IeumTheme {
  IeumTheme._();

  static final ThemeData _light = _createLight();
  static final ThemeData _dark = _createDark();
  static final ThemeData _sky = _createSky();

  static ThemeData light() => _light;

  static ThemeData dark() => _dark;

  static ThemeData sky() => _sky;

  static ThemeData _createLight() {
    final tokens = IeumThemeTokens.light();
    const scheme = ColorScheme.light(
      surface: IeumColors.surface,
      onSurface: IeumColors.ink,
      onSurfaceVariant: IeumColors.inkSoft,
      primary: IeumColors.clay,
      onPrimary: IeumColors.surface,
      secondary: IeumColors.ink,
      onSecondary: IeumColors.surface,
      tertiary: IeumColors.ochre,
      onTertiary: IeumColors.ink,
      error: IeumColors.clay,
      onError: IeumColors.surface,
      outline: IeumColors.sand,
    );
    return _buildTheme(
      brightness: Brightness.light,
      scheme: scheme,
      tokens: tokens,
      appBarBackground: IeumColors.ink,
      appBarForeground: IeumColors.surface,
    );
  }

  static ThemeData _createDark() {
    final tokens = IeumThemeTokens.dark();
    const scheme = ColorScheme.dark(
      surface: IeumColors.nightSurface,
      onSurface: IeumColors.paper,
      onSurfaceVariant: IeumColors.sand,
      primary: IeumColors.clay,
      onPrimary: IeumColors.surface,
      secondary: IeumColors.inkMuted,
      onSecondary: IeumColors.surface,
      tertiary: IeumColors.ochre,
      onTertiary: IeumColors.ink,
      error: IeumColors.clay,
      onError: IeumColors.surface,
      outline: IeumColors.nightBorder,
    );
    return _buildTheme(
      brightness: Brightness.dark,
      scheme: scheme,
      tokens: tokens,
      appBarBackground: IeumColors.nightSurface,
      appBarForeground: IeumColors.paper,
    );
  }

  static ThemeData _createSky() {
    final tokens = IeumThemeTokens.sky();
    const scheme = ColorScheme.light(
      surface: IeumColors.skySurface,
      onSurface: IeumColors.skyInk,
      onSurfaceVariant: IeumColors.skyInkSoft,
      primary: IeumColors.skyPrimary,
      onPrimary: IeumColors.skySurface,
      secondary: IeumColors.skyInk,
      onSecondary: IeumColors.skySurface,
      tertiary: IeumColors.ochre,
      onTertiary: IeumColors.skyInk,
      error: IeumColors.clay,
      onError: IeumColors.skySurface,
      outline: IeumColors.skyBorder,
    );
    return _buildTheme(
      brightness: Brightness.light,
      scheme: scheme,
      tokens: tokens,
      appBarBackground: IeumColors.skyBanner,
      appBarForeground: IeumColors.skySurface,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme scheme,
    required IeumThemeTokens tokens,
    required Color appBarBackground,
    required Color appBarForeground,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: IeumTypography.uiFontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.background,
      extensions: <ThemeExtension<dynamic>>[tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: IeumElevation.none,
        scrolledUnderElevation: IeumElevation.none,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: IeumElevation.subtle,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontFamily: IeumTypography.displayFontFamily,
          fontSize: IeumTypography.titleSize,
          color: tokens.textPrimary,
        ),
        headlineSmall: TextStyle(
          fontFamily: IeumTypography.displayFontFamily,
          fontSize: IeumTypography.headingSize,
          color: tokens.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: IeumTypography.uiFontFamily,
          fontSize: IeumTypography.headingSize,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
        ),
        titleSmall: TextStyle(
          fontFamily: IeumTypography.uiFontFamily,
          fontSize: IeumTypography.bodySize,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: IeumTypography.uiFontFamily,
          fontSize: IeumTypography.bodySize,
          color: tokens.textPrimary,
        ),
        bodySmall: TextStyle(
          fontFamily: IeumTypography.uiFontFamily,
          fontSize: IeumTypography.captionSize,
          color: tokens.textSecondary,
        ),
        labelMedium: TextStyle(
          fontFamily: IeumTypography.uiFontFamily,
          fontSize: IeumTypography.captionSize,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
        ),
        labelSmall: TextStyle(
          fontFamily: IeumTypography.uiFontFamily,
          fontSize: IeumTypography.labelSize,
          fontWeight: FontWeight.w600,
          color: tokens.textSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: IeumElevation.none,
        shadowColor: IeumColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          side: BorderSide(
            color: tokens.border,
            width: tokens.cardBorderWidth,
          ),
        ),
      ),
    );
  }
}
