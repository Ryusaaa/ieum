import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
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
import 'package:ieum_app/features/voxel/voxel_avatar_view.dart';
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
  static const double _passportAvatarSize = 108;
  static const double _presetImageSize = 84;
  static const double _topikBadgeSize = 28;
  static final Random _random = Random();

  _ProfileTab _tab = _ProfileTab.avatar;
  AvatarLayerCategory _cosmeticCategory = AvatarLayerCategory.hair;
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
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          cacheExtent: 240,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                IeumSpace.m,
                IeumSpace.m,
                IeumSpace.m,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(tokens, l10n, textTheme),
                    const SizedBox(height: IeumSpace.m),
                    _buildPassportCard(
                      tokens: tokens,
                      profile: profile,
                      l10n: l10n,
                      textTheme: textTheme,
                    ),
                    const SizedBox(height: IeumSpace.m),
                    _buildTabBlocks(tokens, l10n),
                    const SizedBox(height: IeumSpace.m),
                  ],
                ),
              ),
            ),
            if (_tab == _ProfileTab.avatar)
              ..._buildAvatarSlivers(tokens, profile, l10n, textTheme)
            else if (_tab == _ProfileTab.stats)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                sliver: SliverToBoxAdapter(
                  child: Consumer(
                    builder: (_, tabRef, __) {
                      final stats = tabRef.watch(
                        srsProvider.select(
                          (d) => (
                            total: d.cards.length,
                            mastered: d.cards
                                .where((c) => c.state.repetitions >= 2)
                                .length,
                          ),
                        ),
                      );
                      final readiness = ReadinessCalculator.computePercent(
                        masteredCards: stats.mastered,
                        totalCards: stats.total,
                        avgTopikScore: 0,
                      );
                      return _buildStatsTab(
                        tokens,
                        profile,
                        stats.total,
                        readiness,
                        l10n,
                        textTheme,
                      );
                    },
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                sliver: SliverToBoxAdapter(
                  child: Consumer(
                    builder: (_, tabRef, __) {
                      final social = tabRef.watch(socialProvider);
                      return _buildSocialTab(
                        tokens,
                        profile,
                        social,
                        l10n,
                        textTheme,
                      );
                    },
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.all(IeumSpace.m),
              sliver: SliverToBoxAdapter(
                child: PressableBlock(
                  onTap: () => context.push(IeumRoutes.voxelRoom),
                  feedbackType: FeedbackType.open,
                  backgroundColor: tokens.surface,
                  borderColor: tokens.border,
                  borderRadius: IeumRadius.m,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.mMinus,
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AssetCatalog.resolve('ui.icon.menu_room'),
                        width: IeumSpace.l,
                        height: IeumSpace.l,
                      ),
                      const SizedBox(width: IeumSpace.s),
                      Expanded(
                        child: Text(
                          l10n.voxelRoomTitle,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: tokens.textSecondary),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 4, l10n: l10n),
    );
  }

  Widget _buildTopBar(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Row(
      children: [
        PressableBlock(
          onTap: () {
            IeumFeedback.play(FeedbackType.tap);
            context.go(IeumRoutes.home);
          },
          borderRadius: IeumRadius.s,
          padding: const EdgeInsets.all(IeumSpace.s),
          child: Icon(Icons.arrow_back, color: tokens.textPrimary, size: 20),
        ),
        const SizedBox(width: IeumSpace.s),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  l10n.profileTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: IeumSpace.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.xsPlus,
                  vertical: IeumSpace.xxs,
                ),
                decoration: BoxDecoration(
                  color: tokens.badgeAccent,
                  borderRadius: BorderRadius.circular(IeumRadius.xs),
                  border: Border.all(color: tokens.badgeAccentBorder),
                ),
                child: Text(
                  l10n.wordmark,
                  style: TextStyle(
                    fontSize: IeumTypography.microSize,
                    fontWeight: FontWeight.w700,
                    color: tokens.onBadgeAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: IeumSpace.s),
        PressableBlock(
          onTap: () => context.push(IeumRoutes.settings),
          backgroundColor: tokens.surface,
          borderColor: tokens.border,
          shadowColor: tokens.border,
          borderRadius: IeumRadius.s,
          shadowDepth: IeumElevation.subtle,
          padding: const EdgeInsets.symmetric(
            horizontal: IeumSpace.sPlus,
            vertical: IeumSpace.xsPlus,
          ),
          semanticLabel: l10n.settingsTitle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AssetCatalog.resolve('ui.icon.settings'),
                width: 20,
                height: 20,
                cacheWidth: 64,
                cacheHeight: 64,
              ),
              const SizedBox(width: IeumSpace.xs),
              ExcludeSemantics(
                child: Text(
                  l10n.settingsShortLabel,
                  style: TextStyle(
                    fontSize: IeumTypography.captionSize,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPassportCard({
    required IeumThemeTokens tokens,
    required UserProfile profile,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(IeumRadius.m),
      child: Container(
        padding: const EdgeInsets.all(IeumSpace.m),
        decoration: BoxDecoration(
          color: tokens.bannerBackground,
          border: Border(
            bottom: BorderSide(
              color: tokens.badgeAccent,
              width: IeumSpace.s,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RepaintBoundary(
              child: VoxelAvatar(
                config: profile.avatarConfig,
                size: _passportAvatarSize,
                state: _previewState,
                useAnimatedSprite: true,
                enableRotateDrag: true,
                onTap: () => setState(
                  () => _previewState = IeumCharacterState.cheer,
                ),
              ),
            ),
            const SizedBox(width: IeumSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '이음 학생증',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: IeumTypography.displayFontFamily,
                            fontSize: IeumTypography.titleSize,
                            color: tokens.onBannerPrimary,
                          ),
                        ),
                      ),
                      AnimatedVoxelIcon(
                        assetId:
                            'sprite.v04.ui_badge_topik${profile.targetTopikLevel.clamp(1, 6)}_shine',
                        size: _topikBadgeSize,
                      ),
                    ],
                  ),
                  const SizedBox(height: IeumSpace.xxs),
                  Text(
                    'Kartu Pelajar · @${profile.effectiveUsername}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.onBannerAccent,
                    ),
                  ),
                  const SizedBox(height: IeumSpace.xs),
                  Text(
                    'Lv.${profile.stats.level} · TOPIK ${profile.targetTopikLevel}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: tokens.onBannerPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: IeumSpace.xxs),
                  Consumer(
                    builder: (_, cardRef, __) {
                      final friendCount = cardRef.watch(
                        socialProvider.select((s) => s.acceptedFriends.length),
                      );
                      return Text(
                        '${l10n.daysLabel(profile.stats.streakDays)} · $friendCount ${l10n.friendListTitle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.onBannerAccent,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBlocks(IeumThemeTokens tokens, IeumL10n l10n) {
    final tabs = [
      (_ProfileTab.avatar, l10n.tabAvatar),
      (_ProfileTab.stats, l10n.tabStats),
      (_ProfileTab.social, l10n.tabSocial),
    ];
    return Row(
      children: [
        for (var i = 0; i < tabs.length; i++) ...[
          if (i > 0) const SizedBox(width: IeumSpace.s),
          Expanded(
            child: PressableBlock(
              onTap: () => setState(() => _tab = tabs[i].$1),
              feedbackType: FeedbackType.tab,
              backgroundColor:
                  _tab == tabs[i].$1 ? tokens.selectedFill : tokens.surface,
              borderColor:
                  _tab == tabs[i].$1 ? tokens.selectedBorder : tokens.border,
              shadowColor:
                  _tab == tabs[i].$1 ? tokens.selectedBorder : tokens.border,
              borderRadius: IeumRadius.s,
              shadowDepth: _tab == tabs[i].$1
                  ? IeumElevation.raised
                  : IeumElevation.none,
              padding: const EdgeInsets.symmetric(
                vertical: IeumSpace.sPlus,
                horizontal: IeumSpace.xs,
              ),
              child: Center(
                child: Text(
                  tabs[i].$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: IeumTypography.captionSize,
                    fontWeight: FontWeight.w700,
                    color: _tab == tabs[i].$1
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

  List<Widget> _buildAvatarSlivers(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final controller = ref.read(profileProvider.notifier);
    final selectedSkin = profile.avatarConfig.palette['skin'] ?? 'base_skin_2';
    const skinTones = [
      ('base_skin_1', IeumColors.skinTone1),
      ('base_skin_2', IeumColors.skinTone2),
      ('base_skin_3', IeumColors.skinTone3),
      ('base_skin_4', IeumColors.skinTone4),
      ('base_skin_5', IeumColors.skinTone5),
    ];
    final categoryLabels = {
      AvatarLayerCategory.hair: l10n.avatarCatHair,
      AvatarLayerCategory.outfit: l10n.avatarCatOutfit,
      AvatarLayerCategory.accessory: l10n.avatarCatAccessory,
      AvatarLayerCategory.expression: l10n.avatarCatExpression,
    };
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (final entry in [
                          (IeumCharacterState.wave, l10n.avatarPoseWave),
                          (IeumCharacterState.cheer, l10n.avatarPoseCheer),
                          (
                            IeumCharacterState.celebrate,
                            l10n.avatarPoseCelebrate
                          ),
                        ]) ...[
                          if (entry.$1 != IeumCharacterState.wave)
                            const SizedBox(width: IeumSpace.xs),
                          Expanded(
                            child: PressableBlock(
                              onTap: () =>
                                  setState(() => _previewState = entry.$1),
                              backgroundColor: _previewState == entry.$1
                                  ? tokens.badgeAccent
                                  : tokens.surfaceMuted,
                              borderColor: _previewState == entry.$1
                                  ? tokens.badgeAccentBorder
                                  : tokens.border,
                              borderRadius: IeumRadius.s,
                              padding: const EdgeInsets.symmetric(
                                vertical: IeumSpace.xsPlus,
                              ),
                              child: Center(
                                child: Text(
                                  entry.$2,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: _previewState == entry.$1
                                        ? tokens.onBadgeAccent
                                        : tokens.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: IeumSpace.m),
                    Text(l10n.avatarSkinToneTitle, style: textTheme.titleSmall),
                    const SizedBox(height: IeumSpace.s),
                    Row(
                      children: [
                        for (var i = 0; i < skinTones.length; i++) ...[
                          if (i > 0) const SizedBox(width: IeumSpace.s),
                          Expanded(
                            child: PressableBlock(
                              onTap: () {
                                controller.setSkinTone(skinTones[i].$1);
                                setState(
                                  () =>
                                      _previewState = IeumCharacterState.tryOn,
                                );
                              },
                              feedbackType: FeedbackType.avatarPop,
                              backgroundColor: selectedSkin == skinTones[i].$1
                                  ? tokens.badgeAccent
                                  : tokens.surfaceMuted,
                              borderColor: selectedSkin == skinTones[i].$1
                                  ? tokens.primaryAction
                                  : tokens.border,
                              borderRadius: IeumRadius.s,
                              padding: const EdgeInsets.symmetric(
                                vertical: IeumSpace.s,
                              ),
                              child: Center(
                                child: Container(
                                  width: IeumSpace.l,
                                  height: IeumSpace.l,
                                  decoration: BoxDecoration(
                                    color: skinTones[i].$2,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: tokens.border),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: IeumSpace.m),
                    Text(l10n.avatarPresets, style: textTheme.titleSmall),
                    const SizedBox(height: IeumSpace.s),
                    Row(
                      children: const [
                        ('preset_01', 'Hoodie'),
                        ('preset_02', 'Seragam'),
                        ('preset_03', 'Hanbok'),
                      ].map((entry) {
                        final preset = entry.$1;
                        final label = entry.$2;
                        final selected = profile.avatarConfig.preset == preset;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: IeumSpace.xs,
                            ),
                            child: Material(
                              color: selected
                                  ? tokens.selectedFill
                                  : tokens.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(IeumRadius.s),
                                side: BorderSide(
                                  color: selected
                                      ? tokens.selectedBorder
                                      : tokens.border,
                                ),
                              ),
                              child: InkWell(
                                onTap: () {
                                  IeumFeedback.play(FeedbackType.avatarPop);
                                  controller.selectPreset(preset);
                                  setState(
                                    () => _previewState =
                                        IeumCharacterState.tryOn,
                                  );
                                },
                                borderRadius:
                                    BorderRadius.circular(IeumRadius.s),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: IeumSpace.s,
                                    horizontal: IeumSpace.xs,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      VoxelAvatarView(
                                        look: avatarLookFrom(
                                          profile.avatarConfig.copyWith(
                                            preset: preset,
                                            layers:
                                                AvatarLayers.fromPreset(preset),
                                          ),
                                        ),
                                        size: _presetImageSize,
                                        animate: false,
                                      ),
                                      const SizedBox(height: IeumSpace.xs),
                                      Text(
                                        label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? tokens.onSelectedFill
                                              : tokens.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: IeumSpace.m),
              VoxelAvatarCategoryRow(
                selected: _cosmeticCategory,
                categoryLabels: categoryLabels,
                onSelect: (cat) => setState(() => _cosmeticCategory = cat),
              ),
              const SizedBox(height: IeumSpace.m),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
        sliver: buildCosmeticSliverGrid(
          category: _cosmeticCategory,
          layers: profile.avatarConfig.layers,
          skin: selectedSkin,
          itemLabelResolver: l10n.avatarItemLabel,
          onChanged: (layers) {
            controller.updateAvatarLayers(layers);
            setState(() => _previewState = IeumCharacterState.tryOn);
          },
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: VoxelButton(
                      label: 'Acak',
                      variant: VoxelButtonVariant.surface,
                      expand: true,
                      onTap: () {
                        const presets = AvatarConfig.allowedPresets;
                        final nextPreset =
                            presets[_random.nextInt(presets.length)];
                        final nextSkin =
                            skinTones[_random.nextInt(skinTones.length)];
                        controller.selectPreset(nextPreset);
                        controller.setSkinTone(nextSkin.$1);
                        setState(
                          () => _previewState = IeumCharacterState.cheer,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: IeumSpace.s),
                  Expanded(
                    flex: 2,
                    child: VoxelButton(
                      label: l10n.saveProfile,
                      variant: VoxelButtonVariant.primary,
                      expand: true,
                      isLoading: _saving,
                      onTap: () => _saveProfile(l10n),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildStatsTab(
    IeumThemeTokens tokens,
    UserProfile profile,
    int totalCards,
    int readiness,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Column(
      children: [
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Row(
            children: [
              const AnimatedVoxelIcon(
                assetId: 'sprite.v04.ui_trophy_shine',
                size: 52,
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
        Row(
          children: [
            Expanded(
              child: PressableBlock(
                onTap: () => context.push(IeumRoutes.voxelRoom),
                feedbackType: FeedbackType.open,
                backgroundColor: tokens.primaryAction,
                borderColor: tokens.primaryActionBorder,
                shadowColor: tokens.primaryActionBorder,
                shadowDepth: IeumElevation.raised,
                padding: const EdgeInsets.all(IeumSpace.m),
                child: Column(
                  children: [
                    Image.asset(
                      AssetCatalog.resolve('ui.icon.menu_room'),
                      width: 36,
                      height: 36,
                      cacheWidth: 96,
                      cacheHeight: 96,
                    ),
                    const SizedBox(height: IeumSpace.s),
                    Text(
                      l10n.voxelRoomTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: IeumTypography.captionSize,
                        fontWeight: FontWeight.w700,
                        color: tokens.onPrimaryAction,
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
                backgroundColor: tokens.surface,
                borderColor: tokens.border,
                shadowColor: tokens.border,
                shadowDepth: IeumElevation.raised,
                padding: const EdgeInsets.all(IeumSpace.m),
                child: Column(
                  children: [
                    Image.asset(
                      AssetCatalog.resolve(
                        'world.topik_objects.topik_timer_target',
                      ),
                      width: 36,
                      height: 36,
                      cacheWidth: 96,
                      cacheHeight: 96,
                    ),
                    const SizedBox(height: IeumSpace.s),
                    Text(
                      l10n.statsTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: IeumTypography.captionSize,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialTab(
    IeumThemeTokens tokens,
    UserProfile profile,
    SocialState social,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Row(
            children: [
              Image.asset(
                AssetCatalog.resolve('ui.icon.friends'),
                width: 44,
                height: 44,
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
                      '${social.acceptedFriends.length} ${l10n.friendListTitle} • ${social.posts.length} Feeds',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s,
                  vertical: IeumSpace.xxs,
                ),
                decoration: BoxDecoration(
                  color: social.isLiveConnected
                      ? tokens.successFill
                      : tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  border: Border.all(
                    color: social.isLiveConnected
                        ? tokens.successBorder
                        : tokens.border,
                  ),
                ),
                child: Text(
                  social.isLiveConnected
                      ? l10n.socialLiveStatus
                      : l10n.socialOfflineStatus,
                  style: TextStyle(
                    fontSize: IeumTypography.microSize,
                    fontWeight: FontWeight.w700,
                    color: social.isLiveConnected
                        ? tokens.onSuccessFill
                        : tokens.textSecondary,
                  ),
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
        for (final post in social.posts.take(3)) ...[
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: IeumSpace.xs,
                    decoration: BoxDecoration(
                      color: tokens.primaryAction,
                      borderRadius: BorderRadius.circular(IeumRadius.pill),
                    ),
                  ),
                  const SizedBox(width: IeumSpace.sPlus),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${post.displayName} (@${post.username})',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: IeumSpace.xxs),
                        Text(post.body, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
        ],
      ],
    );
  }
}
