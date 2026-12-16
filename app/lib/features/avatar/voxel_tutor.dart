import 'package:flutter/material.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_character_motion.dart';

class VoxelTutor extends StatelessWidget {
  const VoxelTutor({
    super.key,
    this.size = 96,
    this.state = IeumCharacterState.idle,
    this.amplitude = 0,
    this.onTap,
    this.semanticLabel,
  });

  final double size;
  final IeumCharacterState state;
  final double amplitude;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final spec = _sheetForState(state);
    return VoxelCharacterStage(
      size: size,
      state: state,
      amplitude: amplitude,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: SpriteSheetPlayer(
        assetId: spec.assetId,
        frameCount: 4,
        fps: spec.fps,
        loop: spec.loop,
        size: size,
      ),
    );
  }

  ({String assetId, int fps, bool loop}) _sheetForState(
    IeumCharacterState state,
  ) {
    return switch (state) {
      IeumCharacterState.talk => (
          assetId: 'sprite.character.tutor_talk_sheet',
          fps: 8,
          loop: true,
        ),
      IeumCharacterState.cheer || IeumCharacterState.celebrate => (
          assetId: 'sprite.character.tutor_cheer_sheet',
          fps: 8,
          loop: false,
        ),
      IeumCharacterState.wave => (
          assetId: 'sprite.character.tutor_cheer_sheet',
          fps: 6,
          loop: true,
        ),
      IeumCharacterState.think ||
      IeumCharacterState.sadSoft ||
      IeumCharacterState.sleep =>
        (
          assetId: 'sprite.character.tutor_think_sheet',
          fps: 4,
          loop: true,
        ),
      IeumCharacterState.idle ||
      IeumCharacterState.listen ||
      IeumCharacterState.tryOn =>
        (
          assetId: 'sprite.character.tutor_idle_sheet',
          fps: 4,
          loop: true,
        ),
    };
  }
}
