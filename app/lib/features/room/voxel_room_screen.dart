import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_top_bar.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/dashboard/learning_path_controller.dart';
import 'package:ieum_app/features/room/voxel_room_controller.dart';
import 'package:ieum_app/features/voxel/voxel_avatar_view.dart';
import 'package:ieum_app/features/voxel/voxel_room_view.dart';
import 'package:ieum_app/state/session_controller.dart';

class VoxelRoomLayout {
  VoxelRoomLayout._();

  static const double itemTileHeight = 84;
  static const double itemIconSize = 36;
  static const int itemColumns = 4;
  static const double stageMaxSize = 360;
}

class VoxelRoomScreen extends ConsumerStatefulWidget {
  const VoxelRoomScreen({super.key});

  @override
  ConsumerState<VoxelRoomScreen> createState() => _VoxelRoomScreenState();
}

enum _RoomMode { arrange, inventory, missions }

class _VoxelRoomScreenState extends ConsumerState<VoxelRoomScreen> {
  String _category = VoxelRoomCatalog.categories.first;
  _RoomMode _mode = _RoomMode.arrange;

  void _selectCategory(String category) {
    IeumFeedback.play(FeedbackType.tap);
    setState(() => _category = category);
  }

  @override
  Widget build(BuildContext context) {
    final preferredLanguage = ref.watch(
      profileProvider.select((p) => p.preferredLanguage),
    );
    final avatarConfig = ref.watch(
      profileProvider.select((p) => p.avatarConfig),
    );
    final room = ref.watch(voxelRoomProvider);
    final roomCtrl = ref.read(voxelRoomProvider.notifier);
    final pathState = ref.watch(learningPathProvider);
    final l10n = IeumL10n.of(preferredLanguage);
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final items = VoxelRoomCatalog.itemsForCategory(_category);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IeumTopBar(title: l10n.voxelRoomTitle),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      IeumSpace.m,
                      IeumSpace.m,
                      IeumSpace.m,
                      IeumSpace.s,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            key: const ValueKey('room_stage'),
                            padding: const EdgeInsets.all(IeumSpace.xs),
                            decoration: BoxDecoration(
                              color: tokens.surface,
                              border: Border.all(color: tokens.border),
                              borderRadius: BorderRadius.circular(IeumRadius.m),
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: VoxelRoomLayout.stageMaxSize,
                                ),
                                child: VoxelRoomView(
                                  items: room.tiles,
                                  look: avatarLookFrom(avatarConfig),
                                  semanticLabel: l10n.voxelRoomTitle,
                                  onTapSlot: (slot) {
                                    IeumFeedback.play(FeedbackType.blockPlace);
                                    roomCtrl.tapTile(slot);
                                  },
                                  onMove: roomCtrl.moveItem,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: IeumSpace.mMinus),
                          Text(
                            l10n.voxelRoomHint,
                            style: textTheme.bodySmall?.copyWith(
                              color: tokens.textSecondary,
                            ),
                          ),
                          const SizedBox(height: IeumSpace.mMinus),
                          _RoomModeTabs(
                            selected: _mode,
                            l10n: l10n,
                            onSelect: (mode) => setState(() => _mode = mode),
                          ),
                          if (_mode == _RoomMode.arrange) ...[
                            const SizedBox(height: IeumSpace.mMinus),
                            _CategoryTabs(
                              selected: _category,
                              onSelect: _selectCategory,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (_mode == _RoomMode.arrange) ...[
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                      ),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: VoxelRoomLayout.itemColumns,
                          mainAxisSpacing: IeumSpace.s,
                          crossAxisSpacing: IeumSpace.s,
                          mainAxisExtent: VoxelRoomLayout.itemTileHeight,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, idx) {
                            final item = items[idx];
                            final selected =
                                item.assetId == room.selectedAssetId;
                            return PressableBlock(
                              key: ValueKey('room_item_${item.label}'),
                              onTap: () => roomCtrl.selectBrush(item.assetId),
                              backgroundColor: selected
                                  ? tokens.badgeAccent
                                  : tokens.surface,
                              borderColor: selected
                                  ? tokens.badgeAccentBorder
                                  : tokens.border,
                              borderRadius: IeumRadius.s,
                              padding: const EdgeInsets.all(IeumSpace.xs),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  VoxelItemIcon(
                                    itemId: item.assetId,
                                    size: VoxelRoomLayout.itemIconSize,
                                  ),
                                  const SizedBox(height: IeumSpace.xxs),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? tokens.onBadgeAccent
                                          : tokens.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          childCount: items.length,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        IeumSpace.m,
                        IeumSpace.s,
                        IeumSpace.m,
                        IeumSpace.m,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _ClearBrushButton(
                          label: l10n.clearTile,
                          active: room.selectedAssetId == null,
                          onTap: () => roomCtrl.selectBrush(null),
                        ),
                      ),
                    ),
                  ] else if (_mode == _RoomMode.inventory)
                    SliverPadding(
                      padding: const EdgeInsets.all(IeumSpace.m),
                      sliver: SliverList.separated(
                        itemCount: VoxelRoomCatalog.items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: IeumSpace.s),
                        itemBuilder: (_, idx) {
                          final item = VoxelRoomCatalog.items[idx];
                          final unlocked = pathState.unlockedFurnitureIds
                              .contains(item.assetId);
                          final req = VoxelRoomCatalog.unlockRequirementFor(
                            item.assetId,
                          );
                          return PressableBlock(
                            padding: const EdgeInsets.all(IeumSpace.sPlus),
                            child: Row(
                              children: [
                                VoxelItemIcon(
                                  itemId: item.assetId,
                                  size: VoxelRoomLayout.itemIconSize,
                                  playing: false,
                                ),
                                const SizedBox(width: IeumSpace.m),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.label,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        unlocked
                                            ? l10n.roomUnlockedLabel
                                            : '${l10n.roomLockedLabel} ($req)',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: unlocked
                                              ? tokens.successText
                                              : tokens.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(IeumSpace.m),
                      sliver: SliverList.separated(
                        itemCount: pathState.nodes.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: IeumSpace.s),
                        itemBuilder: (_, idx) {
                          final node = pathState.nodes[idx];
                          return PressableBlock(
                            padding: const EdgeInsets.all(IeumSpace.sPlus),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${node.id.name.toUpperCase()} → ${node.rewardFurnitureId}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${node.progressPercent}%',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: tokens.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  node.isMastered
                                      ? l10n.roomUnlockedLabel
                                      : l10n.roomLockedLabel,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: node.isMastered
                                        ? tokens.successText
                                        : tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomModeTabs extends StatelessWidget {
  const _RoomModeTabs({
    required this.selected,
    required this.l10n,
    required this.onSelect,
  });

  final _RoomMode selected;
  final IeumL10n l10n;
  final ValueChanged<_RoomMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final modes = [
      (_RoomMode.arrange, l10n.roomModeArrange),
      (_RoomMode.inventory, l10n.roomModeInventory),
      (_RoomMode.missions, l10n.roomModeMissions),
    ];
    return Row(
      children: [
        for (var i = 0; i < modes.length; i++) ...[
          if (i > 0) const SizedBox(width: IeumSpace.s),
          Expanded(
            child: PressableBlock(
              key: ValueKey('room_mode_${modes[i].$1.name}'),
              onTap: () => onSelect(modes[i].$1),
              backgroundColor:
                  selected == modes[i].$1 ? tokens.badgeAccent : tokens.surface,
              borderColor: selected == modes[i].$1
                  ? tokens.badgeAccentBorder
                  : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
              child: Center(
                child: Text(
                  modes[i].$2,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected == modes[i].$1
                        ? tokens.onBadgeAccent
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
              backgroundColor:
                  category == selected ? tokens.selectedFill : tokens.surface,
              borderColor:
                  category == selected ? tokens.selectedBorder : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.mMinus),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: category == selected
                        ? tokens.onSelectedFill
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
