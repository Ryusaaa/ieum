import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_orbit_camera.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:vector_math/vector_math.dart' as vm;

class Voxel3DStage extends StatefulWidget {
  const Voxel3DStage({
    super.key,
    required this.profile,
    required this.tiles,
    this.height = 244,
  });

  final UserProfile profile;
  final Map<int, String> tiles;
  final double height;

  @override
  State<Voxel3DStage> createState() => _Voxel3DStageState();
}

class _Voxel3DStageState extends State<Voxel3DStage> {
  static const List<String> _avatarClips = ['idle', 'walk', 'cheer'];
  static const List<String> _tutorClips = ['idle', 'talk', 'cheer', 'think'];
  static const double _environmentIntensity = 1.35;
  static const double _exposure = 1.05;
  static const double _maxFps = 60.0;

  late final VoxelOrbitCamera _camera = VoxelOrbitCamera(
    initialAzimuth: math.pi + 0.34,
    initialElevation: 2.15,
    initialDistance: 5.1,
    target: vm.Vector3(0, 0.72, 0),
    minDistance: 2.3,
    maxDistance: 8.8,
    minElevation: 1.0,
    maxElevation: 4.8,
  );

  bool _gpuReady = false;
  bool _gpuFailed = false;
  bool _playing = true;
  String _avatarClip = 'walk';
  String _tutorClip = 'talk';

  @override
  void initState() {
    super.initState();
    _initSceneEngine();
  }

  Future<void> _initSceneEngine() async {
    try {
      await Scene.initializeStaticResources();
      if (mounted) {
        setState(() => _gpuReady = true);
      }
    } catch (err) {
      debugPrint('Voxel3DStage GPU init failed: $err');
      if (mounted) {
        setState(() => _gpuFailed = true);
      }
    }
  }

  IeumCharacterState _mapAvatarClip(String clip) {
    return switch (clip) {
      'walk' => IeumCharacterState.wave,
      'cheer' => IeumCharacterState.cheer,
      _ => IeumCharacterState.idle,
    };
  }

