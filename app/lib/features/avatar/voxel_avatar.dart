import 'package:flutter/material.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_character_motion.dart';
import 'package:ieum_app/features/voxel/voxel_avatar_view.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';
import 'package:ieum_app/models/profile_models.dart';

AvatarLook avatarLookFrom(AvatarConfig config, {String? expression}) {
  final layers = config.layers;
  return AvatarLook(
    outfit: layers.outfit,
    expression: expression ?? layers.expression,
    hair: layers.hair,
    accessory: layers.accessory,
    skin: config.palette['skin'] ?? 'base_skin_2',
    hairColor: config.palette['hair'] ?? 'hair',
  );
}

class VoxelAvatar extends StatelessWidget {
  const VoxelAvatar({
    super.key,
    required this.config,
    this.size = 112,
    this.state = IeumCharacterState.idle,
    this.amplitude = 0,
    this.enableRotateDrag = false,
    this.useAnimatedSprite = true,
    this.onTap,
    this.semanticLabel,
  });

  final AvatarConfig config;
  final double size;
  final IeumCharacterState state;
  final double amplitude;
  final bool enableRotateDrag;
  final bool useAnimatedSprite;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return VoxelCharacterStage(
      size: size,
      state: state,
      amplitude: amplitude,
      enableRotateDrag: enableRotateDrag,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: VoxelAvatarView(
        look: avatarLookFrom(config, expression: _expressionFor(state)),
        size: size,
        pose: _poseFor(state),
        animate: useAnimatedSprite,
        characterState: state,
        amplitude: amplitude,
      ),
    );
  }

  String _poseFor(IeumCharacterState state) => switch (state) {
        IeumCharacterState.celebrate => 'celebrate',
        IeumCharacterState.cheer => 'cheer',
        IeumCharacterState.wave => 'wave',
        IeumCharacterState.talk || IeumCharacterState.listen => 'study',
        IeumCharacterState.think || IeumCharacterState.sadSoft => 'think',
        IeumCharacterState.tryOn => 'walk',
        IeumCharacterState.idle || IeumCharacterState.sleep => 'idle',
      };

  String? _expressionFor(IeumCharacterState state) => switch (state) {
        IeumCharacterState.cheer || IeumCharacterState.celebrate => 'proud',
        IeumCharacterState.think || IeumCharacterState.sadSoft => 'thinking',
        IeumCharacterState.listen => 'surprised',
        _ => null,
      };
}
