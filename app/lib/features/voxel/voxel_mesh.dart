import 'dart:ui' as ui;

import 'package:ieum_app/features/voxel/voxel_scene.dart';

class VoxelStyle {
  VoxelStyle._();

  static const double isoX = 0.866;
  static const double isoY = 0.45;
  static const double seamWidth = 0.08;
  static const int cacheLimit = 600;
  static const double iconSize = 40;
  static const double avatarPadding = 0.04;
}

ui.Offset projectVoxel(double x, double y, double z) => ui.Offset(
      (x - y) * VoxelStyle.isoX,
      (x + y) * VoxelStyle.isoY - z,
    );

class VoxelFace {
  VoxelFace(this.points, this.color);

  final List<ui.Offset> points;
  final ui.Color color;

  late final ui.Path path = ui.Path()..addPolygon(points, true);
}

ui.Color shadeColor(int argb, double factor) {
  int channel(int shift) =>
      (((argb >> shift) & 0xFF) * factor).clamp(0, 255).toInt();
  return ui.Color.fromARGB(255, channel(16), channel(8), channel(0));
}

List<VoxelFace> buildFaces(VoxelScene scene, VoxelMap voxels) {
  final keys = voxels.keys.toList()
    ..sort((a, b) {
      final depth = (a.$1 + a.$2 + a.$3).compareTo(b.$1 + b.$2 + b.$3);
      return depth != 0 ? depth : a.$3.compareTo(b.$3);
    });
  final faces = <VoxelFace>[];
  for (final key in keys) {
    final (i, j, k) = key;
    final base = scene.palette[voxels[key]] ?? scene.palette['ink']!;
    final x = i.toDouble();
    final y = j.toDouble();
    final z = k.toDouble();
    void face(bool hidden, double factor, List<ui.Offset> points) {
      if (!hidden) {
        faces.add(VoxelFace(points, shadeColor(base, factor)));
      }
    }

    face(voxels.containsKey((i, j, k + 1)), scene.shade[0], [
      projectVoxel(x, y, z + 1),
      projectVoxel(x + 1, y, z + 1),
      projectVoxel(x + 1, y + 1, z + 1),
      projectVoxel(x, y + 1, z + 1),
    ]);
    face(voxels.containsKey((i, j + 1, k)), scene.shade[1], [
      projectVoxel(x, y + 1, z + 1),
      projectVoxel(x + 1, y + 1, z + 1),
      projectVoxel(x + 1, y + 1, z),
      projectVoxel(x, y + 1, z),
    ]);
    face(voxels.containsKey((i + 1, j, k)), scene.shade[2], [
      projectVoxel(x + 1, y, z + 1),
      projectVoxel(x + 1, y + 1, z + 1),
      projectVoxel(x + 1, y + 1, z),
      projectVoxel(x + 1, y, z),
    ]);
  }
  return faces;
}

class VoxelMesh {
  VoxelMesh(this.faces) : picture = _record(faces);

  final List<VoxelFace> faces;
  final ui.Picture picture;

  static final Map<String, VoxelMesh> _cache = <String, VoxelMesh>{};

  static VoxelMesh cached(String key, List<VoxelFace> Function() build) {
    final hit = _cache.remove(key);
    final mesh = hit ?? VoxelMesh(build());
    _cache[key] = mesh;
    if (_cache.length > VoxelStyle.cacheLimit) {
      _cache.remove(_cache.keys.first);
    }
    return mesh;
  }

  static ui.Picture _record(List<VoxelFace> faces) {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    for (final face in faces) {
      canvas.drawPath(face.path, ui.Paint()..color = face.color);
      canvas.drawPath(
        face.path,
        ui.Paint()
          ..color = face.color
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = VoxelStyle.seamWidth,
      );
    }
    return recorder.endRecording();
  }

  bool contains(ui.Offset point) => faces.any((f) => f.path.contains(point));

  ui.Rect get bounds {
    var rect = faces.first.path.getBounds();
    for (final face in faces) {
      rect = rect.expandToInclude(face.path.getBounds());
    }
    return rect;
  }
}

class VoxelViewport {
  VoxelViewport(ui.Rect world, ui.Size size, {double padding = 0})
      : scale = _fit(world, size, padding),
        offset = ui.Offset(
          size.width / 2 - world.center.dx * _fit(world, size, padding),
          size.height / 2 - world.center.dy * _fit(world, size, padding),
        );

  final double scale;
  final ui.Offset offset;

  static double _fit(ui.Rect world, ui.Size size, double padding) {
    final x = size.width * (1 - 2 * padding) / world.width;
    final y = size.height * (1 - 2 * padding) / world.height;
    return x < y ? x : y;
  }

  ui.Offset toWorld(ui.Offset screen) => (screen - offset) / scale;

  void apply(ui.Canvas canvas) {
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);
  }
}
