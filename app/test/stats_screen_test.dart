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
  testWidgets('navigates to StatsScreen and renders readiness card',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp()),
    );
    await _pumpTransition(tester);
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await _pumpTransition(tester);

    await tester.scrollUntilVisible(find.text('0% TOPIK'), 200);
    await tester.ensureVisible(find.text('0% TOPIK'));
    await tester.pump();
    await tester.tap(find.text('0% TOPIK'));
    await _pumpTransition(tester);
    expect(find.text('Statistik & Kesiapan'), findsOneWidget);
    expect(find.textContaining('Siap TOPIK:'), findsOneWidget);
  });
}
