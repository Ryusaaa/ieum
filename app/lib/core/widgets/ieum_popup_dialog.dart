import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';

Future<T?> showIeumPopupDialog<T>({
  required BuildContext context,
  required String title,
  required Widget body,
  String? badgeLabel,
  String? primaryLabel,
  VoidCallback? onPrimary,
  String? secondaryLabel,
  VoidCallback? onSecondary,
  IconData? icon,
}) {
  IeumFeedback.play(FeedbackType.open);
  final motion = MotionScope.of(context);
  final dismissLabel =
      MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: dismissLabel,
    barrierColor: IeumColors.scrim,
    transitionDuration: motion.duration(
      IeumMotionTokens.normal,
      fallback: IeumMotion.instant,
    ),
    pageBuilder: (dialogContext, _, __) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(IeumSpace.l),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: _IeumPopupCard(
                title: title,
                body: body,
                badgeLabel: badgeLabel,
                primaryLabel: primaryLabel,
                onPrimary: () {
                  Navigator.of(dialogContext).pop();
                  onPrimary?.call();
                },
                secondaryLabel: secondaryLabel,
                onSecondary: () {
                  IeumFeedback.play(FeedbackType.close);
                  Navigator.of(dialogContext).pop();
                  onSecondary?.call();
                },
                icon: icon,
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (transitionContext, animation, _, child) {
      final reduceMotion = MotionScope.of(transitionContext).reduceMotion;
      final fade = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );
      if (reduceMotion) {
        return FadeTransition(
          opacity: fade,
          child: child,
        );
      }
      final scale = Tween<double>(
        begin: 0.88,
        end: 1.0,
      ).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        ),
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: scale,
          child: child,
        ),
      );
    },
  );
}

class _IeumPopupCard extends StatelessWidget {
  const _IeumPopupCard({
    required this.title,
    required this.body,
    required this.onPrimary,
    required this.onSecondary,
    this.badgeLabel,
    this.primaryLabel,
    this.secondaryLabel,
    this.icon,
  });

  final String title;
  final Widget body;
  final String? badgeLabel;
  final String? primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback onSecondary;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: IeumColors.transparent,
      child: Container(
        padding: const EdgeInsets.all(IeumSpace.l),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(IeumRadius.l),
          border: Border.all(
            color: tokens.border,
            width: tokens.cardBorderWidth,
          ),
          boxShadow: IeumShadows.modalDialog,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (badgeLabel != null && badgeLabel!.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.sPlus,
                    vertical: IeumSpace.xs,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.badgeAccent,
                    borderRadius: BorderRadius.circular(IeumRadius.pill),
                    border: Border.all(
                      color: tokens.badgeAccentBorder,
                      width: IeumElevation.subtle,
                    ),
                  ),
                  child: Text(
                    badgeLabel!,
                    style: textTheme.labelSmall?.copyWith(
                      color: tokens.onBadgeAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: IeumSpace.s),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(IeumSpace.s),
                    decoration: BoxDecoration(
                      color: tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      border: Border.all(
                        color: tokens.border,
                        width: IeumElevation.subtle,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: tokens.textPrimary,
                      size: IeumSpace.l,
                    ),
                  ),
                  const SizedBox(width: IeumSpace.m),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: IeumSpace.m),
            DefaultTextStyle.merge(
              style: textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
              ),
              child: body,
            ),
            if (primaryLabel != null || secondaryLabel != null) ...[
              const SizedBox(height: IeumSpace.l),
              Row(
                children: [
                  if (secondaryLabel != null) ...[
                    Expanded(
                      child: VoxelButton(
                        label: secondaryLabel!,
                        variant: VoxelButtonVariant.surface,
                        expand: true,
                        feedbackType: FeedbackType.close,
                        padding: const EdgeInsets.symmetric(
                          horizontal: IeumSpace.m,
                          vertical: IeumSpace.sPlus,
                        ),
                        onTap: onSecondary,
                      ),
                    ),
                    if (primaryLabel != null)
                      const SizedBox(width: IeumSpace.s),
                  ],
                  if (primaryLabel != null)
                    Expanded(
                      child: VoxelButton(
                        label: primaryLabel!,
                        variant: VoxelButtonVariant.primary,
                        expand: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: IeumSpace.m,
                          vertical: IeumSpace.sPlus,
                        ),
                        onTap: onPrimary,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
