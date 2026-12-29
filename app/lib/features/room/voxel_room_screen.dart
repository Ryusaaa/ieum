import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/ieum_sheet.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/room/voxel_3d_stage.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class VoxelRoomScreen extends ConsumerWidget {
  const VoxelRoomScreen({super.key});

  String _tileCoord(int idx) {
    final row = String.fromCharCode(65 + (idx ~/ VoxelRoomCatalog.gridSize));
    final col = (idx % VoxelRoomCatalog.gridSize) + 1;
    return '$row$col';
  }

  String _labelForAsset(String assetId) {
    return switch (assetId) {
      'world.learning_objects.learning_path_node' => 'Jalur Belajar',
      'world.learning_objects.vocab_book' => 'Buku Kosakata',
      'world.learning_objects.srs_flashcard' => 'Kartu SRS',
      'world.learning_objects.progress_trophy' => 'Trofi Progres',
      'world.topik_objects.topik_timer_target' => 'Target TOPIK',
      'world.hangul.hangul_tile_consonant' => 'Balok Hangul',
      'world.learning_objects.tutor_chat_bubble' => 'Balon Tutor',
      'world.topik_objects.topik_listening_object' => 'Audio TOPIK',
      'world.topik_objects.topik_reading_object' => 'Bacaan TOPIK',
      'world.topik_objects.topik_writing_object' => 'Tulis TOPIK',
      'ui.icon.flame' => 'Api Streak',
      'ui.icon.mic' => 'Mikrofon',
      'ui.icon.speaker' => 'Speaker',
      _ => assetId.split('.').last,
    };
  }

  Future<void> _openInventorySheet(
    BuildContext context,
    IeumThemeTokens tokens,
    VoxelRoomState room,
    VoxelRoomController roomCtrl,
    IeumL10n l10n,
    TextTheme textTheme,
  ) async {
    final categories = [
      (
        title: l10n.roomCategoryStudy,
        items: const [
          'world.learning_objects.learning_path_node',
          'world.learning_objects.vocab_book',
          'world.learning_objects.srs_flashcard',
          'world.hangul.hangul_tile_consonant',
          'world.learning_objects.tutor_chat_bubble',
        ],
      ),
      (
        title: l10n.roomCategoryTopik,
        items: const [
          'world.topik_objects.topik_timer_target',
          'world.topik_objects.topik_listening_object',
          'world.topik_objects.topik_reading_object',
          'world.topik_objects.topik_writing_object',
        ],
      ),
      (
        title: l10n.roomCategoryDecor,
        items: const [
          'world.learning_objects.progress_trophy',
          'ui.icon.flame',
          'ui.icon.mic',
          'ui.icon.speaker',
        ],
      ),
    ];

    await showIeumSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(IeumSpace.l),
        child: ListView(
          children: [
            Text(l10n.roomInventoryCta, style: textTheme.titleMedium),
            const SizedBox(height: IeumSpace.m),
            for (final category in categories) ...[
              Text(category.title, style: textTheme.titleSmall),
              const SizedBox(height: IeumSpace.s),
              Wrap(
                spacing: IeumSpace.s,
                runSpacing: IeumSpace.s,
                children: [
                  for (final assetId in category.items)
                    PressableBlock(
                      onTap: () {
                        roomCtrl.selectBrush(assetId);
                        Navigator.of(sheetContext).pop();
                      },
                      backgroundColor: room.selectedAssetId == assetId
                          ? tokens.badgeAccent
                          : tokens.surface,
                      borderColor: room.selectedAssetId == assetId
                          ? tokens.badgeAccentBorder
                          : tokens.border,
                      borderRadius: IeumRadius.s,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.mMinus,
                        vertical: IeumSpace.s,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedVoxelIcon(
                            assetId: assetId,
                            size: 28,
                            playing: false,
                          ),
                          const SizedBox(width: IeumSpace.xs),
                          Text(
                            _labelForAsset(assetId),
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: room.selectedAssetId == assetId
                                  ? tokens.onBadgeAccent
                                  : tokens.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: IeumSpace.m),
            ],
          ],
        ),
      ),
    );
  }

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
          Voxel3DStage(
            profile: profile,
            tiles: room.tiles,
          ),
          const SizedBox(height: IeumSpace.s),
          Text(l10n.voxelRoomHint, style: textTheme.bodySmall),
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
                    ? Center(
                        child: Text(
                          _tileCoord(idx),
                          style: textTheme.labelSmall?.copyWith(
                            color: tokens.textSecondary,
                          ),
                        ),
                      )
                    : Image.asset(
                        AssetCatalog.resolve(assetId),
                        fit: BoxFit.contain,
                      ),
              );
            },
          ),
          const SizedBox(height: IeumSpace.m),
          Row(
            children: [
              Expanded(
                child: VoxelButton(
                  label: room.selectedAssetId == null
                      ? l10n.roomInventoryCta
                      : _labelForAsset(room.selectedAssetId!),
                  variant: VoxelButtonVariant.primary,
                  onTap: () => _openInventorySheet(
                    context,
                    tokens,
                    room,
                    roomCtrl,
                    l10n,
                    textTheme,
                  ),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              PressableBlock(
                onTap: () => roomCtrl.selectBrush(null),
                backgroundColor: room.selectedAssetId == null
                    ? tokens.secondaryAction
                    : tokens.surface,
                borderColor: room.selectedAssetId == null
                    ? tokens.secondaryActionBorder
                    : tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.mMinus,
                ),
                child: Text(
                  l10n.clearTile,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: room.selectedAssetId == null
                        ? tokens.onSecondaryAction
                        : tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
