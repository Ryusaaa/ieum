import 'package:flutter/material.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';

Future<void> showPracticeFeedbackPopup({
  required BuildContext context,
  required bool isCorrect,
  required String title,
  required String explanation,
  String continueLabel = 'Lanjut',
  int expAwarded = 0,
}) {
  final reduceMotion = MotionScope.of(context).reduceMotion;
  final duration =
      reduceMotion ? Duration.zero : const Duration(milliseconds: 240);

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: continueLabel,
    barrierColor: IeumColors.scrim,
    transitionDuration: duration,
    pageBuilder: (dialogContext, _, __) {
      return _PracticeFeedbackDialog(
        isCorrect: isCorrect,
        title: title,
        explanation: explanation,
        continueLabel: continueLabel,
        expAwarded: expAwarded,
      );
    },
    transitionBuilder: (dialogContext, animation, _, child) {
      if (reduceMotion) {
        return child;
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

class _PracticeFeedbackDialog extends StatelessWidget {
  const _PracticeFeedbackDialog({
    required this.isCorrect,
    required this.title,
    required this.explanation,
    required this.continueLabel,
    required this.expAwarded,
  });

  final bool isCorrect;
  final String title;
  final String explanation;
  final String continueLabel;
  final int expAwarded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final badgeBg = isCorrect ? tokens.successFill : tokens.dangerFill;
    final badgeBorder = isCorrect ? tokens.successBorder : tokens.dangerBorder;
    final badgeFg = isCorrect ? tokens.onSuccessFill : tokens.onDangerFill;
    final icon =
        isCorrect ? Icons.check_circle_outline_rounded : Icons.cancel_outlined;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(IeumSpace.l),
          child: Material(
            color: tokens.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(IeumRadius.l),
              side: BorderSide(
                color: badgeBorder,
                width: tokens.cardBorderWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(IeumSpace.l),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(IeumSpace.s),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(IeumRadius.m),
                          border: Border.all(
                            color: badgeBorder,
                            width: IeumElevation.subtle,
                          ),
                        ),
                        child: Icon(icon, color: badgeFg, size: IeumSpace.l),
                      ),
                      const SizedBox(width: IeumSpace.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: tokens.textPrimary,
                              ),
                            ),
                            if (expAwarded > 0) ...[
                              const SizedBox(height: IeumSpace.xxs),
                              Text(
                                '+$expAwarded EXP',
                                style: textTheme.labelMedium?.copyWith(
                                  color: tokens.successText,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (explanation.trim().isNotEmpty) ...[
                    const SizedBox(height: IeumSpace.m),
                    Container(
                      padding: const EdgeInsets.all(IeumSpace.m),
                      decoration: BoxDecoration(
                        color: tokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(IeumRadius.s),
                        border: Border.all(
                          color: tokens.border,
                          width: IeumElevation.subtle,
                        ),
                      ),
                      child: Text(
                        explanation,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tokens.textPrimary,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: IeumSpace.l),
                  VoxelButton(
                    label: continueLabel,
                    variant: isCorrect
                        ? VoxelButtonVariant.primary
                        : VoxelButtonVariant.secondary,
                    expand: true,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