  IeumCharacterState _mapTutorClip(String clip) {
    return switch (clip) {
      'talk' => IeumCharacterState.talk,
      'cheer' => IeumCharacterState.cheer,
      'think' => IeumCharacterState.think,
      _ => IeumCharacterState.idle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.of(context).reduceMotion;
    final fallbackAnimate = _playing && !reduce;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: IeumColors.indigoDeep,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        border: Border.all(color: IeumColors.indigoRight, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: _gpuReady && !_gpuFailed
                ? _buildInteractiveSceneView(fallbackAnimate)
                : _buildFallbackStage(fallbackAnimate),
          ),
          Positioned(
            top: IeumSpace.s,
            right: IeumSpace.s,
            child: VoxelCameraControls(
              keyPrefix: 'room_3d',
              canZoomIn: _camera.canZoomIn,
              canZoomOut: _camera.canZoomOut,
              onZoomIn: () => setState(_camera.zoomIn),
              onZoomOut: () => setState(_camera.zoomOut),
              onReset: () => setState(_camera.reset),
            ),
          ),
          Positioned(
            left: IeumSpace.s,
            right: IeumSpace.s,
            bottom: IeumSpace.s,
            child: _buildControlBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveSceneView(bool fallbackAnimate) {
    final nodes = <Widget>[
      for (var row = 0; row < VoxelRoomCatalog.gridSize; row++)
        for (var col = 0; col < VoxelRoomCatalog.gridSize; col++)
          SceneModel(
            AssetCatalog.resolve('model3d.voxel_room_floor_tile'),
            position: vm.Vector3(col - 1.5, 0.0, row - 1.5),
          ),
      for (final entry in widget.tiles.entries) _buildPlacedModel(entry),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_avatar_learner'),
        position: vm.Vector3(-0.85, 0.25, -0.55),
        animations: [
          SceneAnimationSpec(_avatarClip, playing: _playing, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_tutor_ieum'),
        position: vm.Vector3(0.85, 0.25, -0.25),
        animations: [
          SceneAnimationSpec(_tutorClip, playing: _playing, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_study_desk'),
        position: vm.Vector3(-1.25, 0.25, 1.15),
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_reward_chest'),
        position: vm.Vector3(1.25, 0.25, 1.15),
        animations: [
          SceneAnimationSpec('open', playing: _playing, loop: true),
        ],
      ),
    ];

    return Listener(
      onPointerSignal: (signal) {
        if (signal is PointerScrollEvent) {
          setState(() => _camera.applyWheelZoom(signal.scrollDelta.dy));
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: () {
          IeumFeedback.play(FeedbackType.tap);
          setState(_camera.reset);
        },
        onScaleStart: (details) =>
            _camera.beginGesture(details.localFocalPoint),
        onScaleUpdate: (details) {
          setState(() {
            _camera.updateGesture(
              focalPoint: details.localFocalPoint,
              scale: details.scale,
              pointerCount: details.pointerCount,
            );
          });
        },
        child: SceneView.declarative(
          camera: _camera.toPerspectiveCamera(),
          autoTick: _playing,
          maxFrameRate: _maxFps,
          environmentIntensity: _environmentIntensity,
          exposure: _exposure,
          loadingBuilder: (_, __) => _buildFallbackStage(fallbackAnimate),
          errorBuilder: (_, __, ___) => _buildFallbackStage(fallbackAnimate),
          children: nodes,
        ),
      ),
    );
  }

  Widget _buildPlacedModel(MapEntry<int, String> entry) {
    final col = entry.key % VoxelRoomCatalog.gridSize;
    final row = entry.key ~/ VoxelRoomCatalog.gridSize;
    final binding = VoxelRoomCatalog.modelBindings[entry.value];
    if (binding == null) {
      return const SizedBox.shrink();
    }
    final clip = binding.clip;
    return SceneModel(
      AssetCatalog.resolve(binding.modelId),
      position: vm.Vector3(col - 1.5, 0.25, row - 1.5),
      animations: clip == null
          ? const []
          : [SceneAnimationSpec(clip, playing: _playing, loop: true)],
    );
  }

  Widget _buildFallbackStage(bool animate) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.m,
        46,
        54,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [IeumColors.indigoLeft, IeumColors.indigoDeep],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          VoxelAvatar(
            config: widget.profile.avatarConfig,
            size: 102,
            useAnimatedSprite: true,
            state: _mapAvatarClip(_avatarClip),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wrap(
                spacing: IeumSpace.s,
                children: [
                  for (final id in widget.tiles.values.take(3))
                    AnimatedVoxelIcon(assetId: id, size: 36, playing: animate),
                ],
              ),
              const SizedBox(height: IeumSpace.s),
              AnimatedVoxelIcon(
                assetId: 'world.reward_chest',
                size: 44,
                playing: animate,
              ),
            ],
          ),
          VoxelTutor(
            size: 102,
            state: _mapTutorClip(_tutorClip),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: IeumSpace.xs),
            child: PressableBlock(
              key: const ValueKey('room_3d_play_toggle'),
              onTap: () {
                IeumFeedback.play(FeedbackType.tap);
                setState(() => _playing = !_playing);
              },
              backgroundColor:
                  _playing ? IeumColors.terracotta : IeumColors.indigoRight,
              borderColor: IeumColors.indigoTop,
              borderRadius: IeumRadius.pill,
              shadowDepth: 1,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.s,
                vertical: 4,
              ),
              child: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 14,
                color: IeumColors.cream,
              ),
            ),
          ),
          for (final clip in _avatarClips)
            Padding(
              padding: const EdgeInsets.only(right: IeumSpace.xs),
              child: PressableBlock(
                onTap: () {
                  IeumFeedback.play(FeedbackType.tap);
                  setState(() {
                    _avatarClip = clip;
                    _playing = true;
                  });
                },
                backgroundColor: _avatarClip == clip
                    ? IeumColors.gold
                    : IeumColors.indigoRight,
                borderColor: IeumColors.indigoTop,
                borderRadius: IeumRadius.pill,
                shadowDepth: 1,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s + 2,
                  vertical: 4,
                ),
                child: Text(
                  'Avatar: $clip',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _avatarClip == clip
                        ? IeumColors.indigoDeep
                        : IeumColors.cream,
                  ),
                ),
              ),
            ),
          for (final clip in _tutorClips)
            Padding(
              padding: const EdgeInsets.only(right: IeumSpace.xs),
              child: PressableBlock(
                onTap: () {
                  IeumFeedback.play(FeedbackType.tap);
                  setState(() {
                    _tutorClip = clip;
                    _playing = true;
                  });
                },
                backgroundColor: _tutorClip == clip
                    ? IeumColors.sage
                    : IeumColors.indigoRight,
                borderColor: IeumColors.indigoTop,
                borderRadius: IeumRadius.pill,
                shadowDepth: 1,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s + 2,
                  vertical: 4,
                ),
                child: Text(
                  'Tutor: $clip',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _tutorClip == clip
                        ? IeumColors.indigoDeep
                        : IeumColors.cream,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
