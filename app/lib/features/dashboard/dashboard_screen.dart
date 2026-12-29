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
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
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

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  IeumCharacterState _headerState = IeumCharacterState.wave;
  int _selectedIslandIndex = 0;
  Timer? _waveTimer;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _waveTimer = Timer(const Duration(milliseconds: 1800), () {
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

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final deck = ref.watch(srsProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final mastered = deck.cards.where((c) => c.state.repetitions >= 2).length;
    final readiness = ReadinessCalculator.computePercent(
      masteredCards: mastered,
      totalCards: deck.cards.length,
      avgTopikScore: 0,
    );

    final stages = [
      (
        title: l10n.stage1Title,
        subtitle: l10n.stage1Sub,
        islandSpriteId: 'sprite.v04.world_island1_float',
        progress: 1.0,
        badge: l10n.statusDone(100),
        badgeColor: tokens.successFill,
        badgeBorder: tokens.successBorder,
        badgeText: tokens.onSuccessFill,
        barColor: IeumColors.moss,
        route: IeumRoutes.hangul,
      ),
      (
        title: l10n.stage2Title,
        subtitle: l10n.stage2Sub,
        islandSpriteId: 'sprite.v04.world_island2_float',
        progress: deck.cards.isEmpty
            ? 0.0
            : (mastered / deck.cards.length).clamp(0.15, 1.0),
        badge: l10n.statusProgress(
          deck.cards.isEmpty ? 0 : ((mastered * 100) ~/ deck.cards.length),
        ),
        badgeColor: tokens.primaryAction,
        badgeBorder: tokens.primaryActionBorder,
        badgeText: tokens.onPrimaryAction,
        barColor: IeumColors.clay,
        route: IeumRoutes.flashcards,
      ),
      (
        title: l10n.stage3Title,
        subtitle: l10n.stage3Sub,
        islandSpriteId: 'sprite.v04.world_island3_float',
        progress: 0.4,
        badge: l10n.statusAvailable,
        badgeColor: tokens.surfaceMuted,
        badgeBorder: tokens.border,
        badgeText: tokens.textPrimary,
        barColor: tokens.textPrimary,
        route: IeumRoutes.grammar,
      ),
      (
        title: l10n.stage4Title,
        subtitle: l10n.stage4Sub,
        islandSpriteId: 'sprite.v04.world_island4_float',
        progress: (readiness / 100).clamp(0.0, 1.0),
        badge: l10n.statusAvailable,
        badgeColor: tokens.surfaceMuted,
        badgeBorder: tokens.border,
        badgeText: tokens.textPrimary,
        barColor: tokens.textPrimary,
        route: IeumRoutes.topik,
      ),
    ];

    final activeStage =
        stages[_selectedIslandIndex.clamp(0, stages.length - 1)];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggerIn(
                index: 0,
                child: _buildHudHeader(tokens, profile, l10n, textTheme),
              ),
              const SizedBox(height: IeumSpace.m),
              StaggerIn(
                index: 1,
                child: _buildActiveIslandHero(
                  tokens: tokens,
                  stage: activeStage,
                  textTheme: textTheme,
                ),
              ),
              const SizedBox(height: IeumSpace.s),
              _buildIslandSelectorRow(tokens, stages, textTheme),
              const SizedBox(height: IeumSpace.m),
              _buildQuickAccessRow(tokens, readiness, l10n, textTheme),
              const SizedBox(height: IeumSpace.m),
              _buildDailyQuestsCard(tokens, profile, l10n, textTheme),
              const SizedBox(height: IeumSpace.m),
              VoxelButton(
                label: l10n.continueLearningCta,
                variant: VoxelButtonVariant.primary,
                expand: true,
                onTap: () => context.push(activeStage.route),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 0, l10n: l10n),
    );
  }

  Widget _buildHudHeader(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.bannerBackground,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        border: Border.all(
          color: tokens.bannerBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              VoxelAvatar(
                config: profile.avatarConfig,
                size: 52,
                state: _headerState,
                useAnimatedSprite: true,
                semanticLabel: l10n.navProfile,
                onTap: () => context.go(IeumRoutes.profile),
              ),
              const SizedBox(width: IeumSpace.mMinus),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.greeting(profile.displayName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: tokens.onBannerPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: IeumSpace.xxs),
                    Text(
                      l10n.targetAndLevel(
                        profile.targetTopikLevel,
                        profile.stats.level,
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.onBannerAccent,
                      ),
                    ),
                  ],
                ),
              ),
              PressableBlock(
                onTap: () => context.push(IeumRoutes.settings),
                backgroundColor: tokens.surface,
                borderColor: tokens.border,
                shadowColor: tokens.border,
                borderRadius: IeumRadius.s,
                shadowDepth: IeumElevation.subtle,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s,
                  vertical: IeumSpace.xsPlus,
                ),
                semanticLabel: l10n.settingsTitle,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AssetCatalog.resolve('ui.icon.settings'),
                      width: 22,
                      height: 22,
                      cacheWidth: 64,
                      cacheHeight: 64,
                    ),
                    const SizedBox(height: IeumSpace.xxs),
                    ExcludeSemantics(
                      child: Text(
                        l10n.settingsShortLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: IeumTypography.microSize,
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.s,
                    vertical: IeumSpace.xsPlus,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    borderRadius: BorderRadius.circular(IeumRadius.s),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AnimatedVoxelIcon(
                        assetId: 'sprite.v04.ui_streak_flame_burn',
                        size: 22,
                      ),
                      const SizedBox(width: IeumSpace.xs),
                      Flexible(
                        child: CountUp(
                          value: profile.stats.streakDays,
                          suffix: ' ${l10n.daysLabel(0).split(' ').last}',
                          playTick: false,
                          style: textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.s,
                    vertical: IeumSpace.xsPlus,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    borderRadius: BorderRadius.circular(IeumRadius.s),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AnimatedVoxelIcon(
                        assetId: 'sprite.v04.ui_exp_star_twinkle',
                        size: 22,
                      ),
                      const SizedBox(width: IeumSpace.xs),
                      Flexible(
                        child: CountUp(
                          value: profile.stats.exp,
                          suffix: ' EXP',
                          style: textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveIslandHero({
    required IeumThemeTokens tokens,
    required ({
      String title,
      String subtitle,
      String islandSpriteId,
      double progress,
      String badge,
      Color badgeColor,
      Color badgeBorder,
      Color badgeText,
      Color barColor,
      String route,
    }) stage,
    required TextTheme textTheme,
  }) {
    return PressableBlock(
      onTap: () => context.push(stage.route),
      feedbackType: FeedbackType.open,
      backgroundColor: tokens.surface,
      borderColor: tokens.border,
      shadowColor: tokens.border,
      borderRadius: IeumRadius.l,
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        children: [
          Row(
            children: [
              SpriteSheetPlayer(
                assetId: stage.islandSpriteId,
                frameCount: 8,
                fps: 6,
                loop: true,
                size: 112,
              ),
              const SizedBox(width: IeumSpace.m),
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
                        color: stage.badgeColor,
                        borderRadius: BorderRadius.circular(IeumRadius.pill),
                        border: Border.all(color: stage.badgeBorder),
                      ),
                      child: Text(
                        stage.badge,
                        style: TextStyle(
                          fontSize: IeumTypography.microSize,
                          fontWeight: FontWeight.w700,
                          color: stage.badgeText,
                        ),
                      ),
                    ),
                    const SizedBox(height: IeumSpace.xs),
                    Text(stage.title, style: textTheme.titleMedium),
                    const SizedBox(height: IeumSpace.xxs),
                    Text(stage.subtitle, style: textTheme.bodySmall),
                    const SizedBox(height: IeumSpace.s),
                    BlockProgress(
                      value: stage.progress,
                      totalBlocks: 8,
                      height: IeumSpace.s,
                      fillColor: stage.barColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIslandSelectorRow(
    IeumThemeTokens tokens,
    List<
            ({
              String title,
              String subtitle,
              String islandSpriteId,
              double progress,
              String badge,
              Color badgeColor,
              Color badgeBorder,
              Color badgeText,
              Color barColor,
              String route,
            })>
        stages,
    TextTheme textTheme,
  ) {
    return Row(
      children: [
        for (var i = 0; i < stages.length; i++) ...[
          if (i > 0) const SizedBox(width: IeumSpace.s),
          Expanded(
            child: PressableBlock(
              onTap: () {
                IeumFeedback.play(FeedbackType.tab);
                setState(() => _selectedIslandIndex = i);
              },
              backgroundColor: _selectedIslandIndex == i
                  ? tokens.badgeAccent
                  : tokens.surface,
              borderColor: _selectedIslandIndex == i
                  ? tokens.badgeAccentBorder
                  : tokens.border,
              borderRadius: IeumRadius.m,
              padding: const EdgeInsets.symmetric(
                vertical: IeumSpace.xsPlus,
                horizontal: IeumSpace.xs,
              ),
              child: Column(
                children: [
                  SpriteSheetPlayer(
                    assetId: stages[i].islandSpriteId,
                    frameCount: 8,
                    fps: 6,
                    loop: true,
                    playing: _selectedIslandIndex == i,
                    size: 44,
                  ),
                  const SizedBox(height: IeumSpace.xxs),
                  Text(
                    '${i + 1}',
                    style: textTheme.labelSmall?.copyWith(
                      color: _selectedIslandIndex == i
                          ? tokens.onBadgeAccent
                          : tokens.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuickAccessRow(
    IeumThemeTokens tokens,
    int readiness,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Row(
      children: [
        Expanded(
          child: PressableBlock(
            onTap: () => context.push(IeumRoutes.voxelRoom),
            feedbackType: FeedbackType.open,
            padding: const EdgeInsets.symmetric(
              vertical: IeumSpace.sPlus,
              horizontal: IeumSpace.xs,
            ),
            semanticLabel: l10n.voxelRoomTitle,
            child: Column(
              children: [
                Image.asset(
                  AssetCatalog.resolve('ui.icon.menu_room'),
                  width: 32,
                  height: 32,
                  cacheWidth: 96,
                  cacheHeight: 96,
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  l10n.voxelRoomTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: IeumSpace.s),
        Expanded(
          child: PressableBlock(
            onTap: () => context.push(IeumRoutes.contentLibrary),
            feedbackType: FeedbackType.open,
            padding: const EdgeInsets.symmetric(
              vertical: IeumSpace.sPlus,
              horizontal: IeumSpace.xs,
            ),
            semanticLabel: l10n.contentLibraryTitle,
            child: Column(
              children: [
                const AnimatedVoxelIcon(
                  assetId: 'sprite.v04.ui_book_flip',
                  size: 32,
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  l10n.contentLibraryTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: IeumSpace.s),
        Expanded(
          child: PressableBlock(
            onTap: () => context.push(IeumRoutes.stats),
            feedbackType: FeedbackType.open,
            padding: const EdgeInsets.symmetric(
              vertical: IeumSpace.sPlus,
              horizontal: IeumSpace.xs,
            ),
            semanticLabel: l10n.statsTitle,
            child: Column(
              children: [
                const AnimatedVoxelIcon(
                  assetId: 'sprite.v04.ui_trophy_shine',
                  size: 32,
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  '$readiness% TOPIK',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyQuestsCard(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final questState = ref.watch(dailyQuestProvider);
    String labelFor(DailyQuestKind kind) => switch (kind) {
          DailyQuestKind.reviewCards => l10n.questReview5,
          DailyQuestKind.tutorChat => l10n.questTutor1,
          DailyQuestKind.drillPractice => l10n.questPractice1,
        };
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedVoxelIcon(
                assetId: 'sprite.v04.ui_chest_open',
                size: 32,
                playing: questState.allCompleted && !questState.rewardClaimed,
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: Text(l10n.dailyQuestTitle, style: textTheme.titleMedium),
              ),
              if (questState.allCompleted && !questState.rewardClaimed)
                VoxelButton(
                  label: l10n.claimChestCta,
                  variant: VoxelButtonVariant.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.xsPlus,
                  ),
                  onTap: () {
                    ref.read(dailyQuestProvider.notifier).claimReward();
                    showCelebrationMoment(
                      context: context,
                      kind: CelebrationKind.rewardChest,
                      profile: profile,
                      l10n: l10n,
                      onChestOpened: () => ref
                          .read(profileProvider.notifier)
                          .addExp(
                              ExpPolicy.expFor(ExpAwardEvent.dailyQuestClaim)),
                    );
                  },
                )
              else if (questState.rewardClaimed)
                Text(
                  l10n.questClaimedLabel,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.successText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          for (final q in questState.quests) ...[
            Row(
              children: [
                Expanded(
                  child: Text(labelFor(q.kind), style: textTheme.bodySmall),
                ),
                Text(
                  '${q.progress}/${q.target}',
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: IeumSpace.xs),
            BlockProgress(
              value: q.target == 0 ? 1 : q.progress / q.target,
              totalBlocks: q.target,
              height: IeumSpace.s,
            ),
            const SizedBox(height: IeumSpace.xs),
          ],
        ],
      ),
    );
  }
}
