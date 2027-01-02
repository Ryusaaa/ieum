import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';

class TodaySessionPace {
  const TodaySessionPace({
    required this.targetTopikLevel,
    required this.maxDueReviews,
    required this.maxWeakItems,
    required this.newGrammarLimit,
    required this.newHangulLimit,
    required this.newVocabLimit,
    required this.prioritizeVocabOverHangul,
    required this.isExamSprint,
    this.daysUntilExam,
  });

  const TodaySessionPace.standard()
      : targetTopikLevel = 1,
        maxDueReviews = LearningEngine.maxDueReviews,
        maxWeakItems = LearningEngine.maxWeakItems,
        newGrammarLimit = LearningEngine.newGrammarLimit,
        newHangulLimit = LearningEngine.newHangulLimit,
        newVocabLimit = LearningEngine.newVocabLimit,
        prioritizeVocabOverHangul = false,
        isExamSprint = false,
        daysUntilExam = null;

  final int targetTopikLevel;
  final int maxDueReviews;
  final int maxWeakItems;
  final int newGrammarLimit;
  final int newHangulLimit;
  final int newVocabLimit;
  final bool prioritizeVocabOverHangul;
  final bool isExamSprint;
  final int? daysUntilExam;
}

class TodaySessionPlan {
  const TodaySessionPlan({
    required this.dueReviews,
    required this.weakItems,
    required this.newItems,
    required this.totalDueBacklog,
    required this.newMaterialDeferred,
    this.pace = const TodaySessionPace.standard(),
  });

  final List<ReviewItem> dueReviews;
  final List<ReviewItem> weakItems;
  final List<ReviewItem> newItems;
  final int totalDueBacklog;
  final bool newMaterialDeferred;
  final TodaySessionPace pace;

  List<ReviewItem> get queue => [...dueReviews, ...weakItems, ...newItems];
}

class TodaySessionAttempt {
  const TodaySessionAttempt({
    required this.item,
    required this.passed,
    required this.grade,
    required this.nextDueAt,
  });

  final ReviewItem item;
  final bool passed;
  final int grade;
  final DateTime nextDueAt;
}

class TodaySessionSummary {
  const TodaySessionSummary({
    required this.masteredIds,
    required this.weakIds,
    required this.nextReviewAt,
    required this.accuracyPercent,
  });

  final List<String> masteredIds;
  final List<String> weakIds;
  final DateTime? nextReviewAt;
  final int accuracyPercent;
}

class LearningEngine {
  LearningEngine._();

  static const int maxDueReviews = 20;
  static const int maxWeakItems = 5;
  static const int newGrammarLimit = 1;
  static const int newHangulLimit = 3;
  static const int newVocabLimit = 10;
  static const int backlogDeferThreshold = 30;
  static const int examSprintDays = 14;
  static const int examMidHorizonDays = 45;

  static TodaySessionPace resolvePace({
    int targetTopikLevel = 1,
    DateTime? targetExamDate,
    required DateTime now,
  }) {
    final level = targetTopikLevel.clamp(1, 6);
    var dueCap = switch (level) {
      1 => 20,
      2 => 22,
      3 || 4 => 25,
      _ => 30,
    };
    var weakCap = switch (level) {
      1 || 2 => 5,
      3 || 4 => 6,
      _ => 7,
    };
    final grammarCap = level >= 3 ? 2 : 1;
    final hangulCap = switch (level) {
      1 || 2 => 3,
      3 || 4 => 2,
      _ => 1,
    };
    var vocabCap = switch (level) {
      1 => 10,
      2 => 12,
      3 || 4 => 14,
      _ => 16,
    };
    final prioritizeVocab = level >= 3;

    int? daysLeft;
    var isSprint = false;
    if (targetExamDate != null) {
      final today = DateTime(now.year, now.month, now.day);
      final examDay = DateTime(
        targetExamDate.year,
        targetExamDate.month,
        targetExamDate.day,
      );
      daysLeft = examDay.difference(today).inDays;
      if (daysLeft >= 0 && daysLeft <= examSprintDays) {
        isSprint = true;
        dueCap = (dueCap + 5).clamp(20, 35);
        weakCap = (weakCap + 2).clamp(5, 9);
      } else if (daysLeft > examSprintDays && daysLeft <= examMidHorizonDays) {
        dueCap += 4;
        vocabCap += 2;
      }
    }

    return TodaySessionPace(
      targetTopikLevel: level,
      maxDueReviews: dueCap,
      maxWeakItems: weakCap,
      newGrammarLimit: grammarCap,
      newHangulLimit: hangulCap,
      newVocabLimit: vocabCap,
      prioritizeVocabOverHangul: prioritizeVocab,
      isExamSprint: isSprint,
      daysUntilExam: daysLeft,
    );
  }

