import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

void main() {
  testWidgets('navigates from onboarding to home and profile',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    expect(find.text('이음'), findsOneWidget);

    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();
    expect(find.text('Jalur Belajar'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('Preset Avatar 01'), findsOneWidget);
  });
}
