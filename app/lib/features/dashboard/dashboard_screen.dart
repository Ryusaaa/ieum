import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/count_up.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/domain/readiness_calculator.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/rewards/celebration_dialog.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';

class DashboardLayout {
  DashboardLayout._();

  static const double avatarSize = 48;
  static const double hudIconSize = 24;
  static const double settingsIconSize = 20;
  static const double islandSize = 68;
  static const double islandStaggerOffset = 6;
  static const double chestSize = 36;
  static const double rowIconSize = 24;
  static const int dailyQuestExp = 30;
  static const Duration waveDuration = Duration(milliseconds: 1800);
}

class DashboardStage {
  const DashboardStage({
    required this.number,
    required this.title,
    required this.islandSpriteId,
    required this.badge,
    required this.pillColor,
    required this.pillText,
    required this.route,
  });

  final int number;
  final String title;
  final String islandSpriteId;
  final String badge;
  final Color pillColor;
  final Color pillText;
  final String route;

  String get shortTitle =>
      title.contains('•') ? title.split('•').last.trim() : title;
}

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  IeumCharacterState _headerState = IeumCharacterState.wave;
  int _selectedIslandIndex = 1;
  Timer? _waveTimer;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _waveTimer = Timer(DashboardLayout.waveDuration, () {
      if (mounted) {
        setState(() => _headerState = IeumCharacterState.idle);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) {
      return;
    }
    _precached = true;
    const warmIds = [
      'sprite.v04.world_island1_float',
      'sprite.v04.world_island2_float',
      'sprite.v04.world_island3_float',
      'sprite.v04.world_island4_float',
      'sprite.v04.ui_streak_flame_burn',
      'sprite.v04.ui_exp_star_twinkle',
      'sprite.v04.ui_chest_open',
      'ui.icon.settings',
      'ui.icon.menu_room',
    ];
    for (final id in warmIds) {
      precacheImage(AssetImage(AssetCatalog.resolve(id)), context);
    }
  }

  @override
  void dispose() {
    _waveTimer?.cancel();
    super.dispose();
  }

  List<DashboardStage> _stagesFor(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    int masteredPercent,
    int readiness,
  ) {
    return [
      DashboardStage(
        number: 1,
        title: l10n.stage1Title,
        islandSpriteId: 'sprite.v04.world_island1_float',
        badge: l10n.statusDone(100),
        pillColor: tokens.successFill,
        pillText: tokens.onSuccessFill,
        route: IeumRoutes.hangul,
      ),
      DashboardStage(
        number: 2,
        title: l10n.stage2Title,
        islandSpriteId: 'sprite.v04.world_island2_float',
        badge: l10n.statusProgress(masteredPercent),
        pillColor: tokens.badgeAccent,
        pillText: tokens.onBadgeAccent,
        route: IeumRoutes.flashcards,
      ),
      DashboardStage(
        number: 3,
        title: l10n.stage3Title,
        islandSpriteId: 'sprite.v04.world_island3_float',
        badge: l10n.statusAvailable,
        pillColor: tokens.surfaceMuted,
        pillText: tokens.textPrimary,
        route: IeumRoutes.grammar,
      ),
      DashboardStage(
        number: 4,
        title: l10n.stage4Title,
        islandSpriteId: 'sprite.v04.world_island4_float',
        badge: readiness > 0
            ? l10n.statusProgress(readiness)
            : l10n.statusAvailable,
        pillColor: tokens.surfaceMuted,
        pillText: tokens.textPrimary,
        route: IeumRoutes.topik,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final srsSummary = ref.watch(
      srsProvider.select(
        (d) => (
          total: d.cards.length,
          mastered: d.cards.where((c) => c.state.repetitions >= 2).length,
        ),
      ),
    );
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final masteredPercent = srsSummary.total == 0
        ? 0
        : (srsSummary.mastered * 100) ~/ srsSummary.total;
    final readiness = ReadinessCalculator.computePercent(
      masteredCards: srsSummary.mastered,
      totalCards: srsSummary.total,
      avgTopikScore: 0,
    );
    final stages = _stagesFor(tokens, l10n, masteredPercent, readiness);
    final activeStage =
        stages[_selectedIslandIndex.clamp(0, stages.length - 1)];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            StaggerIn(
              index: 0,
              child: _buildTopRow(tokens, profile, l10n),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.m,
                      vertical: IeumSpace.s,
                    ),
                    sliver: SliverList.list(
                      children: [
                        VoxelButton(
                          key: const ValueKey('dashboard_today_session_cta'),
                          label: l10n.todaySessionTitle,
                          variant: VoxelButtonVariant.primary,
                          expand: true,
                          onTap: () => context.push(IeumRoutes.todaySession),
                        ),
                        const SizedBox(height: IeumSpace.s),
                        StaggerIn(
                          index: 1,
                          child: _buildIslandMap(tokens, stages),
                        ),
                        const SizedBox(height: IeumSpace.s),
                        StaggerIn(
                          index: 2,
                          child: _buildDailyQuestRow(tokens, profile, l10n),
                        ),
                        const SizedBox(height: IeumSpace.s),
                        _buildLinkRow(
                          tokens: tokens,
                          iconAssetId: 'sprite.v04.ui_book_flip',
                          label: l10n.contentLibraryTitle,
                          onTap: () => context.push(IeumRoutes.contentLibrary),
                        ),
                        const SizedBox(height: IeumSpace.s),
                        Row(
                          children: [
                            Expanded(
                              child: _buildLinkRow(
                                tokens: tokens,
                                iconAssetId: 'sprite.v04.ui_trophy_shine',
                                label: '$readiness% TOPIK',
                                semanticLabel: l10n.statsTitle,
                                onTap: () => context.push(IeumRoutes.stats),
                              ),
                            ),
                            const SizedBox(width: IeumSpace.s),
                            Expanded(
                              child: _buildLinkRow(
                                tokens: tokens,
                                iconAssetId: 'ui.icon.menu_room',
                                label: l10n.voxelRoomTitle,
                                onTap: () => context.push(IeumRoutes.voxelRoom),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: IeumSpace.m),
                        VoxelButton(
                          label:
                              '${l10n.continueLearningCta}: ${activeStage.shortTitle}',
                          variant: VoxelButtonVariant.primary,
                          expand: true,
                          onTap: () => context.push(activeStage.route),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 0, l10n: l10n),
    );
  }

  Widget _buildTopRow(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.m,
        IeumSpace.m,
        0,
      ),
      child: Row(
        children: [
          VoxelAvatar(
            config: profile.avatarConfig,
            size: DashboardLayout.avatarSize,
            state: _headerState,
            useAnimatedSprite: true,
            semanticLabel: l10n.navProfile,
            onTap: () => context.go(IeumRoutes.profile),
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.greeting(profile.displayName),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: IeumTypography.displayFontFamily,
                    fontSize: IeumTypography.headingSize,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  l10n.targetAndLevel(
                    profile.targetTopikLevel,
                    profile.stats.level,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const AnimatedVoxelIcon(
            assetId: 'sprite.v04.ui_streak_flame_burn',
            size: DashboardLayout.hudIconSize,
          ),
          CountUp(
            value: profile.stats.streakDays,
            playTick: false,
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: IeumSpace.xs),
          const AnimatedVoxelIcon(
            assetId: 'sprite.v04.ui_exp_star_twinkle',
            size: DashboardLayout.hudIconSize,
          ),
          CountUp(
            value: profile.stats.exp,
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: IeumSpace.s),
          _buildSettingsButton(tokens, l10n),
        ],
      ),
    );
  }

  Widget _buildSettingsButton(IeumThemeTokens tokens, IeumL10n l10n) {
    return PressableBlock(
      onTap: () => context.push(IeumRoutes.settings),
      backgroundColor: tokens.surface,
      borderColor: tokens.border,
      shadowColor: tokens.border,
      borderRadius: IeumRadius.s,
      shadowDepth: IeumElevation.subtle,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.xsPlus,
        vertical: IeumSpace.xs,
      ),
      semanticLabel: l10n.settingsTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            AssetCatalog.resolve('ui.icon.settings'),
            width: DashboardLayout.settingsIconSize,
            height: DashboardLayout.settingsIconSize,
          ),
          ExcludeSemantics(
            child: Text(
              l10n.settingsShortLabel,
              maxLines: 1,
              style: TextStyle(
                fontSize: IeumTypography.microSize,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIslandMap(IeumThemeTokens tokens, List<DashboardStage> stages) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final islandSize =
            ((constraints.maxWidth / 2) - IeumSpace.m).clamp(112.0, 168.0);
        return Container(
          key: const ValueKey('dashboard_island_map'),
          padding: const EdgeInsets.all(IeumSpace.xsPlus),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(IeumRadius.m),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            children: [
              for (var row = 0; row < stages.length ~/ 2; row++)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var col = 0; col < 2; col++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: col == 1 ? IeumSpace.m : 0,
                            bottom: IeumSpace.s,
                          ),
                          child: _buildIsland(
                            tokens,
                            stages,
                            row * 2 + col,
                            islandSize,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIsland(
    IeumThemeTokens tokens,
    List<DashboardStage> stages,
    int index,
    double islandSize,
  ) {
    final stage = stages[index];
    final selected = index == _selectedIslandIndex;
    return Semantics(
      button: true,
      selected: selected,
      label: stage.title,
      child: GestureDetector(
        key: ValueKey('dashboard_island_${stage.number}'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          IeumFeedback.play(FeedbackType.open);
          setState(() => _selectedIslandIndex = index);
          context.push(stage.route);
        },
        child: Column(
          children: [
            AnimatedVoxelIcon(
              assetId: stage.islandSpriteId,
              size: islandSize,
              playing: selected,
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.s,
                vertical: IeumSpace.xs,
              ),
              decoration: BoxDecoration(
                color: stage.pillColor,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: selected ? Border.all(color: tokens.textPrimary) : null,
              ),
              child: Text(
                stage.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: IeumTypography.captionSize,
                  fontWeight: FontWeight.w700,
                  color: stage.pillText,
                ),
              ),
            ),
            const SizedBox(height: IeumSpace.xxs),
            Text(
              stage.badge,
              style: TextStyle(
                fontSize: IeumTypography.labelSize,
                color: tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyQuestRow(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
  ) {
    final questState = ref.watch(dailyQuestProvider);
    final textTheme = Theme.of(context).textTheme;
    final done = questState.quests.where((q) => q.progress >= q.target).length;
    final total = questState.quests.length;
    final claimable = questState.allCompleted && !questState.rewardClaimed;
    return Container(
      key: const ValueKey('dashboard_daily_quest'),
      padding: const EdgeInsets.all(IeumSpace.mMinus),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          AnimatedVoxelIcon(
            assetId: 'sprite.v04.ui_chest_open',
            size: DashboardLayout.chestSize,
            playing: claimable,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.dailyQuestTitle} $done/$total',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: IeumSpace.xsPlus),
                BlockProgress(
                  value: total == 0 ? 0 : done / total,
                  totalBlocks: total == 0 ? 1 : total,
                  height: IeumSpace.sPlus,
                ),
              ],
            ),
          ),
          const SizedBox(width: IeumSpace.s),
          if (claimable)
            VoxelButton(
              label: l10n.claimChestCta,
              variant: VoxelButtonVariant.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.mMinus,
                vertical: IeumSpace.xsPlus,
              ),
              onTap: () => _claimChest(profile, l10n),
            )
          else if (questState.rewardClaimed)
            Text(
              l10n.questClaimedLabel,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.successText,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.s,
                vertical: IeumSpace.xs,
              ),
              decoration: BoxDecoration(
                color: tokens.successFill,
                borderRadius: BorderRadius.circular(IeumRadius.s),
              ),
              child: Text(
                '+${DashboardLayout.dailyQuestExp} EXP',
                style: TextStyle(
                  fontSize: IeumTypography.captionSize,
                  fontWeight: FontWeight.w700,
                  color: tokens.onSuccessFill,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _claimChest(UserProfile profile, IeumL10n l10n) {
    final dateKey = ref.read(dailyQuestProvider).dateKey;
    ref.read(dailyQuestProvider.notifier).claimReward();
    showCelebrationMoment(
      context: context,
      kind: CelebrationKind.rewardChest,
      profile: profile,
      l10n: l10n,
      onChestOpened: () => ref.read(profileProvider.notifier).addExp(
            ExpPolicy.expFor(ExpAwardEvent.dailyQuestClaim),
            itemKey: 'daily_quest:$dateKey',
          ),
    );
  }

  Widget _buildLinkRow({
    required IeumThemeTokens tokens,
    required String iconAssetId,
    required String label,
    required VoidCallback onTap,
    String? semanticLabel,
  }) {
    return PressableBlock(
      onTap: onTap,
      feedbackType: FeedbackType.open,
      backgroundColor: tokens.surface,
      borderColor: tokens.border,
      borderRadius: IeumRadius.m,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.mMinus,
        vertical: IeumSpace.sPlus,
      ),
      semanticLabel: semanticLabel,
      child: Row(
        children: [
          AnimatedVoxelIcon(
            assetId: iconAssetId,
            size: DashboardLayout.rowIconSize,
            playing: false,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
          ),
          Icon(Icons.chevron_right, color: tokens.textSecondary),
        ],
      ),
    );
  }
}
