import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class SocialFeedsScreen extends ConsumerStatefulWidget {
  const SocialFeedsScreen({super.key});

  @override
  ConsumerState<SocialFeedsScreen> createState() => _SocialFeedsScreenState();
}

class _SocialFeedsScreenState extends ConsumerState<SocialFeedsScreen> {
  final TextEditingController _friendController = TextEditingController();
  final TextEditingController _postController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future<void>(() {
      if (mounted) {
        ref.read(socialProvider.notifier).syncFromBackend();
      }
    });
  }

  @override
  void dispose() {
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
        .publishFeed(_postController.text);
    if (ok && mounted) {
      IeumFeedback.play(FeedbackType.complete);
      _postController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final social = ref.watch(socialProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.socialFeedsTitle),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () {
            IeumFeedback.play(FeedbackType.tap);
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(IeumRoutes.profile);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(IeumSpace.m),
        children: [
          PressableBlock(
            backgroundColor: tokens.bannerBackground,
            borderColor: tokens.bannerBorder,
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Row(
              children: [
                Image.asset(
                  AssetCatalog.resolve('ui.icon.friends'),
                  width: IeumSpace.xxl,
                  height: IeumSpace.xxl,
                ),
                const SizedBox(width: IeumSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        style: textTheme.titleMedium?.copyWith(
                          color: tokens.onBannerPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.usernameTag(profile.effectiveUsername),
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.onBannerAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.addFriendTitle, style: textTheme.titleSmall),
                const SizedBox(height: IeumSpace.s),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _friendController,
                        decoration: InputDecoration(
                          hintText: l10n.addFriendHint,
                          filled: true,
                          fillColor: tokens.surfaceMuted,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: IeumSpace.m,
                            vertical: IeumSpace.s,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(IeumRadius.s),
                            borderSide: BorderSide(color: tokens.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(IeumRadius.s),
                            borderSide: BorderSide(
                              color: tokens.textPrimary,
                              width: IeumSpace.xxs,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: IeumSpace.s),
                    VoxelButton(
                      label: l10n.addFriendCta,
                      variant: VoxelButtonVariant.primary,
                      isLoading: social.isBusy,
                      onTap: social.isBusy ? null : _addFriend,
                    ),
                  ],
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
                const SizedBox(height: IeumSpace.m),
                Text(
                  '${l10n.friendListTitle} (${social.friends.length})',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: IeumSpace.xs),
                for (final friend in social.friends) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: IeumSpace.xs),
                    padding: const EdgeInsets.all(IeumSpace.s),
                    decoration: BoxDecoration(
                      color: tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          AssetCatalog.resolve('characters.avatar_preset_02'),
                          width: 34,
                          height: 34,
                        ),
                        const SizedBox(width: IeumSpace.s),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${friend.displayName} (@${friend.username})',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Lv.${friend.level} • ${l10n.daysLabel(friend.streakDays)}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.feedTimelineTitle, style: textTheme.titleSmall),
                const SizedBox(height: IeumSpace.s),
                TextField(
                  controller: _postController,
                  decoration: InputDecoration(
                    hintText: l10n.feedComposerHint,
                    filled: true,
                    fillColor: tokens.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.m,
                      vertical: IeumSpace.s,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      borderSide: BorderSide(color: tokens.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      borderSide: BorderSide(
                        color: tokens.textPrimary,
                        width: IeumSpace.xxs,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: IeumSpace.s),
                VoxelButton(
                  label: l10n.postFeedCta,
                  variant: VoxelButtonVariant.secondary,
                  expand: true,
                  onTap: _publishPost,
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          for (final post in social.posts) ...[
            PressableBlock(
              padding: const EdgeInsets.all(IeumSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${post.displayName} • @${post.username}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tokens.textSecondary,
                    ),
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
                    child: Text(
                      '${l10n.cheerAction} (${post.cheers})',
                      style: TextStyle(
                        fontSize: IeumTypography.captionSize,
                        fontWeight: FontWeight.w700,
                        color: post.cheeredByMe
                            ? tokens.onBadgeAccent
                            : tokens.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: IeumSpace.s),
          ],
        ],
      ),
    );
  }
}
