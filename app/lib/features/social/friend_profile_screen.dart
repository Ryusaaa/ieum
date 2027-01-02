import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/social/friend_profile_models.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class FriendProfileScreen extends ConsumerStatefulWidget {
  const FriendProfileScreen({
    super.key,
    required this.username,
    this.summary,
  });

  final String username;
  final SocialFriend? summary;

  @override
  ConsumerState<FriendProfileScreen> createState() =>
      _FriendProfileScreenState();
}

class _FriendProfileScreenState extends ConsumerState<FriendProfileScreen> {
  static const int _avatarCacheSide = 128;
  static const double _avatarSize = 64;

  FriendProfileDetail? _detail;
  Object? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Future<void>(() {
      if (mounted) {
        _load(forceRefresh: false);
      }
    });
  }

  Future<void> _load({required bool forceRefresh}) async {
    final auth = ref.read(authProvider);
    if (auth.isOfflineMode || auth.accessToken.isEmpty) {
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await ref.read(socialProvider.notifier).loadFriendProfile(
            widget.username,
            forceRefresh: forceRefresh,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = err;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final lang = ref.watch(profileProvider.select((p) => p.preferredLanguage));
    final auth = ref.watch(authProvider);
    final l10n = IeumL10n.of(lang);
    final isOffline = auth.isOfflineMode || auth.accessToken.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(tokens, l10n, textTheme, isOffline),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(IeumSpace.m),
                children: [
                  _buildHeaderCard(tokens, l10n, textTheme),
                  const SizedBox(height: IeumSpace.m),
                  if (isOffline)
                    _buildOfflineBanner(tokens, l10n, textTheme)
                  else if (_isLoading && _detail == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: IeumSpace.xl),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null && _detail == null)
                    _buildErrorCard(tokens, l10n, textTheme, _error!)
                  else if (_detail != null)
                    _buildFullStats(tokens, l10n, textTheme, _detail!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    bool isOffline,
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
                context.go(IeumRoutes.socialFeeds);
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
            child: Text(
              l10n.friendProfileTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (!isOffline)
            PressableBlock(
              onTap: _isLoading ? null : () => _load(forceRefresh: true),
              backgroundColor: tokens.surfaceMuted,
              borderColor: tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.all(IeumSpace.s),
              semanticLabel: l10n.friendProfileRefreshLabel,
              child: Icon(
                Icons.refresh_rounded,
                color: tokens.textPrimary,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final detail = _detail;
    final summary = widget.summary;
    final displayName = detail?.displayName.isNotEmpty == true
        ? detail!.displayName
        : (summary?.displayName.isNotEmpty == true
            ? summary!.displayName
            : widget.username);
    final username = detail?.username.isNotEmpty == true
        ? detail!.username
        : widget.username;
    final preset = detail?.avatarConfig.preset ?? 'preset_01';
    final avatarAsset = switch (preset) {
      'preset_02' => AssetCatalog.resolve('characters.avatar_preset_02'),
      'preset_03' => AssetCatalog.resolve('characters.avatar_preset_03'),
      _ => AssetCatalog.resolve('characters.avatar_preset_01'),
    };
    final level = detail?.stats.level ?? summary?.level ?? 1;
    final streak = detail?.stats.streakDays ?? summary?.streakDays ?? 0;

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
          depth: IeumElevation.subtle,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(IeumSpace.xs),
            decoration: BoxDecoration(
              color: tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(IeumRadius.m),
              border: Border.all(color: tokens.border),
            ),
            child: Image.asset(
              avatarAsset,
              width: _avatarSize,
              height: _avatarSize,
              cacheWidth: _avatarCacheSide,
              cacheHeight: _avatarCacheSide,
            ),
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: IeumSpace.xs),
                Wrap(
                  spacing: IeumSpace.xs,
                  runSpacing: IeumSpace.xs,
                  children: [
                    _MetricChip(
                      label: 'Lv.$level • ${l10n.daysLabel(streak)}',
                      tokens: tokens,
                      textTheme: textTheme,
                    ),
                    if (detail != null)
                      _MetricChip(
                        label: l10n
                            .friendProfileTargetLabel(detail.targetTopikLevel),
                        tokens: tokens,
                        textTheme: textTheme,
                      ),
                  ],
                ),
                if (detail != null &&
                    detail.friendsSince.millisecondsSinceEpoch > 0) ...[
                  const SizedBox(height: IeumSpace.xs),
                  Text(
                    l10n.friendProfileSinceLabel(
                      detail.friendsSince
                          .toLocal()
                          .toIso8601String()
                          .split('T')
                          .first,
                    ),
                    style: textTheme.labelSmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(color: tokens.border),
      ),
      child: Text(
        l10n.friendProfileOfflineNotice,
        style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
      ),
    );
  }

  Widget _buildErrorCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    Object err,
  ) {
    final isForbidden = err is ApiException && err.statusCode == 403;
    final isRateLimited = err is ApiException && err.statusCode == 429;
    final message = isForbidden
        ? l10n.friendProfileForbiddenError
        : isRateLimited
            ? l10n.friendProfileRateLimitError
            : l10n.friendProfileLoadError;

    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: textTheme.bodySmall?.copyWith(color: tokens.dangerText),
          ),
          if (!isForbidden) ...[
            const SizedBox(height: IeumSpace.s),
            VoxelButton(
              label: l10n.tutorRetryCta,
              variant: VoxelButtonVariant.primary,
              onTap: () => _load(forceRefresh: true),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFullStats(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    FriendProfileDetail detail,
  ) {
    final stats = detail.stats;
    final rows = [
      (l10n.friendProfileExpLabel, '${stats.exp}'),
      (
        l10n.friendProfileCurrentStreakLabel,
        l10n.daysLabel(stats.streakDays),
      ),
      (
        l10n.friendProfileLongestStreakLabel,
        l10n.daysLabel(stats.longestStreakDays),
      ),
      (l10n.friendProfileTotalCardsLabel, '${stats.totalCards}'),
      (l10n.friendProfileMasteredCardsLabel, '${stats.masteredCards}'),
      (l10n.friendProfileTopikAttemptsLabel, '${stats.topikAttempts}'),
      (l10n.friendProfileAvgScoreLabel, '${stats.avgTopikScore}%'),
      (l10n.friendProfileReadinessLabel, '${stats.readinessPercent}%'),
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
          depth: IeumElevation.subtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.friendProfileStatsTitle, style: textTheme.titleSmall),
          const SizedBox(height: IeumSpace.s),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: IeumSpace.m, color: tokens.border),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ),
                Text(
                  rows[i].$2,
                  style: textTheme.labelLarge?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.tokens,
    required this.textTheme,
  });

  final String label;
  final IeumThemeTokens tokens;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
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
        label,
        style: textTheme.labelSmall?.copyWith(
          color: tokens.onBadgeAccent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
