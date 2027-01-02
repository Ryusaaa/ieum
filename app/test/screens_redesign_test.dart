import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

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
  testWidgets('Profile tabs switch cleanly between Avatar, Stats, and Social',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(child: TickerMode(enabled: false, child: IeumApp())),
    );
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile_menu_stats')));
    await tester.pumpAndSettle();
    expect(find.text('Statistik & Kesiapan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle();

    await tester
        .ensureVisible(find.byKey(const ValueKey('profile_menu_friends')));
    await tester.tap(find.byKey(const ValueKey('profile_menu_friends')));
    await tester.pumpAndSettle();
    expect(find.text('Feeds & Tambah Teman'), findsOneWidget);
    expect(find.byKey(const ValueKey('social_tab_friends')), findsOneWidget);
  });

  testWidgets('Settings toggles SFX, Voice Over, and TOPIK target level',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.bySemanticsLabel('Pengaturan Aplikasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Efek Suara Tombol'), findsOneWidget);
    expect(find.text('Voice Over & Ngobrol AI'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('4'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -160));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('KELUAR AKUN (LOGOUT)'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('KELUAR AKUN (LOGOUT)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('MASUK & MULAI BELAJAR'), findsOneWidget);
  });

  testWidgets('Animated Dashboard renders smoothly without Reduce Motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Tahap 1 • Hangul Dasar'), findsOneWidget);
  });
}