  static TodaySessionPlan buildTodaySession({
    required List<ReviewItem> reviewPool,
    List<ReviewItem> newGrammar = const [],
    List<ReviewItem> newHangul = const [],
    List<ReviewItem> newVocab = const [],
    int targetTopikLevel = 1,
    DateTime? targetExamDate,
    required DateTime now,
  }) {
    final pace = resolvePace(
      targetTopikLevel: targetTopikLevel,
      targetExamDate: targetExamDate,
      now: now,
    );
    final allDue = reviewPool.where((i) => i.isDueAt(now)).toList()
      ..sort((a, b) => a.srsState.dueAt.compareTo(b.srsState.dueAt));

    final totalDueBacklog = allDue.length;
    final dueReviews = _interleaveByKind(allDue, pace.maxDueReviews);
    final selectedIds = <String>{for (final item in dueReviews) item.id};

    final weakPool = reviewPool
        .where((i) => i.isWeak && !selectedIds.contains(i.id))
        .toList()
      ..sort((a, b) {
        final lapseCmp = b.lapses.compareTo(a.lapses);
        return lapseCmp != 0
            ? lapseCmp
            : a.srsState.dueAt.compareTo(b.srsState.dueAt);
      });
    final weakItems = weakPool.take(pace.maxWeakItems).toList();
    for (final item in weakItems) {
      selectedIds.add(item.id);
    }

    final deferNew = totalDueBacklog > backlogDeferThreshold ||
        (pace.isExamSprint && (dueReviews.isNotEmpty || weakItems.isNotEmpty));
    final newItems = deferNew
        ? const <ReviewItem>[]
        : _pickNewMaterial(
            newGrammar: newGrammar,
            newHangul: newHangul,
            newVocab: newVocab,
            excludedIds: selectedIds,
            pace: pace,
          );

    return TodaySessionPlan(
      dueReviews: dueReviews,
      weakItems: weakItems,
      newItems: newItems,
      totalDueBacklog: totalDueBacklog,
      newMaterialDeferred: deferNew,
      pace: pace,
    );
  }

  static List<ReviewItem> _interleaveByKind(
    List<ReviewItem> items,
    int limit,
  ) {
    final buckets = <ReviewItemKind, List<ReviewItem>>{
      for (final kind in ReviewItemKind.values) kind: <ReviewItem>[],
    };
    for (final item in items) {
      buckets[item.kind]!.add(item);
    }

    final result = <ReviewItem>[];
    final cursors = <ReviewItemKind, int>{
      for (final kind in ReviewItemKind.values) kind: 0,
    };

    while (result.length < limit) {
      var addedInRound = false;
      for (final kind in ReviewItemKind.values) {
        if (result.length >= limit) {
          break;
        }
        final bucket = buckets[kind]!;
        final cursor = cursors[kind]!;
        if (cursor < bucket.length) {
          result.add(bucket[cursor]);
          cursors[kind] = cursor + 1;
          addedInRound = true;
        }
      }
      if (!addedInRound) {
        break;
      }
    }
    return result;
  }

  static List<ReviewItem> _pickNewMaterial({
    required List<ReviewItem> newGrammar,
    required List<ReviewItem> newHangul,
    required List<ReviewItem> newVocab,
    required Set<String> excludedIds,
    required TodaySessionPace pace,
  }) {
    final grammarCandidates =
        newGrammar.where((i) => !excludedIds.contains(i.id)).toList();
    if (grammarCandidates.isNotEmpty) {
      return grammarCandidates.take(pace.newGrammarLimit).toList();
    }
    final hangulCandidates =
        newHangul.where((i) => !excludedIds.contains(i.id)).toList();
    final vocabCandidates =
        newVocab.where((i) => !excludedIds.contains(i.id)).toList();
    if (pace.prioritizeVocabOverHangul) {
      if (vocabCandidates.isNotEmpty) {
        return vocabCandidates.take(pace.newVocabLimit).toList();
      }
      if (hangulCandidates.isNotEmpty) {
        return hangulCandidates.take(pace.newHangulLimit).toList();
      }
      return const [];
    }
    if (hangulCandidates.isNotEmpty) {
      return hangulCandidates.take(pace.newHangulLimit).toList();
    }
    if (vocabCandidates.isNotEmpty) {
      return vocabCandidates.take(pace.newVocabLimit).toList();
    }
    return const [];
  }

  static ReviewItem applyReview(
    ReviewItem item, {
    required int grade,
    required DateTime now,
    SrsScheduler scheduler = const Sm2Scheduler(),
  }) {
    final nextSrs = scheduler.schedule(item.srsState, grade, now);
    final passed = grade >= Sm2Scheduler.passingGrade;
    return item.copyWith(
      srsState: nextSrs,
      lapses: passed ? item.lapses : item.lapses + 1,
      lastResult: passed ? ReviewLastResult.pass : ReviewLastResult.fail,
    );
  }

  static TodaySessionSummary summarizeSession(
    List<TodaySessionAttempt> attempts,
  ) {
    if (attempts.isEmpty) {
      return const TodaySessionSummary(
        masteredIds: [],
        weakIds: [],
        nextReviewAt: null,
        accuracyPercent: 0,
      );
    }
    final mastered = <String>[];
    final weak = <String>[];
    DateTime? earliestNext;
    var passCount = 0;

    for (final attempt in attempts) {
      if (attempt.passed) {
        passCount++;
        if (!mastered.contains(attempt.item.id)) {
          mastered.add(attempt.item.id);
        }
      } else {
        if (!weak.contains(attempt.item.id)) {
          weak.add(attempt.item.id);
        }
      }
      if (earliestNext == null || attempt.nextDueAt.isBefore(earliestNext)) {
        earliestNext = attempt.nextDueAt;
      }
    }

    final accuracy = ((passCount / attempts.length) * 100).round();
    return TodaySessionSummary(
      masteredIds: mastered,
      weakIds: weak,
      nextReviewAt: earliestNext,
      accuracyPercent: accuracy,
    );
  }
}
