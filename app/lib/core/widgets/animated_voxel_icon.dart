import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';

class AnimatedVoxelIcon extends StatelessWidget {
  const AnimatedVoxelIcon({
    super.key,
    required this.assetId,
    this.size = 44,
    this.playing = true,
    this.semanticLabel,
  });

  final String assetId;
  final double size;
  final bool playing;
  final String? semanticLabel;

  static const Map<String, ({String sheetId, int fps, bool loop})> _sheetMap = {
    'ui.icon.flame': (
      sheetId: 'sprite.icon.ui_icon_streak_flame_sheet',
      fps: 6,
      loop: true,
    ),
    'ui.icon.mic': (
      sheetId: 'sprite.icon.ui_icon_mic_voice_sheet',
      fps: 6,
      loop: true,
    ),
    'ui.icon.speaker': (
      sheetId: 'sprite.icon.ui_icon_speaker_sound_sheet',
      fps: 6,
      loop: true,
    ),
    'world.learning_objects.progress_trophy': (
      sheetId: 'sprite.icon.ui_icon_trophy_sparkle_sheet',
      fps: 5,
      loop: true,
    ),
    'world.reward_chest': (
      sheetId: 'sprite.icon.ui_icon_voxel_chest_sheet',
      fps: 6,
      loop: false,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final spec = _sheetMap[assetId];
    if (spec != null) {
      return SpriteSheetPlayer(
        assetId: spec.sheetId,
        frameCount: 4,
        fps: spec.fps,
        loop: spec.loop,
        playing: playing,
        size: size,
        semanticLabel: semanticLabel,
      );
    }
    return Image.asset(
      AssetCatalog.resolve(assetId),
      width: size,
      height: size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      semanticLabel: semanticLabel,
    );
  }
}
