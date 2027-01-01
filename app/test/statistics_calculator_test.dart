import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';
import 'package:ieum_app/domain/statistics_calculator.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/state/progress_store.dart';

void main() {
  group('StatisticsCalculator', () {
    final now = DateTime(2027, 1, 10, 12, 0);

    test('returns null accuracy and empty lists when there is no activity', () {
      final snap = StatisticsCalculator.compute(
        now: now,
        range: StatsTimeRange.days7,
        streakDays: 0,
        longestStreakDays: 0,
        activityByDate: const {},
        skillMastery: const SkillMasterySummary(
          hangulPercent: 0,
          vocabPercent: 0,
          grammarPercent: 0,
          topikPercent: 0,
        ),
        reviewItems: const [],
        topikHistory: const [],
      );

      expect(snap.accuracyPercent, isNull);
      expect(snap.totalAttempts, 0);
      expect(snap.totalStudyMinutes, 0);
      expect(snap.heatmapDays.length, 7);
      expect(snap.weakItems, isEmpty);
      expect(snap.topikHistory, isEmpty);
    });

    test('filters 7d vs 30d vs all ranges and summarizes due & weak items', () {
      final activity = {
        localDateKey(now): const DailyActivityRecord(
          dateKey: '2027-01-10',
          studySeconds: 600,
          correctByKind: {'vocab': 8},
          wrongByKind: {'vocab': 2},
        ),
        localDateKey(now.subtract(const Duration(days: 15))):
            const DailyActivityRecord(
          dateKey: '2026-12-26',
          studySeconds: 1200,
          correctByKind: {'grammar': 10},
          wrongByKind: {},
        ),
      };

      final items = [
        ReviewItem(
          id: 'c1',
          kind: ReviewItemKind.vocab,
          title: '사과',
          srsState: SrsCardState(
            easeFactor: 2.5,
            intervalDays: 1,
            repetitions: 1,
            dueAt: now.toUtc().subtract(const Duration(hours: 1)),
          ),
          lapses: 2,
          lastResult: ReviewLastResult.fail,
        ),
        ReviewItem(
          id: 'c2',
          kind: ReviewItemKind.vocab,
          title: '물',
          srsState: SrsCardState(
            easeFactor: 2.5,
            intervalDays: 1,
            repetitions: 2,
            dueAt: now.toUtc().add(const Duration(hours: 12)),
          ),
        ),
      ];

      final snap7 = StatisticsCalculator.compute(
        now: now,
        range: StatsTimeRange.days7,
        streakDays: 3,
        longestStreakDays: 5,
        activityByDate: activity,
        skillMastery: const SkillMasterySummary(
          hangulPercent: 50,
          vocabPercent: 40,
          grammarPercent: 20,
          topikPercent: 10,
        ),
        reviewItems: items,
        topikHistory: [
          PersistedTopikResult(
            score: 160,
            maxScore: 200,
            tierCode: 'topik1',
            passed: true,
            completedAt: now,
          ),
        ],
      );

      expect(snap7.accuracyPercent, 80);
      expect(snap7.totalStudyMinutes, 10);
      expect(snap7.dueNowCount, 1);
      expect(snap7.dueTomorrowCount, 1);
      expect(snap7.weakItems.length, 1);
      expect(snap7.weakItems.first.id, 'c1');
      expect(snap7.topikHistory.length, 1);

      final snap30 = StatisticsCalculator.compute(
        now: now,
        range: StatsTimeRange.days30,
        streakDays: 3,
        longestStreakDays: 5,
        activityByDate: activity,
        skillMastery: const SkillMasterySummary(
          hangulPercent: 50,
          vocabPercent: 40,
          grammarPercent: 20,
          topikPercent: 10,
        ),
        reviewItems: items,
        topikHistory: const [],
      );

      expect(snap30.accuracyPercent, 90);
      expect(snap30.totalStudyMinutes, 30);
      expect(snap30.heatmapDays.length, 30);
    });
  });
}
