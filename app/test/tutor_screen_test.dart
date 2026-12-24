import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/widgets/ieum_formatted_text.dart';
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
    expect(find.text('Sandbox'), findsOneWidget);
    expect(find.text('Siapa kamu?'), findsOneWidget);
    expect(find.text('Contoh TOPIK I'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'Apa arti 이음?');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('안녕하세요!'), findsOneWidget);
    expect(find.text('Putar Ulang Suara'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'siapa anda?');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tutor Ieum'), findsOneWidget);
    expect(find.textContaining('Agnes-3.0'), findsNothing);
    expect(find.textContaining('Sapiens'), findsNothing);

    await tester.enterText(find.byType(TextField), 'buatkan kode python');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('hanya dapat membantu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'budaya hanbok Korea');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('jondaetmal'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'siapa pembuat aplikasi ieum ini?',
    );
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ryusaaa'), findsOneWidget);
    expect(find.textContaining('solo developer'), findsOneWidget);
    expect(find.textContaining('open source'), findsOneWidget);
  });

  testWidgets(
      'IeumFormattedText strips literal ** and renders headings and bullets',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: IeumFormattedText(
            text: '### **Judul**\n- **안녕하세요** = Halo\n* 반갑습니다',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('**'), findsNothing);
    expect(find.textContaining('###'), findsNothing);
    expect(find.textContaining('• 안녕하세요 = Halo', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('• 반갑습니다', findRichText: true), findsOneWidget);
  });
}
