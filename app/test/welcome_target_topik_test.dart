import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/learning_engine.dart';
import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';
import 'package:ieum_app/features/auth/auth_screen.dart';
import 'package:ieum_app/features/practice/today_session_screen.dart';
import 'package:ieum_app/features/settings/settings_screen.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('LearningEngine adapts limits and new-material order by TOPIK level 1-6',
      () {
    final now = DateTime.utc(2026, 9, 1, 10, 0);
    final hangul = [
      for (var i = 0; i < 5; i++)
        _item('nh$i', ReviewItemKind.hangul, now, repetitions: 0),
    ];
    final vocab = [
      for (var i = 0; i < 20; i++)
        _item('nv$i', ReviewItemKind.vocab, now, repetitions: 0),
    ];

    final plan1 = LearningEngine.buildTodaySession(
      reviewPool: const [],
      newHangul: hangul,
      newVocab: vocab,
      targetTopikLevel: 1,
      now: now,
    );
    expect(plan1.pace.maxDueReviews, 20);
    expect(plan1.pace.newVocabLimit, 10);
    expect(plan1.newItems.length, 3);
    expect(
        plan1.newItems.every((i) => i.kind == ReviewItemKind.hangul), isTrue);

    final plan2 = LearningEngine.buildTodaySession(
      reviewPool: const [],
      newVocab: vocab,
      targetTopikLevel: 2,
      now: now,
    );
    expect(plan2.pace.maxDueReviews, 22);
    expect(plan2.newItems.length, 12);

    final plan4 = LearningEngine.buildTodaySession(
      reviewPool: const [],
      newHangul: hangul,
      newVocab: vocab,
      targetTopikLevel: 4,
      now: now,
    );
    expect(plan4.pace.maxDueReviews, 25);
    expect(plan4.newItems.length, 14);
    expect(plan4.newItems.every((i) => i.kind == ReviewItemKind.vocab), isTrue);

    final plan6 = LearningEngine.buildTodaySession(
      reviewPool: const [],
      newHangul: hangul,
      newVocab: vocab,
      targetTopikLevel: 6,
      now: now,
    );
    expect(plan6.pace.maxDueReviews, 30);
    expect(plan6.newItems.length, 16);
  });

  test('LearningEngine activates exam sprint within 14 days and boosts at 30',
      () {
    final now = DateTime.utc(2026, 9, 1, 10, 0);
    final duePool = [
      for (var i = 0; i < 40; i++)
        _item('v$i', ReviewItemKind.vocab,
            now.subtract(const Duration(hours: 2))),
    ];
    final newVocab = [
      for (var i = 0; i < 16; i++)
        _item('nv$i', ReviewItemKind.vocab, now, repetitions: 0),
    ];

    final sprintPlan = LearningEngine.buildTodaySession(
      reviewPool: duePool,
      newVocab: newVocab,
      targetTopikLevel: 4,
      targetExamDate: DateTime(2026, 9, 11),
      now: now,
    );
    expect(sprintPlan.pace.isExamSprint, isTrue);
    expect(sprintPlan.pace.daysUntilExam, 10);
    expect(sprintPlan.pace.maxDueReviews, 30);
    expect(sprintPlan.pace.maxWeakItems, 8);
    expect(sprintPlan.dueReviews.length, 30);
    expect(sprintPlan.newMaterialDeferred, isTrue);
    expect(sprintPlan.newItems, isEmpty);

    final midPlan = LearningEngine.buildTodaySession(
      reviewPool: const [],
      newVocab: newVocab,
      targetTopikLevel: 4,
      targetExamDate: DateTime(2026, 10, 1),
      now: now,
    );
    expect(midPlan.pace.isExamSprint, isFalse);
    expect(midPlan.pace.daysUntilExam, 30);
    expect(midPlan.pace.maxDueReviews, 29);
    expect(midPlan.newItems.length, 16);
  });

  test('ProfileController persists and restores targetTopikLevel and examDate',
      () async {
    final c1 = ProviderContainer();
    await c1.read(profileProvider.notifier).ensureHydrated();
    c1.read(profileProvider.notifier).setTargetTopikLevel(5);
    c1
        .read(profileProvider.notifier)
        .setTargetExamDate(DateTime(2027, 4, 15, 18, 30));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    c1.dispose();

    final c2 = ProviderContainer();
    addTearDown(c2.dispose);
    await c2.read(profileProvider.notifier).ensureHydrated();
    final restored = c2.read(profileProvider);
    expect(restored.targetTopikLevel, 5);
    expect(restored.targetExamDate, DateTime(2027, 4, 15));

    c2.read(profileProvider.notifier).setTargetExamDate(null);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final c3 = ProviderContainer();
    addTearDown(c3.dispose);
    await c3.read(profileProvider.notifier).ensureHydrated();
    expect(c3.read(profileProvider).targetTopikLevel, 5);
    expect(c3.read(profileProvider).targetExamDate, isNull);
  });

  testWidgets(
      'AuthScreen selects TOPIK 1-6 and TodaySessionScreen reflects goal and exam date',
      (tester) async {
    final fixedNow = DateTime(2027, 1, 10, 9, 0);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressClockProvider.overrideWithValue(() => fixedNow),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const AuthScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Selamat datang di Ieum'), findsOneWidget);
    final level4Btn = find.byKey(const ValueKey('onboarding_topik_level_4'));
    await tester.ensureVisible(level4Btn);
    await tester.tap(level4Btn);
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AuthScreen)),
    );
    expect(container.read(profileProvider).targetTopikLevel, 4);
    container
        .read(profileProvider.notifier)
        .setTargetExamDate(DateTime(2027, 1, 20));
    await tester.pump();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TodaySessionScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.byKey(const ValueKey('today_session_goal_banner')),
      findsOneWidget,
    );
    expect(
      find.text('Sprint Ujian (H-10) • Target TOPIK 4 • Maks 30 review'),
      findsOneWidget,
    );
  });

  testWidgets(
      'SettingsScreen displays and clears optional exam date cleanly at 360px 1.5x scale',
      (tester) async {
    final fixedNow = DateTime(2027, 1, 10, 9, 0);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressClockProvider.overrideWithValue(() => fixedNow),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.5),
            ),
            child: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
    container
        .read(profileProvider.notifier)
        .setTargetExamDate(DateTime(2027, 2, 1));
    await tester.pump();

    expect(find.text('2027-02-01 • H-22'), findsOneWidget);
    final clearBtn = find.byKey(const ValueKey('settings_exam_date_clear_btn'));
    await tester.ensureVisible(clearBtn);
    await tester.tap(clearBtn);
    await tester.pump();

    expect(container.read(profileProvider).targetExamDate, isNull);
    expect(find.text('Belum ditentukan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
