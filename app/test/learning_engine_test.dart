import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/learning_engine.dart';
import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';

ReviewItem _item(
  String id,
  ReviewItemKind kind,
  DateTime dueAt, {
  int lapses = 0,
  ReviewLastResult lastResult = ReviewLastResult.none,
  int repetitions = 1,
}) {
  return ReviewItem(
    id: id,
    kind: kind,
    srsState: SrsCardState(
      easeFactor: Sm2Scheduler.defaultEaseFactor,
      intervalDays: 1,
      repetitions: repetitions,
      dueAt: dueAt,
    ),
    lapses: lapses,
    lastResult: lastResult,
    title: id,
    prompt: id,
    answer: id,
  );
}

void main() {
  final now = DateTime.utc(2026, 9, 1, 10, 0);

  test('interleaves due reviews across vocab, hangul, and grammar up to 20',
      () {
    final pool = <ReviewItem>[
      for (var i = 0; i < 10; i++)
        _item(
            'v$i', ReviewItemKind.vocab, now.subtract(Duration(hours: i + 1))),
      for (var i = 0; i < 10; i++)
        _item(
            'h$i', ReviewItemKind.hangul, now.subtract(Duration(hours: i + 1))),
      for (var i = 0; i < 10; i++)
        _item(
          'g$i',
          ReviewItemKind.grammar,
          now.subtract(Duration(hours: i + 1)),
        ),
    ];

    final plan = LearningEngine.buildTodaySession(
      reviewPool: pool,
      newGrammar: [_item('ng1', ReviewItemKind.grammar, now, repetitions: 0)],
      now: now,
    );

    expect(plan.totalDueBacklog, 30);
    expect(plan.dueReviews.length, 20);
    expect(plan.dueReviews[0].kind, ReviewItemKind.vocab);
    expect(plan.dueReviews[1].kind, ReviewItemKind.hangul);
    expect(plan.dueReviews[2].kind, ReviewItemKind.grammar);
    expect(plan.newMaterialDeferred, isFalse);
    expect(plan.newItems.length, 1);
  });

  test('defers new material when due backlog exceeds 30', () {
    final pool = <ReviewItem>[
      for (var i = 0; i < 31; i++)
        _item(
            'v$i', ReviewItemKind.vocab, now.subtract(const Duration(days: 1))),
    ];

    final plan = LearningEngine.buildTodaySession(
      reviewPool: pool,
      newGrammar: [_item('ng1', ReviewItemKind.grammar, now, repetitions: 0)],
      newHangul: [
        for (var i = 0; i < 5; i++)
          _item('nh$i', ReviewItemKind.hangul, now, repetitions: 0),
      ],
      newVocab: [
        for (var i = 0; i < 12; i++)
          _item('nv$i', ReviewItemKind.vocab, now, repetitions: 0),
      ],
      now: now,
    );

    expect(plan.totalDueBacklog, 31);
    expect(plan.newMaterialDeferred, isTrue);
    expect(plan.newItems, isEmpty);
  });

  test('includes up to 5 weak items and picks one new cohort', () {
    final future = now.add(const Duration(days: 2));
    final pool = <ReviewItem>[
      for (var i = 0; i < 7; i++)
        _item(
          'w$i',
          ReviewItemKind.vocab,
          future,
          lapses: i + 1,
          lastResult: ReviewLastResult.fail,
        ),
    ];

    final planHangul = LearningEngine.buildTodaySession(
      reviewPool: pool,
      newHangul: [
        for (var i = 0; i < 5; i++)
          _item('nh$i', ReviewItemKind.hangul, now, repetitions: 0),
      ],
      newVocab: [
        for (var i = 0; i < 12; i++)
          _item('nv$i', ReviewItemKind.vocab, now, repetitions: 0),
      ],
      now: now,
    );

    expect(planHangul.weakItems.length, 5);
    expect(planHangul.weakItems.first.id, 'w6');
    expect(planHangul.newItems.length, 3);
    expect(planHangul.newItems.every((i) => i.kind == ReviewItemKind.hangul),
        isTrue);

    final planVocab = LearningEngine.buildTodaySession(
      reviewPool: const [],
      newVocab: [
        for (var i = 0; i < 15; i++)
          _item('nv$i', ReviewItemKind.vocab, now, repetitions: 0),
      ],
      now: now,
    );
    expect(planVocab.newItems.length, 10);
  });

  test('applyReview schedules via Sm2Scheduler and summarizeSession reports',
      () {
    final a = _item('a', ReviewItemKind.vocab, now);
    final b = _item('b', ReviewItemKind.hangul, now);

    final passedA = LearningEngine.applyReview(a, grade: 4, now: now);
    final failedB = LearningEngine.applyReview(b, grade: 2, now: now);

    expect(passedA.lastResult, ReviewLastResult.pass);
    expect(passedA.lapses, 0);
    expect(passedA.srsState.repetitions, 2);
    expect(failedB.lastResult, ReviewLastResult.fail);
    expect(failedB.lapses, 1);
    expect(failedB.srsState.repetitions, 0);

    final summary = LearningEngine.summarizeSession([
      TodaySessionAttempt(
        item: passedA,
        passed: true,
        grade: 4,
        nextDueAt: passedA.srsState.dueAt,
      ),
      TodaySessionAttempt(
        item: failedB,
        passed: false,
        grade: 2,
        nextDueAt: failedB.srsState.dueAt,
      ),
    ]);
    expect(summary.masteredIds, ['a']);
    expect(summary.weakIds, ['b']);
    expect(summary.accuracyPercent, 50);
    expect(summary.nextReviewAt, failedB.srsState.dueAt);
  });
}
