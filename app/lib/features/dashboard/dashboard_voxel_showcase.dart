import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_orbit_camera.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:vector_math/vector_math.dart' as vm;

class _ShowcasePreset {
  const _ShowcasePreset({
    required this.id,
    required this.label,
    required this.avatarClip,
    required this.tutorClip,
    required this.avatarState,
    required this.tutorState,
  });

  final String id;
  final String label;
  final String avatarClip;
  final String tutorClip;
  final IeumCharacterState avatarState;
  final IeumCharacterState tutorState;
}

class DashboardVoxelShowcase extends StatefulWidget {
  const DashboardVoxelShowcase({
    super.key,
    required this.profile,
    required this.l10n,
    required this.onOpenRoom,
    this.height,
    this.showDebugControls = false,
  });

  final UserProfile profile;
  final IeumL10n l10n;
  final VoidCallback onOpenRoom;
  final double? height;
  final bool showDebugControls;

  @override
  State<DashboardVoxelShowcase> createState() => _DashboardVoxelShowcaseState();
}

class _DashboardVoxelShowcaseState extends State<DashboardVoxelShowcase> {
  static const double _widthAspect = 0.68;
  static const double _heightFraction = 0.36;
  static const double _minHeight = 204.0;
  static const double _maxHeight = 310.0;
  static const double _environmentIntensity = 1.35;
  static const double _exposure = 1.05;
  static const double _maxFps = 60.0;

  static const List<_ShowcasePreset> _presets = [
    _ShowcasePreset(
      id: 'study',
      label: 'Study',
      avatarClip: 'idle',
      tutorClip: 'talk',
      avatarState: IeumCharacterState.idle,
      tutorState: IeumCharacterState.talk,
    ),
    _ShowcasePreset(
      id: 'walk',
      label: 'Walk',
      avatarClip: 'walk',
      tutorClip: 'idle',
      avatarState: IeumCharacterState.wave,
      tutorState: IeumCharacterState.idle,
    ),
    _ShowcasePreset(
      id: 'cheer',
      label: 'Cheer',
      avatarClip: 'cheer',
      tutorClip: 'cheer',
      avatarState: IeumCharacterState.cheer,
      tutorState: IeumCharacterState.cheer,
    ),
    _ShowcasePreset(
      id: 'think',
      label: 'Think',
      avatarClip: 'idle',
      tutorClip: 'think',
      avatarState: IeumCharacterState.idle,
      tutorState: IeumCharacterState.think,
    ),
  ];

  late final VoxelOrbitCamera _camera = VoxelOrbitCamera(
    initialAzimuth: math.pi + 0.22,
    initialElevation: 1.65,
    initialDistance: 4.15,
    target: vm.Vector3(0, 0.72, 0.15),
    minDistance: 2.0,
    maxDistance: 7.6,
    minElevation: 0.85,
    maxElevation: 4.2,
  );

