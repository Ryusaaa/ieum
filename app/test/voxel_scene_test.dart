import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/voxel/voxel_mesh.dart';
import 'package:ieum_app/features/voxel/voxel_room_layout.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';

void main() {
  final scene =
      VoxelScene.parse(File('assets/voxel/scene.json').readAsStringSync());
  final cases = jsonDecode(
    File('test/fixtures/voxel_fixtures.json').readAsStringSync(),
  ) as List<dynamic>;

  test('avatar composition matches the reference generator', () {
    for (final c in cases.cast<Map<String, dynamic>>()) {
      final look = AvatarLook(
        outfit: c['outfit'] as String,
        expression: c['expression'] as String,
        hair: c['hair'] as String,
        accessory: c['accessory'] as String,
        skin: c['skin'] as String,
      );
      final voxels =
          scene.composeAvatar(look, c['pose'] as String, c['frame'] as int);
      final colors = <String, int>{};
      for (final color in voxels.values) {
        colors[color] = (colors[color] ?? 0) + 1;
      }
      final checksum = voxels.keys.fold<int>(
        0,
        (sum, k) => sum + (k.$1 + 5) * 7 + (k.$2 + 5) * 131 + (k.$3 + 5) * 1009,
      );
      expect(voxels.length, c['count'], reason: look.key);
      expect(colors, c['colors'], reason: look.key);
      expect(checksum, c['checksum'], reason: look.key);
    }
  });

  test('every furniture item is animated', () {
    for (final item in scene.furniture.values) {
      final distinct = {
        for (final frame in item.frames)
          frame
              .map(
                  (b) => '${b.x},${b.y},${b.z},${b.w},${b.d},${b.h},${b.color}')
              .join(';'),
      };
      expect(distinct.length, greaterThan(1), reason: item.id);
    }
  });

  test('every floor point maps back to its slot', () {
    for (var slot = 0; slot < VoxelRoomSlots.floorCount; slot++) {
      final x = (slot % scene.grid) * scene.tile + scene.tile / 2;
      final y = (slot ~/ scene.grid) * scene.tile + scene.tile / 2;
      expect(slotAt(scene, projectVoxel(x, y, 0)), slot);
    }
  });

  test('wall points map to wall slots', () {
    final z = scene.wallHeight / 2;
    for (var i = 0; i < scene.grid; i++) {
      final along = i * scene.tile + scene.tile / 2;
      expect(
        slotAt(scene, projectVoxel(along, 0, z)),
        VoxelRoomSlots.backWallStart + i,
      );
      expect(
        slotAt(scene, projectVoxel(0, along, z)),
        VoxelRoomSlots.sideWallStart + i,
      );
    }
    expect(slotAt(scene, const Offset(0, 1000)), isNull);
  });

  test('VoxelMesh.cachedImage rasterizes and caches avatar thumbnail', () {
    const look = AvatarLook();
    final world = const Rect.fromLTWH(-12, -30, 24, 36);
    final img1 = VoxelMesh.cachedImage(
      'test_avatar_thumb',
      64,
      world,
      VoxelStyle.avatarPadding,
      () => buildFaces(scene, scene.composeAvatar(look, 'idle', 0)),
    );
    final img2 = VoxelMesh.cachedImage(
      'test_avatar_thumb',
      64,
      world,
      VoxelStyle.avatarPadding,
      () => buildFaces(scene, scene.composeAvatar(look, 'idle', 0)),
    );
    expect(img1.width, 64);
    expect(img1.height, 64);
    expect(identical(img1, img2), isTrue);
  });
}
