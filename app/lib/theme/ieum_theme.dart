import 'package:flutter/material.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class IeumTheme {
  IeumTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: IeumColors.indigoDeep,
      surface: IeumColors.cream,
      primary: IeumColors.indigoDeep,
      onPrimary: IeumColors.cream,
      secondary: IeumColors.sand,
      onSecondary: IeumColors.indigoDeep,
      tertiary: IeumColors.gold,
      onSurface: IeumColors.indigoDeep,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: IeumColors.cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: IeumColors.indigoDeep,
        foregroundColor: IeumColors.cream,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: IeumTypography.displayFontFamily,
          fontSize: IeumTypography.titleSize,
          color: IeumColors.indigoDeep,
        ),
        titleMedium: TextStyle(
          fontSize: IeumTypography.headingSize,
          fontWeight: FontWeight.w600,
          color: IeumColors.indigoDeep,
        ),
        bodyMedium: TextStyle(
          fontSize: IeumTypography.bodySize,
          color: IeumColors.indigoRight,
        ),
        bodySmall: TextStyle(
          fontSize: IeumTypography.captionSize,
          color: IeumColors.indigoRight,
        ),
      ),
      cardTheme: CardThemeData(
        color: IeumColors.sand,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(IeumSpacing.cardRadius),
        ),
      ),
    );
  }
}
