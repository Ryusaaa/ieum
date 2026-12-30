import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/assets/v04_sprite_manifest.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/features/dashboard/dashboard_screen.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
import 'package:ieum_app/features/settings/settings_screen.dart';
import 'package:ieum_app/features/social/social_feeds_screen.dart';
import 'package:ieum_app/features/tutor/tutor_screen.dart';
import 'package:ieum_app/main.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/screens/hangul_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('AssetCatalog registers all v0.4 sprite sheets and mockup assets', () {
    const spriteKeys = [
      'sprite.v04.chr_tutor_idle',
      'sprite.v04.chr_tutor_talk',
      'sprite.v04.chr_tutor_cheer',
      'sprite.v04.chr_tutor_think',
      'sprite.v04.chr_avatar_idle_preview',
      'sprite.v04.chr_avatar_walk_preview',
      'sprite.v04.chr_avatar_wave_preview',
      'sprite.v04.chr_avatar_cheer_preview',
      'sprite.v04.ui_streak_flame_burn',
      'sprite.v04.ui_mic_pulse',
      'sprite.v04.ui_speaker_wave',
      'sprite.v04.ui_trophy_shine',
      'sprite.v04.ui_chest_open',
      'sprite.v04.world_voxel_room',
      'sprite.v04.chr_avatar_outfit_hoodie',
      'sprite.v04.chr_avatar_outfit_uniform',
      'sprite.v04.chr_avatar_outfit_hanbok',
    ];
    for (final key in spriteKeys) {
      final path = AssetCatalog.resolve(key);
      expect(path, endsWith('.webp'));
      expect(File(path).existsSync(), isTrue, reason: '$path must exist');
    }

    expect(
      AssetCatalog.resolve('world.voxel_stage_bg'),
      'assets/world/backgrounds/voxel_stage_bg.webp',
    );
  });

  testWidgets('V04SpriteManifest frameCounts match decoded image dimensions',
      (WidgetTester tester) async {
    expect(
      V04SpriteManifest.resolve('sprite.v04.chr_avatar_idle_preview')
          ?.frameCount,
      6,
    );
    expect(
      V04SpriteManifest.resolve('sprite.v04.chr_avatar_walk_preview')
          ?.frameCount,
      4,
    );
    expect(
      V04SpriteManifest.resolve('sprite.v04.chr_avatar_wave_preview')
          ?.frameCount,
      4,
    );
    expect(
      V04SpriteManifest.resolve('sprite.v04.chr_avatar_cheer_preview')
          ?.frameCount,
      4,
    );

    await tester.runAsync(() async {
      for (final spec in V04SpriteManifest.specs.values) {
        final path = AssetCatalog.resolve(spec.assetId);
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: '$path must exist');
        final bytes = file.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        expect(
          frame.image.width,
          spec.frameSizePx * spec.frameCount,
          reason: '${spec.assetId} width mismatch',
        );
        expect(
          frame.image.height,
          spec.frameSizePx,
          reason: '${spec.assetId} height mismatch',
        );
        frame.image.dispose();
        codec.dispose();
      }
    });
  });

  testWidgets('SpriteSheetPlayer advances frames and respects Reduce Motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MotionScope(
        reduceMotionOverride: false,
        child: MaterialApp(
          home: Scaffold(
            body: SpriteSheetPlayer(
              assetId: 'sprite.v04.ui_streak_flame_burn',
              frameCount: 6,
              fps: 10,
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
              assetId: 'sprite.v04.ui_streak_flame_burn',
              frameCount: 6,
              fps: 10,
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

  testWidgets('VoxelRoomScreen mounts v0.4 room stage, categories, and reset',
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

    expect(find.byKey(const ValueKey('room_stage')), findsOneWidget);
    expect(find.byKey(const ValueKey('room_reset_camera')), findsOneWidget);
    expect(find.text('Reset kamera'), findsOneWidget);
    await tester.ensureVisible(find.text('Furnitur'));
    expect(find.text('Furnitur'), findsOneWidget);
    expect(find.text('Dekor'), findsOneWidget);
    expect(find.text('Musim'), findsOneWidget);

    await tester
        .ensureVisible(find.byKey(const ValueKey('room_category_Dekor')));
    await tester.tap(find.byKey(const ValueKey('room_category_Dekor')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Speaker'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('room_tile_0')));
    await tester.tap(find.byKey(const ValueKey('room_tile_0')));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const ValueKey('room_reset_camera')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard mounts 4-island map and opens Room',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp(reduceMotion: true)),
    );
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('dashboard_island_map')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_island_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_island_2')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_island_3')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_island_4')), findsOneWidget);

    await tester.ensureVisible(find.text('Ruang Voxel Saya'));
    await tester.tap(find.text('Ruang Voxel Saya'));
    await tester.pumpAndSettle();
    expect(find.text('Ruang Voxel Saya'), findsOneWidget);
    expect(find.text('Reset kamera'), findsOneWidget);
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
}
