import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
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

class _VoxelAvatarViewState extends State<VoxelAvatarView>
    with SingleTickerProviderStateMixin {
  VoxelScene? _scene;
  late final Ticker _ticker;
  int _frame = 0;
  double _bobOffset = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _scene = VoxelScene.current;
    if (_scene == null) {
      VoxelScene.load().then((scene) {
        if (mounted) {
          setState(() => _scene = scene);
          _syncTicker();
        }
      });
    }
  }

  void _syncTicker() {
    final reduce = MotionScope.of(context).reduceMotion;
    final shouldTick =
        _scene != null && widget.animate && !reduce && TickerMode.of(context);
    if (shouldTick && !_ticker.isActive) {
      _ticker.start();
    } else if (!shouldTick && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(VoxelAvatarView old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose || old.animate != widget.animate) {
      _frame = 0;
      _bobOffset = 0;
      if (_ticker.isActive) {
        _ticker.stop();
      }
      _syncTicker();
    }
  }

  void _onTick(Duration elapsed) {
    final scene = _scene;
    if (scene == null || !widget.animate) {
      return;
    }
    final pose = scene.pose(widget.pose);
    final rawFrame = (elapsed.inMicroseconds * pose.fps * 2) ~/ 1000000;
    final nextFrame = pose.loop
        ? rawFrame % pose.frames.length
        : rawFrame.clamp(0, pose.frames.length - 1);
    if (!pose.loop && nextFrame >= pose.frames.length - 1 && _ticker.isActive) {
      _ticker.stop();
    }
    final sec = elapsed.inMicroseconds / 1000000.0;
    final nextBob = math.sin(sec * math.pi * 2.0) * 0.45;
    if (mounted) {
      setState(() {
        _frame = nextFrame;
        _bobOffset = nextBob;
      });
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (scene == null) {
      return SizedBox.square(dimension: widget.size);
    }
    final reduce = MotionScope.of(context).reduceMotion;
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
        painter: _MeshPainter(
          mesh,
          avatarWorldBounds(),
          bobOffset: (reduce || !widget.animate) ? 0 : _bobOffset,
        ),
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

class _VoxelItemIconState extends State<VoxelItemIcon>
    with SingleTickerProviderStateMixin {
  VoxelScene? _scene;
  late final Ticker _ticker;
  int _frame = 0;
  double _bobOffset = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _scene = VoxelScene.current;
    if (_scene == null) {
      VoxelScene.load().then((scene) {
        if (mounted) {
          setState(() => _scene = scene);
          _syncTicker();
        }
      });
    }
  }

  void _syncTicker() {
    final reduce = MotionScope.of(context).reduceMotion;
    final shouldTick =
        _scene != null && widget.playing && !reduce && TickerMode.of(context);
    if (shouldTick && !_ticker.isActive) {
      _ticker.start();
    } else if (!shouldTick && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(VoxelItemIcon old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing || old.itemId != widget.itemId) {
      _frame = 0;
      _bobOffset = 0;
      if (_ticker.isActive) {
        _ticker.stop();
      }
      _syncTicker();
    }
  }

  void _onTick(Duration elapsed) {
    final scene = _scene;
    if (scene == null || !widget.playing) {
      return;
    }
    final nextFrame = (elapsed.inMicroseconds * scene.animFps * 2) ~/ 1000000;
    final sec = elapsed.inMicroseconds / 1000000.0;
    final nextBob = math.sin(sec * math.pi * 1.8) * 0.35;
    if (mounted) {
      setState(() {
        _frame = nextFrame;
        _bobOffset = nextBob;
      });
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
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
    final reduce = MotionScope.of(context).reduceMotion;
    var world = _mesh(scene, item, 0).bounds;
    for (var f = 1; f < item.frames.length; f++) {
      world = world.expandToInclude(_mesh(scene, item, f).bounds);
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _MeshPainter(
          _mesh(scene, item, _frame % item.frames.length),
          world,
          bobOffset: (reduce || !widget.playing) ? 0 : _bobOffset,
        ),
      ),
    );
  }
}

class _MeshPainter extends CustomPainter {
  _MeshPainter(this.mesh, this.world, {this.bobOffset = 0});

  final VoxelMesh mesh;
  final ui.Rect world;
  final double bobOffset;

  @override
  void paint(Canvas canvas, Size size) {
    VoxelViewport(world, size, padding: VoxelStyle.avatarPadding).apply(canvas);
    if (bobOffset != 0) {
      canvas.translate(0, bobOffset);
    }
    canvas.drawPicture(mesh.picture);
  }

  @override
  bool shouldRepaint(_MeshPainter old) =>
      old.mesh != mesh || old.bobOffset != bobOffset;
}
