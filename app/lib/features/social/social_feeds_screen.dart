import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/social/friend_profile_screen.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

enum _SocialTab { feed, friends, weekly }

class SocialFeedsScreen extends ConsumerStatefulWidget {
  const SocialFeedsScreen({super.key});

  @override
  ConsumerState<SocialFeedsScreen> createState() => _SocialFeedsScreenState();
}

class _SocialFeedsScreenState extends ConsumerState<SocialFeedsScreen> {
  final TextEditingController _friendController = TextEditingController();
  final TextEditingController _postController = TextEditingController();
  late final SocialController _socialController;
  String _selectedPostType = 'note';
  _SocialTab _tab = _SocialTab.feed;

  @override
  void initState() {
    super.initState();
    _socialController = ref.read(socialProvider.notifier);
    Future<void>(() {
      if (mounted) {
        _socialController.syncFromBackend();
        _socialController.connectRealtime();
      }
    });
  }

  @override
  void dispose() {
    _socialController.disconnectRealtime();
    _friendController.dispose();
    _postController.dispose();
    super.dispose();
  }

  Future<void> _addFriend() async {
    final ok = await ref
        .read(socialProvider.notifier)
        .addFriendByUsername(_friendController.text);
    if (ok && mounted) {
      IeumFeedback.play(FeedbackType.correct);
      _friendController.clear();
    } else {
      IeumFeedback.play(FeedbackType.error);
    }
  }

