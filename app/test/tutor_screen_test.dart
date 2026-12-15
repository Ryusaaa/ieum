import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

void main() {
  testWidgets('streams fake AI tutor reply on TutorScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('AI Tutor 이음'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Apa arti 이음?');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('안녕하세요!'), findsOneWidget);
  });
}