  bool _gpuReady = false;
  bool _gpuFailed = false;
  bool _playing = true;
  int _presetIndex = 0;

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
      debugPrint('DashboardVoxelShowcase GPU init failed: $err');
      if (mounted) {
        setState(() => _gpuFailed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preset = _presets[_presetIndex];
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
          key: const ValueKey('dashboard_voxel_3d_card'),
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
                    ? _buildInteractiveSceneView(preset, fallbackAnimate)
                    : _buildFallbackStage(preset, fallbackAnimate),
              ),
              Positioned(
                top: IeumSpace.s,
                left: IeumSpace.s,
                right: IeumSpace.s,
                child: _buildTopOverlay(),
              ),
              if (widget.showDebugControls)
                Positioned(
                  left: IeumSpace.s,
                  right: IeumSpace.s,
                  bottom: IeumSpace.s,
                  child: _buildBottomControls(),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInteractiveSceneView(
    _ShowcasePreset preset,
    bool fallbackAnimate,
  ) {
    final nodes = <Widget>[
      for (var row = 0; row < 2; row++)
        for (var col = -1; col <= 1; col++)
          SceneModel(
            AssetCatalog.resolve('model3d.voxel_room_floor_tile'),
            position: vm.Vector3(col * 1.0, 0.0, row * 1.0 - 0.35),
          ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_stage_backdrop'),
        position: vm.Vector3(0.0, 0.0, 1.42),
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_sky_clouds'),
        position: vm.Vector3(0.0, 2.05, 1.75),
        animations: [
          SceneAnimationSpec('drift', playing: _playing, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_avatar_learner'),
        position: vm.Vector3(-0.72, 0.25, -0.25),
        animations: [
          SceneAnimationSpec(preset.avatarClip, playing: _playing, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_tutor_ieum'),
        position: vm.Vector3(0.72, 0.25, -0.25),
        animations: [
          SceneAnimationSpec(preset.tutorClip, playing: _playing, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_streak_flame'),
        position: vm.Vector3(0.0, 0.25, -0.62),
        animations: [
          SceneAnimationSpec('pulse', playing: _playing, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_learning_path_node'),
        position: vm.Vector3(-0.92, 0.25, 0.65),
        animations: [
          SceneAnimationSpec('hover', playing: _playing, loop: true),
        ],
      ),
      SceneModel(
        AssetCatalog.resolve('model3d.voxel_reward_chest'),
        position: vm.Vector3(0.92, 0.25, 0.65),
        animations: [
          SceneAnimationSpec('open', playing: _playing, loop: true),
        ],
      ),
    ];

    return VoxelOrbitTouchSurface(
      key: const ValueKey('dashboard_3d_touch_surface'),
      camera: _camera,
      onCameraChanged: () => setState(() {}),
      child: SceneView.declarative(
        camera: _camera.toPerspectiveCamera(),
        autoTick: _playing,
        maxFrameRate: _maxFps,
        environmentIntensity: _environmentIntensity,
        exposure: _exposure,
        loadingBuilder: (_, __) => _buildFallbackStage(preset, fallbackAnimate),
        errorBuilder: (_, __, ___) =>
            _buildFallbackStage(preset, fallbackAnimate),
        children: nodes,
      ),
    );
  }

  Widget _buildTopOverlay() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.s,
              vertical: IeumSpace.xs,
            ),
            decoration: BoxDecoration(
              color: IeumColors.ink.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(IeumRadius.pill),
              border: Border.all(color: IeumColors.inkSoft),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.view_in_ar_rounded,
                  size: 14,
                  color: IeumColors.ochre,
                ),
                const SizedBox(width: IeumSpace.xs),
                Flexible(
                  child: Text(
                    '${widget.l10n.dashboard3dTitle} • ${widget.l10n.dashboard3dHint}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: IeumTypography.labelSize,
                      fontWeight: FontWeight.w700,
                      color: IeumColors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: IeumSpace.xs),
        PressableBlock(
          key: const ValueKey('dashboard_open_voxel_room'),
          onTap: widget.onOpenRoom,
          backgroundColor: IeumColors.ochre,
          borderColor: IeumColors.ochreDark,
          shadowColor: IeumColors.inkDeep,
          borderRadius: IeumRadius.pill,
          shadowDepth: IeumElevation.subtle,
          padding: const EdgeInsets.symmetric(
            horizontal: IeumSpace.sPlus,
            vertical: IeumSpace.xs,
          ),
          child: Text(
            widget.l10n.openVoxelRoomCta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: IeumTypography.labelSize,
              fontWeight: FontWeight.w800,
              color: IeumColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: IeumSpace.xs),
            child: PressableBlock(
              key: const ValueKey('dashboard_3d_play_toggle'),
              onTap: () {
                IeumFeedback.play(FeedbackType.tap);
                setState(() => _playing = !_playing);
              },
              backgroundColor:
                  _playing ? IeumColors.inkMuted : IeumColors.inkDeep,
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
          for (var i = 0; i < _presets.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: IeumSpace.xs),
              child: PressableBlock(
                key: ValueKey('dashboard_3d_preset_${_presets[i].id}'),
                onTap: () {
                  IeumFeedback.play(FeedbackType.tap);
                  setState(() {
                    _presetIndex = i;
                    _playing = true;
                  });
                },
                backgroundColor:
                    _presetIndex == i ? IeumColors.ochre : IeumColors.inkDeep,
                borderColor: _presetIndex == i
                    ? IeumColors.ochreDark
                    : IeumColors.inkSoft,
                borderRadius: IeumRadius.pill,
                shadowDepth: IeumElevation.subtle,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.sPlus,
                  vertical: IeumSpace.xs,
                ),
                child: Text(
                  _presets[i].label,
                  style: TextStyle(
                    fontSize: IeumTypography.labelSize,
                    fontWeight: FontWeight.w700,
                    color:
                        _presetIndex == i ? IeumColors.ink : IeumColors.surface,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _triggerCharacterReaction() {
    IeumFeedback.play(FeedbackType.tap);
    setState(() {
      _presetIndex = (_presetIndex + 1) % _presets.length;
      _playing = true;
    });
  }

  Widget _buildFallbackStage(_ShowcasePreset preset, bool animate) {
    return VoxelOrbitTouchSurface(
      key: const ValueKey('dashboard_3d_touch_surface'),
      camera: _camera,
      onCameraChanged: () => setState(() {}),
      child: GestureDetector(
        key: const ValueKey('dashboard_3d_react_tap'),
        behavior: HitTestBehavior.translucent,
        onTap: _triggerCharacterReaction,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            IeumSpace.m,
            IeumSpace.xxl,
            IeumSpace.m,
            IeumSpace.xxl,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              VoxelAvatar(
                config: widget.profile.avatarConfig,
                size: 92,
                useAnimatedSprite: true,
                state: preset.avatarState,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedVoxelIcon(
                    assetId: 'ui.icon.flame',
                    size: 36,
                    playing: animate,
                  ),
                  const SizedBox(height: IeumSpace.xs),
                  AnimatedVoxelIcon(
                    assetId: 'world.reward_chest',
                    size: 38,
                    playing: animate,
                  ),
                ],
              ),
              VoxelTutor(
                size: 92,
                state: preset.tutorState,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
