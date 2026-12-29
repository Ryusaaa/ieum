import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/assets/v04_sprite_manifest.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_character_motion.dart';
import 'package:ieum_app/models/profile_models.dart';

class VoxelAvatar extends StatelessWidget {
  const VoxelAvatar({
    super.key,
    required this.config,
    this.size = 112,
    this.state = IeumCharacterState.idle,
    this.amplitude = 0,
    this.enableRotateDrag = false,
    this.useAnimatedSprite = false,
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
    if (useAnimatedSprite) {
      final spec = _sheetForState(state);
      return VoxelCharacterStage(
        size: size,
        state: state,
        amplitude: amplitude,
        enableRotateDrag: enableRotateDrag,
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

    final layers = config.layers;
    final expressionId = _resolveExpressionForState(layers.expression, state);
    final layerAssetIds = [
      'characters.avatar_base_default',
      AvatarLayerCatalog.resolveAsset(
        AvatarLayerCatalog.outfitItems,
        layers.outfit,
      ),
      AvatarLayerCatalog.resolveAsset(
        AvatarLayerCatalog.expressionItems,
        expressionId,
      ),
      AvatarLayerCatalog.resolveAsset(
        AvatarLayerCatalog.hairItems,
        layers.hair,
      ),
      AvatarLayerCatalog.resolveAsset(
        AvatarLayerCatalog.accessoryItems,
        layers.accessory,
      ),
    ];

    return VoxelCharacterStage(
      size: size,
      state: state,
      amplitude: amplitude,
      enableRotateDrag: enableRotateDrag,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final assetId in layerAssetIds)
            if (assetId != null)
              Image.asset(
                AssetCatalog.resolve(assetId),
                width: size,
                height: size,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
        ],
      ),
    );
  }

  SpriteSheetSpec _sheetForState(IeumCharacterState state) {
    final assetId = switch (state) {
      IeumCharacterState.celebrate => 'sprite.v04.chr_avatar_celebrate_preview',
      IeumCharacterState.cheer => 'sprite.v04.chr_avatar_cheer_preview',
      IeumCharacterState.wave => 'sprite.v04.chr_avatar_wave_preview',
      IeumCharacterState.talk ||
      IeumCharacterState.listen =>
        'sprite.v04.chr_avatar_study_preview',
      IeumCharacterState.think ||
      IeumCharacterState.sadSoft =>
        'sprite.v04.chr_avatar_think_preview',
      IeumCharacterState.tryOn => 'sprite.v04.chr_avatar_walk_preview',
      IeumCharacterState.idle ||
      IeumCharacterState.sleep =>
        'sprite.v04.chr_avatar_idle_preview',
    };
    return V04SpriteManifest.resolve(assetId)!;
  }

  String _resolveExpressionForState(String fallback, IeumCharacterState state) {
    return switch (state) {
      IeumCharacterState.cheer || IeumCharacterState.celebrate => 'proud',
      IeumCharacterState.think || IeumCharacterState.sadSoft => 'thinking',
      IeumCharacterState.listen => 'surprised',
      _ => fallback,
    };
  }
}
