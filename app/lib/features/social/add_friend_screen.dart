import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_top_bar.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/state/session_controller.dart';

class AddFriendScreen extends ConsumerStatefulWidget {
  const AddFriendScreen({super.key});

  @override
  ConsumerState<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends ConsumerState<AddFriendScreen> {
  final TextEditingController _usernameController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    final ok = await ref
        .read(socialProvider.notifier)
        .addFriendByUsername(_usernameController.text);
    if (!mounted) {
      return;
    }
    if (ok) {
      IeumFeedback.play(FeedbackType.correct);
      _usernameController.clear();
    } else {
      IeumFeedback.play(FeedbackType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final preferredLanguage = ref.watch(
      profileProvider.select((p) => p.preferredLanguage),
    );
    final social = ref.watch(socialProvider);
    final l10n = IeumL10n.of(preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IeumTopBar(title: l10n.addFriendTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(IeumSpace.m),
                children: [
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
                      border: Border.all(color: tokens.border),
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
                            key: const ValueKey('add_friend_username_input'),
                            controller: _usernameController,
                            onSubmitted: (_) =>
                                social.isBusy ? null : _sendRequest(),
                            decoration: InputDecoration(
                              hintText: l10n.addFriendHint,
                              hintStyle: TextStyle(color: tokens.textSecondary),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: IeumSpace.xs),
                        PressableBlock(
                          key: const ValueKey('add_friend_send_btn'),
                          onTap: social.isBusy ? null : _sendRequest,
                          backgroundColor: tokens.primaryAction,
                          borderColor: tokens.primaryActionBorder,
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
                  const SizedBox(height: IeumSpace.m),
                  Text(l10n.friendRequestsTitle, style: textTheme.titleSmall),
                  const SizedBox(height: IeumSpace.s),
                  if (social.incomingRequests.isEmpty)
                    PressableBlock(
                      padding: const EdgeInsets.all(IeumSpace.m),
                      child: Text(
                        l10n.socialEmptyFriends,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    )
                  else
                    for (final req in social.incomingRequests) ...[
                      PressableBlock(
                        padding: const EdgeInsets.all(IeumSpace.sPlus),
                        child: Row(
                          children: [
                            Image.asset(
                              AssetCatalog.resolve(
                                  'characters.avatar_preset_01'),
                              width: 36,
                              height: 36,
                            ),
                            const SizedBox(width: IeumSpace.sPlus),
                            Expanded(
                              child: Text(
                                '${req.displayName} (@${req.username})',
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            PressableBlock(
                              onTap: social.isBusy
                                  ? null
                                  : () => ref
                                      .read(socialProvider.notifier)
                                      .respondFriendRequest(
                                        username: req.username,
                                        accept: true,
                                      ),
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
                              onTap: social.isBusy
                                  ? null
                                  : () => ref
                                      .read(socialProvider.notifier)
                                      .respondFriendRequest(
                                        username: req.username,
                                        accept: false,
                                      ),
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
                  const SizedBox(height: IeumSpace.m),
                  Text(l10n.socialOutgoingTitle, style: textTheme.titleSmall),
                  const SizedBox(height: IeumSpace.s),
                  if (social.outgoingRequests.isEmpty)
                    PressableBlock(
                      padding: const EdgeInsets.all(IeumSpace.m),
                      child: Text(
                        l10n.socialEmptyOutgoing,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    )
                  else
                    for (final out in social.outgoingRequests) ...[
                      PressableBlock(
                        padding: const EdgeInsets.all(IeumSpace.sPlus),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${out.displayName} (@${out.username})',
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: IeumSpace.s,
                                vertical: IeumSpace.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.surfaceMuted,
                                borderRadius:
                                    BorderRadius.circular(IeumRadius.pill),
                                border: Border.all(color: tokens.border),
                              ),
                              child: Text(
                                l10n.pendingRequestLabel,
                                style: textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xs),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
