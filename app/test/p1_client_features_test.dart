import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/features/practice/pronunciation_scorer.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('PronunciationScorer evaluates Korean syllables cleanly', () {
    final perfect = PronunciationScorer.evaluate(
      target: '이음',
      recognized: '이음',
    );
    expect(perfect.percent, 100);
    expect(
      perfect.syllables.every((s) => s.rating == SyllableMatchRating.good),
      isTrue,
    );

    final partial = PronunciationScorer.evaluate(
      target: '안녕하세요',
      recognized: '안냥하세요',
    );
    expect(partial.percent, inInclusiveRange(60, 99));
    expect(partial.syllables[1].rating, SyllableMatchRating.fair);
  });

  test('DailyQuestController increments progress and unlocks reward claim', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(dailyQuestProvider.notifier);
    notifier.increment(DailyQuestKind.reviewCards, amount: 5);
    notifier.increment(DailyQuestKind.tutorChat);
    notifier.increment(DailyQuestKind.drillPractice);

    final state = container.read(dailyQuestProvider);
    expect(state.allCompleted, isTrue);
    expect(state.rewardClaimed, isFalse);

    notifier.claimReward();
    expect(container.read(dailyQuestProvider).rewardClaimed, isTrue);
  });

  testWidgets('VoxelRoomScreen places selected object onto floor tile',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MotionScope(
          reduceMotionOverride: true,
          child: MaterialApp(home: VoxelRoomScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ruang Voxel Saya'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('room_tile_0')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Kosongkan Ubin'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Kosongkan Ubin'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('room_tile_12')));
    await tester.pumpAndSettle();
  });
}
