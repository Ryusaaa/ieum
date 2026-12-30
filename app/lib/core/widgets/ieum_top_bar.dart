import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/routing/app_router.dart';

class IeumTopBar extends StatelessWidget {
  const IeumTopBar({
    super.key,
    required this.title,
    this.trailing,
    this.fallbackRoute = IeumRoutes.home,
  });

  static const double backButtonSize = 48;

  final String title;
  final Widget? trailing;
  final String fallbackRoute;

  void _goBack(BuildContext context) {
    IeumFeedback.play(FeedbackType.tap);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.sPlus,
        IeumSpace.m,
        IeumSpace.sPlus,
      ),
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(
          bottom: BorderSide(
            color: tokens.border,
            width: tokens.cardBorderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          Tooltip(
            message: 'Back',
            child: Semantics(
              button: true,
              label: 'Kembali',
              child: SizedBox.square(
                dimension: backButtonSize,
                child: PressableBlock(
                  key: const ValueKey('top_bar_back'),
                  onTap: () => _goBack(context),
                  backgroundColor: tokens.surface,
                  borderColor: tokens.border,
                  borderRadius: IeumRadius.s,
                  padding: EdgeInsets.zero,
                  child: Center(
                    child: Icon(Icons.chevron_left, color: tokens.textPrimary),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: IeumSpace.mMinus),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: IeumTypography.displayFontFamily,
                fontSize: IeumTypography.titleSize,
                color: tokens.textPrimary,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
