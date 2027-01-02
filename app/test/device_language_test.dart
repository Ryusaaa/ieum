import 'dart:ui' show Locale;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/l10n/device_language_resolver.dart';
import 'package:ieum_app/features/settings/settings_screen.dart';
import 'package:ieum_app/main.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('resolveLanguageFromLocale maps ko, id/in, and fallback to en', () {
    expect(resolveLanguageFromLocale(const Locale('ko')), PreferredLanguage.ko);
    expect(
      resolveLanguageFromLocale(const Locale('ko', 'KR')),
      PreferredLanguage.ko,
    );
    expect(resolveLanguageFromLocale(const Locale('id')), PreferredLanguage.id);
    expect(
      resolveLanguageFromLocale(const Locale('id', 'ID')),
      PreferredLanguage.id,
    );
    expect(resolveLanguageFromLocale(const Locale('in')), PreferredLanguage.id);
    expect(
      resolveLanguageFromLocale(const Locale('en', 'US')),
      PreferredLanguage.en,
    );
    expect(
      resolveLanguageFromLocale(const Locale('ja', 'JP')),
      PreferredLanguage.en,
    );
    expect(resolveLanguageFromLocale(null), PreferredLanguage.en);
  });

  testWidgets('IeumApp defaults to Korean when device locale is ko_KR',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('ko', 'KR');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('오프라인으로 계속'), findsOneWidget);
  });

  testWidgets('IeumApp defaults to Indonesian when device locale is id_ID',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('id', 'ID');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Lanjut Mode Offline'), findsOneWidget);
  });

  testWidgets('IeumApp defaults to English when device locale is ja_JP',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('ja', 'JP');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Continue Offline'), findsOneWidget);
  });

  test(
      'Manual language choice wins over OS locale changes, server profile, and persists',
      () async {
    final c1 = ProviderContainer(
      overrides: [
        deviceLocaleProvider.overrideWithValue(const Locale('en', 'US')),
      ],
    );
    await c1.read(profileProvider.notifier).ensureHydrated();
    expect(c1.read(profileProvider).preferredLanguage, PreferredLanguage.en);
    expect(c1.read(profileProvider).isManualLanguage, isFalse);

    c1.read(profileProvider.notifier).setLanguage(PreferredLanguage.ko);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c1.read(profileProvider).preferredLanguage, PreferredLanguage.ko);
    expect(c1.read(profileProvider).isManualLanguage, isTrue);

    c1
        .read(profileProvider.notifier)
        .syncDeviceLocale(const Locale('id', 'ID'));
    expect(c1.read(profileProvider).preferredLanguage, PreferredLanguage.ko);

    c1.read(profileProvider.notifier).applyProfile(
          const UserProfile(
            userId: 'u-1',
            displayName: 'Test',
            targetTopikLevel: 1,
            preferredLanguage: PreferredLanguage.id,
            avatarConfig: AvatarConfig(
              base: 'default',
              preset: 'preset_01',
              palette: {},
            ),
            stats: ProfileStats(
              level: 1,
              exp: 0,
              streakDays: 0,
              longestStreakDays: 0,
            ),
          ),
          fromServer: true,
        );
    expect(c1.read(profileProvider).preferredLanguage, PreferredLanguage.ko);
    c1.dispose();

    final c2 = ProviderContainer(
      overrides: [
        deviceLocaleProvider.overrideWithValue(const Locale('id', 'ID')),
      ],
    );
    addTearDown(c2.dispose);
    await c2.read(profileProvider.notifier).ensureHydrated();
    expect(c2.read(profileProvider).preferredLanguage, PreferredLanguage.ko);
    expect(c2.read(profileProvider).isManualLanguage, isTrue);

    c2.read(profileProvider.notifier).useDeviceLanguage();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c2.read(profileProvider).preferredLanguage, PreferredLanguage.id);
    expect(c2.read(profileProvider).isManualLanguage, isFalse);
  });

  testWidgets('SettingsScreen Follow Device reverts to device locale cleanly',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('ko', 'KR');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
    container.read(profileProvider.notifier).setLanguage(PreferredLanguage.en);
    await tester.pump();
    expect(find.text('Follow Device'), findsOneWidget);

    final followBtn = find.byKey(const ValueKey('settings_lang_device'));
    await tester.ensureVisible(followBtn);
    await tester.tap(followBtn);
    await tester.pump();

    expect(
      container.read(profileProvider).preferredLanguage,
      PreferredLanguage.ko,
    );
    expect(container.read(profileProvider).isManualLanguage, isFalse);
    expect(find.text('기기 언어 따르기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
