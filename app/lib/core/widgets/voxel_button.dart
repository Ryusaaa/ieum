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
    final colors = _resolveColors(variant, onTap != null && !isLoading);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: IeumSpace.m,
            height: IeumSpace.m,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
            ),
          ),
          const SizedBox(width: IeumSpace.s),
        ] else if (leading != null) ...[
          leading!,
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
      borderRadius: IeumRadius.m,
      padding: padding,
      feedbackType: feedbackType,
      semanticLabel: semanticLabel ?? label,
      child: expand ? Center(child: content) : content,
    );
  }

  _ButtonPalette _resolveColors(VoxelButtonVariant variant, bool enabled) {
    final palette = switch (variant) {
      VoxelButtonVariant.primary => const _ButtonPalette(
          background: IeumColors.gold,
          foreground: IeumColors.indigoDeep,
          border: IeumColors.goldDark,
          shadow: IeumColors.goldDark,
        ),
      VoxelButtonVariant.secondary => const _ButtonPalette(
          background: IeumColors.indigoDeep,
          foreground: IeumColors.cream,
          border: IeumColors.indigoRight,
          shadow: IeumColors.indigoRight,
        ),
      VoxelButtonVariant.danger => const _ButtonPalette(
          background: IeumColors.terracotta,
          foreground: IeumColors.paper,
          border: IeumColors.terracottaDark,
          shadow: IeumColors.terracottaDark,
        ),
      VoxelButtonVariant.success => const _ButtonPalette(
          background: IeumColors.sage,
          foreground: IeumColors.indigoDeep,
          border: IeumColors.sageDark,
          shadow: IeumColors.sageDark,
        ),
      VoxelButtonVariant.surface => const _ButtonPalette(
          background: IeumColors.paper,
          foreground: IeumColors.indigoDeep,
          border: IeumColors.sand,
          shadow: IeumColors.blockShadow,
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
    );
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.background,
    required this.foreground,
    required this.border,
    required this.shadow,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final Color shadow;
}