  Future<void> _publishPost() async {
    final ok = await ref
        .read(socialProvider.notifier)
        .publishFeed(_postController.text, postType: _selectedPostType);
    if (ok && mounted) {
      IeumFeedback.play(FeedbackType.complete);
      _postController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final preferredLanguage = ref.watch(
      profileProvider.select((p) => p.preferredLanguage),
    );
    final profile = ref.read(profileProvider);
    final social = ref.watch(socialProvider);
    final l10n = IeumL10n.of(preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(tokens, profile, social, l10n, textTheme),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                IeumSpace.m,
                IeumSpace.s,
                IeumSpace.m,
                0,
              ),
              child: _buildSocialTabs(tokens, l10n),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(IeumSpace.m),
                children: [
                  if (social.incomingRequests.isNotEmpty) ...[
                    _buildIncomingRequestsSection(
                      tokens,
                      social.incomingRequests,
                      social.isBusy,
                      l10n,
                      textTheme,
                    ),
                    const SizedBox(height: IeumSpace.m),
                  ],
                  if (_tab == _SocialTab.feed) ...[
                    _buildComposerCard(tokens, l10n, textTheme),
                    const SizedBox(height: IeumSpace.m),
                    if (social.posts.isEmpty)
                      PressableBlock(
                        padding: const EdgeInsets.all(IeumSpace.m),
                        child: Text(
                          l10n.socialEmptyFeeds,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                      )
                    else
                      for (final post in social.posts) ...[
                        _buildFeedCard(tokens, post, l10n, textTheme),
                        const SizedBox(height: IeumSpace.s),
                      ],
                  ] else if (_tab == _SocialTab.friends) ...[
                    _buildFriendSection(tokens, social, l10n, textTheme),
                    const SizedBox(height: IeumSpace.m),
                    PressableBlock(
                      key: const ValueKey('social_open_add_friend'),
                      onTap: () => context.push(IeumRoutes.addFriend),
                      backgroundColor: tokens.primaryAction,
                      borderColor: tokens.primaryActionBorder,
                      borderRadius: IeumRadius.s,
                      padding: const EdgeInsets.symmetric(
                        vertical: IeumSpace.mMinus,
                      ),
                      child: Center(
                        child: Text(
                          l10n.socialAddFriendCta,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: tokens.onPrimaryAction,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    _buildWeeklyBoard(tokens, profile, social, l10n, textTheme),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialTabs(IeumThemeTokens tokens, IeumL10n l10n) {
    final tabs = [
      (_SocialTab.feed, l10n.socialTabFeed),
      (_SocialTab.friends, l10n.socialTabFriends),
      (_SocialTab.weekly, l10n.socialTabWeekly),
    ];
    return Row(
      children: [
        for (var i = 0; i < tabs.length; i++) ...[
          if (i > 0) const SizedBox(width: IeumSpace.s),
          Expanded(
            child: PressableBlock(
              key: ValueKey('social_tab_${tabs[i].$1.name}'),
              onTap: () => setState(() => _tab = tabs[i].$1),
              backgroundColor:
                  _tab == tabs[i].$1 ? tokens.selectedFill : tokens.surface,
              borderColor:
                  _tab == tabs[i].$1 ? tokens.selectedBorder : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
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

  void _openFriendProfile(SocialFriend friend) {
    IeumFeedback.play(FeedbackType.tap);
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      context.push(IeumRoutes.friendProfilePath(friend.username),
          extra: friend);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FriendProfileScreen(
          username: friend.username,
          summary: friend,
        ),
      ),
    );
  }

  Widget _buildWeeklyBoard(
    IeumThemeTokens tokens,
    UserProfile profile,
    SocialState social,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final entries = [
      (
        name: profile.displayName,
        username: profile.effectiveUsername,
        level: profile.stats.level,
        streak: profile.stats.streakDays,
        friend: null as SocialFriend?,
      ),
      for (final f in social.acceptedFriends)
        (
          name: f.displayName,
          username: f.username,
          level: f.level,
          streak: f.streakDays,
          friend: f as SocialFriend?,
        ),
    ]..sort((a, b) => b.level.compareTo(a.level));

    if (entries.isEmpty) {
      return PressableBlock(
        padding: const EdgeInsets.all(IeumSpace.m),
        child: Text(l10n.socialEmptyFriends, style: textTheme.bodySmall),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          PressableBlock(
            onTap: entries[i].friend == null
                ? null
                : () => _openFriendProfile(entries[i].friend!),
            padding: const EdgeInsets.all(IeumSpace.sPlus),
            child: Row(
              children: [
                Text(
                  '#${i + 1}',
                  style: textTheme.titleSmall?.copyWith(
                    color: tokens.primaryAction,
                  ),
                ),
                const SizedBox(width: IeumSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entries[i].name,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '@${entries[i].username}',
                        style: textTheme.labelSmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Lv.${entries[i].level} • ${l10n.daysLabel(entries[i].streak)}',
                  style: textTheme.labelMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
        ],
      ],
    );
  }

  Widget _buildTopBar(
    IeumThemeTokens tokens,
    UserProfile profile,
    SocialState social,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.sPlus,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(
          bottom: BorderSide(
            color: tokens.border,
            width: tokens.cardBorderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          PressableBlock(
            onTap: () {
              IeumFeedback.play(FeedbackType.tap);
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(IeumRoutes.profile);
              }
            },
            backgroundColor: tokens.surfaceMuted,
            borderColor: tokens.border,
            borderRadius: IeumRadius.s,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: 'Back',
            child: Icon(Icons.arrow_back, color: tokens.textPrimary, size: 18),
          ),
          const SizedBox(width: IeumSpace.sPlus),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.socialFeedsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.usernameTag(profile.effectiveUsername),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: IeumSpace.s),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.sPlus,
              vertical: IeumSpace.xs,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: IeumSpace.xsPlus,
                  height: IeumSpace.xsPlus,
                  decoration: BoxDecoration(
                    color: social.isLiveConnected
                        ? tokens.onSuccessFill
                        : tokens.textSecondary,
                    borderRadius: BorderRadius.circular(IeumRadius.pill),
                  ),
                ),
                const SizedBox(width: IeumSpace.xs),
                Text(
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomingRequestsSection(
    IeumThemeTokens tokens,
    List<SocialFriend> requests,
    bool isBusy,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child:
                  Text(l10n.friendRequestsTitle, style: textTheme.titleSmall),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.s,
                vertical: IeumSpace.xxs,
              ),
              decoration: BoxDecoration(
                color: tokens.primaryAction,
                borderRadius: BorderRadius.circular(IeumRadius.pill),
              ),
              child: Text(
                '${requests.length}',
                style: TextStyle(
                  fontSize: IeumTypography.microSize,
                  fontWeight: FontWeight.w700,
                  color: tokens.onPrimaryAction,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: IeumSpace.s),
        for (final req in requests) ...[
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.sPlus),
            child: Row(
              children: [
                Image.asset(
                  AssetCatalog.resolve('characters.avatar_preset_01'),
                  width: 36,
                  height: 36,
                ),
                const SizedBox(width: IeumSpace.sPlus),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${req.displayName} (@${req.username})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.incomingRequestSubtitle,
                        style: textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: IeumSpace.xs),
                PressableBlock(
                  onTap: isBusy
                      ? null
                      : () async {
                          final ok = await ref
                              .read(socialProvider.notifier)
                              .respondFriendRequest(
                                username: req.username,
                                accept: true,
                              );
                          if (ok) {
                            IeumFeedback.play(FeedbackType.correct);
                          }
                        },
                  backgroundColor: tokens.successFill,
                  borderColor: tokens.successBorder,
                  borderRadius: IeumRadius.s,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.sPlus,
                    vertical: IeumSpace.xsPlus,
                  ),
                  child: Text(
                    l10n.acceptFriendCta,
                    style: TextStyle(
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w700,
                      color: tokens.onSuccessFill,
                    ),
                  ),
                ),
                const SizedBox(width: IeumSpace.xs),
                PressableBlock(
                  onTap: isBusy
                      ? null
                      : () async {
                          final ok = await ref
                              .read(socialProvider.notifier)
                              .respondFriendRequest(
                                username: req.username,
                                accept: false,
                              );
                          if (ok) {
                            IeumFeedback.play(FeedbackType.tap);
                          }
                        },
                  backgroundColor: tokens.surfaceMuted,
                  borderColor: tokens.border,
                  borderRadius: IeumRadius.s,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.sPlus,
                    vertical: IeumSpace.xsPlus,
                  ),
                  child: Text(
                    l10n.declineFriendCta,
                    style: TextStyle(
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w700,
                      color: tokens.dangerText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
        ],
      ],
    );
  }

  Widget _buildFriendSection(
    IeumThemeTokens tokens,
    SocialState social,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    const avatarIds = [
      'characters.avatar_preset_01',
      'characters.avatar_preset_02',
      'characters.avatar_preset_03',
    ];
    final visibleFriends = [
      ...social.acceptedFriends,
      ...social.outgoingRequests,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.addFriendTitle, style: textTheme.titleSmall),
            ),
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
                '${social.acceptedFriends.length} ${l10n.friendListTitle}',
                style: TextStyle(
                  fontSize: IeumTypography.microSize,
                  fontWeight: FontWeight.w700,
                  color: tokens.onBadgeAccent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: IeumSpace.s),
        Container(
          padding: const EdgeInsets.fromLTRB(
            IeumSpace.sPlus,
            IeumSpace.xs,
            IeumSpace.xs,
            IeumSpace.xs,
          ),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(IeumRadius.m),
            border: Border.all(
              color: tokens.border,
              width: tokens.cardBorderWidth,
            ),
            boxShadow: IeumShadows.blockLip(
              color: tokens.border,
              depth: IeumElevation.subtle,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.alternate_email_rounded,
                size: 18,
                color: tokens.textSecondary,
              ),
              const SizedBox(width: IeumSpace.xs),
              Expanded(
                child: TextField(
                  controller: _friendController,
                  onSubmitted: (_) => social.isBusy ? null : _addFriend(),
                  decoration: InputDecoration(
                    hintText: l10n.addFriendHint,
                    hintStyle: TextStyle(color: tokens.textSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: IeumSpace.s,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: IeumSpace.xs),
              PressableBlock(
                onTap: social.isBusy ? null : _addFriend,
                backgroundColor: tokens.primaryAction,
                borderColor: tokens.primaryActionBorder,
                shadowColor: tokens.primaryActionBorder,
                shadowDepth: IeumElevation.subtle,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.s,
                ),
                child: Text(
                  l10n.addFriendCta,
                  style: TextStyle(
                    fontSize: IeumTypography.captionSize,
                    fontWeight: FontWeight.w700,
                    color: tokens.onPrimaryAction,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (social.errorMessage != null) ...[
          const SizedBox(height: IeumSpace.xs),
          Text(
            social.errorMessage!,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.dangerText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: IeumSpace.sPlus),
        if (visibleFriends.isEmpty)
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Text(
              l10n.socialEmptyFriends,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          )
        else
          SizedBox(
            height: 126,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: visibleFriends.length,
              separatorBuilder: (_, __) => const SizedBox(width: IeumSpace.s),
              itemBuilder: (_, idx) {
                final friend = visibleFriends[idx];
                final avatarId = avatarIds[idx % avatarIds.length];
                return PressableBlock(
                  onTap: friend.isAccepted
                      ? () => _openFriendProfile(friend)
                      : null,
                  backgroundColor: tokens.surface,
                  borderColor: tokens.border,
                  borderRadius: IeumRadius.m,
                  padding: const EdgeInsets.all(IeumSpace.s),
                  child: SizedBox(
                    width: 102,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(IeumSpace.xxs),
                          decoration: BoxDecoration(
                            color: tokens.surfaceMuted,
                            borderRadius: BorderRadius.circular(IeumRadius.s),
                            border: Border.all(color: tokens.border),
                          ),
                          child: Image.asset(
                            AssetCatalog.resolve(avatarId),
                            width: 36,
                            height: 36,
                            cacheWidth: 72,
                            cacheHeight: 72,
                          ),
                        ),
                        const SizedBox(height: IeumSpace.xs),
                        Text(
                          friend.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: tokens.textPrimary,
                          ),
                        ),
                        Text(
                          '@${friend.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(height: IeumSpace.xxs),
                        Text(
                          friend.isOutgoingRequest
                              ? l10n.pendingRequestLabel
                              : 'Lv.${friend.level} • ${l10n.daysLabel(friend.streakDays)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: friend.isOutgoingRequest
                                ? tokens.textSecondary
                                : tokens.primaryAction,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildComposerCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final postTypes = [
      ('note', l10n.feedTypeNote),
      ('streak', l10n.feedTypeStreak),
      ('milestone', l10n.feedTypeMilestone),
    ];
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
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
          Row(
            children: [
              _dot(tokens.primaryAction),
              const SizedBox(width: IeumSpace.xs),
              _dot(tokens.badgeAccent),
              const SizedBox(width: IeumSpace.xs),
              _dot(tokens.successFill),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child:
                    Text(l10n.feedTimelineTitle, style: textTheme.titleSmall),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          Wrap(
            spacing: IeumSpace.xs,
            children: postTypes.map((entry) {
              final active = _selectedPostType == entry.$1;
              return PressableBlock(
                onTap: () => setState(() => _selectedPostType = entry.$1),
                backgroundColor:
                    active ? tokens.secondaryAction : tokens.surfaceMuted,
                borderColor:
                    active ? tokens.secondaryActionBorder : tokens.border,
                borderRadius: IeumRadius.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.sPlus,
                  vertical: IeumSpace.xs,
                ),
                child: Text(
                  entry.$2,
                  style: TextStyle(
                    fontSize: IeumTypography.microSize,
                    fontWeight: FontWeight.w700,
                    color:
                        active ? tokens.onSecondaryAction : tokens.textPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: IeumSpace.s),
          TextField(
            controller: _postController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: l10n.feedComposerHint,
              hintStyle: TextStyle(color: tokens.textSecondary),
              filled: true,
              fillColor: tokens.surfaceMuted,
              contentPadding: const EdgeInsets.all(IeumSpace.sPlus),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(IeumRadius.m),
                borderSide: BorderSide(color: tokens.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(IeumRadius.m),
                borderSide: BorderSide(
                  color: tokens.textPrimary,
                  width: IeumSpace.xxs,
                ),
              ),
            ),
          ),
          const SizedBox(height: IeumSpace.s),
          Align(
            alignment: Alignment.centerRight,
            child: PressableBlock(
              onTap: _publishPost,
              backgroundColor: tokens.primaryAction,
              borderColor: tokens.primaryActionBorder,
              shadowColor: tokens.primaryActionBorder,
              shadowDepth: IeumElevation.subtle,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.sPlus,
              ),
              child: Text(
                l10n.postFeedCta,
                style: TextStyle(
                  fontSize: IeumTypography.captionSize,
                  fontWeight: FontWeight.w700,
                  color: tokens.onPrimaryAction,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedCard(
    IeumThemeTokens tokens,
    SocialFeedPost post,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final railColor = switch (post.postType) {
      'milestone' => tokens.primaryAction,
      'streak' => tokens.badgeAccent,
      _ => tokens.successFill,
    };
    final tagLabel = switch (post.postType) {
      'milestone' => l10n.feedTypeMilestone,
      'streak' => l10n.feedTypeStreak,
      _ => l10n.feedTypeNote,
    };

    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: IeumSpace.xs,
              decoration: BoxDecoration(
                color: railColor,
                borderRadius: BorderRadius.circular(IeumRadius.pill),
              ),
            ),
            const SizedBox(width: IeumSpace.sPlus),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${post.displayName} • @${post.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: IeumSpace.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: IeumSpace.s,
                          vertical: IeumSpace.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.surfaceMuted,
                          borderRadius: BorderRadius.circular(IeumRadius.pill),
                          border: Border.all(color: tokens.border),
                        ),
                        child: Text(
                          tagLabel,
                          style: textTheme.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: IeumSpace.xs),
                  Text(post.body, style: textTheme.bodyMedium),
                  const SizedBox(height: IeumSpace.s),
                  PressableBlock(
                    onTap: () =>
                        ref.read(socialProvider.notifier).toggleCheer(post.id),
                    backgroundColor: post.cheeredByMe
                        ? tokens.badgeAccent
                        : tokens.surfaceMuted,
                    borderColor: post.cheeredByMe
                        ? tokens.badgeAccentBorder
                        : tokens.border,
                    borderRadius: IeumRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.m,
                      vertical: IeumSpace.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 16,
                          color: post.cheeredByMe
                              ? tokens.onBadgeAccent
                              : tokens.primaryAction,
                        ),
                        const SizedBox(width: IeumSpace.xs),
                        Text(
                          '${l10n.cheerAction} (${post.cheers})',
                          style: TextStyle(
                            fontSize: IeumTypography.captionSize,
                            fontWeight: FontWeight.w700,
                            color: post.cheeredByMe
                                ? tokens.onBadgeAccent
                                : tokens.textPrimary,
                          ),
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
}
