import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/ieum_top_bar.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/state/session_controller.dart';

class VoxelRoomLayout {
  VoxelRoomLayout._();

  static const double roomCardHeight = 360;
  static const double roomImageSize = 330;
  static const double itemTileHeight = 84;
  static const double itemIconSize = 36;
  static const double floorTileIconSize = 30;
  static const int itemColumns = 4;
  static const double minZoom = 0.8;
  static const double maxZoom = 3;
}

class VoxelRoomScreen extends ConsumerStatefulWidget {
  const VoxelRoomScreen({super.key});

  @override
  ConsumerState<VoxelRoomScreen> createState() => _VoxelRoomScreenState();
}

class _VoxelRoomScreenState extends ConsumerState<VoxelRoomScreen> {
  final TransformationController _camera = TransformationController();
  String _category = VoxelRoomCatalog.categories.first;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _resetCamera() {
    IeumFeedback.play(FeedbackType.tap);
    _camera.value = Matrix4.identity();
  }

  void _selectCategory(String category) {
    IeumFeedback.play(FeedbackType.tap);
    setState(() => _category = category);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final room = ref.watch(voxelRoomProvider);
    final roomCtrl = ref.read(voxelRoomProvider.notifier);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IeumTopBar(
              title: l10n.voxelRoomTitle,
              trailing: _ResetCameraButton(onTap: _resetCamera),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(IeumSpace.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _RoomStage(camera: _camera, tiles: room.tiles),
                    const SizedBox(height: IeumSpace.mMinus),
                    Text(
                      l10n.voxelRoomHint,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: IeumSpace.mMinus),
                    _FloorGrid(
                      tiles: room.tiles,
                      onTapTile: roomCtrl.tapTile,
                    ),
                    const SizedBox(height: IeumSpace.mMinus),
                    _CategoryTabs(
                      selected: _category,
                      onSelect: _selectCategory,
                    ),
                    const SizedBox(height: IeumSpace.s),
                    _ItemGrid(
                      items: VoxelRoomCatalog.itemsForCategory(_category),
                      selectedAssetId: room.selectedAssetId,
                      onSelect: roomCtrl.selectBrush,
                    ),
                    const SizedBox(height: IeumSpace.s),
                    _ClearBrushButton(
                      label: l10n.clearTile,
                      active: room.selectedAssetId == null,
                      onTap: () => roomCtrl.selectBrush(null),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResetCameraButton extends StatelessWidget {
  const _ResetCameraButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return PressableBlock(
      key: const ValueKey('room_reset_camera'),
      onTap: onTap,
      backgroundColor: tokens.surface,
      borderColor: tokens.border,
      borderRadius: IeumRadius.s,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.mMinus,
        vertical: IeumSpace.mMinus,
      ),
      child: Text(
        'Reset kamera',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
        ),
      ),
    );
  }
}

class _RoomStage extends StatelessWidget {
  const _RoomStage({required this.camera, required this.tiles});

  final TransformationController camera;
  final Map<int, String> tiles;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return Container(
      key: const ValueKey('room_stage'),
      height: VoxelRoomLayout.roomCardHeight,
      padding: const EdgeInsets.all(IeumSpace.xs),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border.all(color: tokens.border),
        borderRadius: BorderRadius.circular(IeumRadius.m),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(IeumRadius.s),
        child: InteractiveViewer(
          transformationController: camera,
          minScale: VoxelRoomLayout.minZoom,
          maxScale: VoxelRoomLayout.maxZoom,
          child: Center(
            child: SizedBox.square(
              dimension: VoxelRoomLayout.roomImageSize,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      AssetCatalog.resolve('sprite.v04.world_voxel_room'),
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      semanticLabel:
                          'Kamar belajar voxel dengan meja, rak buku, jendela Seoul, dan avatar',
                    ),
                  ),
                  Positioned(
                    left: IeumSpace.s,
                    right: IeumSpace.s,
                    bottom: IeumSpace.s,
                    child: _PlacedItemsStrip(tiles: tiles),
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

class _PlacedItemsStrip extends StatelessWidget {
  const _PlacedItemsStrip({required this.tiles});

  final Map<int, String> tiles;

  @override
  Widget build(BuildContext context) {
    final placed = tiles.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: IeumSpace.xs,
      runSpacing: IeumSpace.xs,
      children: [
        for (final entry in placed)
          AnimatedVoxelIcon(
            key: ValueKey('room_placed_${entry.key}'),
            assetId: entry.value,
            size: VoxelRoomLayout.floorTileIconSize,
          ),
      ],
    );
  }
}

class _FloorGrid extends StatelessWidget {
  const _FloorGrid({required this.tiles, required this.onTapTile});

  final Map<int, String> tiles;
  final ValueChanged<int> onTapTile;

  String _tileCoord(int idx) {
    final row = String.fromCharCode(65 + (idx ~/ VoxelRoomCatalog.gridSize));
    final col = (idx % VoxelRoomCatalog.gridSize) + 1;
    return '$row$col';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    const totalCells = VoxelRoomCatalog.gridSize * VoxelRoomCatalog.gridSize;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: VoxelRoomCatalog.gridSize,
        mainAxisSpacing: IeumSpace.xsPlus,
        crossAxisSpacing: IeumSpace.xsPlus,
        childAspectRatio: 1.6,
      ),
      itemBuilder: (_, idx) {
        final assetId = tiles[idx];
        return PressableBlock(
          key: ValueKey('room_tile_$idx'),
          onTap: () => onTapTile(idx),
          feedbackType: FeedbackType.blockPlace,
          backgroundColor:
              assetId == null ? tokens.surface : tokens.surfaceMuted,
          borderColor: tokens.border,
          borderRadius: IeumRadius.s,
          padding: const EdgeInsets.all(IeumSpace.xxs),
          child: Center(
            child: assetId == null
                ? Text(
                    _tileCoord(idx),
                    style: textTheme.labelSmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  )
                : AnimatedVoxelIcon(
                    assetId: assetId,
                    size: VoxelRoomLayout.floorTileIconSize,
                    playing: false,
                  ),
          ),
        );
      },
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({required this.selected, required this.onSelect});

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return Row(
      children: [
        for (final category in VoxelRoomCatalog.categories) ...[
          if (category != VoxelRoomCatalog.categories.first)
            const SizedBox(width: IeumSpace.s),
          Expanded(
            child: PressableBlock(
              key: ValueKey('room_category_$category'),
              onTap: () => onSelect(category),
              backgroundColor: category == selected
                  ? tokens.bannerBackground
                  : tokens.surface,
              borderColor: category == selected
                  ? tokens.bannerBackground
                  : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.mMinus),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: category == selected
                        ? tokens.onBannerPrimary
                        : tokens.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ItemGrid extends StatelessWidget {
  const _ItemGrid({
    required this.items,
    required this.selectedAssetId,
    required this.onSelect,
  });

  final List<VoxelRoomItem> items;
  final String? selectedAssetId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: VoxelRoomLayout.itemColumns,
        mainAxisSpacing: IeumSpace.s,
        crossAxisSpacing: IeumSpace.s,
        mainAxisExtent: VoxelRoomLayout.itemTileHeight,
      ),
      itemBuilder: (_, idx) {
        final item = items[idx];
        final selected = item.assetId == selectedAssetId;
        return PressableBlock(
          key: ValueKey('room_item_${item.label}'),
          onTap: () => onSelect(item.assetId),
          backgroundColor: selected ? tokens.badgeAccent : tokens.surface,
          borderColor: selected ? tokens.badgeAccentBorder : tokens.border,
          borderRadius: IeumRadius.s,
          padding: const EdgeInsets.all(IeumSpace.xs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedVoxelIcon(
                assetId: item.assetId,
                size: VoxelRoomLayout.itemIconSize,
                playing: selected,
              ),
              const SizedBox(height: IeumSpace.xxs),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? tokens.onBadgeAccent : tokens.textPrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ClearBrushButton extends StatelessWidget {
  const _ClearBrushButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return PressableBlock(
      key: const ValueKey('room_clear_brush'),
      onTap: onTap,
      backgroundColor: active ? tokens.secondaryAction : tokens.surface,
      borderColor: active ? tokens.secondaryActionBorder : tokens.border,
      borderRadius: IeumRadius.s,
      padding: const EdgeInsets.symmetric(vertical: IeumSpace.mMinus),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: active ? tokens.onSecondaryAction : tokens.textPrimary,
          ),
        ),
      ),
    );
  }
}
