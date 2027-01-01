import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/voxel/voxel_avatar_view.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';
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
    this.skin = 'base_skin_2',
  });

  final String skin;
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
    final selectedId = selectedAvatarLayerId(widget.layers, _category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VoxelAvatarCategoryRow(
          selected: _category,
          categoryLabels: widget.categoryLabels,
          onSelect: (cat) => setState(() => _category = cat),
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
            return VoxelAvatarItemTile(
              item: item,
              active: item.id == selectedId,
              label: widget.itemLabelResolver?.call(item.code) ?? item.code,
              look: avatarLookForCategoryItem(
                layers: widget.layers,
                category: _category,
                itemId: item.id,
                skin: widget.skin,
              ),
              onTap: () => widget.onChanged(
                applyAvatarLayerSelection(widget.layers, _category, item.id),
              ),
            );
          },
        ),
      ],
    );
  }
}

class VoxelAvatarCategoryRow extends StatelessWidget {
  const VoxelAvatarCategoryRow({
    super.key,
    required this.selected,
    required this.categoryLabels,
    required this.onSelect,
  });

  final AvatarLayerCategory selected;
  final Map<AvatarLayerCategory, String> categoryLabels;
  final ValueChanged<AvatarLayerCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: AvatarLayerCategory.values.map((cat) {
          final active = cat == selected;
          return Padding(
            padding: const EdgeInsets.only(right: IeumSpace.s),
            child: PressableBlock(
              onTap: () => onSelect(cat),
              feedbackType: FeedbackType.tab,
              backgroundColor: active ? tokens.selectedFill : tokens.surface,
              borderColor: active ? tokens.selectedBorder : tokens.border,
              borderRadius: IeumRadius.pill,
              shadowDepth: active ? IeumElevation.subtle : IeumElevation.none,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.s,
              ),
              child: Text(
                categoryLabels[cat] ?? cat.name,
                style: TextStyle(
                  fontFamily: IeumTypography.uiFontFamily,
                  fontSize: IeumTypography.captionSize,
                  fontWeight: FontWeight.w700,
                  color: active ? tokens.onSelectedFill : tokens.textPrimary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class VoxelAvatarItemTile extends StatelessWidget {
  const VoxelAvatarItemTile({
    super.key,
    required this.item,
    required this.active,
    required this.label,
    required this.look,
    required this.onTap,
  });

  static const double _tileAvatarSize = 68;

  final AvatarLayerItem item;
  final bool active;
  final String label;
  final AvatarLook look;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return RepaintBoundary(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: Material(
          color: tokens.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(IeumRadius.m),
            side: BorderSide(
              color: active ? tokens.primaryAction : tokens.border,
              width: active ? IeumSpace.xxs : tokens.cardBorderWidth,
            ),
          ),
          child: InkWell(
            onTap: () {
              IeumFeedback.play(FeedbackType.avatarPop);
              onTap();
            },
            borderRadius: BorderRadius.circular(IeumRadius.m),
            child: Padding(
              padding: const EdgeInsets.all(IeumSpace.s),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: VoxelAvatarView(
                          look: look,
                          size: _tileAvatarSize,
                          animate: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: IeumSpace.xs),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: IeumTypography.uiFontFamily,
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildCosmeticSliverGrid({
  required AvatarLayerCategory category,
  required AvatarLayers layers,
  required String skin,
  required ValueChanged<AvatarLayers> onChanged,
  String Function(String code)? itemLabelResolver,
}) {
  final items = AvatarLayerCatalog.itemsFor(category);
  final selectedId = selectedAvatarLayerId(layers, category);
  return SliverGrid(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisSpacing: IeumSpace.s,
      crossAxisSpacing: IeumSpace.s,
      childAspectRatio: 0.92,
    ),
    delegate: SliverChildBuilderDelegate(
      (context, idx) {
        final item = items[idx];
        return VoxelAvatarItemTile(
          item: item,
          active: item.id == selectedId,
          label: itemLabelResolver?.call(item.code) ?? item.code,
          look: avatarLookForCategoryItem(
            layers: layers,
            category: category,
            itemId: item.id,
            skin: skin,
          ),
          onTap: () => onChanged(
            applyAvatarLayerSelection(layers, category, item.id),
          ),
        );
      },
      childCount: items.length,
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
    ),
  );
}

AvatarLook avatarLookForCategoryItem({
  required AvatarLayers layers,
  required AvatarLayerCategory category,
  required String itemId,
  required String skin,
}) {
  String pick(AvatarLayerCategory target, String current) =>
      category == target ? itemId : current;
  return AvatarLook(
    hair: pick(AvatarLayerCategory.hair, layers.hair),
    outfit: pick(AvatarLayerCategory.outfit, layers.outfit),
    accessory: pick(AvatarLayerCategory.accessory, layers.accessory),
    expression: pick(AvatarLayerCategory.expression, layers.expression),
    skin: skin,
  );
}

String selectedAvatarLayerId(
  AvatarLayers layers,
  AvatarLayerCategory category,
) {
  return switch (category) {
    AvatarLayerCategory.hair => layers.hair,
    AvatarLayerCategory.outfit => layers.outfit,
    AvatarLayerCategory.accessory => layers.accessory,
    AvatarLayerCategory.expression => layers.expression,
  };
}

AvatarLayers applyAvatarLayerSelection(
  AvatarLayers layers,
  AvatarLayerCategory category,
  String itemId,
) {
  return switch (category) {
    AvatarLayerCategory.hair => layers.copyWith(hair: itemId),
    AvatarLayerCategory.outfit => layers.copyWith(outfit: itemId),
    AvatarLayerCategory.accessory => layers.copyWith(accessory: itemId),
    AvatarLayerCategory.expression => layers.copyWith(expression: itemId),
  };
}
