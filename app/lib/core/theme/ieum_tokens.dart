import 'package:flutter/material.dart';
import 'package:ieum_app/core/theme/generated_tokens.dart';

export 'package:ieum_app/core/theme/ieum_theme_tokens.dart';

class IeumColors {
  IeumColors._();

  static const Color paper = GeneratedDesignTokens.paper;
  static const Color surface = GeneratedDesignTokens.surface;
  static const Color sand = GeneratedDesignTokens.sand;
  static const Color ink = GeneratedDesignTokens.ink;
  static const Color inkSoft = GeneratedDesignTokens.inkSoft;
  static const Color ochre = GeneratedDesignTokens.ochre;
  static const Color clay = GeneratedDesignTokens.clay;
  static const Color clayDark = GeneratedDesignTokens.clayDark;
  static const Color moss = GeneratedDesignTokens.moss;
  static const Color mossDark = GeneratedDesignTokens.mossDark;
  static const Color night = GeneratedDesignTokens.night;
  static const Color nightSurface = GeneratedDesignTokens.nightSurface;
  static const Color nightBorder = GeneratedDesignTokens.nightBorder;
  static const Color inkDeep = GeneratedDesignTokens.inkDeep;
  static const Color inkMuted = GeneratedDesignTokens.inkMuted;
  static const Color ochreDark = GeneratedDesignTokens.ochreDark;
  static const Color skyPaper = GeneratedDesignTokens.skyPaper;
  static const Color skySurface = GeneratedDesignTokens.skySurface;
  static const Color skyMuted = GeneratedDesignTokens.skyMuted;
  static const Color skyBorder = GeneratedDesignTokens.skyBorder;
  static const Color skyInk = GeneratedDesignTokens.skyInk;
  static const Color skyInkDeep = GeneratedDesignTokens.skyInkDeep;
  static const Color skyInkSoft = GeneratedDesignTokens.skyInkSoft;
  static const Color skyPrimary = GeneratedDesignTokens.skyPrimary;
  static const Color skyPrimaryDark = GeneratedDesignTokens.skyPrimaryDark;
  static const Color skyBanner = GeneratedDesignTokens.skyBanner;
  static const Color skyBannerDark = GeneratedDesignTokens.skyBannerDark;
  static const Color skinTone1 = Color(0xFFF3D7BE);
  static const Color skinTone2 = Color(0xFFDFB995);
  static const Color skinTone3 = Color(0xFFC99B72);
  static const Color skinTone4 = Color(0xFFA67650);
  static const Color skinTone5 = Color(0xFF7B5237);
  static const Color transparent = Color(0x00000000);

  static const Color blockShadow = Color(0x528A7858);
  static const Color softShadow = Color(0x1F222A42);
  static const Color scrim = Color(0x521F2535);

  static const Color cream = paper;
  static const Color indigoDeep = ink;
  static const Color indigoRight = inkDeep;
  static const Color indigoLeft = inkMuted;
  static const Color indigoTop = inkSoft;
  static const Color indigoTint = surface;
  static const Color gold = ochre;
  static const Color goldDark = ochreDark;
  static const Color terracotta = clay;
  static const Color terracottaDark = clayDark;
  static const Color sage = moss;
  static const Color sageDark = mossDark;
}

class IeumRadius {
  IeumRadius._();

  static const double xs = GeneratedDesignTokens.radiusXs;
  static const double s = GeneratedDesignTokens.radiusS;
  static const double m = GeneratedDesignTokens.radiusM;
  static const double l = GeneratedDesignTokens.radiusL;
  static const double pill = GeneratedDesignTokens.radiusPill;
}

class IeumSpace {
  IeumSpace._();

  static const double xxs = GeneratedDesignTokens.spaceXxs;
  static const double xs = GeneratedDesignTokens.spaceXs;
  static const double xsPlus = GeneratedDesignTokens.spaceXsPlus;
  static const double s = GeneratedDesignTokens.spaceS;
  static const double sPlus = GeneratedDesignTokens.spaceSPlus;
  static const double mMinus = GeneratedDesignTokens.spaceMMinus;
  static const double m = GeneratedDesignTokens.spaceM;
  static const double l = GeneratedDesignTokens.spaceL;
  static const double xl = GeneratedDesignTokens.spaceXl;
  static const double xxl = GeneratedDesignTokens.spaceXxl;
  static const double stageInset = GeneratedDesignTokens.spaceStageInset;
}

class IeumSpacing {
  IeumSpacing._();

  static const double xs = IeumSpace.xs;
  static const double sm = IeumSpace.s;
  static const double md = IeumSpace.m;
  static const double lg = IeumSpace.l;
  static const double xl = IeumSpace.xl;
  static const double cardRadius = IeumRadius.m;
}

class IeumTypography {
  IeumTypography._();

  static const String uiFontFamily = GeneratedDesignTokens.uiFont;
  static const String displayFontFamily = GeneratedDesignTokens.displayFont;
  static const double microSize = GeneratedDesignTokens.fontMicro;
  static const double labelSize = GeneratedDesignTokens.fontLabel;
  static const double captionSize = GeneratedDesignTokens.fontCaption;
  static const double bodySize = GeneratedDesignTokens.fontBody;
  static const double headingSize = GeneratedDesignTokens.fontHeading;
  static const double titleSize = GeneratedDesignTokens.fontTitle;
  static const double flashcardSize = GeneratedDesignTokens.fontFlashcard;
  static const double displayHeroSize = GeneratedDesignTokens.fontDisplayHero;
  static const double hangulGlyphSize = GeneratedDesignTokens.fontHangulGlyph;
}

class IeumElevation {
  IeumElevation._();

  static const double none = GeneratedDesignTokens.elevationNone;
  static const double subtle = GeneratedDesignTokens.elevationSubtle;
  static const double raised = GeneratedDesignTokens.elevationRaised;
}

class IeumMotionTokens {
  IeumMotionTokens._();

  static const int fastMs = GeneratedDesignTokens.motionFastMs;
  static const int normalMs = GeneratedDesignTokens.motionNormalMs;
  static const Duration fast = Duration(milliseconds: fastMs);
  static const Duration normal = Duration(milliseconds: normalMs);
}

class IeumShadows {
  IeumShadows._();

  static const List<BoxShadow> none = <BoxShadow>[];

  static const List<BoxShadow> floatingNav = <BoxShadow>[
    BoxShadow(
      color: IeumColors.softShadow,
      offset: Offset(0, 3),
      blurRadius: 10,
    ),
  ];

  static const List<BoxShadow> modalSheet = <BoxShadow>[
    BoxShadow(
      color: IeumColors.softShadow,
      offset: Offset(0, -4),
      blurRadius: 14,
    ),
  ];

  static const List<BoxShadow> modalDialog = <BoxShadow>[
    BoxShadow(
      color: IeumColors.blockShadow,
      offset: Offset(0, 4),
      blurRadius: 0,
    ),
  ];

  static const List<BoxShadow> stageCard = <BoxShadow>[
    BoxShadow(
      color: IeumColors.inkDeep,
      offset: Offset(0, 3),
      blurRadius: 0,
    ),
  ];

  static List<BoxShadow> blockLip({
    required Color color,
    required double depth,
  }) {
    if (depth <= 0) {
      return none;
    }
    return <BoxShadow>[
      BoxShadow(
        color: color,
        offset: Offset(0, depth),
        blurRadius: 0,
      ),
    ];
  }
}
