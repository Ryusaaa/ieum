import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';

class TodaySessionPlan {
  const TodaySessionPlan({
    required this.dueReviews,
    required this.weakItems,
    required this.newItems,
    required this.totalDueBacklog,
    required this.newMaterialDeferred,
  });

  final List<ReviewItem> dueReviews;
  final List<ReviewItem> weakItems;
  final List<ReviewItem> newItems;
  final int totalDueBacklog;
  final bool newMaterialDeferred;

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

  static TodaySessionPlan buildTodaySession({
    required List<ReviewItem> reviewPool,
    List<ReviewItem> newGrammar = const [],
    List<ReviewItem> newHangul = const [],
    List<ReviewItem> newVocab = const [],
    required DateTime now,
  }) {
    final allDue = reviewPool.where((i) => i.isDueAt(now)).toList()
      ..sort((a, b) => a.srsState.dueAt.compareTo(b.srsState.dueAt));

    final totalDueBacklog = allDue.length;
    final dueReviews = _interleaveByKind(allDue, maxDueReviews);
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
    final weakItems = weakPool.take(maxWeakItems).toList();
    for (final item in weakItems) {
      selectedIds.add(item.id);
    }

    final deferNew = totalDueBacklog > backlogDeferThreshold;
    final newItems = deferNew
        ? const <ReviewItem>[]
        : _pickNewMaterial(
            newGrammar: newGrammar,
            newHangul: newHangul,
            newVocab: newVocab,
            excludedIds: selectedIds,
          );

    return TodaySessionPlan(
      dueReviews: dueReviews,
      weakItems: weakItems,
      newItems: newItems,
      totalDueBacklog: totalDueBacklog,
      newMaterialDeferred: deferNew,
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
  }) {
    final grammarCandidates =
        newGrammar.where((i) => !excludedIds.contains(i.id)).toList();
    if (grammarCandidates.isNotEmpty) {
      return grammarCandidates.take(newGrammarLimit).toList();
    }
    final hangulCandidates =
        newHangul.where((i) => !excludedIds.contains(i.id)).toList();
    if (hangulCandidates.isNotEmpty) {
      return hangulCandidates.take(newHangulLimit).toList();
    }
    final vocabCandidates =
        newVocab.where((i) => !excludedIds.contains(i.id)).toList();
    if (vocabCandidates.isNotEmpty) {
      return vocabCandidates.take(newVocabLimit).toList();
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
