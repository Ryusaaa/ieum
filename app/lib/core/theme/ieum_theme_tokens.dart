import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

@immutable
class IeumThemeTokens extends ThemeExtension<IeumThemeTokens> {
  const IeumThemeTokens({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.primaryAction,
    required this.primaryActionBorder,
    required this.onPrimaryAction,
    required this.secondaryAction,
    required this.secondaryActionBorder,
    required this.onSecondaryAction,
    required this.bannerBackground,
    required this.bannerBorder,
    required this.onBannerPrimary,
    required this.onBannerAccent,
    required this.badgeAccent,
    required this.badgeAccentBorder,
    required this.onBadgeAccent,
    required this.successFill,
    required this.successBorder,
    required this.onSuccessFill,
    required this.successText,
    required this.dangerFill,
    required this.dangerBorder,
    required this.onDangerFill,
    required this.dangerText,
    required this.cardRadius,
    required this.controlRadius,
    required this.cardBorderWidth,
    required this.raisedDepth,
  });

  factory IeumThemeTokens.light() {
    return const IeumThemeTokens(
      isDark: false,
      background: IeumColors.paper,
      surface: IeumColors.surface,
      surfaceMuted: IeumColors.paper,
      border: IeumColors.sand,
      textPrimary: IeumColors.ink,
      textSecondary: IeumColors.inkSoft,
      primaryAction: IeumColors.clay,
      primaryActionBorder: IeumColors.clayDark,
      onPrimaryAction: IeumColors.surface,
      secondaryAction: IeumColors.ink,
      secondaryActionBorder: IeumColors.inkDeep,
      onSecondaryAction: IeumColors.surface,
      bannerBackground: IeumColors.ink,
      bannerBorder: IeumColors.inkDeep,
      onBannerPrimary: IeumColors.surface,
      onBannerAccent: IeumColors.ochre,
      badgeAccent: IeumColors.ochre,
      badgeAccentBorder: IeumColors.ochreDark,
      onBadgeAccent: IeumColors.ink,
      successFill: IeumColors.moss,
      successBorder: IeumColors.mossDark,
      onSuccessFill: IeumColors.ink,
      successText: IeumColors.mossDark,
      dangerFill: IeumColors.clay,
      dangerBorder: IeumColors.clayDark,
      onDangerFill: IeumColors.surface,
      dangerText: IeumColors.clay,
      cardRadius: IeumRadius.m,
      controlRadius: IeumRadius.s,
      cardBorderWidth: IeumElevation.subtle,
      raisedDepth: IeumElevation.raised,
    );
  }

  factory IeumThemeTokens.dark() {
    return const IeumThemeTokens(
      isDark: true,
      background: IeumColors.night,
      surface: IeumColors.nightSurface,
      surfaceMuted: IeumColors.night,
      border: IeumColors.nightBorder,
      textPrimary: IeumColors.paper,
      textSecondary: IeumColors.sand,
      primaryAction: IeumColors.clay,
      primaryActionBorder: IeumColors.clayDark,
      onPrimaryAction: IeumColors.surface,
      secondaryAction: IeumColors.inkMuted,
      secondaryActionBorder: IeumColors.nightBorder,
      onSecondaryAction: IeumColors.surface,
      bannerBackground: IeumColors.nightSurface,
      bannerBorder: IeumColors.nightBorder,
      onBannerPrimary: IeumColors.paper,
      onBannerAccent: IeumColors.ochre,
      badgeAccent: IeumColors.ochre,
      badgeAccentBorder: IeumColors.ochreDark,
      onBadgeAccent: IeumColors.ink,
      successFill: IeumColors.moss,
      successBorder: IeumColors.mossDark,
      onSuccessFill: IeumColors.ink,
      successText: IeumColors.moss,
      dangerFill: IeumColors.clay,
      dangerBorder: IeumColors.clayDark,
      onDangerFill: IeumColors.surface,
      dangerText: IeumColors.ochre,
      cardRadius: IeumRadius.m,
      controlRadius: IeumRadius.s,
      cardBorderWidth: IeumElevation.subtle,
      raisedDepth: IeumElevation.raised,
    );
  }

  factory IeumThemeTokens.sky() {
    return const IeumThemeTokens(
      isDark: false,
      background: IeumColors.skyPaper,
      surface: IeumColors.skySurface,
      surfaceMuted: IeumColors.skyMuted,
      border: IeumColors.skyBorder,
      textPrimary: IeumColors.skyInk,
      textSecondary: IeumColors.skyInkSoft,
      primaryAction: IeumColors.skyPrimary,
      primaryActionBorder: IeumColors.skyPrimaryDark,
      onPrimaryAction: IeumColors.skySurface,
      secondaryAction: IeumColors.skyInk,
      secondaryActionBorder: IeumColors.skyInkDeep,
      onSecondaryAction: IeumColors.skySurface,
      bannerBackground: IeumColors.skyBanner,
      bannerBorder: IeumColors.skyBannerDark,
      onBannerPrimary: IeumColors.skySurface,
      onBannerAccent: IeumColors.ochre,
      badgeAccent: IeumColors.ochre,
      badgeAccentBorder: IeumColors.ochreDark,
      onBadgeAccent: IeumColors.skyInk,
      successFill: IeumColors.moss,
      successBorder: IeumColors.mossDark,
      onSuccessFill: IeumColors.skyInk,
      successText: IeumColors.mossDark,
      dangerFill: IeumColors.clay,
      dangerBorder: IeumColors.clayDark,
      onDangerFill: IeumColors.skySurface,
      dangerText: IeumColors.clay,
      cardRadius: IeumRadius.m,
      controlRadius: IeumRadius.s,
      cardBorderWidth: IeumElevation.subtle,
      raisedDepth: IeumElevation.raised,
    );
  }

