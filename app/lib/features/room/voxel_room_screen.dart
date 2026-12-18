import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/room/voxel_3d_stage.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class VoxelRoomScreen extends ConsumerWidget {
  const VoxelRoomScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final room = ref.watch(voxelRoomProvider);
    final roomCtrl = ref.read(voxelRoomProvider.notifier);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    const totalCells = VoxelRoomCatalog.gridSize * VoxelRoomCatalog.gridSize;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.voxelRoomTitle),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () {
            IeumFeedback.play(FeedbackType.tap);
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(IeumRoutes.home);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(IeumSpace.m),
        children: [
          Container(
            padding: const EdgeInsets.all(IeumSpace.m),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(IeumRadius.m),
              border: Border.all(
                color: tokens.border,
                width: tokens.cardBorderWidth,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.view_in_ar_rounded,
                  color: tokens.textPrimary,
                  size: 28,
                ),
                const SizedBox(width: IeumSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: IeumSpace.s,
                          vertical: IeumSpace.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.bannerBackground,
                          borderRadius: BorderRadius.circular(IeumRadius.pill),
                        ),
                        child: Text(
                          l10n.voxelRoomDevBadge,
                          style: textTheme.labelSmall?.copyWith(
                            color: tokens.onBannerAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xs),
                      Text(
                        l10n.voxelRoomDevTitle,
                        style: textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xxs),
                      Text(
                        l10n.voxelRoomDevBody,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          Voxel3DStage(
            profile: profile,
            tiles: room.tiles,
          ),
          const SizedBox(height: IeumSpace.m),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: VoxelRoomCatalog.gridSize,
              mainAxisSpacing: IeumSpace.s,
              crossAxisSpacing: IeumSpace.s,
            ),
            itemBuilder: (_, idx) {
              final assetId = room.tiles[idx];
              return PressableBlock(
                key: ValueKey('room_tile_$idx'),
                onTap: () => roomCtrl.tapTile(idx),
                feedbackType: FeedbackType.blockPlace,
                backgroundColor: tokens.surface,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.all(IeumSpace.xs),
                child: assetId == null
                    ? const SizedBox.shrink()
                    : Image.asset(
                        AssetCatalog.resolve(assetId),
                        fit: BoxFit.contain,
                      ),
              );
            },
          ),
          const SizedBox(height: IeumSpace.m),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: IeumSpace.s),
                  child: PressableBlock(
                    onTap: () => roomCtrl.selectBrush(null),
                    backgroundColor: room.selectedAssetId == null
                        ? tokens.primaryAction
                        : tokens.surface,
                    borderColor: room.selectedAssetId == null
                        ? tokens.primaryActionBorder
                        : tokens.border,
                    borderRadius: IeumRadius.s,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.m,
                      vertical: IeumSpace.s,
                    ),
                    child: Text(
                      l10n.clearTile,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: room.selectedAssetId == null
                            ? tokens.onPrimaryAction
                            : tokens.textPrimary,
                      ),
                    ),
                  ),
                ),
                for (final assetId in VoxelRoomCatalog.placeableAssetIds)
                  Padding(
                    padding: const EdgeInsets.only(right: IeumSpace.s),
                    child: PressableBlock(
                      onTap: () => roomCtrl.selectBrush(assetId),
                      backgroundColor: room.selectedAssetId == assetId
                          ? tokens.badgeAccent
                          : tokens.surface,
                      borderColor: room.selectedAssetId == assetId
                          ? tokens.badgeAccentBorder
                          : tokens.border,
                      borderRadius: IeumRadius.s,
                      padding: const EdgeInsets.all(IeumSpace.s),
                      child: AnimatedVoxelIcon(
                        assetId: assetId,
                        size: 36,
                        playing: false,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
