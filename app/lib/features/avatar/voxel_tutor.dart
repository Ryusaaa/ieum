import 'package:flutter/material.dart';
import 'package:ieum_app/assets/v04_sprite_manifest.dart';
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
        frameCount: spec.frameCount,
        fps: spec.fps,
        loop: spec.loop,
        size: size,
      ),
    );
  }

  SpriteSheetSpec _sheetForState(IeumCharacterState state) {
    final assetId = switch (state) {
      IeumCharacterState.talk => 'sprite.v04.chr_tutor_talk',
      IeumCharacterState.listen => 'sprite.v04.chr_tutor_listen',
      IeumCharacterState.think ||
      IeumCharacterState.sadSoft =>
        'sprite.v04.chr_tutor_think',
      IeumCharacterState.sleep => 'sprite.v04.chr_tutor_sleep',
      IeumCharacterState.cheer ||
      IeumCharacterState.celebrate ||
      IeumCharacterState.wave =>
        'sprite.v04.chr_tutor_cheer',
      IeumCharacterState.idle ||
      IeumCharacterState.tryOn =>
        'sprite.v04.chr_tutor_idle',
    };
    return V04SpriteManifest.resolve(assetId)!;
  }
}
