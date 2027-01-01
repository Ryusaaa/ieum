import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/v04_sprite_manifest.dart';
import 'package:ieum_app/core/routing/ieum_page_route.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/features/voxel/voxel_mesh.dart';
import 'package:ieum_app/features/voxel/voxel_room_view.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';

void main() {
  test('V04SpriteManifest uses calibrated game-ready FPS without inflation',
      () {
    expect(V04SpriteManifest.resolve('sprite.v04.world_island1_float')!.fps, 5);
    expect(V04SpriteManifest.resolve('sprite.v04.world_island2_float')!.fps, 5);
    expect(V04SpriteManifest.resolve('sprite.v04.world_island3_float')!.fps, 5);
    expect(V04SpriteManifest.resolve('sprite.v04.world_island4_float')!.fps, 5);
    expect(V04SpriteManifest.resolve('sprite.v04.chr_tutor_sleep')!.fps, 4);
    expect(V04SpriteManifest.resolve('sprite.v04.chr_tutor_idle')!.fps, 5);
    expect(V04SpriteManifest.resolve('sprite.v04.chr_tutor_listen')!.fps, 6);
    expect(V04SpriteManifest.resolve('sprite.v04.chr_tutor_think')!.fps, 6);
    expect(V04SpriteManifest.resolve('sprite.v04.chr_tutor_talk')!.fps, 9);
    expect(V04SpriteManifest.resolve('sprite.v04.chr_tutor_cheer')!.fps, 10);
    expect(V04SpriteManifest.resolve('sprite.v04.ui_timer_tick')!.fps, 2);
    expect(V04SpriteManifest.resolve('sprite.v04.ui_chest_open')!.fps, 12);
    expect(V04SpriteManifest.resolve('sprite.v04.ui_answer_correct')!.fps, 12);
    expect(V04SpriteManifest.resolve('sprite.v04.ui_answer_wrong')!.fps, 12);
    expect(V04SpriteManifest.resolve('sprite.v04.ui_nav_home_active')!.fps, 12);
    expect(
        V04SpriteManifest.resolve('sprite.v04.ui_streak_flame_burn')!.fps, 8);
    expect(V04SpriteManifest.resolve('sprite.v04.ui_exp_star_twinkle')!.fps, 6);

    for (final spec in V04SpriteManifest.specs.values) {
      expect(spec.fps, inInclusiveRange(2, 12), reason: spec.assetId);
    }
  });

  testWidgets(
      'SpriteSheetPlayer renders crisp single frame without cross-fade ghosting',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpriteSheetPlayer(
            assetId: 'sprite.v04.ui_streak_flame_burn',
            frameCount: 6,
            fps: 8,
            loop: true,
            size: 48,
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(
      tester
          .widget<Transform>(find.byType(Transform).first)
          .transform
          .storage[12],
      0.0,
    );

    await tester.pump(const Duration(milliseconds: 260));
    expect(find.byType(Image), findsOneWidget);
    final tx = tester
        .widget<Transform>(find.byType(Transform).first)
        .transform
        .storage[12];
    expect(tx, -2 * 48.0);
  });

  testWidgets('SpriteSheetPlayer one-shot stops at last frame',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpriteSheetPlayer(
            assetId: 'sprite.v04.ui_nav_home_active',
            frameCount: 6,
            fps: 12,
            loop: false,
            size: 48,
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 600));
    final tx = tester
        .widget<Transform>(find.byType(Transform).first)
        .transform
        .storage[12];
    expect(tx, -5 * 48.0);
  });

  testWidgets('VoxelRoomView mounts cleanly with ValueNotifier repaint',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      TickerMode(
        enabled: true,
        child: MaterialApp(
          home: Scaffold(
            body: VoxelRoomView(
              items: const {0: 'rak_buku'},
              look: const AvatarLook(),
              onTapSlot: (_) {},
              onMove: (_, __) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(VoxelRoomView), findsOneWidget);
  });

  testWidgets(
      'page transitions stay in 220-260 ms range and cacheLimit is safe',
      (WidgetTester tester) async {
    late CustomTransitionPage<void> tabPage;
    late CustomTransitionPage<void> pushPage;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) {
            tabPage = buildIeumTransitionPage<void>(
              state: state,
              child: const SizedBox.shrink(),
              transitionKind: IeumTransitionKind.fadeThrough,
            );
            pushPage = buildIeumTransitionPage<void>(
              state: state,
              child: const SizedBox.shrink(),
              transitionKind: IeumTransitionKind.sharedAxisX,
            );
            return tabPage;
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    expect(
      tabPage.transitionDuration.inMilliseconds,
      inInclusiveRange(220, 260),
    );
    expect(
      pushPage.transitionDuration.inMilliseconds,
      inInclusiveRange(220, 260),
    );
    expect(VoxelStyle.cacheLimit, greaterThanOrEqualTo(600));
    router.dispose();
  });
}
