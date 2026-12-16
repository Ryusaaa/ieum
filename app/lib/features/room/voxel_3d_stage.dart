import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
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
    this.height = 196,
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

  bool _gpuReady = false;
  bool _gpuFailed = false;
  double _azimuth = 0.48;
  double _elevation = 2.6;
  String _avatarClip = 'idle';
  String _tutorClip = 'idle';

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
    } catch (_) {
      if (mounted) {
        setState(() => _gpuFailed = true);
      }
    }
  }

  PerspectiveCamera _buildCamera() {
    const distance = 5.2;
    return PerspectiveCamera(
      position: vm.Vector3(
        distance * math.sin(_azimuth),
        _elevation,
        distance * math.cos(_azimuth),
      ),
      target: vm.Vector3(0, 0.75, 0),
    );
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
    final animate = !reduce;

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
                ? _buildInteractiveSceneView(animate)
                : _buildFallbackStage(animate),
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

  Widget _buildInteractiveSceneView(bool animate) {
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
        position: vm.Vector3(-0.9, 0.25, 0.9),
        animations: [
          SceneAnimationSpec(_avatarClip, playing: animate, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_tutor_ieum'),
        position: vm.Vector3(0.9, 0.25, -0.6),
        animations: [
          SceneAnimationSpec(_tutorClip, playing: animate, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_study_desk'),
        position: vm.Vector3(-1.3, 0.25, -1.2),
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_reward_chest'),
        position: vm.Vector3(1.3, 0.25, 1.2),
        animations: [
          SceneAnimationSpec('open', playing: animate, loop: true),
        ],
      ),
    ];

    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _azimuth = (_azimuth - details.delta.dx * 0.012);
          _elevation = (_elevation + details.delta.dy * 0.015).clamp(1.1, 4.6);
        });
      },
      child: SceneView.declarative(
        camera: _buildCamera(),
        autoTick: animate,
        loadingBuilder: (_, __) => _buildFallbackStage(animate),
        errorBuilder: (_, __, ___) => _buildFallbackStage(animate),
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
      animations:
          clip == null ? const [] : [SceneAnimationSpec(clip, loop: true)],
    );
  }

  Widget _buildFallbackStage(bool animate) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.m,
        IeumSpace.m,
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
            size: 108,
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
                    AnimatedVoxelIcon(assetId: id, size: 38, playing: animate),
                ],
              ),
              const SizedBox(height: IeumSpace.s),
              AnimatedVoxelIcon(
                assetId: 'world.reward_chest',
                size: 46,
                playing: animate,
              ),
            ],
          ),
          VoxelTutor(
            size: 108,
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
          for (final clip in _avatarClips)
            Padding(
              padding: const EdgeInsets.only(right: IeumSpace.xs),
              child: PressableBlock(
                onTap: () {
                  IeumFeedback.play(FeedbackType.tap);
                  setState(() => _avatarClip = clip);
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
                  setState(() => _tutorClip = clip);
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
