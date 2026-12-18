import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/domain/topik_session.dart';

void main() {
  group('TopikScoringEngine golden boundaries', () {
    test('resolves exact PBT TOPIK I level boundaries (79/80, 139/140)', () {
      const format = TopikExamFormats.pbtTopik1;
      expect(TopikScoringEngine.resolveLevel(format, 0), isNull);
      expect(TopikScoringEngine.resolveLevel(format, 79), isNull);
      expect(TopikScoringEngine.resolveLevel(format, 80), 1);
      expect(TopikScoringEngine.resolveLevel(format, 139), 1);
      expect(TopikScoringEngine.resolveLevel(format, 140), 2);
      expect(TopikScoringEngine.resolveLevel(format, 200), 2);
    });

    test(
      'resolves exact PBT TOPIK II level boundaries (119/120, 149/150, 189/190, 229/230)',
      () {
        const format = TopikExamFormats.pbtTopik2;
        expect(TopikScoringEngine.resolveLevel(format, 119), isNull);
        expect(TopikScoringEngine.resolveLevel(format, 120), 3);
        expect(TopikScoringEngine.resolveLevel(format, 149), 3);
        expect(TopikScoringEngine.resolveLevel(format, 150), 4);
        expect(TopikScoringEngine.resolveLevel(format, 189), 4);
        expect(TopikScoringEngine.resolveLevel(format, 190), 5);
        expect(TopikScoringEngine.resolveLevel(format, 229), 5);
        expect(TopikScoringEngine.resolveLevel(format, 230), 6);
        expect(TopikScoringEngine.resolveLevel(format, 300), 6);
      },
    );

    test('resolves exact iBT TOPIK I & II boundaries and format switching', () {
      const ibt1 = TopikExamFormats.ibtTopik1;
      expect(TopikScoringEngine.resolveLevel(ibt1, 120), isNull);
      expect(TopikScoringEngine.resolveLevel(ibt1, 121), 1);
      expect(TopikScoringEngine.resolveLevel(ibt1, 235), 1);
      expect(TopikScoringEngine.resolveLevel(ibt1, 236), 2);
      expect(TopikScoringEngine.resolveLevel(ibt1, 400), 2);

      const ibt2 = TopikExamFormats.ibtTopik2;
      expect(TopikScoringEngine.resolveLevel(ibt2, 190), isNull);
      expect(TopikScoringEngine.resolveLevel(ibt2, 191), 3);
      expect(TopikScoringEngine.resolveLevel(ibt2, 290), 3);
      expect(TopikScoringEngine.resolveLevel(ibt2, 291), 4);
      expect(TopikScoringEngine.resolveLevel(ibt2, 360), 4);
      expect(TopikScoringEngine.resolveLevel(ibt2, 361), 5);
      expect(TopikScoringEngine.resolveLevel(ibt2, 430), 5);
      expect(TopikScoringEngine.resolveLevel(ibt2, 431), 6);

      expect(
        TopikExamFormats.resolve(TopikExamScheme.pbt, TopikExamTier.topik1),
        TopikExamFormats.pbtTopik1,
      );
      expect(
        TopikExamFormats.resolve(TopikExamScheme.ibt, TopikExamTier.topik2),
        TopikExamFormats.ibtTopik2,
      );
    });
  });

  group('TopikScoringEngine section and exam evaluation', () {
    test('scores all correct and all blank accurately with even estimation',
        () {
      const format = TopikExamFormats.pbtTopik1;
      const items = [
        TopikScorableItem(
          id: 'r1',
          section: TopikSection.reading,
          optionCount: 4,
          correctIndex: 0,
        ),
        TopikScorableItem(
          id: 'r2',
          section: TopikSection.reading,
          optionCount: 4,
          correctIndex: 2,
        ),
        TopikScorableItem(
          id: 'l1',
          section: TopikSection.listening,
          optionCount: 4,
          correctIndex: 1,
        ),
        TopikScorableItem(
          id: 'l2',
          section: TopikSection.listening,
          optionCount: 4,
          correctIndex: 3,
        ),
      ];

      final allCorrectReading = TopikScoringEngine.scoreSection(
        format: format,
        section: TopikSection.reading,
        items: items,
        answers: const {'r1': 0, 'r2': 2},
      );
      final allCorrectListening = TopikScoringEngine.scoreSection(
        format: format,
        section: TopikSection.listening,
        items: items,
        answers: const {'l1': 1, 'l2': 3},
      );
      final evalFull = TopikScoringEngine.evaluateExam(
        format: format,
        sectionResults: {
          TopikSection.reading: allCorrectReading,
          TopikSection.listening: allCorrectListening,
        },
      );
      expect(allCorrectReading.roundedScore, 100);
      expect(allCorrectReading.usesEstimatedWeights, isTrue);
      expect(evalFull.allRequiredSectionsCompleted, isTrue);
      expect(evalFull.roundedScoreMin, 200);
      expect(evalFull.estimatedLevelMin, 2);
      expect(evalFull.isEstimated, isTrue);

      final allBlankReading = TopikScoringEngine.scoreSection(
        format: format,
        section: TopikSection.reading,
        items: items,
        answers: const {},
      );
      expect(allBlankReading.roundedScore, 0);
      expect(allBlankReading.answeredCount, 0);
    });

    test('excludes unkeyed questions and flags them without silent scoring',
        () {
      const format = TopikExamFormats.pbtTopik1;
      const items = [
        TopikScorableItem(
          id: 'r1',
          section: TopikSection.reading,
          optionCount: 4,
          correctIndex: 0,
        ),
        TopikScorableItem(
          id: 'r2',
          section: TopikSection.reading,
          optionCount: 4,
          correctIndex: null,
        ),
        TopikScorableItem(
          id: 'r3',
          section: TopikSection.reading,
          optionCount: 4,
          correctIndex: 9,
        ),
      ];

      final result = TopikScoringEngine.scoreSection(
        format: format,
        section: TopikSection.reading,
        items: items,
        answers: const {'r1': 0, 'r2': 0, 'r3': 0},
      );

      expect(result.scorableCount, 1);
      expect(result.correctCount, 1);
      expect(result.unkeyedCount, 2);
      expect(result.unkeyedQuestionIds, ['r2', 'r3']);
      expect(result.roundedScore, 100);
    });

    test('does not compute level when required sections are incomplete', () {
      const format = TopikExamFormats.pbtTopik1;
      const items = [
        TopikScorableItem(
          id: 'r1',
          section: TopikSection.reading,
          optionCount: 4,
          correctIndex: 0,
        ),
      ];

      final readingOnly = TopikScoringEngine.scoreSection(
        format: format,
        section: TopikSection.reading,
        items: items,
        answers: const {'r1': 0},
      );

      final eval = TopikScoringEngine.evaluateExam(
        format: format,
        sectionResults: {TopikSection.reading: readingOnly},
      );

      expect(eval.allRequiredSectionsCompleted, isFalse);
      expect(eval.estimatedLevelMin, isNull);
      expect(eval.estimatedLevelMax, isNull);
      expect(eval.roundedScoreMin, 100);
    });

    test('produces level range when writing uses self-assessment range', () {
      const format = TopikExamFormats.pbtTopik2;
      const readingResult = TopikSectionScoreResult(
        section: TopikSection.reading,
        score: 70,
        maxScore: 100,
        scorableCount: 10,
        correctCount: 7,
        answeredCount: 10,
        unkeyedQuestionIds: [],
        usesEstimatedWeights: true,
      );
      const listeningResult = TopikSectionScoreResult(
        section: TopikSection.listening,
        score: 70,
        maxScore: 100,
        scorableCount: 10,
        correctCount: 7,
        answeredCount: 10,
        unkeyedQuestionIds: [],
        usesEstimatedWeights: true,
      );

      final eval = TopikScoringEngine.evaluateExam(
        format: format,
        sectionResults: const {
          TopikSection.reading: readingResult,
          TopikSection.listening: listeningResult,
        },
        writingSelfScoreMin: 30,
        writingSelfScoreMax: 60,
      );

      expect(eval.allRequiredSectionsCompleted, isTrue);
      expect(eval.roundedScoreMin, 170);
      expect(eval.roundedScoreMax, 200);
      expect(eval.estimatedLevelMin, 4);
      expect(eval.estimatedLevelMax, 5);
      expect(eval.hasLevelRange, isTrue);
    });
  });

  group('TopikReadinessEvaluator', () {
    test('returns range for fewer than 3 attempts and weights recent higher',
        () {
      final empty = TopikReadinessEvaluator.evaluate(const []);
      expect(empty.hasMinimumData, isFalse);
      expect(empty.attemptCount, 0);

      final lowData = TopikReadinessEvaluator.evaluate(const [60, 80]);
      expect(lowData.hasMinimumData, isFalse);
      expect(lowData.isRange, isTrue);
      expect(lowData.weightedPercent, 73);
      expect(lowData.minPercent, 63);
      expect(lowData.maxPercent, 83);

      final enough = TopikReadinessEvaluator.evaluate(const [40, 60, 90]);
      expect(enough.hasMinimumData, isTrue);
      expect(enough.isRange, isFalse);
      expect(enough.weightedPercent, 72);
    });
  });
}
