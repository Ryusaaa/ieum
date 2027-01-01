import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/learning_path.dart';
import 'package:ieum_app/features/dashboard/dashboard_screen.dart';
import 'package:ieum_app/features/dashboard/learning_path_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LearningPathEngine', () {
    test(
        'placement test bank has 10 valid unique questions per lockable island',
        () {
      for (final island in [
        LearningIslandId.partikel,
        LearningIslandId.konjugasi,
        LearningIslandId.ekspresi,
        LearningIslandId.penghubung,
      ]) {
        final questions = PlacementTestBank.questionsFor(island);
        expect(questions.length, PlacementTestBank.questionsPerTest);
        final ids = questions.map((q) => q.id).toSet();
        expect(ids.length, questions.length);
        for (final q in questions) {
          expect(q.options.toSet().length, q.options.length);
          expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        }
      }
    });

    test('soft unlock requires previous island mastery or >= 80% placement',
        () {
      final lockedPath = LearningPathEngine.buildPath(
        hangulMasteredCount: 5,
        hangulTotalCount: 24,
        partikelProgressPercent: 0,
        partikelMastered: false,
        konjugasiProgressPercent: 0,
        konjugasiMastered: false,
        ekspresiProgressPercent: 0,
        ekspresiMastered: false,
        penghubungProgressPercent: 0,
        penghubungMastered: false,
        placementUnlockedIslands: const {},
      );
      expect(lockedPath[0].isUnlocked, isTrue);
      expect(lockedPath[0].progressPercent, 20);
      expect(lockedPath[1].isUnlocked, isFalse);
      expect(lockedPath[2].isUnlocked, isFalse);

      final questions =
          PlacementTestBank.questionsFor(LearningIslandId.partikel);
      final failAnswers = {
        for (var i = 0; i < 7; i++) questions[i].id: questions[i].correctIndex,
      };
      final failEval = LearningPathEngine.evaluatePlacement(
        islandId: LearningIslandId.partikel,
        questions: questions,
        answers: failAnswers,
      );
      expect(failEval.percent, 70);
      expect(failEval.passed, isFalse);

      final passAnswers = {
        for (var i = 0; i < 8; i++) questions[i].id: questions[i].correctIndex,
      };
      final passEval = LearningPathEngine.evaluatePlacement(
        islandId: LearningIslandId.partikel,
        questions: questions,
        answers: passAnswers,
      );
      expect(passEval.percent, 80);
      expect(passEval.passed, isTrue);

      final unlockedPath = LearningPathEngine.buildPath(
        hangulMasteredCount: 5,
        hangulTotalCount: 24,
        partikelProgressPercent: 0,
        partikelMastered: false,
        konjugasiProgressPercent: 0,
        konjugasiMastered: false,
        ekspresiProgressPercent: 0,
        ekspresiMastered: false,
        penghubungProgressPercent: 0,
        penghubungMastered: false,
        placementUnlockedIslands: const {LearningIslandId.partikel},
      );
      expect(unlockedPath[1].isUnlocked, isTrue);
      expect(unlockedPath[1].unlockedByPlacement, isTrue);
    });

    test('furniture rewards unlock on mastered and never duplicate', () {
      final firstGrant = LearningPathEngine.grantRewardsForMastered(
        masteredIslands: const {
          LearningIslandId.hangul,
          LearningIslandId.partikel,
        },
        alreadyClaimed: const {},
      );
      expect(
          firstGrant.newlyGranted, containsAll(['poster_hangul', 'rak_buku']));
      expect(
        firstGrant.allUnlocked,
        containsAll(['meja', 'kursi', 'poster_hangul', 'rak_buku']),
      );

      final secondGrant = LearningPathEngine.grantRewardsForMastered(
        masteredIslands: const {
          LearningIslandId.hangul,
          LearningIslandId.partikel,
        },
        alreadyClaimed: firstGrant.allUnlocked,
      );
      expect(secondGrant.newlyGranted, isEmpty);

      final seasonalGrant = LearningPathEngine.grantRewardsForMastered(
        masteredIslands: const {
          LearningIslandId.hangul,
          LearningIslandId.partikel,
          LearningIslandId.konjugasi,
        },
        alreadyClaimed: firstGrant.allUnlocked,
      );
      expect(
        seasonalGrant.newlyGranted,
        containsAll(['lampu_meja', 'musim_semi', 'chuseok', 'seollal']),
      );
    });

    test('LearningPathController persists placement unlock', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final questions =
          PlacementTestBank.questionsFor(LearningIslandId.partikel);
      final answers = {
        for (final q in questions) q.id: q.correctIndex,
      };
      final eval = await container
          .read(learningPathProvider.notifier)
          .submitPlacementTest(
            islandId: LearningIslandId.partikel,
            answers: answers,
          );
      expect(eval.passed, isTrue);
      expect(
        container
            .read(learningPathProvider)
            .nodeFor(LearningIslandId.partikel)
            .isUnlocked,
        isTrue,
      );
    });
  });

  testWidgets('DashboardScreen mounts all 5 voxel islands', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TickerMode(
          enabled: false,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const DashboardScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const ValueKey('dashboard_island_map')), findsOneWidget);
    for (var i = 1; i <= 5; i++) {
      expect(find.byKey(ValueKey('dashboard_island_$i')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
