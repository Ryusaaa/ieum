import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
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
    final assetId = _assetForState(state);
    return VoxelCharacterStage(
      size: size,
      state: state,
      amplitude: amplitude,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Image.asset(
        AssetCatalog.resolve(assetId),
        width: size,
        height: size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
      ),
    );
  }

  String _assetForState(IeumCharacterState state) {
    return switch (state) {
      IeumCharacterState.talk => 'characters.tutor_ieum_speaking',
      IeumCharacterState.think ||
      IeumCharacterState.sadSoft ||
      IeumCharacterState.sleep =>
        'characters.tutor_ieum_neutral',
      _ => 'characters.tutor_ieum_happy',
    };
  }
}
