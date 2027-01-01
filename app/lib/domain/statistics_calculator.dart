import 'dart:math' as math;

import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/state/progress_store.dart';

enum StatsTimeRange { days7, days30, all }

class HeatmapDay {
  const HeatmapDay({
    required this.dateKey,
    required this.totalAttempts,
    required this.intensity,
  });

  final String dateKey;
  final int totalAttempts;
  final int intensity;
}

class SkillMasterySummary {
  const SkillMasterySummary({
    required this.hangulPercent,
    required this.vocabPercent,
    required this.grammarPercent,
    required this.topikPercent,
  });

  final int hangulPercent;
  final int vocabPercent;
  final int grammarPercent;
  final int topikPercent;
}

class StatisticsSnapshot {
  const StatisticsSnapshot({
    required this.range,
    required this.streakDays,
    required this.longestStreakDays,
    required this.accuracyPercent,
    required this.totalStudyMinutes,
    required this.totalAttempts,
    required this.heatmapDays,
    required this.skillMastery,
    required this.weakItems,
    required this.dueNowCount,
    required this.dueTomorrowCount,
    required this.dueWeekCount,
    required this.topikHistory,
  });

  final StatsTimeRange range;
  final int streakDays;
  final int longestStreakDays;
  final int? accuracyPercent;
  final int totalStudyMinutes;
  final int totalAttempts;
  final List<HeatmapDay> heatmapDays;
  final SkillMasterySummary skillMastery;
  final List<ReviewItem> weakItems;
  final int dueNowCount;
  final int dueTomorrowCount;
  final int dueWeekCount;
  final List<PersistedTopikResult> topikHistory;
}

class StatisticsCalculator {
  StatisticsCalculator._();

  static StatisticsSnapshot compute({
    required DateTime now,
    required StatsTimeRange range,
    required int streakDays,
    required int longestStreakDays,
    required Map<String, DailyActivityRecord> activityByDate,
    required SkillMasterySummary skillMastery,
    required List<ReviewItem> reviewItems,
    required List<PersistedTopikResult> topikHistory,
  }) {
    final todayKey = localDateKey(now);
    final cutoffDays = switch (range) {
      StatsTimeRange.days7 => 7,
      StatsTimeRange.days30 => 30,
      StatsTimeRange.all => null,
    };

    var correctSum = 0;
    var wrongSum = 0;
    var totalSeconds = 0;

    for (final entry in activityByDate.entries) {
      final diff = calendarDayDifference(entry.key, todayKey);
      if (diff < 0) {
        continue;
      }
      if (cutoffDays != null && diff >= cutoffDays) {
        continue;
      }
      for (final c in entry.value.correctByKind.values) {
        correctSum += c;
      }
      for (final w in entry.value.wrongByKind.values) {
        wrongSum += w;
      }
      totalSeconds += entry.value.studySeconds;
    }

    final totalAttempts = correctSum + wrongSum;
    final accuracyPercent =
        totalAttempts == 0 ? null : ((correctSum * 100) ~/ totalAttempts);

    final heatmapCount = cutoffDays ?? 30;
    final localToday =
        DateTime(now.toLocal().year, now.toLocal().month, now.toLocal().day);
    final heatmapDays = <HeatmapDay>[];
    for (var offset = heatmapCount - 1; offset >= 0; offset--) {
      final day = localToday.subtract(Duration(days: offset));
      final key = localDateKey(day);
      final record = activityByDate[key];
      final attempts = record == null
          ? 0
          : record.correctByKind.values.fold<int>(0, (a, b) => a + b) +
              record.wrongByKind.values.fold<int>(0, (a, b) => a + b);
      heatmapDays.add(
        HeatmapDay(
          dateKey: key,
          totalAttempts: attempts,
          intensity: _intensityFor(attempts),
        ),
      );
    }

    final weakItems = reviewItems
        .where((item) => item.isWeak)
        .toList(growable: false)
      ..sort((a, b) => b.lapses.compareTo(a.lapses));

    final utcNow = now.toUtc();
    final tomorrowEnd = utcNow.add(const Duration(days: 1));
    final weekEnd = utcNow.add(const Duration(days: 7));

    var dueNow = 0;
    var dueTomorrow = 0;
    var dueWeek = 0;
    for (final item in reviewItems) {
      final due = item.srsState.dueAt.toUtc();
      if (!due.isAfter(utcNow)) {
        dueNow++;
      } else if (!due.isAfter(tomorrowEnd)) {
        dueTomorrow++;
      } else if (!due.isAfter(weekEnd)) {
        dueWeek++;
      }
    }

    final filteredTopik = [
      for (final result in topikHistory)
        if (cutoffDays == null ||
            now.toUtc().difference(result.completedAt.toUtc()).inDays <
                cutoffDays)
          result,
    ]..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    return StatisticsSnapshot(
      range: range,
      streakDays: streakDays,
      longestStreakDays: math.max(longestStreakDays, streakDays),
      accuracyPercent: accuracyPercent,
      totalStudyMinutes: totalSeconds ~/ 60,
      totalAttempts: totalAttempts,
      heatmapDays: heatmapDays,
      skillMastery: skillMastery,
      weakItems: weakItems.take(5).toList(growable: false),
      dueNowCount: dueNow,
      dueTomorrowCount: dueTomorrow,
      dueWeekCount: dueWeek,
      topikHistory: filteredTopik,
    );
  }

  static int _intensityFor(int attempts) {
    if (attempts <= 0) {
      return 0;
    }
    if (attempts <= 4) {
      return 1;
    }
    if (attempts <= 10) {
      return 2;
    }
    if (attempts <= 20) {
      return 3;
    }
    return 4;
  }
}
