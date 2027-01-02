import 'dart:ui' show Locale;
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/domain/hangul_stroke_evaluator.dart';
import 'package:ieum_app/domain/hangul_syllable_family.dart';
import 'package:ieum_app/features/practice/hangul_mastery_controller.dart';
import 'package:ieum_app/features/practice/hangul_screen.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<List<Offset>> _scaleTemplate(String glyph, Size board) {
  final template = HangulStrokeEvaluator.templateForGlyph(glyph);
  final side = math.min(board.width, board.height);
  final dx = (board.width - side) * 0.5;
  final dy = (board.height - side) * 0.5;
  return [
    for (final stroke in template)
      [
        for (final p in stroke) Offset(dx + p.dx * side, dy + p.dy * side),
      ],
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const board = Size(240, 190);

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({});
  });

  group('HangulStrokeEvaluator', () {
    test('rejects full-board scribble (coretan penuh)', () {
      final scribble = <List<Offset>>[
        [
          for (var i = 0; i < 12; i++)
            Offset(
              i.isEven ? 10 : 230,
              15.0 + i * 14,
            ),
        ],
      ];
      final eval = HangulStrokeEvaluator.evaluate(
        glyph: 'ㄱ',
        strokes: scribble,
        boardSize: board,
      );
      expect(eval.passed, isFalse);
      expect(eval.precisionScore, lessThan(60));
    });

    test('rejects random off-path lines (garis acak)', () {
      final randomLines = <List<Offset>>[
        const [Offset(20, 170), Offset(220, 20)],
        const [Offset(30, 30), Offset(210, 160)],
        const [Offset(120, 10), Offset(120, 180)],
      ];
      final eval = HangulStrokeEvaluator.evaluate(
        glyph: 'ㅡ',
        strokes: randomLines,
        boardSize: board,
      );
      expect(eval.passed, isFalse);
      expect(eval.totalScore, lessThan(70));
    });

    test('rejects strokes shorter than 30% of board', () {
      final eval = HangulStrokeEvaluator.evaluate(
        glyph: 'ㅣ',
        strokes: const [
          [Offset(120, 90), Offset(120, 105)],
        ],
        boardSize: board,
      );
      expect(eval.passed, isFalse);
      expect(eval.feedbackCode, HangulStrokeFeedbackCode.tooShort);
    });

    test('passes valid strokes for ㄱ, ㄹ, ㅡ, ㅣ, ㅇ, and composed syllables', () {
      for (final glyph in ['ㄱ', 'ㄹ', 'ㅡ', 'ㅣ', 'ㅇ', '라', '물']) {
        final strokes = _scaleTemplate(glyph, board);
        final eval = HangulStrokeEvaluator.evaluate(
          glyph: glyph,
          strokes: strokes,
          boardSize: board,
        );
        expect(eval.passed, isTrue, reason: '$glyph should pass');
        expect(eval.totalScore, greaterThanOrEqualTo(70), reason: glyph);
        expect(eval.coverageScore, greaterThanOrEqualTo(60), reason: glyph);
        expect(eval.precisionScore, greaterThanOrEqualTo(60), reason: glyph);
      }
    });

    test('penalizes reversed stroke order / direction (urutan terbalik)', () {
      final normalStrokes = _scaleTemplate('ㅏ', board);
      final reversedOrder = [
        normalStrokes[1].reversed.toList(),
        normalStrokes[0].reversed.toList(),
      ];

      final normalEval = HangulStrokeEvaluator.evaluate(
        glyph: 'ㅏ',
        strokes: normalStrokes,
        boardSize: board,
      );
      final reversedEval = HangulStrokeEvaluator.evaluate(
        glyph: 'ㅏ',
        strokes: reversedOrder,
        boardSize: board,
      );

      expect(normalEval.passed, isTrue);
      expect(reversedEval.strokeScore, lessThan(normalEval.strokeScore));
      expect(reversedEval.strokeScore, lessThan(60));
    });
  });

  group('HangulSyllableFamilyGenerator', () {
    test('generates 3 varied syllables centered on ㄹ including batchim', () {
      final entry = HangulCatalog.entries.firstWhere((e) => e.glyph == 'ㄹ');
      final family = HangulSyllableFamilyGenerator.stageTwoSyllables(entry);
      expect(family.length, 3);
      expect(family.map((s) => s.glyph).toSet().length, 3);
      expect(family.every((s) => s.coreGlyph == 'ㄹ'), isTrue);
      expect(family[0].glyph, '라');
      expect(family[1].glyph, '로');
      expect(family[2].glyph, '물');
    });

    test('generates 3 varied syllables centered on vowel ㅏ', () {
      final entry = HangulCatalog.entries.firstWhere((e) => e.glyph == 'ㅏ');
      final family = HangulSyllableFamilyGenerator.stageTwoSyllables(entry);
      expect(family.length, 3);
      expect(family.every((s) => s.coreGlyph == 'ㅏ'), isTrue);
      expect(family.map((s) => s.glyph).toList(), ['아', '가', '나']);
    });
  });

  group('Hangul 4-stage mastery & migration', () {
    test('migrates legacy >=80% to stage 2 and >0% to stage 1 without EXP loss',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        ProgressStore.legacyHangulMasteryKey,
        jsonEncode({'ㄱ': 80, 'ㄴ': 50, 'ㄷ': 100, 'ㄹ': 0}),
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final ctrl = container.read(hangulMasteryProvider.notifier);
      await ctrl.ensureHydrated();

      expect(ctrl.stageOf('ㄱ'), 2);
      expect(ctrl.percentOf('ㄱ'), 60);
      expect(ctrl.stageOf('ㄴ'), 1);
      expect(ctrl.percentOf('ㄴ'), 20);
      expect(ctrl.stageOf('ㄷ'), 2);
      expect(ctrl.percentOf('ㄷ'), 60);
      expect(ctrl.stageOf('ㄹ'), 0);
      expect(ctrl.isMastered('ㄷ'), isFalse);
    });

    test(
        'stage 4 schedules review tomorrow and failed review demotes to stage 3',
        () async {
      final today = DateTime(2026, 8, 10, 14, 0);
      final tomorrow = DateTime(2026, 8, 11, 9, 0);

      final container = ProviderContainer(
        overrides: [progressClockProvider.overrideWithValue(() => today)],
      );
      addTearDown(container.dispose);
      final ctrl = container.read(hangulMasteryProvider.notifier);
      await ctrl.ensureHydrated();

      ctrl.completeStage('ㄱ', 4, now: today);
      expect(ctrl.stageOf('ㄱ'), 4);
      expect(ctrl.percentOf('ㄱ'), 100);
      expect(ctrl.isMastered('ㄱ'), isTrue);
      expect(ctrl.isDueForReview('ㄱ', now: today), isFalse);
      expect(ctrl.isDueForReview('ㄱ', now: tomorrow), isTrue);

      ctrl.recordReviewResult('ㄱ', passed: false, now: tomorrow);
      expect(ctrl.stageOf('ㄱ'), 3);
      expect(ctrl.percentOf('ㄱ'), 80);
      expect(ctrl.isMastered('ㄱ'), isFalse);

      ctrl.recordReviewResult('ㄴ', passed: true, now: tomorrow);
      expect(ctrl.stageOf('ㄴ'), 0);
    });

    testWidgets('CP 4 hint toggles stroke count and sound hint on demand',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const HangulStudioScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('CP 4'));
      await tester.pump();

      expect(find.text('Lihat Petunjuk'), findsOneWidget);
      expect(find.textContaining('Petunjuk:'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('hangul_cp4_hint_btn')));
      await tester.pump();

      expect(find.text('Sembunyikan Petunjuk'), findsOneWidget);
      expect(find.textContaining('Petunjuk:'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('hangul_cp4_hint_btn')));
      await tester.pump();

      expect(find.text('Lihat Petunjuk'), findsOneWidget);
      expect(find.textContaining('Petunjuk:'), findsNothing);
    });
  });
}
