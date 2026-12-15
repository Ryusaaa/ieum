import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class VoxelRoomScreen extends ConsumerWidget {
  const VoxelRoomScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              color: IeumColors.gold.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(IeumRadius.m),
              border: Border.all(color: IeumColors.goldDark, width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.view_in_ar_rounded,
                  color: IeumColors.indigoDeep,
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
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: IeumColors.indigoDeep,
                          borderRadius: BorderRadius.circular(IeumRadius.pill),
                        ),
                        child: Text(
                          l10n.voxelRoomDevBadge,
                          style: textTheme.labelSmall?.copyWith(
                            color: IeumColors.gold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xs),
                      Text(
                        l10n.voxelRoomDevTitle,
                        style: textTheme.titleSmall?.copyWith(
                          color: IeumColors.indigoDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.voxelRoomDevBody,
                        style: textTheme.bodySmall?.copyWith(
                          color: IeumColors.indigoDeep,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          PressableBlock(
            backgroundColor: IeumColors.indigoDeep,
            borderColor: IeumColors.indigoRight,
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Row(
              children: [
                VoxelAvatar(
                  config: profile.avatarConfig,
                  size: 64,
                  state: IeumCharacterState.idle,
                ),
                const SizedBox(width: IeumSpace.m),
                Expanded(
                  child: Text(
                    l10n.voxelRoomHint,
                    style:
                        textTheme.bodySmall?.copyWith(color: IeumColors.cream),
                  ),
                ),
              ],
            ),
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
                backgroundColor: IeumColors.paper,
                borderColor: IeumColors.sand,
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
                        ? IeumColors.terracotta
                        : IeumColors.paper,
                    borderColor: IeumColors.sand,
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
                            ? IeumColors.paper
                            : IeumColors.indigoDeep,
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
                          ? IeumColors.gold
                          : IeumColors.paper,
                      borderColor: IeumColors.sand,
                      borderRadius: IeumRadius.s,
                      padding: const EdgeInsets.all(IeumSpace.s),
                      child: Image.asset(
                        AssetCatalog.resolve(assetId),
                        width: 36,
                        height: 36,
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