  final bool isDark;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color primaryAction;
  final Color primaryActionBorder;
  final Color onPrimaryAction;
  final Color secondaryAction;
  final Color secondaryActionBorder;
  final Color onSecondaryAction;
  final Color bannerBackground;
  final Color bannerBorder;
  final Color onBannerPrimary;
  final Color onBannerAccent;
  final Color badgeAccent;
  final Color badgeAccentBorder;
  final Color onBadgeAccent;
  final Color successFill;
  final Color successBorder;
  final Color onSuccessFill;
  final Color successText;
  final Color dangerFill;
  final Color dangerBorder;
  final Color onDangerFill;
  final Color dangerText;
  final double cardRadius;
  final double controlRadius;
  final double cardBorderWidth;
  final double raisedDepth;

  @override
  IeumThemeTokens copyWith({
    bool? isDark,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? primaryAction,
    Color? primaryActionBorder,
    Color? onPrimaryAction,
    Color? secondaryAction,
    Color? secondaryActionBorder,
    Color? onSecondaryAction,
    Color? bannerBackground,
    Color? bannerBorder,
    Color? onBannerPrimary,
    Color? onBannerAccent,
    Color? badgeAccent,
    Color? badgeAccentBorder,
    Color? onBadgeAccent,
    Color? successFill,
    Color? successBorder,
    Color? onSuccessFill,
    Color? successText,
    Color? dangerFill,
    Color? dangerBorder,
    Color? onDangerFill,
    Color? dangerText,
    double? cardRadius,
    double? controlRadius,
    double? cardBorderWidth,
    double? raisedDepth,
  }) {
    return IeumThemeTokens(
      isDark: isDark ?? this.isDark,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      primaryAction: primaryAction ?? this.primaryAction,
      primaryActionBorder: primaryActionBorder ?? this.primaryActionBorder,
      onPrimaryAction: onPrimaryAction ?? this.onPrimaryAction,
      secondaryAction: secondaryAction ?? this.secondaryAction,
      secondaryActionBorder:
          secondaryActionBorder ?? this.secondaryActionBorder,
      onSecondaryAction: onSecondaryAction ?? this.onSecondaryAction,
      bannerBackground: bannerBackground ?? this.bannerBackground,
      bannerBorder: bannerBorder ?? this.bannerBorder,
      onBannerPrimary: onBannerPrimary ?? this.onBannerPrimary,
      onBannerAccent: onBannerAccent ?? this.onBannerAccent,
      badgeAccent: badgeAccent ?? this.badgeAccent,
      badgeAccentBorder: badgeAccentBorder ?? this.badgeAccentBorder,
      onBadgeAccent: onBadgeAccent ?? this.onBadgeAccent,
      successFill: successFill ?? this.successFill,
      successBorder: successBorder ?? this.successBorder,
      onSuccessFill: onSuccessFill ?? this.onSuccessFill,
      successText: successText ?? this.successText,
      dangerFill: dangerFill ?? this.dangerFill,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      onDangerFill: onDangerFill ?? this.onDangerFill,
      dangerText: dangerText ?? this.dangerText,
      cardRadius: cardRadius ?? this.cardRadius,
      controlRadius: controlRadius ?? this.controlRadius,
      cardBorderWidth: cardBorderWidth ?? this.cardBorderWidth,
      raisedDepth: raisedDepth ?? this.raisedDepth,
    );
  }

  @override
  IeumThemeTokens lerp(ThemeExtension<IeumThemeTokens>? other, double t) {
    if (other is! IeumThemeTokens) {
      return this;
    }
    return IeumThemeTokens(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primaryAction: Color.lerp(primaryAction, other.primaryAction, t)!,
      primaryActionBorder:
          Color.lerp(primaryActionBorder, other.primaryActionBorder, t)!,
      onPrimaryAction: Color.lerp(onPrimaryAction, other.onPrimaryAction, t)!,
      secondaryAction: Color.lerp(secondaryAction, other.secondaryAction, t)!,
      secondaryActionBorder:
          Color.lerp(secondaryActionBorder, other.secondaryActionBorder, t)!,
      onSecondaryAction:
          Color.lerp(onSecondaryAction, other.onSecondaryAction, t)!,
      bannerBackground:
          Color.lerp(bannerBackground, other.bannerBackground, t)!,
      bannerBorder: Color.lerp(bannerBorder, other.bannerBorder, t)!,
      onBannerPrimary: Color.lerp(onBannerPrimary, other.onBannerPrimary, t)!,
      onBannerAccent: Color.lerp(onBannerAccent, other.onBannerAccent, t)!,
      badgeAccent: Color.lerp(badgeAccent, other.badgeAccent, t)!,
      badgeAccentBorder:
          Color.lerp(badgeAccentBorder, other.badgeAccentBorder, t)!,
      onBadgeAccent: Color.lerp(onBadgeAccent, other.onBadgeAccent, t)!,
      successFill: Color.lerp(successFill, other.successFill, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      onSuccessFill: Color.lerp(onSuccessFill, other.onSuccessFill, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      dangerFill: Color.lerp(dangerFill, other.dangerFill, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      onDangerFill: Color.lerp(onDangerFill, other.onDangerFill, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      controlRadius: lerpDouble(controlRadius, other.controlRadius, t)!,
      cardBorderWidth: lerpDouble(cardBorderWidth, other.cardBorderWidth, t)!,
      raisedDepth: lerpDouble(raisedDepth, other.raisedDepth, t)!,
    );
  }
}

extension IeumThemeContext on BuildContext {
  IeumThemeTokens get ieumTokens =>
      Theme.of(this).extension<IeumThemeTokens>() ?? IeumThemeTokens.light();
}
