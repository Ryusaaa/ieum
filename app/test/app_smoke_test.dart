import 'dart:ui' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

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
  testWidgets(
      'navigates from auth to dashboard, profile, settings, and switches l10n',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp()),
    );
    await _pumpTransition(tester);
    expect(find.text('이음'), findsOneWidget);

    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await _pumpTransition(tester);
    expect(find.text('Tahap 1 • Hangul Dasar'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await _pumpTransition(tester);
    expect(find.text('Profil Pengguna'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Pengaturan Aplikasi'));
    await _pumpTransition(tester);
    expect(find.text('Bahasa Antarmuka (ID / EN / KO)'), findsOneWidget);

    await tester.ensureVisible(find.text('한국어'));
    await tester.tap(find.text('한국어'));
    await _pumpTransition(tester);
    expect(find.text('인터페이스 언어 (ID / EN / KO)'), findsOneWidget);

    await tester.tap(find.text('홈'));
    await _pumpTransition(tester);
    expect(find.text('1단계 • 기초 한글'), findsOneWidget);
  });
}
