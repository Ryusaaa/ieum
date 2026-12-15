import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/main.dart';

class _NoopVoiceOver implements VoiceOverService {
  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  testWidgets(
      'streams AI tutor reply and supports quick replies on TutorScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [voiceOverProvider.overrideWithValue(_NoopVoiceOver())],
        child: const IeumApp(reduceMotion: true),
      ),
    );
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('AI Tutor 이음'), findsOneWidget);
    expect(find.text('Contoh TOPIK I'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Apa arti 이음?');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('안녕하세요!'), findsOneWidget);
    expect(find.text('Putar Ulang Suara'), findsOneWidget);
  });
}
