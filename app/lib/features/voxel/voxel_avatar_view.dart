import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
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
  static const int _staticThumbnailPx = 192;

  VoxelScene? _scene;
  Ticker? _ticker;
  ValueNotifier<int>? _frameNotifier;
  late final ui.Rect _worldBounds = avatarWorldBounds();

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _frameNotifier = ValueNotifier<int>(0);
      _ticker = createTicker(_onTick);
    }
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

  void _ensureTickerCreated() {
    _frameNotifier ??= ValueNotifier<int>(0);
    _ticker ??= createTicker(_onTick);
  }

  void _syncTicker() {
    if (!widget.animate) {
      if (_ticker != null && _ticker!.isActive) {
        _ticker!.stop();
      }
      return;
    }
    _ensureTickerCreated();
    final shouldTick = _scene != null && TickerMode.valuesOf(context).enabled;
    if (shouldTick && !_ticker!.isActive) {
      _ticker!.start();
    } else if (!shouldTick && _ticker!.isActive) {
      _ticker!.stop();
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
      _frameNotifier?.value = 0;
      if (_ticker != null && _ticker!.isActive) {
        _ticker!.stop();
      }
      _syncTicker();
    }
  }

  void _onTick(Duration elapsed) {
    final scene = _scene;
    final notifier = _frameNotifier;
    if (scene == null || !widget.animate || notifier == null) {
      return;
    }
    final pose = scene.pose(widget.pose);
    final rawFrame = (elapsed.inMicroseconds * pose.fps) ~/ 1000000;
    final nextFrame = pose.loop
        ? rawFrame % pose.frames.length
        : rawFrame.clamp(0, pose.frames.length - 1);
    if (!pose.loop &&
        nextFrame >= pose.frames.length - 1 &&
        (_ticker?.isActive ?? false)) {
      _ticker?.stop();
    }
    if (nextFrame != notifier.value) {
      notifier.value = nextFrame;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _frameNotifier?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (scene == null) {
      return SizedBox.square(dimension: widget.size);
    }
    if (!widget.animate) {
      return RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _StaticAvatarPainter(
            scene: scene,
            look: widget.look,
            pose: widget.pose,
            world: _worldBounds,
            pixelSize: _staticThumbnailPx,
          ),
        ),
      );
    }
    _ensureTickerCreated();
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _AvatarMeshPainter(
          scene: scene,
          look: widget.look,
          pose: widget.pose,
          world: _worldBounds,
          frameNotifier: _frameNotifier!,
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
  final ValueNotifier<int> _frameNotifier = ValueNotifier<int>(0);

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
    final shouldTick = _scene != null &&
        widget.playing &&
        TickerMode.valuesOf(context).enabled;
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
      _frameNotifier.value = 0;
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
    final nextFrame = (elapsed.inMicroseconds * scene.animFps) ~/ 1000000;
    if (nextFrame != _frameNotifier.value) {
      _frameNotifier.value = nextFrame;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frameNotifier.dispose();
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
        painter: _FurnitureMeshPainter(
          scene: scene,
          item: item,
          world: world,
          frameNotifier: _frameNotifier,
        ),
      ),
    );
  }
}

class _StaticAvatarPainter extends CustomPainter {
  _StaticAvatarPainter({
    required this.scene,
    required this.look,
    required this.pose,
    required this.world,
    required this.pixelSize,
  });

  final VoxelScene scene;
  final AvatarLook look;
  final String pose;
  final ui.Rect world;
  final int pixelSize;

  @override
  void paint(Canvas canvas, Size size) {
    final image = VoxelMesh.cachedImage(
      'avatar|${look.key}|$pose|0',
      pixelSize,
      world,
      VoxelStyle.avatarPadding,
      () => buildFaces(scene, scene.composeAvatar(look, pose, 0)),
    );
    final src = ui.Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final dst = ui.Offset.zero & size;
    canvas.drawImageRect(
      image,
      src,
      dst,
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_StaticAvatarPainter old) =>
      old.scene != scene ||
      old.look.key != look.key ||
      old.pose != pose ||
      old.pixelSize != pixelSize;
}

class _AvatarMeshPainter extends CustomPainter {
  _AvatarMeshPainter({
    required this.scene,
    required this.look,
    required this.pose,
    required this.world,
    required this.frameNotifier,
  }) : super(repaint: frameNotifier);

  final VoxelScene scene;
  final AvatarLook look;
  final String pose;
  final ui.Rect world;
  final ValueNotifier<int> frameNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = frameNotifier.value;
    final mesh = VoxelMesh.cached(
      'avatar|${look.key}|$pose|$frame',
      () => buildFaces(scene, scene.composeAvatar(look, pose, frame)),
    );
    VoxelViewport(world, size, padding: VoxelStyle.avatarPadding).apply(canvas);
    canvas.drawPicture(mesh.picture);
  }

  @override
  bool shouldRepaint(_AvatarMeshPainter old) =>
      old.scene != scene || old.look.key != look.key || old.pose != pose;
}

class _FurnitureMeshPainter extends CustomPainter {
  _FurnitureMeshPainter({
    required this.scene,
    required this.item,
    required this.world,
    required this.frameNotifier,
  }) : super(repaint: frameNotifier);

  final VoxelScene scene;
  final VoxelFurniture item;
  final ui.Rect world;
  final ValueNotifier<int> frameNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = frameNotifier.value % item.frames.length;
    final mesh = VoxelMesh.cached('icon|${item.id}|$frame', () {
      final voxels = <(int, int, int), String>{};
      fillVoxels(voxels, item.frameAt(frame));
      return buildFaces(scene, voxels);
    });
    VoxelViewport(world, size, padding: VoxelStyle.avatarPadding).apply(canvas);
    canvas.drawPicture(mesh.picture);
  }

  @override
  bool shouldRepaint(_FurnitureMeshPainter old) =>
      old.scene != scene || old.item.id != item.id;
}
