import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

void main() {
  testWidgets('navigates to StatsScreen and renders readiness card',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp(reduceMotion: true)),
    );
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('0% TOPIK'));
    await tester.tap(find.text('0% TOPIK'));
    await tester.pumpAndSettle();
    expect(find.text('Statistik & Kesiapan'), findsOneWidget);
    expect(find.textContaining('Siap TOPIK:'), findsOneWidget);
  });
}
