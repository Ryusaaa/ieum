import 'package:flutter/material.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

class IeumConnectingProgress extends StatelessWidget {
  const IeumConnectingProgress({
    super.key,
    required this.value,
    this.blocks = 6,
    this.height = IeumSpace.sPlus,
    this.activeColor,
    this.semanticLabel,
  });

  final double value;
  final int blocks;
  final double height;
  final Color? activeColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final clamped = value.clamp(0.0, 1.0);
    final filledCount =
        clamped <= 0 ? 0 : (clamped * blocks).ceil().clamp(1, blocks);
    final fillColor = activeColor ?? tokens.successFill;
    final duration = IeumMotion.resolve(context, IeumMotion.small);
    final curve = IeumMotion.resolveCurve(context, IeumMotion.click);

    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: Row(
        children: [
          for (var i = 0; i < blocks; i++) ...[
            if (i > 0)
              Container(
                width: IeumSpace.xs,
                height: IeumSpace.xxs,
                color: i < filledCount ? fillColor : tokens.border,
              ),
            Expanded(
              child: AnimatedContainer(
                duration: duration,
                curve: curve,
                height: height,
                decoration: BoxDecoration(
                  color: i < filledCount ? fillColor : tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(IeumRadius.xs),
                  border: Border.all(
                    color:
                        i < filledCount ? tokens.successBorder : tokens.border,
                    width: IeumElevation.subtle,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
