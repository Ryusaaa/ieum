import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/widgets/ieum_formatted_text.dart';
import 'package:ieum_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SpyTutorVoiceOver implements VoiceOverService {
  final List<String> spoken = [];
  int stopCount = 0;

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'streams AI tutor reply, avoids looping voice-over, and stops audio on exit',
      (WidgetTester tester) async {
    final spyVoice = _SpyTutorVoiceOver();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [voiceOverProvider.overrideWithValue(spyVoice)],
        child: const IeumApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Tutor'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('AI Tutor 이음'), findsOneWidget);
    expect(find.text('Sandbox'), findsOneWidget);
    expect(find.text('Siapa kamu?'), findsOneWidget);
    expect(find.text('Contoh TOPIK I'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'Apa arti 이음?');
    await tester.tap(find.text('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('안녕하세요!'), findsOneWidget);
    expect(find.text('Putar Ulang Suara'), findsOneWidget);
    final spokenAfterFirst = spyVoice.spoken.length;
    expect(spokenAfterFirst, 1);

    await tester.tap(find.text('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(spyVoice.spoken.length, spokenAfterFirst);

    await tester.enterText(find.byType(TextField), 'siapa anda?');
    await tester.tap(find.text('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Tutor Ieum'), findsOneWidget);
    expect(find.textContaining('Agnes-3.0'), findsNothing);
    expect(find.textContaining('Sapiens'), findsNothing);

    await tester.enterText(find.byType(TextField), 'buatkan kode python');
    await tester.tap(find.text('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('hanya dapat membantu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'budaya hanbok Korea');
    await tester.tap(find.text('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('jondaetmal'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'siapa pembuat aplikasi ieum ini?',
    );
    await tester.tap(find.text('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Ryusaaa'), findsOneWidget);
    expect(find.textContaining('solo developer'), findsOneWidget);
    expect(find.textContaining('open source'), findsOneWidget);

    final stopsBeforeExit = spyVoice.stopCount;
    await tester.tap(find.text('Beranda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(spyVoice.stopCount, greaterThan(stopsBeforeExit));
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
