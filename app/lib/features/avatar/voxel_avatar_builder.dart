import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/models/profile_models.dart';

class VoxelAvatarBuilder extends StatefulWidget {
  const VoxelAvatarBuilder({
    super.key,
    required this.layers,
    required this.onChanged,
    this.categoryLabels = const {
      AvatarLayerCategory.hair: 'Hair',
      AvatarLayerCategory.outfit: 'Outfit',
      AvatarLayerCategory.accessory: 'Accessory',
      AvatarLayerCategory.expression: 'Mood',
    },
    this.itemLabelResolver,
  });

  final AvatarLayers layers;
  final ValueChanged<AvatarLayers> onChanged;
  final Map<AvatarLayerCategory, String> categoryLabels;
  final String Function(String code)? itemLabelResolver;

  @override
  State<VoxelAvatarBuilder> createState() => _VoxelAvatarBuilderState();
}

class _VoxelAvatarBuilderState extends State<VoxelAvatarBuilder> {
  AvatarLayerCategory _category = AvatarLayerCategory.hair;

  @override
  Widget build(BuildContext context) {
    final items = AvatarLayerCatalog.itemsFor(_category);
    final selectedId = _selectedIdFor(_category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: AvatarLayerCategory.values.map((cat) {
              final active = cat == _category;
              return Padding(
                padding: const EdgeInsets.only(right: IeumSpace.s),
                child: PressableBlock(
                  onTap: () => setState(() => _category = cat),
                  feedbackType: FeedbackType.tab,
                  backgroundColor:
                      active ? IeumColors.indigoDeep : IeumColors.cream,
                  borderColor:
                      active ? IeumColors.indigoRight : IeumColors.sand,
                  borderRadius: IeumRadius.pill,
                  shadowDepth: active ? 2 : 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.s,
                  ),
                  child: Text(
                    widget.categoryLabels[cat] ?? cat.name,
                    style: TextStyle(
                      fontFamily: IeumTypography.uiFontFamily,
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w700,
                      color: active ? IeumColors.cream : IeumColors.indigoDeep,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: IeumSpace.m),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: IeumSpace.s,
            crossAxisSpacing: IeumSpace.s,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, idx) {
            final item = items[idx];
            final active = item.id == selectedId;
            final label =
                widget.itemLabelResolver?.call(item.code) ?? item.code;
            return PressableBlock(
              onTap: () => _selectItem(_category, item.id),
              feedbackType: FeedbackType.avatarPop,
              backgroundColor:
                  active ? IeumColors.indigoTint : IeumColors.paper,
              borderColor: active ? IeumColors.indigoDeep : IeumColors.sand,
              borderWidth: active ? 2 : 1.5,
              padding: const EdgeInsets.all(IeumSpace.s),
              semanticLabel: label,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: item.assetId == null
                        ? const Icon(
                            Icons.block,
                            color: IeumColors.indigoLeft,
                          )
                        : Image.asset(
                            AssetCatalog.resolve(item.assetId!),
                            fit: BoxFit.contain,
                          ),
                  ),
                  const SizedBox(height: IeumSpace.xs),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: IeumTypography.uiFontFamily,
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w600,
                      color: IeumColors.indigoDeep,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  String _selectedIdFor(AvatarLayerCategory category) {
    return switch (category) {
      AvatarLayerCategory.hair => widget.layers.hair,
      AvatarLayerCategory.outfit => widget.layers.outfit,
      AvatarLayerCategory.accessory => widget.layers.accessory,
      AvatarLayerCategory.expression => widget.layers.expression,
    };
  }

  void _selectItem(AvatarLayerCategory category, String itemId) {
    final next = switch (category) {
      AvatarLayerCategory.hair => widget.layers.copyWith(hair: itemId),
      AvatarLayerCategory.outfit => widget.layers.copyWith(outfit: itemId),
      AvatarLayerCategory.accessory =>
        widget.layers.copyWith(accessory: itemId),
      AvatarLayerCategory.expression =>
        widget.layers.copyWith(expression: itemId),
    };
    widget.onChanged(next);
  }
}
