import 'package:flutter/material.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_message.dart';
import 'package:ieum_app/state/tutor_controller.dart';

class TutorMessageList extends StatelessWidget {
  const TutorMessageList({
    super.key,
    required this.controller,
    required this.messages,
    required this.l10n,
    required this.isStreaming,
    required this.isVoiceActive,
    required this.speakingMessageIndex,
    required this.showScrollToBottom,
    required this.onScrollToBottom,
    required this.onQuickReply,
    required this.onPlayVoice,
    required this.onPlaySlow,
    required this.onStopVoice,
    required this.onCheckSpeech,
    this.onMetricsChanged,
    this.onScrollNotification,
  });

  static const double _scrollBtnMinHeight = 48;
  static const double _scrollIconSize = 18;
  static const int _maxQuickReplies = 3;

  final ScrollController controller;
  final List<TutorMessage> messages;
  final IeumL10n l10n;
  final bool isStreaming;
  final bool isVoiceActive;
  final int? speakingMessageIndex;
  final bool showScrollToBottom;
  final VoidCallback onScrollToBottom;
  final ValueChanged<String> onQuickReply;
  final void Function(int index, String text) onPlayVoice;
  final void Function(int index, String text) onPlaySlow;
  final VoidCallback onStopVoice;
  final ValueChanged<String> onCheckSpeech;
  final VoidCallback? onMetricsChanged;
  final ValueChanged<ScrollNotification>? onScrollNotification;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final showQuickReplies =
        !isStreaming && messages.isNotEmpty && !messages.last.isUser;
    final itemCount = messages.length + (showQuickReplies ? 1 : 0);

    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (_) {
            onMetricsChanged?.call();
            return false;
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              onScrollNotification?.call(notification);
              return false;
            },
            child: ListView.builder(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(
                IeumSpace.m,
                IeumSpace.mMinus,
                IeumSpace.m,
                IeumSpace.s,
              ),
              itemCount: itemCount,
              itemBuilder: (_, idx) {
                if (idx >= messages.length) {
                  return _QuickReplyRow(
                    chips: l10n.quickReplies.take(_maxQuickReplies).toList(),
                    tokens: tokens,
                    textTheme: textTheme,
                    onTap: onQuickReply,
                  );
                }
                final msg = messages[idx];
                final isLast = idx == messages.length - 1;
                return TutorMessageBubble(
                  message: msg,
                  l10n: l10n,
                  isStreamingTail: isLast && isStreaming,
                  isSpeakingThis: speakingMessageIndex == idx && isVoiceActive,
                  onPlayVoice: () => onPlayVoice(idx, msg.text),
                  onPlaySlow: () => onPlaySlow(idx, msg.text),
                  onStopVoice: onStopVoice,
                  onCheckSpeech: onCheckSpeech,
                );
              },
            ),
          ),
        ),
        if (showScrollToBottom)
          Positioned(
            right: IeumSpace.m,
            bottom: IeumSpace.s,
            child: Semantics(
              button: true,
              label: l10n.tutorScrollToBottomLabel,
              child: Material(
                color: tokens.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  side: BorderSide(color: tokens.border),
                ),
                child: InkWell(
                  onTap: onScrollToBottom,
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: _scrollBtnMinHeight,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.mMinus,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: _scrollIconSize,
                          color: tokens.textPrimary,
                        ),
                        const SizedBox(width: IeumSpace.xxs),
                        Text(
                          l10n.tutorScrollToBottomLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: tokens.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickReplyRow extends StatelessWidget {
  const _QuickReplyRow({
    required this.chips,
    required this.tokens,
    required this.textTheme,
    required this.onTap,
  });

  final List<String> chips;
  final IeumThemeTokens tokens;
  final TextTheme textTheme;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: IeumSpace.s),
      child: Wrap(
        spacing: IeumSpace.s,
        runSpacing: IeumSpace.xs,
        children: [
          for (final chip in chips)
            Material(
              color: tokens.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(IeumRadius.pill),
                side: BorderSide(color: tokens.border),
              ),
              child: InkWell(
                onTap: () => onTap(chip),
                borderRadius: BorderRadius.circular(IeumRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.mMinus,
                    vertical: IeumSpace.s,
                  ),
                  child: Text(
                    chip,
                    style: textTheme.labelMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
