import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  static const double _passportAvatarSize = 108;
  static const double _topikBadgeSize = 28;

  IeumCharacterState _previewState = IeumCharacterState.idle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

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
              l10n: l10n,
              textTheme: textTheme,
            ),
            const SizedBox(height: IeumSpace.m),
            _ProfileHubMenuTile(
              key: const ValueKey('profile_menu_cosmetics'),
              icon: Icons.checkroom_outlined,
              title: l10n.profileEditCosmetics,
              subtitle: l10n.profileEditCosmeticsSub,
              onTap: () => context.push(IeumRoutes.avatarCosmetics),
            ),
            const SizedBox(height: IeumSpace.s),
            _ProfileHubMenuTile(
              key: const ValueKey('profile_menu_stats'),
              icon: Icons.bar_chart_rounded,
              title: l10n.profileStatsMenu,
              subtitle: l10n.profileStatsMenuSub,
              onTap: () => context.push(IeumRoutes.stats),
            ),
            const SizedBox(height: IeumSpace.s),
            _ProfileHubMenuTile(
              key: const ValueKey('profile_menu_friends'),
              icon: Icons.group_outlined,
              title: l10n.friendsQuickLink,
              subtitle: l10n.profileFriendsMenuSub,
              onTap: () => context.push(IeumRoutes.socialFeeds),
            ),
            const SizedBox(height: IeumSpace.s),
            _ProfileHubMenuTile(
              key: const ValueKey('profile_menu_room'),
              icon: Icons.weekend_outlined,
              title: l10n.voxelRoomTitle,
              subtitle: l10n.profileRoomMenuSub,
              onTap: () => context.push(IeumRoutes.voxelRoom),
            ),
            const SizedBox(height: IeumSpace.s),
            _ProfileHubMenuTile(
              key: const ValueKey('profile_menu_settings'),
              icon: Icons.settings_outlined,
              title: l10n.settingsTitle,
              subtitle: l10n.profileSettingsMenuSub,
              onTap: () => context.push(IeumRoutes.settings),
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
}

class _ProfileHubMenuTile extends StatelessWidget {
  const _ProfileHubMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    return PressableBlock(
      onTap: onTap,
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(IeumRadius.s),
              border: Border.all(color: tokens.border),
            ),
            child: Icon(icon, color: tokens.textPrimary, size: 22),
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: IeumSpace.xxs),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: tokens.textSecondary),
        ],
      ),
    );
  }
}
