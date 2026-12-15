import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/features/dashboard/dashboard_screen.dart';
import 'package:ieum_app/features/settings/settings_screen.dart';
import 'package:ieum_app/main.dart';
import 'package:ieum_app/models/profile_models.dart';

void main() {
  test('IeumL10n returns localized non-empty copy for ID, EN, and KO', () {
    for (final lang in PreferredLanguage.values) {
      final l10n = IeumL10n.of(lang);
      expect(l10n.authSubtitle, isNotEmpty);
      expect(l10n.dashboardStatsTitle, isNotEmpty);
      expect(l10n.learningRoadmapTitle, isNotEmpty);
      expect(l10n.dailyQuestTitle, isNotEmpty);
      expect(l10n.voxelRoomTitle, isNotEmpty);
      expect(l10n.settingsTitle, isNotEmpty);
      expect(l10n.quickReplies.length, 3);
    }
  });

  testWidgets(
      'Dashboard and Settings render without overflow at 1.6x text scale',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.6),
            disableAnimations: true,
          ),
          child: const MaterialApp(home: DashboardScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.6),
            disableAnimations: true,
          ),
          child: const MaterialApp(home: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('IeumApp respects system disableAnimations for Reduce Motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: IeumApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('이음'), findsOneWidget);
  });
}
