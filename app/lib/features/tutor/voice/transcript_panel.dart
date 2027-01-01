import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/tutor/voice/tutor_turns_client.dart';
import 'package:ieum_app/state/tutor_controller.dart';

class TranscriptPanel extends StatelessWidget {
  const TranscriptPanel({
    super.key,
    required this.messages,
    required this.liveTranscript,
    required this.l10n,
    required this.onReplayKorean,
    this.lastCorrection,
  });

  final List<TutorMessage> messages;
  final String liveTranscript;
  final IeumL10n l10n;
  final void Function(String korean) onReplayKorean;
  final TutorCorrectionCard? lastCorrection;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(IeumSpace.sPlus),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (liveTranscript.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(IeumSpace.s),
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: Border.all(color: tokens.border),
              ),
              child: Text(
                liveTranscript,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: IeumSpace.s),
          ],
          if (lastCorrection != null &&
              lastCorrection!.explanationId.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(IeumSpace.s),
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: Border.all(color: tokens.badgeAccentBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (lastCorrection!.exampleKo.isNotEmpty)
                    Text(
                      lastCorrection!.exampleKo,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  Text(
                    lastCorrection!.explanationId,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: IeumSpace.s),
          ],
          if (messages.isEmpty)
            Text(
              l10n.tutorOrbIdleHint,
              style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: messages.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: IeumSpace.xs),
                itemBuilder: (_, index) {
                  final msg = messages[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${msg.isUser ? "Kamu" : "Ieum"}: ${msg.text}',
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.textPrimary,
                            fontWeight:
                                msg.isUser ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (!msg.isUser)
                        PressableBlock(
                          onTap: () => onReplayKorean(msg.text),
                          backgroundColor: tokens.surfaceMuted,
                          borderColor: tokens.border,
                          borderRadius: IeumRadius.s,
                          padding: const EdgeInsets.all(IeumSpace.xs),
                          semanticLabel: l10n.playVoiceOver,
                          child: Image.asset(
                            AssetCatalog.resolve('ui.icon.speaker'),
                            width: 16,
                            height: 16,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
