import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:ieum_app/features/voxel/voxel_mesh.dart';
import 'package:ieum_app/features/voxel/voxel_room_layout.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';

class VoxelRoomView extends StatefulWidget {
  const VoxelRoomView({
    super.key,
    required this.items,
    required this.look,
    required this.onTapSlot,
    required this.onMove,
    this.semanticLabel,
  });

  final Map<int, String> items;
  final AvatarLook look;
  final ValueChanged<int> onTapSlot;
  final void Function(int from, int to) onMove;
  final String? semanticLabel;

  @override
  State<VoxelRoomView> createState() => _VoxelRoomViewState();
}

class _VoxelRoomViewState extends State<VoxelRoomView>
    with SingleTickerProviderStateMixin {
  VoxelScene? _scene;
  int? _dragFrom;
  int? _dragTo;
  late final Ticker _ticker;
  final ValueNotifier<int> _tickNotifier = ValueNotifier<int>(0);
  final ValueNotifier<double> _bobNotifier = ValueNotifier<double>(0);
  late final Listenable _repaintListenable =
      Listenable.merge([_tickNotifier, _bobNotifier]);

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
    final shouldTick = _scene != null && TickerMode.valuesOf(context).enabled;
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

  void _onTick(Duration elapsed) {
    final scene = _scene;
    if (scene == null) {
      return;
    }
    final nextTick = (elapsed.inMicroseconds * scene.animFps) ~/ 1000000;
    if (nextTick != _tickNotifier.value) {
      _tickNotifier.value = nextTick;
    }
    final sec = elapsed.inMicroseconds / 1000000.0;
    _bobNotifier.value = math.sin(sec * math.pi * 2.0) * 0.35;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _tickNotifier.dispose();
    _bobNotifier.dispose();
    super.dispose();
  }

  VoxelMesh? _itemMesh(VoxelScene scene, int slot, String value, int tick) {
    final item = scene.furniture[roomItemId(value)];
    if (item == null) {
      return null;
    }
    final frame = tick % item.frames.length;
    return VoxelMesh.cached('room|$value|$slot|$frame', () {
      final voxels = <(int, int, int), String>{};
      fillVoxels(
        voxels,
        placeItem(scene, item, slot, roomItemTurns(value), frame),
      );
      return buildFaces(scene, voxels);
    });
  }

  VoxelMesh _avatarMesh(VoxelScene scene, int slot, int tick) {
    final idle = scene.pose('idle');
    final frame = tick * idle.fps ~/ scene.animFps % idle.frames.length;
    return VoxelMesh.cached('roomAvatar|${widget.look.key}|$slot|$frame', () {
      final dx = (slot % scene.grid) * scene.tile + 1;
      final dy = (slot ~/ scene.grid) * scene.tile + 3;
      final source = scene.composeAvatar(widget.look, 'idle', frame);
      final moved = <(int, int, int), String>{
        for (final e in source.entries)
          (e.key.$1 + dx, e.key.$2 + dy, e.key.$3): e.value,
      };
      return buildFaces(scene, moved);
    });
  }

  Map<int, String> _visibleItems() {
    final items = Map<int, String>.of(widget.items);
    final from = _dragFrom;
    final to = _dragTo;
    if (from != null && to != null && !items.containsKey(to)) {
      final value = items.remove(from);
      final item = value == null ? null : _scene!.furniture[roomItemId(value)];
      if (value != null) {
        items[item != null && VoxelRoomSlots.accepts(item.kind, to)
            ? to
            : from] = value;
      }
    }
    return items;
  }

  List<(int?, VoxelMesh)> _ordered(VoxelScene scene, int tick) {
    final items = _visibleItems();
    VoxelItemKind? kindOf(int slot) {
      final value = items[slot];
      return value == null ? null : scene.furniture[roomItemId(value)]?.kind;
    }

    int depth(int slot) =>
        (slot % scene.grid + slot ~/ scene.grid) * scene.grid +
        slot % scene.grid;
    final slots = items.keys.toList()..sort();
    final avatarSlot = VoxelRoomSlots.avatarPreference.firstWhere(
      (s) => kindOf(s) != VoxelItemKind.floor,
      orElse: () => VoxelRoomSlots.avatarPreference.first,
    );
    final result = <(int?, VoxelMesh)>[];
    void add(int slot) {
      final mesh = _itemMesh(scene, slot, items[slot]!, tick);
      if (mesh != null) {
        result.add((slot, mesh));
      }
    }

    slots.where((s) => kindOf(s) == VoxelItemKind.rug).forEach(add);
    slots.where((s) => kindOf(s) == VoxelItemKind.wall).forEach(add);
    final standing = [
      ...slots.where((s) => kindOf(s) == VoxelItemKind.floor),
      avatarSlot,
    ]..sort((a, b) => depth(a).compareTo(depth(b)));
    for (final slot in standing) {
      if (slot == avatarSlot && kindOf(slot) != VoxelItemKind.floor) {
        result.add((null, _avatarMesh(scene, slot, tick)));
      } else {
        add(slot);
      }
    }
    return result;
  }

  int? _hit(VoxelScene scene, VoxelViewport view, Offset local) {
    final world = view.toWorld(local);
    for (final (slot, mesh) in _ordered(scene, _tickNotifier.value).reversed) {
      if (slot != null && mesh.contains(world)) {
        return slot;
      }
    }
    return slotAt(scene, world);
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    return AspectRatio(
      aspectRatio: 1,
      child: scene == null
          ? const SizedBox.shrink()
          : LayoutBuilder(
              builder: (_, constraints) {
                final view = VoxelViewport(
                  roomWorldBounds(scene),
                  constraints.biggest,
                  padding: VoxelStyle.avatarPadding,
                );
                return Semantics(
                  label: widget.semanticLabel,
                  image: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      final slot = _hit(scene, view, d.localPosition);
                      if (slot != null) {
                        widget.onTapSlot(slot);
                      }
                    },
                    onLongPressStart: (d) {
                      final slot = _hit(scene, view, d.localPosition);
                      if (slot != null && widget.items.containsKey(slot)) {
                        setState(() => _dragFrom = slot);
                      }
                    },
                    onLongPressMoveUpdate: (d) {
                      final slot = slotAt(scene, view.toWorld(d.localPosition));
                      if (_dragFrom != null && slot != _dragTo) {
                        setState(() => _dragTo = slot);
                      }
                    },
                    onLongPressEnd: (_) {
                      final from = _dragFrom;
                      final to = _dragTo;
                      setState(() {
                        _dragFrom = null;
                        _dragTo = null;
                      });
                      if (from != null && to != null && from != to) {
                        widget.onMove(from, to);
                      }
                    },
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: constraints.biggest,
                        painter: _RoomPainter(
                          view: view,
                          shell: VoxelMesh.cached(
                            'shell',
                            () => roomShell(scene),
                          ),
                          orderForTick: (tick) => _ordered(scene, tick),
                          tickNotifier: _tickNotifier,
                          bobNotifier: _bobNotifier,
                          repaint: _repaintListenable,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _RoomPainter extends CustomPainter {
  _RoomPainter({
    required this.view,
    required this.shell,
    required this.orderForTick,
    required this.tickNotifier,
    required this.bobNotifier,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final VoxelViewport view;
  final VoxelMesh shell;
  final List<(int?, VoxelMesh)> Function(int tick) orderForTick;
  final ValueNotifier<int> tickNotifier;
  final ValueNotifier<double> bobNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    view.apply(canvas);
    canvas.drawPicture(shell.picture);
    final entries = orderForTick(tickNotifier.value);
    final avatarBob = bobNotifier.value;
    for (final (slot, mesh) in entries) {
      if (slot == null && avatarBob != 0) {
        canvas.save();
        canvas.translate(0, avatarBob);
        canvas.drawPicture(mesh.picture);
        canvas.restore();
      } else {
        canvas.drawPicture(mesh.picture);
      }
    }
  }

  @override
  bool shouldRepaint(_RoomPainter old) => true;
}
