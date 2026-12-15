import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

void main() {
  testWidgets('opens hangul and reviews offline flashcard',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hangul'));
    await tester.pumpAndSettle();
    expect(find.text('Huruf Hangul'), findsOneWidget);
    expect(find.textContaining('ㄱ'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flashcard'));
    await tester.pumpAndSettle();
    expect(find.text('Jatuh tempo: 2 kartu'), findsOneWidget);

    await tester.tap(find.text('Lihat Arti'));
    await tester.pumpAndSettle();
    expect(find.text('penghubung'), findsOneWidget);

    await tester.tap(find.text('Baik'));
    await tester.pumpAndSettle();
    expect(find.text('Jatuh tempo: 1 kartu'), findsOneWidget);
  });
}
