import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/generated_tokens.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/practice/topik_screen.dart';
import 'package:ieum_app/state/topik_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';

File _resolveDesignTokensJson() {
  final candidates = [
    File('../assets/design_tokens.json'),
    File('assets/design_tokens.json'),
  ];
  for (final file in candidates) {
    if (file.existsSync()) {
      return file;
    }
  }
  throw StateError('Unable to locate assets/design_tokens.json');
}

Directory _resolveAppLibDir() {
  final candidates = [
    Directory('lib'),
    Directory('app/lib'),
  ];
  for (final dir in candidates) {
    if (dir.existsSync()) {
      return dir;
    }
  }
  throw StateError('Unable to locate Flutter lib directory');
}

Color _parseHexColor(String hex) {
  final clean = hex.startsWith('#') ? hex.substring(1) : hex;
  final rgb = int.parse(clean, radix: 16);
  return Color(0xFF000000 | rgb);
}

double _channelLuminance(double channel) {
  if (channel <= 0.03928) {
    return channel / 12.92;
  }
  return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color color) {
  final r = _channelLuminance(color.r);
  final g = _channelLuminance(color.g);
  final b = _channelLuminance(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double wcagContrastRatio(Color foreground, Color background) {
  final l1 = _relativeLuminance(foreground);
  final l2 = _relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Design token 1:1 JSON <-> Dart parity', () {
    test('every color, radius, space, font, elevation, and motion matches JSON',
        () {
      final raw = jsonDecode(
        _resolveDesignTokensJson().readAsStringSync(),
      ) as Map<String, dynamic>;

      final colors = raw['colors'] as Map<String, dynamic>;
      final expectedColors = <String, (Color, Color)>{
        'paper': (GeneratedDesignTokens.paper, IeumColors.paper),
        'surface': (GeneratedDesignTokens.surface, IeumColors.surface),
        'sand': (GeneratedDesignTokens.sand, IeumColors.sand),
        'ink': (GeneratedDesignTokens.ink, IeumColors.ink),
        'ink_soft': (GeneratedDesignTokens.inkSoft, IeumColors.inkSoft),
        'ochre': (GeneratedDesignTokens.ochre, IeumColors.ochre),
        'clay': (GeneratedDesignTokens.clay, IeumColors.clay),
        'moss': (GeneratedDesignTokens.moss, IeumColors.moss),
        'night': (GeneratedDesignTokens.night, IeumColors.night),
        'night_surface': (
          GeneratedDesignTokens.nightSurface,
          IeumColors.nightSurface,
        ),
        'ink_deep': (GeneratedDesignTokens.inkDeep, IeumColors.inkDeep),
        'ink_muted': (GeneratedDesignTokens.inkMuted, IeumColors.inkMuted),
        'ochre_dark': (GeneratedDesignTokens.ochreDark, IeumColors.ochreDark),
        'clay_dark': (GeneratedDesignTokens.clayDark, IeumColors.clayDark),
        'moss_dark': (GeneratedDesignTokens.mossDark, IeumColors.mossDark),
        'night_border': (
          GeneratedDesignTokens.nightBorder,
          IeumColors.nightBorder,
        ),
        'sky_paper': (GeneratedDesignTokens.skyPaper, IeumColors.skyPaper),
        'sky_surface': (
          GeneratedDesignTokens.skySurface,
          IeumColors.skySurface,
        ),
        'sky_muted': (GeneratedDesignTokens.skyMuted, IeumColors.skyMuted),
        'sky_border': (GeneratedDesignTokens.skyBorder, IeumColors.skyBorder),
        'sky_ink': (GeneratedDesignTokens.skyInk, IeumColors.skyInk),
        'sky_ink_deep': (
          GeneratedDesignTokens.skyInkDeep,
          IeumColors.skyInkDeep,
        ),
        'sky_ink_soft': (
          GeneratedDesignTokens.skyInkSoft,
          IeumColors.skyInkSoft,
        ),
        'sky_primary': (
          GeneratedDesignTokens.skyPrimary,
          IeumColors.skyPrimary,
        ),
        'sky_primary_dark': (
          GeneratedDesignTokens.skyPrimaryDark,
          IeumColors.skyPrimaryDark,
        ),
        'sky_banner': (GeneratedDesignTokens.skyBanner, IeumColors.skyBanner),
        'sky_banner_dark': (
          GeneratedDesignTokens.skyBannerDark,
          IeumColors.skyBannerDark,
        ),
        'dark_gold': (GeneratedDesignTokens.darkGold, IeumColors.darkGold),
        'dark_gold_dark': (
          GeneratedDesignTokens.darkGoldDark,
          IeumColors.darkGoldDark,
        ),
        'sakura_paper': (
          GeneratedDesignTokens.sakuraPaper,
          IeumColors.sakuraPaper,
        ),
        'sakura_surface': (
          GeneratedDesignTokens.sakuraSurface,
          IeumColors.sakuraSurface,
        ),
        'sakura_muted': (
          GeneratedDesignTokens.sakuraMuted,
          IeumColors.sakuraMuted,
        ),
        'sakura_border': (
          GeneratedDesignTokens.sakuraBorder,
          IeumColors.sakuraBorder,
        ),
        'sakura_ink': (GeneratedDesignTokens.sakuraInk, IeumColors.sakuraInk),
        'sakura_ink_soft': (
          GeneratedDesignTokens.sakuraInkSoft,
          IeumColors.sakuraInkSoft,
        ),
        'sakura_primary': (
          GeneratedDesignTokens.sakuraPrimary,
          IeumColors.sakuraPrimary,
        ),
        'sakura_primary_dark': (
          GeneratedDesignTokens.sakuraPrimaryDark,
          IeumColors.sakuraPrimaryDark,
        ),
        'sakura_secondary': (
          GeneratedDesignTokens.sakuraSecondary,
          IeumColors.sakuraSecondary,
        ),
        'sakura_banner': (
          GeneratedDesignTokens.sakuraBanner,
          IeumColors.sakuraBanner,
        ),
        'sakura_banner_accent': (
          GeneratedDesignTokens.sakuraBannerAccent,
          IeumColors.sakuraBannerAccent,
        ),
        'matcha_paper': (
          GeneratedDesignTokens.matchaPaper,
          IeumColors.matchaPaper,
        ),
        'matcha_surface': (
          GeneratedDesignTokens.matchaSurface,
          IeumColors.matchaSurface,
        ),
        'matcha_muted': (
          GeneratedDesignTokens.matchaMuted,
          IeumColors.matchaMuted,
        ),
        'matcha_border': (
          GeneratedDesignTokens.matchaBorder,
          IeumColors.matchaBorder,
        ),
        'matcha_ink': (GeneratedDesignTokens.matchaInk, IeumColors.matchaInk),
        'matcha_ink_soft': (
          GeneratedDesignTokens.matchaInkSoft,
          IeumColors.matchaInkSoft,
        ),
        'matcha_primary': (
          GeneratedDesignTokens.matchaPrimary,
          IeumColors.matchaPrimary,
        ),
        'matcha_primary_dark': (
          GeneratedDesignTokens.matchaPrimaryDark,
          IeumColors.matchaPrimaryDark,
        ),
        'matcha_secondary': (
          GeneratedDesignTokens.matchaSecondary,
          IeumColors.matchaSecondary,
        ),
        'matcha_banner': (
          GeneratedDesignTokens.matchaBanner,
          IeumColors.matchaBanner,
        ),
        'matcha_banner_accent': (
          GeneratedDesignTokens.matchaBannerAccent,
          IeumColors.matchaBannerAccent,
        ),
        'lavender_paper': (
          GeneratedDesignTokens.lavenderPaper,
          IeumColors.lavenderPaper,
        ),
        'lavender_surface': (
          GeneratedDesignTokens.lavenderSurface,
          IeumColors.lavenderSurface,
        ),
        'lavender_muted': (
          GeneratedDesignTokens.lavenderMuted,
          IeumColors.lavenderMuted,
        ),
        'lavender_border': (
          GeneratedDesignTokens.lavenderBorder,
          IeumColors.lavenderBorder,
        ),
        'lavender_ink': (
          GeneratedDesignTokens.lavenderInk,
          IeumColors.lavenderInk,
        ),
        'lavender_ink_soft': (
          GeneratedDesignTokens.lavenderInkSoft,
          IeumColors.lavenderInkSoft,
        ),
        'lavender_primary': (
          GeneratedDesignTokens.lavenderPrimary,
          IeumColors.lavenderPrimary,
        ),
        'lavender_primary_dark': (
          GeneratedDesignTokens.lavenderPrimaryDark,
          IeumColors.lavenderPrimaryDark,
        ),
        'lavender_secondary': (
          GeneratedDesignTokens.lavenderSecondary,
          IeumColors.lavenderSecondary,
        ),
        'lavender_banner': (
          GeneratedDesignTokens.lavenderBanner,
          IeumColors.lavenderBanner,
        ),
        'lavender_banner_accent': (
          GeneratedDesignTokens.lavenderBannerAccent,
          IeumColors.lavenderBannerAccent,
        ),
        'hanji_paper': (
          GeneratedDesignTokens.hanjiPaper,
          IeumColors.hanjiPaper,
        ),
        'hanji_surface': (
          GeneratedDesignTokens.hanjiSurface,
          IeumColors.hanjiSurface,
        ),
        'hanji_muted': (
          GeneratedDesignTokens.hanjiMuted,
          IeumColors.hanjiMuted,
        ),
        'hanji_border': (
          GeneratedDesignTokens.hanjiBorder,
          IeumColors.hanjiBorder,
        ),
        'hanji_ink': (GeneratedDesignTokens.hanjiInk, IeumColors.hanjiInk),
        'hanji_ink_soft': (
          GeneratedDesignTokens.hanjiInkSoft,
          IeumColors.hanjiInkSoft,
        ),
        'hanji_primary': (
          GeneratedDesignTokens.hanjiPrimary,
          IeumColors.hanjiPrimary,
        ),
        'hanji_primary_dark': (
          GeneratedDesignTokens.hanjiPrimaryDark,
          IeumColors.hanjiPrimaryDark,
        ),
        'hanji_secondary': (
          GeneratedDesignTokens.hanjiSecondary,
          IeumColors.hanjiSecondary,
        ),
        'hanji_banner': (
          GeneratedDesignTokens.hanjiBanner,
          IeumColors.hanjiBanner,
        ),
        'hanji_banner_accent': (
          GeneratedDesignTokens.hanjiBannerAccent,
          IeumColors.hanjiBannerAccent,
        ),
      };

      expect(colors.keys.toSet(), expectedColors.keys.toSet());
      for (final entry in expectedColors.entries) {
        final jsonColor = _parseHexColor(colors[entry.key] as String);
        expect(entry.value.$1, jsonColor, reason: 'Generated ${entry.key}');
        expect(entry.value.$2, jsonColor, reason: 'IeumColors ${entry.key}');
      }

      final radius = raw['radius'] as Map<String, dynamic>;
      final expectedRadius = <String, (double, double)>{
        'xs': (GeneratedDesignTokens.radiusXs, IeumRadius.xs),
        's': (GeneratedDesignTokens.radiusS, IeumRadius.s),
        'm': (GeneratedDesignTokens.radiusM, IeumRadius.m),
        'l': (GeneratedDesignTokens.radiusL, IeumRadius.l),
        'pill': (GeneratedDesignTokens.radiusPill, IeumRadius.pill),
      };
      expect(radius.keys.toSet(), expectedRadius.keys.toSet());
      for (final entry in expectedRadius.entries) {
        final jsonVal = (radius[entry.key] as num).toDouble();
        expect(entry.value.$1, jsonVal,
            reason: 'Generated radius ${entry.key}');
        expect(entry.value.$2, jsonVal, reason: 'IeumRadius ${entry.key}');
      }

      final space = raw['space'] as Map<String, dynamic>;
      final expectedSpace = <String, (double, double)>{
        'xxs': (GeneratedDesignTokens.spaceXxs, IeumSpace.xxs),
        'xs': (GeneratedDesignTokens.spaceXs, IeumSpace.xs),
        'xs_plus': (GeneratedDesignTokens.spaceXsPlus, IeumSpace.xsPlus),
        's': (GeneratedDesignTokens.spaceS, IeumSpace.s),
        's_plus': (GeneratedDesignTokens.spaceSPlus, IeumSpace.sPlus),
        'm_minus': (GeneratedDesignTokens.spaceMMinus, IeumSpace.mMinus),
        'm': (GeneratedDesignTokens.spaceM, IeumSpace.m),
        'l': (GeneratedDesignTokens.spaceL, IeumSpace.l),
        'xl': (GeneratedDesignTokens.spaceXl, IeumSpace.xl),
        'xxl': (GeneratedDesignTokens.spaceXxl, IeumSpace.xxl),
        'stage_inset': (
          GeneratedDesignTokens.spaceStageInset,
          IeumSpace.stageInset,
        ),
      };
      expect(space.keys.toSet(), expectedSpace.keys.toSet());
      for (final entry in expectedSpace.entries) {
        final jsonVal = (space[entry.key] as num).toDouble();
        expect(entry.value.$1, jsonVal, reason: 'Generated space ${entry.key}');
        expect(entry.value.$2, jsonVal, reason: 'IeumSpace ${entry.key}');
      }

      final typography = raw['typography'] as Map<String, dynamic>;
      expect(GeneratedDesignTokens.uiFont, typography['ui_font']);
      expect(IeumTypography.uiFontFamily, typography['ui_font']);
      expect(GeneratedDesignTokens.displayFont, typography['display_font']);
      expect(IeumTypography.displayFontFamily, typography['display_font']);

      final expectedFontSizes = <String, (double, double)>{
        'micro': (GeneratedDesignTokens.fontMicro, IeumTypography.microSize),
        'label': (GeneratedDesignTokens.fontLabel, IeumTypography.labelSize),
        'caption': (
          GeneratedDesignTokens.fontCaption,
          IeumTypography.captionSize,
        ),
        'body': (GeneratedDesignTokens.fontBody, IeumTypography.bodySize),
        'heading': (
          GeneratedDesignTokens.fontHeading,
          IeumTypography.headingSize,
        ),
        'title': (GeneratedDesignTokens.fontTitle, IeumTypography.titleSize),
        'flashcard': (
          GeneratedDesignTokens.fontFlashcard,
          IeumTypography.flashcardSize,
        ),
        'display_hero': (
          GeneratedDesignTokens.fontDisplayHero,
          IeumTypography.displayHeroSize,
        ),
        'hangul_glyph': (
          GeneratedDesignTokens.fontHangulGlyph,
          IeumTypography.hangulGlyphSize,
        ),
      };
      for (final entry in expectedFontSizes.entries) {
        final jsonVal = (typography[entry.key] as num).toDouble();
        expect(entry.value.$1, jsonVal, reason: 'Generated font ${entry.key}');
        expect(entry.value.$2, jsonVal, reason: 'IeumTypography ${entry.key}');
      }

      final elevation = raw['elevation'] as Map<String, dynamic>;
      expect(
        GeneratedDesignTokens.elevationNone,
        (elevation['none'] as num).toDouble(),
      );
      expect(IeumElevation.none, (elevation['none'] as num).toDouble());
      expect(
        GeneratedDesignTokens.elevationSubtle,
        (elevation['subtle'] as num).toDouble(),
      );
      expect(IeumElevation.subtle, (elevation['subtle'] as num).toDouble());
      expect(
        GeneratedDesignTokens.elevationRaised,
        (elevation['raised'] as num).toDouble(),
      );
      expect(IeumElevation.raised, (elevation['raised'] as num).toDouble());

      final motion = raw['motion_ms'] as Map<String, dynamic>;
      expect(GeneratedDesignTokens.motionFastMs, motion['fast']);
      expect(IeumMotionTokens.fastMs, motion['fast']);
      expect(GeneratedDesignTokens.motionNormalMs, motion['normal']);
      expect(IeumMotionTokens.normalMs, motion['normal']);
    });

    test('IeumTheme registers IeumThemeTokens extension and supports lerp', () {
      final lightTheme = IeumTheme.light();
      final darkTheme = IeumTheme.dark();
      final skyTheme = IeumTheme.sky();
      final sakuraTheme = IeumTheme.sakura();
      final matchaTheme = IeumTheme.matcha();
      final lavenderTheme = IeumTheme.lavender();
      final hanjiTheme = IeumTheme.hanji();
      final lightExt = lightTheme.extension<IeumThemeTokens>();
      final darkExt = darkTheme.extension<IeumThemeTokens>();
      final skyExt = skyTheme.extension<IeumThemeTokens>();
      final sakuraExt = sakuraTheme.extension<IeumThemeTokens>();
      final matchaExt = matchaTheme.extension<IeumThemeTokens>();
      final lavenderExt = lavenderTheme.extension<IeumThemeTokens>();
      final hanjiExt = hanjiTheme.extension<IeumThemeTokens>();

      expect(lightExt, isNotNull);
      expect(darkExt, isNotNull);
      expect(skyExt, isNotNull);
      expect(sakuraExt, isNotNull);
      expect(matchaExt, isNotNull);
      expect(lavenderExt, isNotNull);
      expect(hanjiExt, isNotNull);
      expect(lightExt!.isDark, isFalse);
      expect(darkExt!.isDark, isTrue);
      expect(skyExt!.isDark, isFalse);
      expect(sakuraExt!.isDark, isFalse);
      expect(matchaExt!.isDark, isFalse);
      expect(lavenderExt!.isDark, isFalse);
      expect(hanjiExt!.isDark, isFalse);
      expect(lightTheme.scaffoldBackgroundColor, IeumColors.paper);
      expect(darkTheme.scaffoldBackgroundColor, IeumColors.night);
      expect(skyTheme.scaffoldBackgroundColor, IeumColors.skyPaper);
      expect(sakuraTheme.scaffoldBackgroundColor, IeumColors.sakuraPaper);
      expect(matchaTheme.scaffoldBackgroundColor, IeumColors.matchaPaper);
      expect(lavenderTheme.scaffoldBackgroundColor, IeumColors.lavenderPaper);
      expect(hanjiTheme.scaffoldBackgroundColor, IeumColors.hanjiPaper);
      expect(darkExt.selectedFill, isNot(equals(darkExt.surface)));
      expect(darkExt.selectedFill, isNot(equals(darkExt.bannerBackground)));

      final copied = lightExt.copyWith(cardRadius: IeumRadius.l);
      expect(copied.cardRadius, IeumRadius.l);
      expect(copied.background, IeumColors.paper);

      final mid = lightExt.lerp(darkExt, 0.5);
      expect(
          mid.background, Color.lerp(IeumColors.paper, IeumColors.night, 0.5));

      final midSky = lightExt.lerp(skyExt, 0.5);
      expect(midSky.background,
          Color.lerp(IeumColors.paper, IeumColors.skyPaper, 0.5));
    });
  });

  group('WCAG 2.1 contrast verification', () {
    test('all normal text foreground/background pairs meet >= 4.5:1', () {
      final normalTextPairs = <(String, Color, Color)>[
        ('ink on paper', IeumColors.ink, IeumColors.paper),
        ('ink on surface', IeumColors.ink, IeumColors.surface),
        ('inkSoft on paper', IeumColors.inkSoft, IeumColors.paper),
        ('inkSoft on surface', IeumColors.inkSoft, IeumColors.surface),
        ('surface on clay (primary CTA)', IeumColors.surface, IeumColors.clay),
        ('paper on clay', IeumColors.paper, IeumColors.clay),
        ('surface on ink (secondary CTA)', IeumColors.surface, IeumColors.ink),
        ('paper on ink', IeumColors.paper, IeumColors.ink),
        ('ochre on ink (header subtitle)', IeumColors.ochre, IeumColors.ink),
        ('ink on ochre (badge)', IeumColors.ink, IeumColors.ochre),
        ('ink on moss (success pill)', IeumColors.ink, IeumColors.moss),
        ('mossDark on paper', IeumColors.mossDark, IeumColors.paper),
        ('mossDark on surface', IeumColors.mossDark, IeumColors.surface),
        ('clay on paper', IeumColors.clay, IeumColors.paper),
        ('clay on surface', IeumColors.clay, IeumColors.surface),
        ('paper on night', IeumColors.paper, IeumColors.night),
        ('paper on nightSurface', IeumColors.paper, IeumColors.nightSurface),
        ('sand on night', IeumColors.sand, IeumColors.night),
        ('sand on nightSurface', IeumColors.sand, IeumColors.nightSurface),
        ('ochre on nightSurface', IeumColors.ochre, IeumColors.nightSurface),
        ('moss on nightSurface', IeumColors.moss, IeumColors.nightSurface),
      ];

      for (final pair in normalTextPairs) {
        final ratio = wcagContrastRatio(pair.$2, pair.$3);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '${pair.$1} contrast ${ratio.toStringAsFixed(2)}:1 < 4.5:1',
        );
      }

      for (final (modeLabel, tokens) in [
        ('light', IeumThemeTokens.light()),
        ('dark', IeumThemeTokens.dark()),
        ('sky', IeumThemeTokens.sky()),
        ('sakura', IeumThemeTokens.sakura()),
        ('matcha', IeumThemeTokens.matcha()),
        ('lavender', IeumThemeTokens.lavender()),
        ('hanji', IeumThemeTokens.hanji()),
      ]) {
        final semanticPairs = <(String, Color, Color)>[
          (
            '$modeLabel textPrimary/background',
            tokens.textPrimary,
            tokens.background
          ),
          (
            '$modeLabel textPrimary/surface',
            tokens.textPrimary,
            tokens.surface
          ),
          (
            '$modeLabel textSecondary/background',
            tokens.textSecondary,
            tokens.background
          ),
          (
            '$modeLabel textSecondary/surface',
            tokens.textSecondary,
            tokens.surface
          ),
          (
            '$modeLabel onPrimaryAction/primaryAction',
            tokens.onPrimaryAction,
            tokens.primaryAction
          ),
          (
            '$modeLabel onSecondaryAction/secondaryAction',
            tokens.onSecondaryAction,
            tokens.secondaryAction
          ),
          (
            '$modeLabel onSelectedFill/selectedFill',
            tokens.onSelectedFill,
            tokens.selectedFill
          ),
          (
            '$modeLabel onBannerPrimary/bannerBackground',
            tokens.onBannerPrimary,
            tokens.bannerBackground
          ),
          (
            '$modeLabel onBannerAccent/bannerBackground',
            tokens.onBannerAccent,
            tokens.bannerBackground
          ),
          (
            '$modeLabel onBadgeAccent/badgeAccent',
            tokens.onBadgeAccent,
            tokens.badgeAccent
          ),
          (
            '$modeLabel onSuccessFill/successFill',
            tokens.onSuccessFill,
            tokens.successFill
          ),
          (
            '$modeLabel onDangerFill/dangerFill',
            tokens.onDangerFill,
            tokens.dangerFill
          ),
          (
            '$modeLabel successText/surface',
            tokens.successText,
            tokens.surface
          ),
          ('$modeLabel dangerText/surface', tokens.dangerText, tokens.surface),
        ];
        for (final pair in semanticPairs) {
          final ratio = wcagContrastRatio(pair.$2, pair.$3);
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason: '${pair.$1} contrast ${ratio.toStringAsFixed(2)}:1 < 4.5:1',
          );
        }
      }
    });

    test('all UI component and large text pairs meet >= 3.0:1', () {
      final uiPairs = <(String, Color, Color)>[
        ('clay on surface', IeumColors.clay, IeumColors.surface),
        ('ink on sand', IeumColors.ink, IeumColors.sand),
        ('paper on nightBorder', IeumColors.paper, IeumColors.nightBorder),
      ];
      for (final pair in uiPairs) {
        final ratio = wcagContrastRatio(pair.$2, pair.$3);
        expect(
          ratio,
          greaterThanOrEqualTo(3.0),
          reason: '${pair.$1} contrast ${ratio.toStringAsFixed(2)}:1 < 3.0:1',
        );
      }
    });
  });

  group('Anti-literal & non-color status guard', () {
    test(
        'lib/features and lib/core/widgets contain 0 visual literals or comments',
        () {
      final libDir = _resolveAppLibDir();
      final scanDirs = [
        Directory('${libDir.path}/features'),
        Directory('${libDir.path}/core/widgets'),
      ];

      final checks = <String, RegExp>{
        'Color(0x': RegExp(r'Color\(0x'),
        'Colors.': RegExp(r'\bColors\.'),
        'fontSize literal': RegExp(r'fontSize:\s*\d'),
        'circular literal': RegExp(r'[cC]ircular\(\s*\d'),
        'line comment': RegExp(r'(?<!:)\/{2}'),
        'block comment': RegExp(r'\/\*'),
      };

      final violations = <String>[];
      for (final dir in scanDirs) {
        for (final entity in dir.listSync(recursive: true)) {
          if (entity is! File || !entity.path.endsWith('.dart')) {
            continue;
          }
          final lines = entity.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            final line = lines[i];
            for (final check in checks.entries) {
              if (check.value.hasMatch(line)) {
                violations.add(
                  '${entity.path}:${i + 1} [${check.key}] ${line.trim()}',
                );
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    testWidgets('TOPIK submitted options render explicit check and cross icons',
        (WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final ctrl = container.read(topikSessionProvider.notifier);
      ctrl.startExam();
      final questions = container.read(topikSessionProvider).questions;
      final first = questions.first;
      final wrongIdx = (first.correctIndex + 1) % first.options.length;
      ctrl.selectAnswer(first.id, wrongIdx);
      ctrl.submit();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MotionScope(
            reduceMotionOverride: true,
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: const TopikPracticeScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_outline_rounded), findsWidgets);
      expect(find.byIcon(Icons.cancel_outlined), findsWidgets);
    });
  });
}
