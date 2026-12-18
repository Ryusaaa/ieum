import 'dart:math' as math;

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
    this.height,
  });

  final UserProfile profile;
  final Map<int, String> tiles;
  final double? height;

  @override
  State<Voxel3DStage> createState() => _Voxel3DStageState();
}

class _Voxel3DStageState extends State<Voxel3DStage> {
  static const List<String> _avatarClips = ['idle', 'walk', 'cheer'];
  static const List<String> _tutorClips = ['idle', 'talk', 'cheer', 'think'];
  static const double _widthAspect = 0.76;
  static const double _heightFraction = 0.38;
  static const double _minHeight = 216.0;
  static const double _maxHeight = 360.0;
  static const double _environmentIntensity = 1.35;
  static const double _exposure = 1.05;
  static const double _maxFps = 60.0;

  late final VoxelOrbitCamera _camera = VoxelOrbitCamera(
    initialAzimuth: math.pi + 0.32,
    initialElevation: 2.25,
    initialDistance: 5.4,
    target: vm.Vector3(0, 0.82, 0.2),
    minDistance: 2.3,
    maxDistance: 9.2,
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = MediaQuery.sizeOf(context);
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : screen.width - IeumSpace.l;
        final responsiveHeight = math
            .min(width * _widthAspect, screen.height * _heightFraction)
            .clamp(_minHeight, _maxHeight);
        final stageHeight = widget.height ?? responsiveHeight;
        final borderWidth = width >= 420 ? IeumElevation.raised : IeumSpace.xxs;

        return Container(
          key: const ValueKey('room_voxel_3d_card'),
          width: double.infinity,
          height: stageHeight,
          decoration: BoxDecoration(
            color: IeumColors.ink,
            borderRadius: BorderRadius.circular(IeumRadius.l),
            border: Border.all(
              color: IeumColors.inkDeep,
              width: borderWidth,
            ),
            boxShadow: IeumShadows.stageCard,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  AssetCatalog.resolve('world.voxel_stage_bg'),
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: _gpuReady && !_gpuFailed
                    ? _buildInteractiveSceneView(fallbackAnimate)
                    : _buildFallbackStage(fallbackAnimate),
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
      },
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
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_stage_backdrop'),
        position: vm.Vector3(0.0, 0.0, 2.28),
        scale: vm.Vector3(1.18, 1.15, 1.1),
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_sky_clouds'),
        position: vm.Vector3(0.0, 2.38, 2.55),
        scale: vm.Vector3(1.12, 1.12, 1.12),
        animations: [
          SceneAnimationSpec('drift', playing: _playing, loop: true),
        ],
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

    return VoxelOrbitTouchSurface(
      key: const ValueKey('room_3d_touch_surface'),
      camera: _camera,
      onCameraChanged: () => setState(() {}),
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
    return VoxelOrbitTouchSurface(
      key: const ValueKey('room_3d_touch_surface'),
      camera: _camera,
      onCameraChanged: () => setState(() {}),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          IeumSpace.m,
          IeumSpace.m,
          IeumSpace.m,
          IeumSpace.stageInset,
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
                      AnimatedVoxelIcon(
                        assetId: id,
                        size: 36,
                        playing: animate,
                      ),
                  ],
                ),
                const SizedBox(height: IeumSpace.s),
                AnimatedVoxelIcon(
                  assetId: 'world.reward_chest',
                  size: IeumSpace.xxl,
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
              backgroundColor: _playing ? IeumColors.clay : IeumColors.inkDeep,
              borderColor: IeumColors.inkSoft,
              borderRadius: IeumRadius.pill,
              shadowDepth: IeumElevation.subtle,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.s,
                vertical: IeumSpace.xs,
              ),
              child: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 14,
                color: IeumColors.surface,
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
                backgroundColor:
                    _avatarClip == clip ? IeumColors.ochre : IeumColors.inkDeep,
                borderColor: _avatarClip == clip
                    ? IeumColors.ochreDark
                    : IeumColors.inkSoft,
                borderRadius: IeumRadius.pill,
                shadowDepth: IeumElevation.subtle,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.sPlus,
                  vertical: IeumSpace.xs,
                ),
                child: Text(
                  'Avatar: $clip',
                  style: TextStyle(
                    fontSize: IeumTypography.labelSize,
                    fontWeight: FontWeight.w700,
                    color: _avatarClip == clip
                        ? IeumColors.ink
                        : IeumColors.surface,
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
                backgroundColor:
                    _tutorClip == clip ? IeumColors.moss : IeumColors.inkDeep,
                borderColor: _tutorClip == clip
                    ? IeumColors.mossDark
                    : IeumColors.inkSoft,
                borderRadius: IeumRadius.pill,
                shadowDepth: IeumElevation.subtle,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.sPlus,
                  vertical: IeumSpace.xs,
                ),
                child: Text(
                  'Tutor: $clip',
                  style: TextStyle(
                    fontSize: IeumTypography.labelSize,
                    fontWeight: FontWeight.w700,
                    color: _tutorClip == clip
                        ? IeumColors.ink
                        : IeumColors.surface,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
