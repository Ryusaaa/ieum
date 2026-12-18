import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/count_up.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/readiness_calculator.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_avatar_builder.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';

enum _ProfileTab { avatar, stats, social }

class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  _ProfileTab _tab = _ProfileTab.avatar;
  IeumCharacterState _previewState = IeumCharacterState.idle;
  bool _saving = false;
  String? _statusMessage;

  Future<void> _saveProfile(IeumL10n l10n) async {
    setState(() {
      _saving = true;
      _statusMessage = null;
    });
    final auth = ref.read(authProvider);
    final profile = ref.read(profileProvider);
    if (!auth.isOfflineMode && auth.accessToken.isNotEmpty) {
      try {
        await ref
            .read(ieumApiClientProvider)
            .updateProfile(accessToken: auth.accessToken, profile: profile);
      } catch (_) {}
    }
    if (!mounted) {
      return;
    }
    IeumFeedback.play(FeedbackType.correct);
    setState(() {
      _saving = false;
      _previewState = IeumCharacterState.celebrate;
      _statusMessage = l10n.profileSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final deck = ref.watch(srsProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(IeumSpace.m),
          children: [
            _buildHeroCard(tokens, profile, l10n, textTheme),
            const SizedBox(height: IeumSpace.m),
            _buildTabSwitcher(tokens, l10n),
            const SizedBox(height: IeumSpace.m),
            if (_tab == _ProfileTab.avatar)
              _buildAvatarTab(tokens, profile, l10n, textTheme)
            else if (_tab == _ProfileTab.stats)
              _buildStatsTab(profile, deck, l10n, textTheme)
            else
              _buildSocialTab(tokens, profile, l10n, textTheme),
          ],
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 4, l10n: l10n),
    );
  }

  Widget _buildHeroCard(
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
              IconButton(
                onPressed: () {
                  IeumFeedback.play(FeedbackType.tap);
                  context.go(IeumRoutes.home);
                },
                icon: Icon(Icons.arrow_back, color: tokens.onBannerPrimary),
              ),
              Expanded(
                child: Text(
                  l10n.profileTitle,
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.onBannerPrimary,
                  ),
                ),
              ),
              PressableBlock(
                onTap: () => context.push(IeumRoutes.settings),
                backgroundColor: IeumColors.inkMuted,
                borderColor: IeumColors.inkSoft,
                borderRadius: IeumRadius.s,
                shadowDepth: IeumElevation.subtle,
                padding: const EdgeInsets.all(IeumSpace.s),
                semanticLabel: l10n.settingsTitle,
                child: Image.asset(
                  AssetCatalog.resolve('ui.icon.settings'),
                  width: 24,
                  height: 24,
                ),
              ),
            ],
          ),
          VoxelAvatar(
            config: profile.avatarConfig,
            size: 120,
            state: _previewState,
            enableRotateDrag: true,
            onTap: () =>
                setState(() => _previewState = IeumCharacterState.cheer),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            '${profile.displayName} • Lv.${profile.stats.level} • TOPIK ${profile.targetTopikLevel}',
            style: textTheme.bodyMedium?.copyWith(
              color: tokens.onBannerAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.xxs),
          Text(
            l10n.usernameTag(profile.effectiveUsername),
            style: textTheme.bodySmall?.copyWith(
              color: tokens.onBannerPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher(IeumThemeTokens tokens, IeumL10n l10n) {
    final tabs = [
      (_ProfileTab.avatar, l10n.tabAvatar),
      (_ProfileTab.stats, l10n.tabStats),
      (_ProfileTab.social, l10n.tabSocial),
    ];
    return Container(
      padding: const EdgeInsets.all(IeumSpace.xs),
      decoration: BoxDecoration(
        color: tokens.border.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(IeumRadius.pill),
      ),
      child: Row(
        children: tabs.map((item) {
          final active = _tab == item.$1;
          return Expanded(
            child: PressableBlock(
              onTap: () => setState(() => _tab = item.$1),
              feedbackType: FeedbackType.tab,
              backgroundColor: active ? tokens.surface : IeumColors.transparent,
              borderColor: active ? tokens.border : IeumColors.transparent,
              borderRadius: IeumRadius.pill,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
              child: Center(
                child: Text(
                  item.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: IeumTypography.captionSize,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? tokens.textPrimary : tokens.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAvatarTab(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final controller = ref.read(profileProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.avatarPresets, style: textTheme.titleMedium),
        const SizedBox(height: IeumSpace.s),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: AvatarConfig.allowedPresets.map((preset) {
            final selected = profile.avatarConfig.preset == preset;
            return PressableBlock(
              onTap: () {
                controller.selectPreset(preset);
                setState(() => _previewState = IeumCharacterState.tryOn);
              },
              feedbackType: FeedbackType.avatarPop,
              backgroundColor: tokens.surface,
              borderColor: selected ? tokens.primaryAction : tokens.border,
              borderWidth: selected ? IeumSpace.xxs : tokens.cardBorderWidth,
              padding: const EdgeInsets.all(IeumSpace.s),
              child: Image.asset(
                AssetCatalog.resolve('characters.avatar_$preset'),
                width: 52,
                height: 52,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: IeumSpace.m),
        VoxelAvatarBuilder(
          layers: profile.avatarConfig.layers,
          onChanged: (layers) {
            controller.updateAvatarLayers(layers);
            setState(() => _previewState = IeumCharacterState.tryOn);
          },
        ),
        if (_statusMessage != null) ...[
          const SizedBox(height: IeumSpace.s),
          Text(
            _statusMessage!,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.successText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: IeumSpace.m),
        VoxelButton(
          label: l10n.saveProfile,
          variant: VoxelButtonVariant.primary,
          expand: true,
          isLoading: _saving,
          onTap: () => _saveProfile(l10n),
        ),
      ],
    );
  }

  Widget _buildStatsTab(
    UserProfile profile,
    SrsDeckState deck,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final mastered = deck.cards.where((c) => c.state.repetitions >= 2).length;
    final readiness = ReadinessCalculator.computePercent(
      masteredCards: mastered,
      totalCards: deck.cards.length,
      avgTopikScore: 0,
    );
    return Column(
      children: [
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Row(
            children: [
              Image.asset(
                AssetCatalog.resolve('world.learning_objects.progress_trophy'),
                width: 56,
                height: 56,
              ),
              const SizedBox(width: IeumSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CountUp(
                      value: profile.stats.exp,
                      suffix: ' EXP',
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      'Lv.${profile.stats.level} • ${l10n.daysLabel(profile.stats.streakDays)}',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: IeumSpace.s),
                    BlockProgress(value: readiness / 100, totalBlocks: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: IeumSpace.s),
        VoxelButton(
          label: l10n.voxelRoomTitle,
          variant: VoxelButtonVariant.primary,
          expand: true,
          onTap: () => context.push(IeumRoutes.voxelRoom),
        ),
        const SizedBox(height: IeumSpace.s),
        VoxelButton(
          label: l10n.statsTitle,
          variant: VoxelButtonVariant.surface,
          expand: true,
          onTap: () => context.push(IeumRoutes.stats),
        ),
      ],
    );
  }

  Widget _buildSocialTab(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final social = ref.watch(socialProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Row(
            children: [
              Image.asset(
                AssetCatalog.resolve('ui.icon.friends'),
                width: 48,
                height: 48,
              ),
              const SizedBox(width: IeumSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.usernameTag(profile.effectiveUsername),
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      '${social.friends.length} ${l10n.friendListTitle} • ${social.posts.length} Feeds',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: IeumSpace.s),
        VoxelButton(
          label: l10n.openFeedsCta,
          variant: VoxelButtonVariant.primary,
          expand: true,
          onTap: () => context.push(IeumRoutes.socialFeeds),
        ),
        const SizedBox(height: IeumSpace.s),
        for (final post in social.posts.take(2)) ...[
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${post.displayName} (@${post.username})',
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: IeumSpace.xxs),
                Text(post.body, style: textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
        ],
      ],
    );
  }
}
