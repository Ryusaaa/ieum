import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });
  test('SettingsController persists and restores sky theme preference',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final container1 = ProviderContainer();
    container1.read(settingsProvider);
    await Future<void>.delayed(Duration.zero);
    container1
        .read(settingsProvider.notifier)
        .setThemePreference(IeumThemePreference.sky);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    container1.dispose();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ieum.settings.theme_mode'), 'sky');

    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    container2.read(settingsProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
      container2.read(settingsProvider).themePreference,
      IeumThemePreference.sky,
    );
  });

  testWidgets('Tapping Biru Langit in Settings switches IeumApp to Sky theme',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(
      const ProviderScope(child: IeumApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.bySemanticsLabel('Pengaturan Aplikasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('Biru Langit'));
    await tester.tap(find.text('Biru Langit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).scaffoldBackgroundColor, IeumColors.skyPaper);
    expect(context.ieumTokens.primaryAction, IeumColors.skyPrimary);
  });

  test('SettingsController persists and restores new theme preferences',
      () async {
    for (final (pref, raw) in [
      (IeumThemePreference.sakura, 'sakura'),
      (IeumThemePreference.matcha, 'matcha'),
      (IeumThemePreference.lavender, 'lavender'),
      (IeumThemePreference.hanji, 'hanji'),
    ]) {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final c1 = ProviderContainer();
      c1.read(settingsProvider);
      await Future<void>.delayed(Duration.zero);
      c1.read(settingsProvider.notifier).setThemePreference(pref);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      c1.dispose();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('ieum.settings.theme_mode'), raw);

      final c2 = ProviderContainer();
      addTearDown(c2.dispose);
      c2.read(settingsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(c2.read(settingsProvider).themePreference, pref);
    }
  });

  testWidgets('Tapping new themes in Settings switches IeumApp theme',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(
      const ProviderScope(child: IeumApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.bySemanticsLabel('Pengaturan Aplikasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    for (final (label, expectedBg, expectedPrimary) in [
      ('Sakura', IeumColors.sakuraPaper, IeumColors.sakuraPrimary),
      ('Matcha', IeumColors.matchaPaper, IeumColors.matchaPrimary),
      ('Senja Lavender', IeumColors.lavenderPaper, IeumColors.lavenderPrimary),
      ('Hanji', IeumColors.hanjiPaper, IeumColors.hanjiPrimary),
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final ctx = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(ctx).scaffoldBackgroundColor, expectedBg);
      expect(ctx.ieumTokens.primaryAction, expectedPrimary);
    }
  });
}
