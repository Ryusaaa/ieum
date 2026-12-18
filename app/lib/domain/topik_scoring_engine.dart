import 'package:ieum_app/domain/topik_session.dart';

enum TopikExamScheme {
  pbt('pbt', 'PBT'),
  ibt('ibt', 'iBT');

  const TopikExamScheme(this.code, this.label);

  final String code;
  final String label;
}

enum TopikExamTier {
  topik1('topik_1', 'TOPIK I'),
  topik2('topik_2', 'TOPIK II');

  const TopikExamTier(this.code, this.label);

  final String code;
  final String label;
}

enum TopikPracticeMode {
  practice('practice'),
  simulation('simulation');

  const TopikPracticeMode(this.code);

  final String code;
}

class TopikSectionSpec {
  const TopikSectionSpec({
    required this.section,
    required this.questionCount,
    required this.durationMinutes,
    required this.maxPoints,
  });

  final TopikSection section;
  final int questionCount;
  final int durationMinutes;
  final int maxPoints;
}

class TopikLevelThreshold {
  const TopikLevelThreshold({
    required this.level,
    required this.minScore,
  });

  final int level;
  final int minScore;
}

class TopikExamFormatSpec {
  const TopikExamFormatSpec({
    required this.schemaVersion,
    required this.verifiedDateIso,
    required this.scheme,
    required this.tier,
    required this.maxTotalScore,
    required this.sections,
    required this.thresholds,
  });

  final int schemaVersion;
  final String verifiedDateIso;
  final TopikExamScheme scheme;
  final TopikExamTier tier;
  final int maxTotalScore;
  final List<TopikSectionSpec> sections;
  final List<TopikLevelThreshold> thresholds;

  TopikSectionSpec? specFor(TopikSection section) {
    for (final spec in sections) {
      if (spec.section == section) {
        return spec;
      }
    }
    return null;
  }

  int get totalDurationMinutes {
    var sum = 0;
    for (final spec in sections) {
      sum += spec.durationMinutes;
    }
    return sum;
  }

  List<TopikSection> get availableSections =>
      sections.map((s) => s.section).toList(growable: false);
}

class TopikExamFormats {
  TopikExamFormats._();

  static const int currentSchemaVersion = 1;
  static const String currentVerifiedDateIso = '2026-12-18';

  static const TopikExamFormatSpec pbtTopik1 = TopikExamFormatSpec(
    schemaVersion: currentSchemaVersion,
    verifiedDateIso: currentVerifiedDateIso,
    scheme: TopikExamScheme.pbt,
    tier: TopikExamTier.topik1,
    maxTotalScore: 200,
    sections: [
      TopikSectionSpec(
        section: TopikSection.listening,
        questionCount: 30,
        durationMinutes: 40,
        maxPoints: 100,
      ),
      TopikSectionSpec(
        section: TopikSection.reading,
        questionCount: 40,
        durationMinutes: 60,
        maxPoints: 100,
      ),
    ],
    thresholds: [
      TopikLevelThreshold(level: 1, minScore: 80),
      TopikLevelThreshold(level: 2, minScore: 140),
    ],
  );

  static const TopikExamFormatSpec pbtTopik2 = TopikExamFormatSpec(
    schemaVersion: currentSchemaVersion,
    verifiedDateIso: currentVerifiedDateIso,
    scheme: TopikExamScheme.pbt,
    tier: TopikExamTier.topik2,
    maxTotalScore: 300,
    sections: [
      TopikSectionSpec(
        section: TopikSection.listening,
        questionCount: 50,
        durationMinutes: 60,
        maxPoints: 100,
      ),
      TopikSectionSpec(
        section: TopikSection.reading,
        questionCount: 50,
        durationMinutes: 70,
        maxPoints: 100,
      ),
      TopikSectionSpec(
        section: TopikSection.writing,
        questionCount: 4,
        durationMinutes: 50,
        maxPoints: 100,
      ),
    ],
    thresholds: [
      TopikLevelThreshold(level: 3, minScore: 120),
      TopikLevelThreshold(level: 4, minScore: 150),
      TopikLevelThreshold(level: 5, minScore: 190),
      TopikLevelThreshold(level: 6, minScore: 230),
    ],
  );

  static const TopikExamFormatSpec ibtTopik1 = TopikExamFormatSpec(
    schemaVersion: currentSchemaVersion,
    verifiedDateIso: currentVerifiedDateIso,
    scheme: TopikExamScheme.ibt,
    tier: TopikExamTier.topik1,
    maxTotalScore: 400,
    sections: [
      TopikSectionSpec(
        section: TopikSection.listening,
        questionCount: 26,
        durationMinutes: 30,
        maxPoints: 200,
      ),
      TopikSectionSpec(
        section: TopikSection.reading,
        questionCount: 26,
        durationMinutes: 40,
        maxPoints: 200,
      ),
    ],
    thresholds: [
      TopikLevelThreshold(level: 1, minScore: 121),
      TopikLevelThreshold(level: 2, minScore: 236),
    ],
  );

