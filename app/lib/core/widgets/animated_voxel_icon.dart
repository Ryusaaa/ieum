import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/assets/v04_sprite_manifest.dart';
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

  static const Map<String, String> _logicalToV04 = {
    'ui.icon.flame': 'sprite.v04.ui_streak_flame_burn',
    'ui.icon.mic': 'sprite.v04.ui_mic_pulse',
    'ui.icon.speaker': 'sprite.v04.ui_speaker_wave',
    'world.learning_objects.progress_trophy': 'sprite.v04.ui_trophy_shine',
    'world.reward_chest': 'sprite.v04.ui_chest_open',
    'ui.icon.menu_library': 'sprite.v04.ui_book_flip',
    'world.learning_objects.vocab_book': 'sprite.v04.ui_book_flip',
  };

  @override
  Widget build(BuildContext context) {
    final mappedId = _logicalToV04[assetId] ?? assetId;
    final spec = V04SpriteManifest.resolve(mappedId);
    if (spec != null) {
      return SpriteSheetPlayer(
        assetId: spec.assetId,
        frameCount: spec.frameCount,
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
