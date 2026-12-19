import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

Future<T?> showIeumDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduced = IeumMotion.isReduced(context);
  return showModal<T>(
    context: context,
    configuration: FadeScaleTransitionConfiguration(
      barrierDismissible: barrierDismissible,
      barrierColor: IeumColors.scrim,
      transitionDuration: reduced ? Duration.zero : IeumMotion.medium,
      reverseTransitionDuration:
          reduced ? Duration.zero : IeumMotion.exitMedium,
    ),
    builder: builder,
  );
}

Future<T?> showIeumBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final tokens = context.ieumTokens;
  final reduced = IeumMotion.isReduced(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: tokens.surface,
    barrierColor: IeumColors.scrim,
    sheetAnimationStyle: reduced
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: IeumMotion.medium,
            reverseDuration: IeumMotion.exitMedium,
          ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(IeumRadius.l)),
    ),
    builder: builder,
  );
}

void showIeumToast(
  BuildContext context, {
  required String message,
  bool isError = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }
  final tokens = context.ieumTokens;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        backgroundColor: isError ? tokens.dangerFill : tokens.bannerBackground,
        content: Text(
          message,
          style: TextStyle(
            color: isError ? tokens.onDangerFill : tokens.onBannerPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
}