  static const TopikExamFormatSpec ibtTopik2 = TopikExamFormatSpec(
    schemaVersion: currentSchemaVersion,
    verifiedDateIso: currentVerifiedDateIso,
    scheme: TopikExamScheme.ibt,
    tier: TopikExamTier.topik2,
    maxTotalScore: 600,
    sections: [
      TopikSectionSpec(
        section: TopikSection.listening,
        questionCount: 30,
        durationMinutes: 35,
        maxPoints: 200,
      ),
      TopikSectionSpec(
        section: TopikSection.reading,
        questionCount: 30,
        durationMinutes: 40,
        maxPoints: 200,
      ),
      TopikSectionSpec(
        section: TopikSection.writing,
        questionCount: 3,
        durationMinutes: 50,
        maxPoints: 200,
      ),
    ],
    thresholds: [
      TopikLevelThreshold(level: 3, minScore: 191),
      TopikLevelThreshold(level: 4, minScore: 291),
      TopikLevelThreshold(level: 5, minScore: 361),
      TopikLevelThreshold(level: 6, minScore: 431),
    ],
  );

  static TopikExamFormatSpec resolve(
    TopikExamScheme scheme,
    TopikExamTier tier,
  ) {
    return switch ((scheme, tier)) {
      (TopikExamScheme.pbt, TopikExamTier.topik1) => pbtTopik1,
      (TopikExamScheme.pbt, TopikExamTier.topik2) => pbtTopik2,
      (TopikExamScheme.ibt, TopikExamTier.topik1) => ibtTopik1,
      (TopikExamScheme.ibt, TopikExamTier.topik2) => ibtTopik2,
    };
  }
}

class TopikScorableItem {
  const TopikScorableItem({
    required this.id,
    required this.section,
    required this.optionCount,
    this.correctIndex,
    this.pointWeight,
  });

  final String id;
  final TopikSection section;
  final int optionCount;
  final int? correctIndex;
  final double? pointWeight;

  bool get hasValidKey =>
      correctIndex != null && correctIndex! >= 0 && correctIndex! < optionCount;
}

class TopikSectionScoreResult {
  const TopikSectionScoreResult({
    required this.section,
    required this.score,
    required this.maxScore,
    required this.scorableCount,
    required this.correctCount,
    required this.answeredCount,
    required this.unkeyedQuestionIds,
    required this.usesEstimatedWeights,
  });

  final TopikSection section;
  final double score;
  final int maxScore;
  final int scorableCount;
  final int correctCount;
  final int answeredCount;
  final List<String> unkeyedQuestionIds;
  final bool usesEstimatedWeights;

  int get roundedScore => score.round();
  int get unkeyedCount => unkeyedQuestionIds.length;
  double get accuracyRatio =>
      scorableCount == 0 ? 0.0 : correctCount / scorableCount;
}

class TopikExamEvaluation {
  const TopikExamEvaluation({
    required this.format,
    required this.sectionResults,
    required this.totalScoreMin,
    required this.totalScoreMax,
    required this.allRequiredSectionsCompleted,
    required this.estimatedLevelMin,
    required this.estimatedLevelMax,
    required this.isEstimated,
    required this.unkeyedCount,
  });

  final TopikExamFormatSpec format;
  final Map<TopikSection, TopikSectionScoreResult> sectionResults;
  final double totalScoreMin;
  final double totalScoreMax;
  final bool allRequiredSectionsCompleted;
  final int? estimatedLevelMin;
  final int? estimatedLevelMax;
  final bool isEstimated;
  final int unkeyedCount;

  bool get hasScoreRange => (totalScoreMax - totalScoreMin).abs() > 0.01;
  bool get hasLevelRange => estimatedLevelMin != estimatedLevelMax;
  int get roundedScoreMin => totalScoreMin.round();
  int get roundedScoreMax => totalScoreMax.round();
}

class TopikScoringEngine {
  TopikScoringEngine._();

  static TopikSectionScoreResult scoreSection({
    required TopikExamFormatSpec format,
    required TopikSection section,
    required List<TopikScorableItem> items,
    required Map<String, int> answers,
  }) {
    final spec = format.specFor(section);
    final maxPoints = spec?.maxPoints ?? 100;
    final sectionItems =
        items.where((item) => item.section == section).toList(growable: false);
    final unkeyedIds = <String>[];
    final scorable = <TopikScorableItem>[];

    for (final item in sectionItems) {
      if (!item.hasValidKey) {
        unkeyedIds.add(item.id);
      } else {
        scorable.add(item);
      }
    }

    if (scorable.isEmpty) {
      return TopikSectionScoreResult(
        section: section,
        score: 0,
        maxScore: maxPoints,
        scorableCount: 0,
        correctCount: 0,
        answeredCount: 0,
        unkeyedQuestionIds: unkeyedIds,
        usesEstimatedWeights: true,
      );
    }

    final allWeighted = scorable
        .every((item) => item.pointWeight != null && item.pointWeight! > 0);
    final totalExplicitWeight = allWeighted
        ? scorable.fold<double>(0, (acc, item) => acc + item.pointWeight!)
        : 0.0;
    final evenPoint = maxPoints / scorable.length;

    var correctCount = 0;
    var answeredCount = 0;
    var earned = 0.0;

    for (final item in scorable) {
      final selected = answers[item.id];
      if (selected != null) {
        answeredCount++;
        if (selected == item.correctIndex) {
          correctCount++;
          if (allWeighted && totalExplicitWeight > 0) {
            earned += (item.pointWeight! / totalExplicitWeight) * maxPoints;
          } else {
            earned += evenPoint;
          }
        }
      }
    }

    final clampedScore = earned.clamp(0.0, maxPoints.toDouble());
    return TopikSectionScoreResult(
      section: section,
      score: clampedScore,
      maxScore: maxPoints,
      scorableCount: scorable.length,
      correctCount: correctCount,
      answeredCount: answeredCount,
      unkeyedQuestionIds: unkeyedIds,
      usesEstimatedWeights: !allWeighted,
    );
  }

