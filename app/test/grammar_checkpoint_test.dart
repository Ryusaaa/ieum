import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/grammar_content.dart';
import 'package:ieum_app/features/practice/grammar_checkpoint_controller.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GrammarContentBundle bundle;
  late GrammarCategory partikel;

  setUpAll(() {
    final raw = File('assets/learning/grammar_v1.json').readAsStringSync();
    bundle = GrammarContentRepository.parseJson(raw);
    partikel = bundle.byId('partikel')!;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('CP1 unlocks after 3 examples reviewed', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(grammarCheckpointProvider.notifier);
    await ctrl.ensureHydrated();

    ctrl.markExampleReviewed('partikel', 'ex_eun_1');
    ctrl.markExampleReviewed('partikel', 'ex_eun_2');
    expect(
        container
            .read(grammarCheckpointProvider)
            .progressFor('partikel')
            .completedCp,
        0);

    ctrl.markExampleReviewed('partikel', 'ex_eun_3');
    expect(
        container
            .read(grammarCheckpointProvider)
            .progressFor('partikel')
            .completedCp,
        1);
  });

  test(
      'CP2 & CP3 have 8 questions, first-attempt accuracy, and max 2 re-queues',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(grammarCheckpointProvider.notifier);
    await ctrl.ensureHydrated();

    ctrl.startCheckpoint(partikel, 2);
    var session = container.read(grammarCheckpointProvider).activeSession!;
    expect(session.uniqueQuestionCount, 8);
    expect(session.showHint, isTrue);

    final firstQ = session.currentQuestion!;
    final wrongIdx = (firstQ.correctIndex + 1) % firstQ.options.length;
    session = ctrl.submitAnswer(wrongIdx)!;
    expect(session.queue.length, 9);
    expect(session.firstAttemptResults[firstQ.id], isFalse);

    while (!session.isFinished) {
      final q = session.currentQuestion!;
      final next = ctrl.submitAnswer(q.correctIndex)!;
      session = next;
      if (next.isFinished) {
        break;
      }
    }

    expect(session.firstAttemptAccuracyPercent, 88);
    expect(session.passed, isTrue);
    expect(
        container
            .read(grammarCheckpointProvider)
            .progressFor('partikel')
            .completedCp,
        2);

    ctrl.startCheckpoint(partikel, 3);
    session = container.read(grammarCheckpointProvider).activeSession!;
    expect(session.uniqueQuestionCount, 8);
    expect(session.showHint, isTrue);
    for (var i = 0; i < 8; i++) {
      final q = session.currentQuestion!;
      session = ctrl.submitAnswer(q.correctIndex)!;
    }
    expect(session.passed, isTrue);
    expect(
        container
            .read(grammarCheckpointProvider)
            .progressFor('partikel')
            .completedCp,
        3);
  });

  test(
      'CP4 has 10 questions without hints, sets status passed (lulus), and promotes to mastered only after >=1 day review >=80%',
      () async {
    final day0 = DateTime.utc(2026, 9, 10, 10, 0);
    final sameDay = DateTime.utc(2026, 9, 10, 18, 0);
    final nextDay = DateTime.utc(2026, 9, 11, 10, 0);

    final container = ProviderContainer(
      overrides: [progressClockProvider.overrideWithValue(() => day0)],
    );
    final ctrl = container.read(grammarCheckpointProvider.notifier);
    await ctrl.ensureHydrated();

    ctrl.startCheckpoint(partikel, 4);
    var session = container.read(grammarCheckpointProvider).activeSession!;
    expect(session.uniqueQuestionCount, 10);
    expect(session.showHint, isFalse);

    while (!session.isFinished) {
      final q = session.currentQuestion!;
      session = ctrl.submitAnswer(q.correctIndex, now: day0)!;
    }

    final afterCp4 =
        container.read(grammarCheckpointProvider).progressFor('partikel');
    expect(afterCp4.completedCp, 4);
    expect(afterCp4.status, GrammarMasteryStatus.passed);
    expect(afterCp4.srsState, isNotNull);

    ctrl.recordCategoryReview('partikel', accuracyPercent: 90, now: sameDay);
    expect(
      container.read(grammarCheckpointProvider).progressFor('partikel').status,
      GrammarMasteryStatus.passed,
    );

    ctrl.recordCategoryReview('partikel', accuracyPercent: 90, now: nextDay);
    expect(
      container.read(grammarCheckpointProvider).progressFor('partikel').status,
      GrammarMasteryStatus.mastered,
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    container.dispose();

    final restored = ProviderContainer();
    addTearDown(restored.dispose);
    await restored.read(grammarCheckpointProvider.notifier).ensureHydrated();
    expect(
      restored.read(grammarCheckpointProvider).progressFor('partikel').status,
      GrammarMasteryStatus.mastered,
    );
  });
}
