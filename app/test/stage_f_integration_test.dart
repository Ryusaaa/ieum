import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/core/widgets/voxel_orbit_camera.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/features/dashboard/dashboard_screen.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
import 'package:ieum_app/features/settings/settings_screen.dart';
import 'package:ieum_app/features/social/social_feeds_screen.dart';
import 'package:ieum_app/features/tutor/tutor_screen.dart';
import 'package:ieum_app/main.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/screens/hangul_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vector_math/vector_math.dart' as vm;

Map<String, dynamic> _readGlbJson(String relativePath) {
  final bytes = File(relativePath).readAsBytesSync();
  final view = ByteData.sublistView(Uint8List.fromList(bytes));
  final jsonLen = view.getUint32(12, Endian.little);
  final jsonBytes = bytes.sublist(20, 20 + jsonLen);
  return jsonDecode(utf8.decode(jsonBytes)) as Map<String, dynamic>;
}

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
    expect(
      AssetCatalog.resolve('model3d.voxel_stage_backdrop'),
      'assets/models_3d/voxel_stage_backdrop.glb',
    );
    expect(
      AssetCatalog.resolve('model3d.voxel_sky_clouds'),
      'assets/models_3d/voxel_sky_clouds.glb',
    );
    expect(
      AssetCatalog.resolve('world.voxel_stage_bg'),
      'assets/world/backgrounds/voxel_stage_bg.webp',
    );
  });

  test('Animated GLB binaries avoid root collision and bind valid clips', () {
    const expectedClips = {
      'assets/models_3d/voxel_avatar_learner.glb': ['idle', 'walk', 'cheer'],
      'assets/models_3d/voxel_tutor_ieum.glb': [
        'idle',
        'walk',
        'cheer',
        'talk',
        'think',
      ],
      'assets/models_3d/voxel_reward_chest.glb': ['open'],
      'assets/models_3d/voxel_streak_flame.glb': ['pulse'],
      'assets/models_3d/voxel_learning_path_node.glb': ['hover'],
      'assets/models_3d/voxel_sky_clouds.glb': ['drift'],
    };

    for (final entry in expectedClips.entries) {
      final doc = _readGlbJson(entry.key);
      final nodes = (doc['nodes'] as List<dynamic>)
          .map((n) => (n as Map<String, dynamic>)['name'] as String)
          .toList();
      expect(nodes, isNot(contains('root')));
      expect(nodes, contains('rig_root'));

      final animations = (doc['animations'] as List<dynamic>)
          .map((a) => a as Map<String, dynamic>)
          .toList();
      final names = animations.map((a) => a['name'] as String).toList();
      expect(names, entry.value);
      for (final anim in animations) {
        final channels = anim['channels'] as List<dynamic>;
        expect(channels, isNotEmpty);
        for (final ch in channels) {
          final target =
              (ch as Map<String, dynamic>)['target'] as Map<String, dynamic>;
          final nodeIndex = target['node'] as int;
          expect(nodeIndex, inInclusiveRange(0, nodes.length - 1));
        }
      }
    }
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

    expect(find.byKey(const ValueKey('room_3d_play_toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('room_3d_touch_surface')), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    expect(find.byIcon(Icons.remove_rounded), findsNothing);
    expect(find.text('Avatar: walk'), findsOneWidget);
    expect(find.text('Tutor: talk'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('room_3d_play_toggle')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Avatar: cheer'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.text('Tutor: think'));
    await tester.tap(find.text('Tutor: think'));
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets(
      'Dashboard mounts 3D voxel showcase, switches presets, and opens Room',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp(reduceMotion: true)),
    );
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pumpAndSettle();

    expect(
        find.byKey(const ValueKey('dashboard_voxel_3d_card')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_3d_touch_surface')),
        findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    expect(find.byIcon(Icons.remove_rounded), findsNothing);
    await tester.tap(find.byKey(const ValueKey('dashboard_3d_preset_cheer')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('dashboard_3d_play_toggle')));
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.byKey(const ValueKey('dashboard_open_voxel_room')));
    await tester.pumpAndSettle();
    expect(find.text('Ruang Voxel Saya'), findsOneWidget);
  });

  testWidgets(
      'Cached SharedPreferences hydration never mutates providers during build',
      (WidgetTester tester) async {
    final now = DateTime.now().toUtc();
    final todayKey =
        'ieum.quests.${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'ieum.settings.sfx': false,
      'ieum.settings.haptics': false,
      'ieum.settings.voice_over': true,
      'ieum.voxel_room.tiles': jsonEncode({'0': 'ui.icon.flame'}),
      'ieum.hangul.mastery': jsonEncode({'ㄱ': 75}),
      'ieum.social.friends': jsonEncode([
        {
          'username': 'seojun_kr',
          'displayName': 'Seojun',
          'level': 5,
          'streakDays': 12,
        },
      ]),
      'ieum.social.feeds': jsonEncode([
        {
          'id': 'f-1',
          'username': 'seojun_kr',
          'displayName': 'Seojun',
          'body': '화이팅!',
          'cheers': 4,
          'cheeredByMe': false,
        },
      ]),
      todayKey: jsonEncode([
        {
          'kind': 'reviewCards',
          'progress': 3,
          'target': 5,
          'claimed': false,
        },
      ]),
    });
    await SharedPreferences.getInstance();

    final screens = <Widget>[
      const DashboardScreen(),
      const VoxelRoomScreen(),
      const SocialFeedsScreen(),
      const HangulScreen(),
      const SettingsScreen(),
      const TutorChatScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(
        ProviderScope(
          child: MotionScope(
            reduceMotionOverride: true,
            child: MaterialApp(home: screen),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'VoxelOrbitTouchSurface handles finger drag orbit and two-finger pinch inside scroll view',
      (WidgetTester tester) async {
    final cam = VoxelOrbitCamera(
      initialAzimuth: 3.4,
      initialElevation: 1.8,
      initialDistance: 4.0,
      target: vm.Vector3(0, 0.7, 0),
      minDistance: 2.0,
      maxDistance: 7.0,
      minElevation: 1.0,
      maxElevation: 4.0,
    );
    final scrollCtrl = ScrollController();
    addTearDown(scrollCtrl.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scrollCtrl,
            child: Column(
              children: [
                SizedBox(
                  width: 360,
                  height: 240,
                  child: VoxelOrbitTouchSurface(
                    key: const ValueKey('test_touch_surface'),
                    camera: cam,
                    onCameraChanged: () {},
                    child: const ColoredBox(color: Colors.indigo),
                  ),
                ),
                const SizedBox(height: 900),
              ],
            ),
          ),
        ),
      ),
    );

    final center =
        tester.getCenter(find.byKey(const ValueKey('test_touch_surface')));
    final drag = await tester.startGesture(center);
    await drag.moveBy(const Offset(60, 0));
    await drag.moveBy(const Offset(30, 12));
    await drag.up();
    await tester.pump();
    expect(cam.azimuth, greaterThan(3.4));
    expect(scrollCtrl.offset, 0.0);

    final vDrag = await tester.startGesture(center);
    await vDrag.moveBy(const Offset(0, -32));
    await vDrag.moveBy(const Offset(0, -96));
    await vDrag.up();
    await tester.pump();
    expect(scrollCtrl.offset, greaterThan(0.0));

    final p1 = await tester.startGesture(center - const Offset(30, 0));
    final p2 = await tester.startGesture(center + const Offset(30, 0));
    await p1.moveBy(const Offset(-30, 0));
    await p2.moveBy(const Offset(30, 0));
    await p1.up();
    await p2.up();
    await tester.pump();
    expect(cam.distance, lessThan(4.0));

    cam.applyWheelZoom(500);
    expect(cam.distance, greaterThan(2.0));

    cam.reset();
    expect(cam.azimuth, 3.4);
    expect(cam.elevation, 1.8);
    expect(cam.distance, 4.0);
  });
}
