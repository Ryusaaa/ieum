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
import 'package:ieum_app/core/widgets/ieum_sheet.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/domain/readiness_calculator.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/dashboard/dashboard_voxel_showcase.dart';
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
      'world.learning_objects.learning_path_node',
      'world.learning_objects.srs_flashcard',
      'world.topik_objects.topik_timer_target',
      'world.learning_objects.tutor_chat_bubble',
      'world.hangul.hangul_tile_consonant',
      'ui.icon.settings',
      'ui.icon.speaker',
      'ui.icon.mic',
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
        assetId: 'world.hangul.hangul_tile_consonant',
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
        assetId: 'world.learning_objects.srs_flashcard',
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
        assetId: 'world.learning_objects.vocab_book',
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
        assetId: 'world.topik_objects.topik_reading_object',
        progress: (readiness / 100).clamp(0.0, 1.0),
        badge: l10n.statusAvailable,
        badgeColor: tokens.surfaceMuted,
        badgeBorder: tokens.border,
        badgeText: tokens.textPrimary,
        barColor: tokens.textPrimary,
        route: IeumRoutes.topik,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggerIn(
                index: 0,
                child: _buildHeaderCard(tokens, profile, l10n, textTheme),
              ),
              const SizedBox(height: IeumSpace.m),
              DashboardVoxelShowcase(
                profile: profile,
                l10n: l10n,
                onOpenRoom: () => context.push(IeumRoutes.voxelRoom),
              ),
              const SizedBox(height: IeumSpace.m),
              Text(l10n.dashboardStatsTitle, style: textTheme.titleMedium),
              const SizedBox(height: IeumSpace.s),
              StaggerIn(
                index: 1,
                child: _buildStatsRow(
                  tokens,
                  profile,
                  mastered,
                  readiness,
                  l10n,
                  textTheme,
                ),
              ),
              const SizedBox(height: IeumSpace.m),
              VoxelButton(
                label: l10n.continueLearningCta,
                variant: VoxelButtonVariant.primary,
                expand: true,
                onTap: () => context.push(IeumRoutes.flashcards),
              ),
              const SizedBox(height: IeumSpace.s),
              PressableBlock(
                onTap: () => context.push(IeumRoutes.contentLibrary),
                feedbackType: FeedbackType.open,
                backgroundColor: tokens.surface,
                padding: const EdgeInsets.all(IeumSpace.m),
                semanticLabel: l10n.contentLibraryTitle,
                child: Row(
                  children: [
                    Image.asset(
                      AssetCatalog.resolve('ui.icon.menu_library'),
                      width: IeumSpace.xxl,
                      height: IeumSpace.xxl,
                      cacheWidth: 128,
                      cacheHeight: 128,
                    ),
                    const SizedBox(width: IeumSpace.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.contentLibraryTitle,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: IeumSpace.xxs),
                          Text(
                            l10n.contentLibrarySubtitle,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: tokens.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: IeumSpace.l),
              Text(l10n.learningRoadmapTitle, style: textTheme.titleMedium),
              const SizedBox(height: IeumSpace.s),
              for (var i = 0; i < stages.length; i++) ...[
                StaggerIn(
                  index: i + 2,
                  child: _buildRoadmapIsland(
                    context: context,
                    stage: stages[i],
                    l10n: l10n,
                    textTheme: textTheme,
                  ),
                ),
                if (i < stages.length - 1)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: IeumSpace.xxl),
                      child: Container(
                        width: IeumSpace.xs,
                        height: IeumSpace.m,
                        color: tokens.border,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: IeumSpace.l),
              _buildDailyQuestsCard(tokens, profile, l10n, textTheme),
            ],
          ),
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 0, l10n: l10n),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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

  Widget _buildHeaderCard(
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
      child: Row(
        children: [
          VoxelAvatar(
            config: profile.avatarConfig,
            size: 64,
            state: _headerState,
            semanticLabel: l10n.navProfile,
            onTap: () => context.go(IeumRoutes.profile),
          ),
          const SizedBox(width: IeumSpace.m),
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
            backgroundColor: IeumColors.inkMuted,
            borderColor: IeumColors.inkSoft,
            shadowColor: IeumColors.inkDeep,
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
                      color: tokens.onBannerPrimary,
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

  Widget _buildStatsRow(
    IeumThemeTokens tokens,
    UserProfile profile,
    int mastered,
    int readiness,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Row(
      children: [
        Expanded(
          child: PressableBlock(
            onTap: () => context.push(IeumRoutes.stats),
            padding: const EdgeInsets.all(IeumSpace.m),
            semanticLabel: l10n.statsTitle,
            child: Row(
              children: [
                const AnimatedVoxelIcon(
                  assetId: 'ui.icon.flame',
                  size: IeumSpace.xxl,
                ),
                const SizedBox(width: IeumSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountUp(
                        value: profile.stats.streakDays,
                        suffix: ' ${l10n.daysLabel(0).split(' ').last}',
                        playTick: false,
                        style: textTheme.titleMedium,
                      ),
                      CountUp(
                        value: profile.stats.exp,
                        suffix: ' EXP',
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.successText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.masteredLabel(mastered),
                        style: textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
            padding: const EdgeInsets.all(IeumSpace.m),
            semanticLabel: l10n.topikReadyLabel,
            child: Row(
              children: [
                Image.asset(
                  AssetCatalog.resolve(
                    'world.topik_objects.topik_timer_target',
                  ),
                  width: IeumSpace.xxl,
                  height: IeumSpace.xxl,
                ),
                const SizedBox(width: IeumSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountUp(
                        value: readiness,
                        suffix: '%',
                        playTick: false,
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        l10n.topikReadyLabel,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.dangerText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.attemptsLabel(0),
                        style: textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoadmapIsland({
    required BuildContext context,
    required ({
      String title,
      String subtitle,
      String assetId,
      double progress,
      String badge,
      Color badgeColor,
      Color badgeBorder,
      Color badgeText,
      Color barColor,
      String route,
    }) stage,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    return PressableBlock(
      feedbackType: FeedbackType.open,
      onTap: () {
        showIeumSheet<void>(
          context: context,
          builder: (_) => Padding(
            padding: const EdgeInsets.all(IeumSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      AssetCatalog.resolve(stage.assetId),
                      width: 56,
                      height: 56,
                    ),
                    const SizedBox(width: IeumSpace.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stage.title, style: textTheme.titleMedium),
                          Text(stage.subtitle, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: IeumSpace.m),
                BlockProgress(
                  value: stage.progress,
                  totalBlocks: 8,
                  fillColor: stage.barColor,
                ),
                const Spacer(),
                VoxelButton(
                  label: l10n.continueLearningCta,
                  expand: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(stage.route);
                  },
                ),
              ],
            ),
          ),
        );
      },
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Row(
        children: [
          Image.asset(
            AssetCatalog.resolve(stage.assetId),
            width: 58,
            height: 58,
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stage.title, style: textTheme.titleMedium),
                const SizedBox(height: IeumSpace.xxs),
                Text(stage.subtitle, style: textTheme.bodySmall),
                const SizedBox(height: IeumSpace.s),
                BlockProgress(
                  value: stage.progress,
                  totalBlocks: 8,
                  height: IeumSpace.sPlus,
                  fillColor: stage.barColor,
                ),
                const SizedBox(height: IeumSpace.s),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.mMinus,
                    vertical: IeumSpace.xs,
                  ),
                  decoration: BoxDecoration(
                    color: stage.badgeColor,
                    borderRadius: BorderRadius.circular(IeumRadius.pill),
                    border: Border.all(
                      color: stage.badgeBorder,
                      width: IeumElevation.subtle,
                    ),
                  ),
                  child: Text(
                    stage.badge,
                    style: TextStyle(
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w700,
                      color: stage.badgeText,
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
