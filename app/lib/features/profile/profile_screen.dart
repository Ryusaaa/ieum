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
import 'package:ieum_app/core/widgets/ieum_connecting_progress.dart';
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
  bool _useAnimatedPreview = false;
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
    final social = ref.watch(socialProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final mastered = deck.cards.where((c) => c.state.repetitions >= 2).length;
    final readiness = ReadinessCalculator.computePercent(
      masteredCards: mastered,
      totalCards: deck.cards.length,
      avgTopikScore: 0,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(IeumSpace.m),
          children: [
            _buildTopBar(tokens, l10n, textTheme),
            const SizedBox(height: IeumSpace.m),
            _buildPassportCard(
              tokens: tokens,
              profile: profile,
              social: social,
              readiness: readiness,
              l10n: l10n,
              textTheme: textTheme,
            ),
            const SizedBox(height: IeumSpace.m),
            _buildTabBlocks(tokens, l10n),
            const SizedBox(height: IeumSpace.m),
            if (_tab == _ProfileTab.avatar)
              _buildAvatarTab(tokens, profile, l10n, textTheme)
            else if (_tab == _ProfileTab.stats)
              _buildStatsTab(tokens, profile, deck, readiness, l10n, textTheme)
            else
              _buildSocialTab(tokens, profile, social, l10n, textTheme),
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
    required SocialState social,
    required int readiness,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        border: Border.all(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
        boxShadow: IeumShadows.blockLip(
          color: tokens.border,
          depth: IeumElevation.raised,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              IeumSpace.m,
              IeumSpace.mMinus,
              IeumSpace.m,
              IeumSpace.xs,
            ),
            child: Row(
              children: [
                _dot(tokens.primaryAction),
                const SizedBox(width: IeumSpace.xs),
                _dot(tokens.badgeAccent),
                const SizedBox(width: IeumSpace.xs),
                _dot(tokens.successFill),
                const Spacer(),
                AnimatedVoxelIcon(
                  assetId:
                      'sprite.v04.ui_badge_topik${profile.targetTopikLevel.clamp(1, 6)}_shine',
                  size: 28,
                ),
                const SizedBox(width: IeumSpace.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.s,
                    vertical: IeumSpace.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.secondaryAction,
                    borderRadius: BorderRadius.circular(IeumRadius.xs),
                  ),
                  child: Text(
                    'TOPIK ${profile.targetTopikLevel}',
                    style: TextStyle(
                      fontSize: IeumTypography.microSize,
                      fontWeight: FontWeight.w700,
                      color: tokens.onSecondaryAction,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              IeumSpace.m,
              IeumSpace.xs,
              IeumSpace.m,
              IeumSpace.m,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(IeumSpace.xs),
                      decoration: BoxDecoration(
                        color: tokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(IeumRadius.m),
                        border: Border.all(color: tokens.border),
                      ),
                      child: VoxelAvatar(
                        config: profile.avatarConfig,
                        size: 96,
                        state: _previewState,
                        useAnimatedSprite: _useAnimatedPreview,
                        enableRotateDrag: true,
                        onTap: () => setState(
                          () => _previewState = IeumCharacterState.cheer,
                        ),
                      ),
                    ),
                    const SizedBox(height: IeumSpace.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.s,
                        vertical: IeumSpace.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.badgeAccent,
                        borderRadius: BorderRadius.circular(IeumRadius.pill),
                        border: Border.all(color: tokens.badgeAccentBorder),
                      ),
                      child: Text(
                        'Lv.${profile.stats.level}',
                        style: TextStyle(
                          fontSize: IeumTypography.microSize,
                          fontWeight: FontWeight.w700,
                          color: tokens.onBadgeAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: IeumSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: IeumSpace.xxs),
                      Text(
                        l10n.usernameTag(profile.effectiveUsername),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: IeumSpace.s),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.topikReadyLabel,
                              style: textTheme.labelSmall,
                            ),
                          ),
                          Text(
                            '$readiness%',
                            style: textTheme.labelSmall?.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: IeumSpace.xs),
                      IeumConnectingProgress(
                        value: readiness / 100,
                        blocks: 5,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: IeumElevation.subtle, color: tokens.border),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _metricCell(
                    tokens: tokens,
                    textTheme: textTheme,
                    label: 'EXP',
                    child: CountUp(
                      value: profile.stats.exp,
                      style: textTheme.titleSmall,
                    ),
                  ),
                ),
                VerticalDivider(
                  width: IeumElevation.subtle,
                  color: tokens.border,
                ),
                Expanded(
                  child: _metricCell(
                    tokens: tokens,
                    textTheme: textTheme,
                    label: 'Streak',
                    child: Text(
                      l10n.daysLabel(profile.stats.streakDays),
                      style: textTheme.titleSmall,
                    ),
                  ),
                ),
                VerticalDivider(
                  width: IeumElevation.subtle,
                  color: tokens.border,
                ),
                Expanded(
                  child: _metricCell(
                    tokens: tokens,
                    textTheme: textTheme,
                    label: l10n.friendListTitle,
                    child: Text(
                      '${social.acceptedFriends.length}',
                      style: textTheme.titleSmall,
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

  Widget _dot(Color color) {
    return Container(
      width: IeumSpace.s,
      height: IeumSpace.s,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(IeumRadius.xs),
      ),
    );
  }

  Widget _metricCell({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required String label,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: IeumSpace.sPlus,
        horizontal: IeumSpace.s,
      ),
      child: Column(
        children: [
          child,
          const SizedBox(height: IeumSpace.xxs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall,
          ),
        ],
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
                  _tab == tabs[i].$1 ? tokens.secondaryAction : tokens.surface,
              borderColor: _tab == tabs[i].$1
                  ? tokens.secondaryActionBorder
                  : tokens.border,
              shadowColor: _tab == tabs[i].$1
                  ? tokens.secondaryActionBorder
                  : tokens.border,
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
                        ? tokens.onSecondaryAction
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

  Widget _buildAvatarTab(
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: PressableBlock(
                      onTap: () => setState(() => _useAnimatedPreview = false),
                      backgroundColor: !_useAnimatedPreview
                          ? tokens.secondaryAction
                          : tokens.surfaceMuted,
                      borderColor: !_useAnimatedPreview
                          ? tokens.secondaryActionBorder
                          : tokens.border,
                      borderRadius: IeumRadius.s,
                      padding:
                          const EdgeInsets.symmetric(vertical: IeumSpace.s),
                      child: Center(
                        child: Text(
                          l10n.avatarLayersPreviewLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: !_useAnimatedPreview
                                ? tokens.onSecondaryAction
                                : tokens.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: IeumSpace.s),
                  Expanded(
                    child: PressableBlock(
                      onTap: () => setState(() => _useAnimatedPreview = true),
                      backgroundColor: _useAnimatedPreview
                          ? tokens.primaryAction
                          : tokens.surfaceMuted,
                      borderColor: _useAnimatedPreview
                          ? tokens.primaryActionBorder
                          : tokens.border,
                      borderRadius: IeumRadius.s,
                      padding:
                          const EdgeInsets.symmetric(vertical: IeumSpace.s),
                      child: Center(
                        child: Text(
                          l10n.avatarAnimatedPreviewLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: _useAnimatedPreview
                                ? tokens.onPrimaryAction
                                : tokens.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_useAnimatedPreview) ...[
                const SizedBox(height: IeumSpace.s),
                Row(
                  children: [
                    for (final entry in [
                      (IeumCharacterState.wave, 'Wave'),
                      (IeumCharacterState.cheer, 'Cheer'),
                      (IeumCharacterState.celebrate, 'Celebrate'),
                    ]) ...[
                      if (entry.$1 != IeumCharacterState.wave)
                        const SizedBox(width: IeumSpace.xs),
                      Expanded(
                        child: PressableBlock(
                          onTap: () => setState(() => _previewState = entry.$1),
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
              ],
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
                            () => _previewState = IeumCharacterState.tryOn,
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
                children: AvatarConfig.allowedPresets.map((preset) {
                  final selected = profile.avatarConfig.preset == preset;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.xs,
                      ),
                      child: PressableBlock(
                        onTap: () {
                          controller.selectPreset(preset);
                          setState(
                            () => _previewState = IeumCharacterState.tryOn,
                          );
                        },
                        feedbackType: FeedbackType.avatarPop,
                        backgroundColor:
                            selected ? tokens.surfaceMuted : tokens.surface,
                        borderColor:
                            selected ? tokens.primaryAction : tokens.border,
                        borderWidth:
                            selected ? IeumSpace.xxs : tokens.cardBorderWidth,
                        padding: const EdgeInsets.all(IeumSpace.s),
                        child: Center(
                          child: Image.asset(
                            AssetCatalog.resolve('characters.avatar_$preset'),
                            width: 52,
                            height: 52,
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
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: VoxelAvatarBuilder(
            layers: profile.avatarConfig.layers,
            onChanged: (layers) {
              controller.updateAvatarLayers(layers);
              setState(() => _previewState = IeumCharacterState.tryOn);
            },
          ),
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
    IeumThemeTokens tokens,
    UserProfile profile,
    SrsDeckState deck,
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
