import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:ieum_app/features/voxel/voxel_mesh.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';

ui.Rect avatarWorldBounds() {
  final points = [
    for (final x in const [-1.0, 10.0])
      for (final y in const [-2.0, 9.0])
        for (final z in const [0.0, 26.0]) projectVoxel(x, y, z),
  ];
  var rect = ui.Rect.fromPoints(points.first, points.first);
  for (final p in points) {
    rect = rect.expandToInclude(ui.Rect.fromPoints(p, p));
  }
  return rect;
}

class VoxelAvatarView extends StatefulWidget {
  const VoxelAvatarView({
    super.key,
    required this.look,
    required this.size,
    this.pose = 'idle',
    this.animate = true,
  });

  final AvatarLook look;
  final double size;
  final String pose;
  final bool animate;

  @override
  State<VoxelAvatarView> createState() => _VoxelAvatarViewState();
}

class _VoxelAvatarViewState extends State<VoxelAvatarView> {
  VoxelScene? _scene;
  Timer? _timer;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    _scene = VoxelScene.current;
    if (_scene != null) {
      _restart();
      return;
    }
    VoxelScene.load().then((scene) {
      if (mounted) {
        setState(() => _scene = scene);
        _restart();
      }
    });
  }

  @override
  void didUpdateWidget(VoxelAvatarView old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose || old.animate != widget.animate) {
      _restart();
    }
  }

  void _restart() {
    _timer?.cancel();
    _frame = 0;
    final scene = _scene;
    if (scene == null || !widget.animate) {
      return;
    }
    final pose = scene.pose(widget.pose);
    _timer = Timer.periodic(Duration(milliseconds: 1000 ~/ pose.fps), (timer) {
      if (!pose.loop && _frame >= pose.frames.length - 1) {
        timer.cancel();
        return;
      }
      if (mounted && TickerMode.of(context)) {
        setState(() => _frame = (_frame + 1) % pose.frames.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (scene == null) {
      return SizedBox.square(dimension: widget.size);
    }
    final mesh = VoxelMesh.cached(
      'avatar|${widget.look.key}|${widget.pose}|$_frame',
      () => buildFaces(
        scene,
        scene.composeAvatar(widget.look, widget.pose, _frame),
      ),
    );
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _MeshPainter(mesh, avatarWorldBounds()),
      ),
    );
  }
}

class VoxelItemIcon extends StatefulWidget {
  const VoxelItemIcon({
    super.key,
    required this.itemId,
    this.size = VoxelStyle.iconSize,
    this.playing = true,
  });

  final String itemId;
  final double size;
  final bool playing;

  @override
  State<VoxelItemIcon> createState() => _VoxelItemIconState();
}

class _VoxelItemIconState extends State<VoxelItemIcon> {
  VoxelScene? _scene;
  Timer? _timer;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    _scene = VoxelScene.current;
    if (_scene != null) {
      _restart();
      return;
    }
    VoxelScene.load().then((scene) {
      if (mounted) {
        setState(() => _scene = scene);
        _restart();
      }
    });
  }

  @override
  void didUpdateWidget(VoxelItemIcon old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing || old.itemId != widget.itemId) {
      _restart();
    }
  }

  void _restart() {
    _timer?.cancel();
    _frame = 0;
    final scene = _scene;
    if (scene == null || !widget.playing) {
      return;
    }
    _timer = Timer.periodic(Duration(milliseconds: 1000 ~/ scene.animFps), (_) {
      if (mounted && TickerMode.of(context)) {
        setState(() => _frame++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  VoxelMesh _mesh(VoxelScene scene, VoxelFurniture item, int frame) {
    return VoxelMesh.cached('icon|${item.id}|$frame', () {
      final voxels = <(int, int, int), String>{};
      fillVoxels(voxels, item.frameAt(frame));
      return buildFaces(scene, voxels);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    final item = scene?.furniture[widget.itemId];
    if (scene == null || item == null) {
      return SizedBox.square(dimension: widget.size);
    }
    var world = _mesh(scene, item, 0).bounds;
    for (var f = 1; f < item.frames.length; f++) {
      world = world.expandToInclude(_mesh(scene, item, f).bounds);
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _MeshPainter(
            _mesh(scene, item, _frame % item.frames.length), world),
      ),
    );
  }
}

class _MeshPainter extends CustomPainter {
  _MeshPainter(this.mesh, this.world);

  final VoxelMesh mesh;
  final ui.Rect world;

  @override
  void paint(Canvas canvas, Size size) {
    VoxelViewport(world, size, padding: VoxelStyle.avatarPadding).apply(canvas);
    canvas.drawPicture(mesh.picture);
  }

  @override
  bool shouldRepaint(_MeshPainter old) => old.mesh != mesh;
}
