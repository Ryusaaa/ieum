import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ieum_app/features/voxel/voxel_scene.dart';

class VoxelStyle {
  VoxelStyle._();

  static const double isoX = 0.866;
  static const double isoY = 0.45;
  static const double seamWidth = 0.08;
  static const double seamExpand = 0.025;
  static const int cacheLimit = 600;
  static const int imageCacheLimit = 128;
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
  static final Map<String, ui.Image> _imageCache = <String, ui.Image>{};

  static VoxelMesh cached(String key, List<VoxelFace> Function() build) {
    final hit = _cache.remove(key);
    final mesh = hit ?? VoxelMesh(build());
    _cache[key] = mesh;
    if (_cache.length > VoxelStyle.cacheLimit) {
      _cache.remove(_cache.keys.first);
    }
    return mesh;
  }

  static ui.Image cachedImage(
    String key,
    int pixelSize,
    ui.Rect world,
    double padding,
    List<VoxelFace> Function() build,
  ) {
    final cacheKey = '$key@$pixelSize';
    final hit = _imageCache.remove(cacheKey);
    if (hit != null) {
      _imageCache[cacheKey] = hit;
      return hit;
    }
    final mesh = cached(key, build);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    VoxelViewport(
      world,
      ui.Size.square(pixelSize.toDouble()),
      padding: padding,
    ).apply(canvas);
    canvas.drawPicture(mesh.picture);
    final pic = recorder.endRecording();
    final image = pic.toImageSync(pixelSize, pixelSize);
    pic.dispose();
    _imageCache[cacheKey] = image;
    if (_imageCache.length > VoxelStyle.imageCacheLimit) {
      _imageCache.remove(_imageCache.keys.first);
    }
    return image;
  }

  static ui.Picture _record(List<VoxelFace> faces) {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    if (faces.isEmpty) {
      return recorder.endRecording();
    }
    final positions = Float32List(faces.length * 12);
    final colors = Int32List(faces.length * 6);
    var pIdx = 0;
    var cIdx = 0;

    for (final face in faces) {
      final pts = face.points;
      if (pts.length < 4) {
        continue;
      }
      final cx = (pts[0].dx + pts[1].dx + pts[2].dx + pts[3].dx) * 0.25;
      final cy = (pts[0].dy + pts[1].dy + pts[2].dy + pts[3].dy) * 0.25;
      double ex(ui.Offset p) =>
          p.dx + (p.dx >= cx ? 1 : -1) * VoxelStyle.seamExpand;
      double ey(ui.Offset p) =>
          p.dy + (p.dy >= cy ? 1 : -1) * VoxelStyle.seamExpand;
      final x0 = ex(pts[0]);
      final y0 = ey(pts[0]);
      final x1 = ex(pts[1]);
      final y1 = ey(pts[1]);
      final x2 = ex(pts[2]);
      final y2 = ey(pts[2]);
      final x3 = ex(pts[3]);
      final y3 = ey(pts[3]);

      positions[pIdx++] = x0;
      positions[pIdx++] = y0;
      positions[pIdx++] = x1;
      positions[pIdx++] = y1;
      positions[pIdx++] = x2;
      positions[pIdx++] = y2;
      positions[pIdx++] = x0;
      positions[pIdx++] = y0;
      positions[pIdx++] = x2;
      positions[pIdx++] = y2;
      positions[pIdx++] = x3;
      positions[pIdx++] = y3;

      final argb = face.color.toARGB32();
      for (var n = 0; n < 6; n++) {
        colors[cIdx++] = argb;
      }
    }

    if (pIdx > 0) {
      final vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        pIdx == positions.length ? positions : positions.sublist(0, pIdx),
        colors: cIdx == colors.length ? colors : colors.sublist(0, cIdx),
      );
      canvas.drawVertices(vertices, ui.BlendMode.srcOver, ui.Paint());
    }
    return recorder.endRecording();
  }

  bool contains(ui.Offset point) => faces.any((f) => f.path.contains(point));

  ui.Rect get bounds {
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    for (final face in faces) {
      for (final p in face.points) {
        if (p.dx < minX) minX = p.dx;
        if (p.dy < minY) minY = p.dy;
        if (p.dx > maxX) maxX = p.dx;
        if (p.dy > maxY) maxY = p.dy;
      }
    }
    return ui.Rect.fromLTRB(minX, minY, maxX, maxY);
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
