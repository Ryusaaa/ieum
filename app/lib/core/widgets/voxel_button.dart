import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';

enum VoxelButtonVariant { primary, secondary, danger, success, surface }

class VoxelButton extends StatelessWidget {
  const VoxelButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = VoxelButtonVariant.primary,
    this.leading,
    this.isLoading = false,
    this.expand = false,
    this.feedbackType = FeedbackType.tap,
    this.semanticLabel,
    this.padding = const EdgeInsets.symmetric(
      horizontal: IeumSpace.l,
      vertical: IeumSpace.m,
    ),
  });

  final String label;
  final VoidCallback? onTap;
  final VoxelButtonVariant variant;
  final Widget? leading;
  final bool isLoading;
  final bool expand;
  final FeedbackType feedbackType;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final colors = _resolveColors(tokens, variant, onTap != null && !isLoading);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: IeumSpace.m,
            height: IeumSpace.m,
            child: CircularProgressIndicator(
              strokeWidth: IeumSpace.xxs,
              valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
            ),
          ),
          const SizedBox(width: IeumSpace.s),
        ] else if (leading != null) ...[
          IconTheme(
            data: IconThemeData(color: colors.foreground),
            child: leading!,
          ),
          const SizedBox(width: IeumSpace.s),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: IeumTypography.uiFontFamily,
              fontSize: IeumTypography.bodySize,
              fontWeight: FontWeight.w700,
              color: colors.foreground,
            ),
          ),
        ),
      ],
    );

    return PressableBlock(
      onTap: isLoading ? null : onTap,
      backgroundColor: colors.background,
      borderColor: colors.border,
      shadowColor: colors.shadow,
      shadowDepth: colors.depth,
      borderRadius: IeumRadius.m,
      padding: padding,
      feedbackType: feedbackType,
      semanticLabel: semanticLabel ?? label,
      child: expand ? Center(child: content) : content,
    );
  }

  _ButtonPalette _resolveColors(
    IeumThemeTokens tokens,
    VoxelButtonVariant variant,
    bool enabled,
  ) {
    final palette = switch (variant) {
      VoxelButtonVariant.primary => _ButtonPalette(
          background: tokens.primaryAction,
          foreground: tokens.onPrimaryAction,
          border: tokens.primaryActionBorder,
          shadow: tokens.primaryActionBorder,
          depth: tokens.raisedDepth,
        ),
      VoxelButtonVariant.secondary => _ButtonPalette(
          background: tokens.secondaryAction,
          foreground: tokens.onSecondaryAction,
          border: tokens.secondaryActionBorder,
          shadow: tokens.secondaryActionBorder,
          depth: tokens.raisedDepth,
        ),
      VoxelButtonVariant.danger => _ButtonPalette(
          background: tokens.dangerFill,
          foreground: tokens.onDangerFill,
          border: tokens.dangerBorder,
          shadow: tokens.dangerBorder,
          depth: tokens.raisedDepth,
        ),
      VoxelButtonVariant.success => _ButtonPalette(
          background: tokens.successFill,
          foreground: tokens.onSuccessFill,
          border: tokens.successBorder,
          shadow: tokens.successBorder,
          depth: tokens.raisedDepth,
        ),
      VoxelButtonVariant.surface => _ButtonPalette(
          background: tokens.surface,
          foreground: tokens.textPrimary,
          border: tokens.border,
          shadow: IeumColors.blockShadow,
          depth: IeumElevation.subtle,
        ),
    };
    if (enabled) {
      return palette;
    }
    return _ButtonPalette(
      background: palette.background.withValues(alpha: 0.55),
      foreground: palette.foreground.withValues(alpha: 0.65),
      border: palette.border.withValues(alpha: 0.45),
      shadow: palette.shadow.withValues(alpha: 0.3),
      depth: IeumElevation.none,
    );
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.background,
    required this.foreground,
    required this.border,
    required this.shadow,
    required this.depth,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final Color shadow;
  final double depth;
}
