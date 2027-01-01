import 'package:flutter/material.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';

class TutorComposer extends StatelessWidget {
  const TutorComposer({
    super.key,
    required this.controller,
    required this.l10n,
    required this.isStreaming,
    required this.isListening,
    required this.canRetry,
    required this.onChanged,
    required this.onSubmit,
    required this.onToggleMic,
    this.statusMessage,
    this.onRetry,
  });

  static const double _touchTarget = 48;
  static const double _micIconSize = 28;
  static const double _sendIconSize = 22;
  static const double _retryMinHeight = 44;

  final TextEditingController controller;
  final IeumL10n l10n;
  final bool isStreaming;
  final bool isListening;
  final bool canRetry;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;
  final VoidCallback onToggleMic;
  final String? statusMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final showStatusStrip =
        (statusMessage != null && statusMessage!.trim().isNotEmpty) || canRetry;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.xs,
        IeumSpace.m,
        IeumSpace.sPlus,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showStatusStrip) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.mMinus,
                vertical: IeumSpace.xs,
              ),
              decoration: BoxDecoration(
                color: tokens.surface,
                borderRadius: BorderRadius.circular(IeumRadius.m),
                border: Border.all(color: tokens.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      statusMessage?.trim().isNotEmpty == true
                          ? statusMessage!
                          : l10n.tutorErrorGeneric,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                  if (canRetry && onRetry != null) ...[
                    const SizedBox(width: IeumSpace.s),
                    InkWell(
                      onTap: onRetry,
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: _retryMinHeight,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: IeumSpace.s,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.tutorRetryCta,
                          style: textTheme.labelMedium?.copyWith(
                            color: tokens.primaryAction,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: IeumSpace.xs),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    IeumSpace.m,
                    IeumSpace.xxs,
                    IeumSpace.xs,
                    IeumSpace.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    borderRadius: BorderRadius.circular(IeumRadius.pill),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          minLines: 1,
                          maxLines: 4,
                          onChanged: (_) => onChanged(),
                          onSubmitted: isStreaming ? null : (_) => onSubmit(),
                          decoration: InputDecoration(
                            hintText: l10n.tutorPlaceholder,
                            hintStyle: TextStyle(color: tokens.textSecondary),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: IeumSpace.sPlus,
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: l10n.tutorDictateLabel,
                        child: InkWell(
                          onTap: onToggleMic,
                          borderRadius: BorderRadius.circular(IeumRadius.pill),
                          child: Container(
                            width: _touchTarget,
                            height: _touchTarget,
                            decoration: isListening
                                ? BoxDecoration(
                                    color: tokens.surfaceMuted,
                                    borderRadius:
                                        BorderRadius.circular(IeumRadius.pill),
                                  )
                                : null,
                            alignment: Alignment.center,
                            child: AnimatedVoxelIcon(
                              assetId: 'ui.icon.mic',
                              size: _micIconSize,
                              playing: isListening,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (_, value, __) {
                  final canSend = value.text.trim().isNotEmpty && !isStreaming;
                  return Semantics(
                    button: true,
                    enabled: canSend,
                    label: l10n.sendLabel,
                    child: Material(
                      color:
                          canSend ? tokens.primaryAction : tokens.surfaceMuted,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(IeumRadius.pill),
                        side: canSend
                            ? BorderSide.none
                            : BorderSide(color: tokens.border),
                      ),
                      child: InkWell(
                        onTap: canSend ? onSubmit : null,
                        borderRadius: BorderRadius.circular(IeumRadius.pill),
                        child: SizedBox(
                          width: _touchTarget,
                          height: _touchTarget,
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            size: _sendIconSize,
                            color: canSend
                                ? tokens.onPrimaryAction
                                : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
