import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/theme/ieum_theme_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_connecting_progress.dart';
import 'package:ieum_app/features/practice/topik_screen.dart';
import 'package:ieum_app/features/settings/settings_screen.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _relativeLuminance(Color c) {
  double linear(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b);
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Overhaul O1-O5 code and token guards', () {
    test('no raw Opacity widgets or raw Color(0x literals outside core/theme',
        () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue);
      final rawOpacityPattern = RegExp(r'\bOpacity\(');
      final rawColorPattern = RegExp(r'Color\(0x');

      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) {
          continue;
        }
        final normalized = entity.path.replaceAll('\\', '/');
        final content = entity.readAsStringSync();
        expect(
          rawOpacityPattern.hasMatch(content),
          isFalse,
          reason: '$normalized must use FadeTransition/AnimatedOpacity',
        );
        if (!normalized.contains('/core/theme/')) {
          expect(
            rawColorPattern.hasMatch(content),
            isFalse,
            reason: '$normalized must not use literal Color(0x',
          );
        }
      }
    });

    test('new O1-O5 shared dialogs and practice screens avoid raw showDialog',
        () {
      const guardedFiles = [
        'lib/features/practice/topik_screen.dart',
        'lib/features/practice/topik_fullscreen_session.dart',
        'lib/features/practice/flashcard_screen.dart',
      ];
      for (final path in guardedFiles) {
        final content = File(path).readAsStringSync();
        expect(
          content.contains('showDialog('),
          isFalse,
          reason: '$path must use showIeumDialog',
        );
        expect(
          content.contains('showModalBottomSheet('),
          isFalse,
          reason: '$path must use showIeumBottomSheet',
        );
      }
    });

    test('Light, Dark, and Sky IeumThemeTokens pass WCAG 4.5:1 contrast', () {
      for (final tokens in [
        IeumThemeTokens.light(),
        IeumThemeTokens.dark(),
        IeumThemeTokens.sky(),
        IeumThemeTokens.sakura(),
        IeumThemeTokens.matcha(),
        IeumThemeTokens.lavender(),
        IeumThemeTokens.hanji(),
      ]) {
        expect(
          _contrastRatio(tokens.textPrimary, tokens.background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(tokens.textSecondary, tokens.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(tokens.onPrimaryAction, tokens.primaryAction),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(tokens.onSecondaryAction, tokens.secondaryAction),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(tokens.onSelectedFill, tokens.selectedFill),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });

  group('Overhaul motion & accessibility', () {
    testWidgets(
      'IeumMotion.resolve returns Duration.zero when disableAnimations is true',
      (tester) async {
        late Duration resolved;
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                resolved = IeumMotion.resolve(context, IeumMotion.medium);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(resolved, Duration.zero);
      },
    );

    testWidgets(
      'IeumConnectingProgress, TopikPracticeScreen, and SettingsScreen render cleanly at 1.5x text scale in dark mode',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: IeumTheme.dark(),
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.5),
                ),
                child: const Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: IeumConnectingProgress(value: 0.5),
                    ),
                    Expanded(child: TopikPracticeScreen()),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: IeumTheme.dark(),
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.5),
                ),
                child: const SettingsScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: IeumTheme.sky(),
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.5),
                ),
                child: const SettingsScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
