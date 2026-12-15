import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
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
    this.onTap,
    this.semanticLabel,
  });

  final AvatarConfig config;
  final double size;
  final IeumCharacterState state;
  final double amplitude;
  final bool enableRotateDrag;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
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

  String _resolveExpressionForState(String fallback, IeumCharacterState state) {
    return switch (state) {
      IeumCharacterState.cheer || IeumCharacterState.celebrate => 'proud',
      IeumCharacterState.think || IeumCharacterState.sadSoft => 'thinking',
      IeumCharacterState.listen => 'surprised',
      _ => fallback,
    };
  }
}
