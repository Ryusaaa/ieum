import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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
      const ProviderScope(
        child: IeumApp(reduceMotion: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Pengaturan Aplikasi'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Biru Langit'));
    await tester.tap(find.text('Biru Langit'));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).scaffoldBackgroundColor, IeumColors.skyPaper);
    expect(context.ieumTokens.primaryAction, IeumColors.skyPrimary);
  });
}
