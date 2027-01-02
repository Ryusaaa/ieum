import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/practice/pronunciation_scorer.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
import 'package:ieum_app/features/voxel/voxel_room_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });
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

  test('VoxelRoomController validates wall/floor slots, rotation, and moveItem',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final ctrl = container.read(voxelRoomProvider.notifier);

    ctrl.selectBrush('kursi');
    ctrl.tapTile(1);
    expect(container.read(voxelRoomProvider).tiles[1], 'kursi');

    ctrl.tapTile(1);
    expect(container.read(voxelRoomProvider).tiles[1], 'kursi@1');
    ctrl.tapTile(1);
    expect(container.read(voxelRoomProvider).tiles[1], 'kursi@2');
    ctrl.tapTile(1);
    expect(container.read(voxelRoomProvider).tiles[1], 'kursi@3');
    ctrl.tapTile(1);
    expect(container.read(voxelRoomProvider).tiles[1], 'kursi@0');

    ctrl.selectBrush('jendela_seoul');
    ctrl.tapTile(2);
    expect(container.read(voxelRoomProvider).tiles.containsKey(2), isFalse);

    ctrl.selectBrush('kursi');
    ctrl.tapTile(16);
    expect(container.read(voxelRoomProvider).tiles.containsKey(16), isFalse);

    ctrl.moveItem(1, 2);
    expect(container.read(voxelRoomProvider).tiles.containsKey(1), isFalse);
    expect(container.read(voxelRoomProvider).tiles[2], 'kursi@0');

    ctrl.moveItem(2, 0);
    expect(container.read(voxelRoomProvider).tiles[2], 'kursi@0');
    expect(container.read(voxelRoomProvider).tiles[0], 'rak_buku');

    ctrl.moveItem(2, 16);
    expect(container.read(voxelRoomProvider).tiles[2], 'kursi@0');
    expect(container.read(voxelRoomProvider).tiles.containsKey(16), isFalse);

    ctrl.selectBrush(null);
    ctrl.tapTile(2);
    expect(container.read(voxelRoomProvider).tiles.containsKey(2), isFalse);
  });

  testWidgets('VoxelRoomScreen renders room stage and VoxelRoomView',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TickerMode(
          enabled: false,
          child: MaterialApp(home: VoxelRoomScreen()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Ruang Voxel Saya'), findsOneWidget);
    expect(find.byType(VoxelRoomView), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Kosongkan Ubin'), 200);
    expect(find.text('Kosongkan Ubin'), findsOneWidget);
  });
}