  static int? resolveLevel(TopikExamFormatSpec format, double totalScore) {
    final rounded = totalScore.floor();
    int? achieved;
    for (final threshold in format.thresholds) {
      if (rounded >= threshold.minScore) {
        achieved = threshold.level;
      }
    }
    return achieved;
  }

  static TopikExamEvaluation evaluateExam({
    required TopikExamFormatSpec format,
    required Map<TopikSection, TopikSectionScoreResult> sectionResults,
    double? writingSelfScoreMin,
    double? writingSelfScoreMax,
  }) {
    var baseScore = 0.0;
    var unkeyedCount = 0;
    for (final entry in sectionResults.entries) {
      unkeyedCount += entry.value.unkeyedCount;
      if (entry.key == TopikSection.writing && writingSelfScoreMin != null) {
        continue;
      }
      baseScore += entry.value.score;
    }

    final writingSpec = format.specFor(TopikSection.writing);
    final hasSelfWriting = writingSpec != null && writingSelfScoreMin != null;
    final clampedWriteMin = hasSelfWriting
        ? writingSelfScoreMin.clamp(0.0, writingSpec.maxPoints.toDouble())
        : 0.0;
    final clampedWriteMax = hasSelfWriting
        ? (writingSelfScoreMax ?? writingSelfScoreMin)
            .clamp(clampedWriteMin, writingSpec.maxPoints.toDouble())
        : 0.0;

    final totalMin = baseScore + (hasSelfWriting ? clampedWriteMin : 0.0);
    final totalMax = baseScore + (hasSelfWriting ? clampedWriteMax : 0.0);

    var allPresent = true;
    for (final spec in format.sections) {
      if (spec.section == TopikSection.writing && hasSelfWriting) {
        continue;
      }
      final result = sectionResults[spec.section];
      if (result == null || result.scorableCount == 0) {
        allPresent = false;
        break;
      }
    }

    final levelMin = allPresent ? resolveLevel(format, totalMin) : null;
    final levelMax = allPresent ? resolveLevel(format, totalMax) : null;

    return TopikExamEvaluation(
      format: format,
      sectionResults: sectionResults,
      totalScoreMin: totalMin,
      totalScoreMax: totalMax,
      allRequiredSectionsCompleted: allPresent,
      estimatedLevelMin: levelMin,
      estimatedLevelMax: levelMax,
      isEstimated: true,
      unkeyedCount: unkeyedCount,
    );
  }
}

class TopikReadinessResult {
  const TopikReadinessResult({
    required this.attemptCount,
    required this.hasMinimumData,
    required this.minPercent,
    required this.maxPercent,
    required this.weightedPercent,
  });

  final int attemptCount;
  final bool hasMinimumData;
  final int minPercent;
  final int maxPercent;
  final int weightedPercent;

  bool get isRange => !hasMinimumData && attemptCount > 0;
}

class TopikReadinessEvaluator {
  TopikReadinessEvaluator._();

  static const int minimumAttemptsForPointEstimate = 3;
  static const int lowDataUncertaintyMargin = 10;

  static TopikReadinessResult evaluate(List<double> chronologicalPercents) {
    final count = chronologicalPercents.length;
    if (count == 0) {
      return const TopikReadinessResult(
        attemptCount: 0,
        hasMinimumData: false,
        minPercent: 0,
        maxPercent: 0,
        weightedPercent: 0,
      );
    }

    var weightedSum = 0.0;
    var weightTotal = 0.0;
    for (var i = 0; i < count; i++) {
      final weight = (i + 1).toDouble();
      final clamped = chronologicalPercents[i].clamp(0.0, 100.0);
      weightedSum += clamped * weight;
      weightTotal += weight;
    }
    final avg = (weightedSum / weightTotal).round().clamp(0, 100);
    if (count < minimumAttemptsForPointEstimate) {
      return TopikReadinessResult(
        attemptCount: count,
        hasMinimumData: false,
        minPercent: (avg - lowDataUncertaintyMargin).clamp(0, 100),
        maxPercent: (avg + lowDataUncertaintyMargin).clamp(0, 100),
        weightedPercent: avg,
      );
    }
    return TopikReadinessResult(
      attemptCount: count,
      hasMinimumData: true,
      minPercent: avg,
      maxPercent: avg,
      weightedPercent: avg,
    );
  }
}
