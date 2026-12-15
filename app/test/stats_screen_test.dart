import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

void main() {
  testWidgets('navigates to StatsScreen and renders readiness card',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Statistik & Kesiapan'), findsOneWidget);
    expect(find.textContaining('Kesiapan TOPIK:'), findsOneWidget);
  });
}
