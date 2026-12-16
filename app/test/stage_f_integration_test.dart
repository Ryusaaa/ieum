import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('AssetCatalog registers all Stage F sprite sheets and 3D models', () {
    const spriteKeys = [
      'sprite.character.tutor_idle_sheet',
      'sprite.character.tutor_talk_sheet',
      'sprite.character.tutor_cheer_sheet',
      'sprite.character.tutor_think_sheet',
      'sprite.character.avatar_idle_sheet',
      'sprite.character.avatar_walk_sheet',
      'sprite.character.avatar_cheer_sheet',
      'sprite.icon.ui_icon_streak_flame_sheet',
      'sprite.icon.ui_icon_mic_voice_sheet',
      'sprite.icon.ui_icon_speaker_sound_sheet',
      'sprite.icon.ui_icon_trophy_sparkle_sheet',
      'sprite.icon.ui_icon_voxel_chest_sheet',
    ];
    for (final key in spriteKeys) {
      expect(AssetCatalog.resolve(key), endsWith('.webp'));
    }

    for (final binding in VoxelRoomCatalog.modelBindings.values) {
      expect(AssetCatalog.resolve(binding.modelId), endsWith('.glb'));
    }
    expect(
      AssetCatalog.resolve('model3d.voxel_room_floor_tile'),
      'assets/models_3d/voxel_room_floor_tile.glb',
    );
    expect(
      AssetCatalog.resolve('model3d.voxel_avatar_learner'),
      'assets/models_3d/voxel_avatar_learner.glb',
    );
    expect(
      AssetCatalog.resolve('model3d.voxel_tutor_ieum'),
      'assets/models_3d/voxel_tutor_ieum.glb',
    );
    expect(
      AssetCatalog.resolve('model3d.voxel_reward_chest'),
      'assets/models_3d/voxel_reward_chest.glb',
    );
  });

  testWidgets('SpriteSheetPlayer advances frames and respects Reduce Motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MotionScope(
        reduceMotionOverride: false,
        child: MaterialApp(
          home: Scaffold(
            body: SpriteSheetPlayer(
              assetId: 'sprite.icon.ui_icon_streak_flame_sheet',
              fps: 6,
              size: 48,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    final moved = tester.widget<Transform>(find.byType(Transform).first);
    expect(moved.transform.storage[12], lessThan(0));

    await tester.pumpWidget(
      const MotionScope(
        reduceMotionOverride: true,
        child: MaterialApp(
          home: Scaffold(
            body: SpriteSheetPlayer(
              assetId: 'sprite.icon.ui_icon_streak_flame_sheet',
              fps: 6,
              size: 48,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final staticTransform =
        tester.widget<Transform>(find.byType(Transform).first);
    expect(staticTransform.transform.storage[12], 0.0);
  });

  testWidgets(
      'VoxelTutor, VoxelAvatar, and AnimatedVoxelIcon render all states',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MotionScope(
        reduceMotionOverride: false,
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                VoxelTutor(size: 80, state: IeumCharacterState.talk),
                VoxelAvatar(
                  config: AvatarConfig(
                    base: 'default',
                    preset: 'preset_01',
                    palette: {'background': '#26346E'},
                  ),
                  size: 80,
                  useAnimatedSprite: true,
                  state: IeumCharacterState.cheer,
                ),
                AnimatedVoxelIcon(assetId: 'ui.icon.flame', size: 40),
                AnimatedVoxelIcon(assetId: 'world.reward_chest', size: 40),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(SpriteSheetPlayer), findsNWidgets(4));
  });

  testWidgets('VoxelRoomScreen mounts 3D stage controls and updates clip state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MotionScope(
          reduceMotionOverride: false,
          child: MaterialApp(home: VoxelRoomScreen()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Avatar: walk'), findsOneWidget);
    expect(find.text('Tutor: talk'), findsOneWidget);

    await tester.tap(find.text('Avatar: walk'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Tutor: talk'));
    await tester.pump(const Duration(milliseconds: 100));
  });
}
