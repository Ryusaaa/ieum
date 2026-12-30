import 'dart:ui' as ui;

import 'package:ieum_app/features/voxel/voxel_mesh.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';

class VoxelRoomSlots {
  VoxelRoomSlots._();

  static const int floorCount = 16;
  static const int backWallStart = 16;
  static const int sideWallStart = 20;
  static const int total = 24;
  static const int wallItemZ = 9;
  static const List<int> avatarPreference = [
    9,
    6,
    10,
    5,
    11,
    14,
    13,
    7,
    15,
    2,
    8,
    1,
    3,
    4,
    12,
    0,
  ];

  static bool isWall(int slot) => slot >= floorCount;

  static bool accepts(VoxelItemKind kind, int slot) =>
      slot >= 0 && slot < total && (kind == VoxelItemKind.wall) == isWall(slot);
}

String roomItemId(String value) => value.split('@').first;

int roomItemTurns(String value) {
  final parts = value.split('@');
  return parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
}

List<VoxelBox> placeItem(
  VoxelScene scene,
  VoxelFurniture item,
  int slot,
  int turns, [
  int frame = 0,
]) {
  final tile = scene.tile;
  if (VoxelRoomSlots.isWall(slot)) {
    final side = slot >= VoxelRoomSlots.sideWallStart;
    final column = (slot - VoxelRoomSlots.floorCount) % scene.grid;
    final shift = column * tile + (tile - item.width) ~/ 2;
    return [
      for (final b in item.frameAt(frame))
        side
            ? b.copy(
                x: b.y,
                y: b.x + shift,
                z: b.z + VoxelRoomSlots.wallItemZ,
                w: b.d,
                d: b.w,
              )
            : b.copy(x: b.x + shift, z: b.z + VoxelRoomSlots.wallItemZ),
    ];
  }
  final boxes = item.rotated(turns, frame);
  final width = turns.isOdd ? item.depth : item.width;
  final depth = turns.isOdd ? item.width : item.depth;
  final dx = (slot % scene.grid) * tile + (tile - width) ~/ 2;
  final dy = (slot ~/ scene.grid) * tile + (tile - depth) ~/ 2;
  return [for (final b in boxes) b.copy(x: b.x + dx, y: b.y + dy)];
}

int? slotAt(VoxelScene scene, ui.Offset world) {
  final size = (scene.tile * scene.grid).toDouble();
  final a = world.dx / VoxelStyle.isoX;
  final b = world.dy / VoxelStyle.isoY;
  final x = (a + b) / 2;
  final y = (b - a) / 2;
  if (x >= 0 && x < size && y >= 0 && y < size) {
    return y ~/ scene.tile * scene.grid + x ~/ scene.tile;
  }
  final backZ = a * VoxelStyle.isoY - world.dy;
  if (a >= 0 && a < size && backZ > 0 && backZ <= scene.wallHeight) {
    return VoxelRoomSlots.backWallStart + a ~/ scene.tile;
  }
  final sideY = -a;
  final sideZ = sideY * VoxelStyle.isoY - world.dy;
  if (sideY >= 0 && sideY < size && sideZ > 0 && sideZ <= scene.wallHeight) {
    return VoxelRoomSlots.sideWallStart + sideY ~/ scene.tile;
  }
  return null;
}

ui.Rect roomWorldBounds(VoxelScene scene) {
  final size = (scene.tile * scene.grid).toDouble();
  return ui.Rect.fromLTRB(
    -size * VoxelStyle.isoX,
    -scene.wallHeight.toDouble(),
    size * VoxelStyle.isoX,
    size * VoxelStyle.isoY * 2 + 1,
  );
}

List<VoxelFace> roomShell(VoxelScene scene) {
  final s = (scene.tile * scene.grid).toDouble();
  final h = scene.wallHeight.toDouble();
  VoxelFace quad(String color, int shade, List<ui.Offset> points) => VoxelFace(
        points,
        shadeColor(scene.palette[color]!, scene.shade[shade]),
      );
  return [
    quad('cream', 2, [
      projectVoxel(0, 0, 0),
      projectVoxel(0, s, 0),
      projectVoxel(0, s, h),
      projectVoxel(0, 0, h),
    ]),
    quad('sand', 1, [
      projectVoxel(0, 0, 0),
      projectVoxel(s, 0, 0),
      projectVoxel(s, 0, h),
      projectVoxel(0, 0, h),
    ]),
    quad('wood', 0, [
      projectVoxel(0, 0, 0),
      projectVoxel(s, 0, 0),
      projectVoxel(s, s, 0),
      projectVoxel(0, s, 0),
    ]),
    quad('wood', 1, [
      projectVoxel(0, s, 0),
      projectVoxel(s, s, 0),
      projectVoxel(s, s, -1),
      projectVoxel(0, s, -1),
    ]),
    quad('wood', 2, [
      projectVoxel(s, 0, 0),
      projectVoxel(s, s, 0),
      projectVoxel(s, s, -1),
      projectVoxel(s, 0, -1),
    ]),
  ];
}
