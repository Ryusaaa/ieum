import 'dart:ui' show Locale;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/main.dart';

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

class _SpyVoiceOver implements VoiceOverService {
  final List<String> spoken = [];

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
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
      'opens hangul roadmap island, triggers voice over, and reviews offline SRS card',
      (WidgetTester tester) async {
    final spyVoice = _SpyVoiceOver();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [voiceOverProvider.overrideWithValue(spyVoice)],
        child: const IeumApp(),
      ),
    );
    await _pumpTransition(tester);
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await _pumpTransition(tester);

    await tester.ensureVisible(find.text('Tahap 1 • Hangul Dasar'));
    await tester.tap(find.text('Tahap 1 • Hangul Dasar'));
    await _pumpTransition(tester);

    expect(find.text('Huruf Hangul'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ㅏ (a)'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('ㅏ (a)'));
    await _pumpTransition(tester);
    await tester.tap(find.text('ㅏ (a)'));
    await _pumpTransition(tester);
    expect(spyVoice.spoken, contains('ㅏ'));

    await tester.tap(find.byTooltip('Back'));
    await _pumpTransition(tester);

    await tester.tap(find.text('Belajar'));
    await _pumpTransition(tester);
    expect(find.text('Jatuh tempo: 24 kartu'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Putar Voice Over (ko-KR)'), 200);
    await tester.tap(find.text('Putar Voice Over (ko-KR)'));
    await tester.pump();
    expect(spyVoice.spoken, contains('이음'));

    await tester.scrollUntilVisible(find.text('Lihat Arti'), 200);
    await tester.tap(find.text('Lihat Arti'));
    await _pumpTransition(tester);
    expect(find.text('penghubung'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Baik'), 200);
    await tester.tap(find.text('Baik'));
    await _pumpTransition(tester);
    expect(find.text('Jatuh tempo: 23 kartu'), findsOneWidget);
  });
}
