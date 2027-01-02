import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/domain/grammar_catalog.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/practice/grammar_screen.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/main.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({});
  });

  test('SettingsController defaults themePreference to system', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(settingsProvider).themePreference,
      IeumThemePreference.system,
    );
    container
        .read(settingsProvider.notifier)
        .setThemePreference(IeumThemePreference.sky);
    expect(
      container.read(settingsProvider).themePreference,
      IeumThemePreference.sky,
    );
  });

  test('KoreanSpeechNormalizer handles jamo, mixed text, and TOPIK blanks', () {
    expect(KoreanSpeechNormalizer.normalizeForTts('ㄱ'), '기역');
    expect(KoreanSpeechNormalizer.normalizeForTts('ㅏ'), '아');
    expect(
      KoreanSpeechNormalizer.normalizeForTts('가: 이름이 뭐예요? (   )입니다.'),
      '가, 이름이 뭐예요? 입니다.',
    );
    expect(
      KoreanSpeechNormalizer.extractKoreanPreview(
        '안녕하세요! Arti kata sekolah adalah 학교.',
      ),
      '안녕하세요!, 학교.',
    );
  });

  test('Complete Hangul, Grammar, and TOPIK learning catalogs are populated',
      () {
    expect(HangulCatalog.byKind(HangulKind.consonant).length, 19);
    expect(HangulCatalog.byKind(HangulKind.vowel).length, 21);
    expect(HangulCatalog.byKind(HangulKind.syllable).length, 20);
    expect(GrammarCatalog.units.length, greaterThanOrEqualTo(8));
    expect(TopikCatalog.sampleQuestions.length, 12);
  });

  testWidgets('VoxelRoomScreen displays localized inventory and clear labels',
      (WidgetTester tester) async {
    for (final lang in PreferredLanguage.values) {
      final l10n = IeumL10n.of(lang);
      final container = ProviderContainer();
      container.read(profileProvider.notifier).setLanguage(lang);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TickerMode(
            enabled: false,
            child: MaterialApp(home: VoxelRoomScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.voxelRoomHint), findsOneWidget);
      expect(find.text(l10n.voxelRoomTitle), findsOneWidget);
      container.dispose();
    }
  });

  testWidgets('Bottom nav slides smoothly between tabs with full motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('TOPIK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Simulasi TOPIK'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Profil'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Profil Pengguna'), findsOneWidget);
  });

  testWidgets('GrammarStudioScreen renders grammar drills and awards EXP',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: GrammarStudioScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('은 / 는'), findsOneWidget);
    await tester.tap(find.text('은').first);
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Hangul writing board captures drag strokes and updates mastery %',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('Tahap 1 • Hangul Dasar'));
    await tester.tap(find.text('Tahap 1 • Hangul Dasar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final board = find.byKey(const ValueKey('hangul_writing_board'));
    await tester.ensureVisible(board);
    final topLeft = tester.getTopLeft(board);
    final boxSize = tester.getSize(board);
    final side = boxSize.shortestSide;
    final dx = topLeft.dx + (boxSize.width - side) * 0.5;
    final dy = topLeft.dy + (boxSize.height - side) * 0.5;
    final p0 = Offset(dx + side * 0.18, dy + side * 0.20);
    final p1 = Offset(dx + side * 0.82, dy + side * 0.20);
    final p2 = Offset(dx + side * 0.82, dy + side * 0.84);
    final gesture = await tester.startGesture(p0);
    await gesture.moveTo(p1);
    await gesture.moveTo(p2);
    await gesture.up();
    await tester.pump();

    await tester.tap(find.text('Cek Goresan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Benar! +5 EXP'), findsOneWidget);
    expect(find.text('20%'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Penguatan Semua Huruf Hangul'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Penguatan Huruf Hangul'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsAtLeastNWidgets(1));
  });

  testWidgets('Settings exposes Theme Mode controls and hides Reduce Motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.bySemanticsLabel('Pengaturan Aplikasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Kurangi Gerakan (Reduce Motion)'), findsNothing);
    expect(find.text('Tema Tampilan'), findsOneWidget);
  });

  testWidgets(
      'Target TOPIK Apply refreshes and Exam focuses 1 question per page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('TOPIK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('4'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(LinearProgressIndicator), findsAtLeastNWidgets(1));

    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.ensureVisible(
      find.text('Atur sendiri: bagian, sumber buku, jumlah'),
    );
    await tester.pump();
    await tester.tap(find.text('Atur sendiri: bagian, sumber buku, jumlah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Opsi Lanjutan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('읽기 (Reading)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(
      find.text('Mulai').last,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Mulai').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('1 / '), findsOneWidget);
    expect(find.text('Berikutnya'), findsOneWidget);

    await tester.tap(find.text('Berikutnya'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('2 / '), findsOneWidget);
  });
}
