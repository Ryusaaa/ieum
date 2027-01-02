import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_formatted_text.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_typing_bubble.dart';
import 'package:ieum_app/state/tutor_controller.dart';

class TutorMessageBubble extends StatelessWidget {
  const TutorMessageBubble({
    super.key,
    required this.message,
    required this.l10n,
    required this.isStreamingTail,
    required this.isSpeakingThis,
    required this.onPlayVoice,
    required this.onPlaySlow,
    required this.onStopVoice,
    required this.onCheckSpeech,
  });

  static const double _maxBubbleFraction = 0.80;
  static const double _minBubbleWidth = 120;
  static const double _maxBubbleCap = 420;
  static const double _actionTouchTarget = 48;
  static const double _actionIconSize = 20;
  static const double _correctionBorderWidth = 3;

  final TutorMessage message;
  final IeumL10n l10n;
  final bool isStreamingTail;
  final bool isSpeakingThis;
  final VoidCallback onPlayVoice;
  final VoidCallback onPlaySlow;
  final VoidCallback onStopVoice;
  final ValueChanged<String> onCheckSpeech;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final maxBubbleWidth =
        (MediaQuery.sizeOf(context).width * _maxBubbleFraction)
            .clamp(_minBubbleWidth, _maxBubbleCap);

    if (message.isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: IeumSpace.mMinus),
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            constraints: BoxConstraints(maxWidth: maxBubbleWidth),
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.m,
              vertical: IeumSpace.sPlus,
            ),
            decoration: BoxDecoration(
              color: tokens.secondaryAction,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(IeumRadius.l),
                topRight: Radius.circular(IeumRadius.l),
                bottomLeft: Radius.circular(IeumRadius.l),
                bottomRight: Radius.circular(IeumRadius.xs),
              ),
            ),
            child: IeumFormattedText(
              text: message.text,
              style: textTheme.bodyLarge?.copyWith(
                color: tokens.onSecondaryAction,
              ),
            ),
          ),
        ),
      );
    }

    final isWaitingFirstToken = isStreamingTail && message.text.isEmpty;
    final koreanTarget =
        KoreanSpeechNormalizer.extractKoreanPreview(message.text);

    return Padding(
      padding: const EdgeInsets.only(bottom: IeumSpace.mMinus),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          padding: EdgeInsets.fromLTRB(
            IeumSpace.m,
            IeumSpace.mMinus,
            IeumSpace.m,
            isWaitingFirstToken ? IeumSpace.mMinus : IeumSpace.xs,
          ),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(IeumRadius.l),
              topRight: Radius.circular(IeumRadius.l),
              bottomRight: Radius.circular(IeumRadius.l),
              bottomLeft: Radius.circular(IeumRadius.xs),
            ),
          ),
          child: AnimatedSize(
            duration: IeumMotion.typingExpand,
            alignment: Alignment.topLeft,
            curve: IeumMotion.enter,
            child: AnimatedSwitcher(
              duration: IeumMotion.typingFadeOut,
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.topLeft,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              ),
              child: isWaitingFirstToken
                  ? TutorTypingBubble(
                      key: const ValueKey('tutor_typing_cubes'),
                      l10n: l10n,
                    )
                  : _buildAssistantBody(
                      tokens: tokens,
                      textTheme: textTheme,
                      koreanTarget: koreanTarget,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssistantBody({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required String koreanTarget,
  }) {
    final displayText = isStreamingTail
        ? '${message.text} ▍'
        : (message.text.isEmpty ? '…' : message.text);
    final newlineIndex = displayText.indexOf('\n');
    final firstLine = newlineIndex == -1
        ? displayText
        : displayText.substring(0, newlineIndex);
    final restLines = newlineIndex == -1
        ? ''
        : displayText.substring(newlineIndex + 1).trim();
    final firstHasHangul =
        KoreanSpeechNormalizer.extractKoreanPreview(firstLine).isNotEmpty;

    return Column(
      key: const ValueKey('tutor_reply_content'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (firstHasHangul && restLines.isNotEmpty) ...[
          IeumFormattedText(
            text: firstLine,
            style: textTheme.titleMedium?.copyWith(
              color: tokens.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
          IeumFormattedText(
            text: restLines,
            style: textTheme.bodyMedium?.copyWith(
              color: tokens.textSecondary,
            ),
          ),
        ] else
          IeumFormattedText(
            text: displayText,
            style:
                (firstHasHangul ? textTheme.titleMedium : textTheme.bodyMedium)
                    ?.copyWith(
              color: tokens.textPrimary,
              fontWeight: firstHasHangul ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        if (message.feedbackNote != null) ...[
          const SizedBox(height: IeumSpace.s),
          Container(
            padding: const EdgeInsets.only(left: IeumSpace.sPlus),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: tokens.primaryAction,
                  width: _correctionBorderWidth,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tutorCorrectionPrefix,
                  style: textTheme.labelMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: IeumSpace.xxs),
                IeumFormattedText(
                  text: message.feedbackNote!,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (!isStreamingTail && message.citations.isNotEmpty) ...[
          const SizedBox(height: IeumSpace.xs),
          Wrap(
            spacing: IeumSpace.xs,
            runSpacing: IeumSpace.xs,
            children: [
              for (final label in message.citations
                  .map(
                    (c) => c.bookTitle.isEmpty
                        ? c.chapter
                        : '${c.bookTitle} • ${c.chapter}',
                  )
                  .toSet())
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.s,
                    vertical: IeumSpace.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(IeumRadius.s),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Text(
                    '${l10n.tutorBookSourcePrefix}: $label',
                    style: textTheme.labelSmall?.copyWith(
                      color: tokens.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (!isStreamingTail && message.text.isNotEmpty) ...[
          const SizedBox(height: IeumSpace.xs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ActionIconButton(
                label:
                    isSpeakingThis ? l10n.stopVoice : l10n.tutorPlayAudioLabel,
                icon: isSpeakingThis
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_rounded,
                color:
                    isSpeakingThis ? tokens.dangerText : tokens.primaryAction,
                onTap: isSpeakingThis ? onStopVoice : onPlayVoice,
              ),
              _ActionIconButton(
                label: l10n.tutorPlaySlowLabel,
                icon: Icons.schedule_rounded,
                color: tokens.primaryAction,
                onTap: onPlaySlow,
              ),
              if (koreanTarget.isNotEmpty)
                _ActionIconButton(
                  label: l10n.tutorCheckSpeechLabel,
                  icon: Icons.mic_none_rounded,
                  color: tokens.primaryAction,
                  onTap: () => onCheckSpeech(koreanTarget),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(IeumRadius.pill),
        child: SizedBox(
          width: TutorMessageBubble._actionTouchTarget,
          height: TutorMessageBubble._actionTouchTarget,
          child: Icon(
            icon,
            size: TutorMessageBubble._actionIconSize,
            color: color,
          ),
        ),
      ),
    );
  }
}
