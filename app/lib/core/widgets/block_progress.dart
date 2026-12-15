import 'package:flutter/material.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

class BlockProgress extends StatelessWidget {
  const BlockProgress({
    super.key,
    required this.value,
    this.totalBlocks = 10,
    this.fillColor = IeumColors.sage,
    this.emptyColor = IeumColors.cream,
    this.height = 14,
    this.semanticLabel,
  });

  final double value;
  final int totalBlocks;
  final Color fillColor;
  final Color emptyColor;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final activeCount = (clamped * totalBlocks).round();
    final motion = MotionScope.of(context);

    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: Row(
        children: List.generate(totalBlocks, (idx) {
          final filled = idx < activeCount;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: idx == totalBlocks - 1 ? 0 : IeumSpace.xs,
              ),
              child: _VoxelBlockSegment(
                filled: filled,
                index: idx,
                height: height,
                fillColor: fillColor,
                emptyColor: emptyColor,
                reduceMotion: motion.reduceMotion,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _VoxelBlockSegment extends StatefulWidget {
  const _VoxelBlockSegment({
    required this.filled,
    required this.index,
    required this.height,
    required this.fillColor,
    required this.emptyColor,
    required this.reduceMotion,
  });

  final bool filled;
  final int index;
  final double height;
  final Color fillColor;
  final Color emptyColor;
  final bool reduceMotion;

  @override
  State<_VoxelBlockSegment> createState() => _VoxelBlockSegmentState();
}

class _VoxelBlockSegmentState extends State<_VoxelBlockSegment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: IeumMotion.quick,
      value: widget.filled ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _VoxelBlockSegment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filled == widget.filled) {
      return;
    }
    if (widget.reduceMotion) {
      _controller.value = widget.filled ? 1 : 0;
      return;
    }
    if (widget.filled) {
      _controller.forward(from: 0);
    } else {
      _controller.reverse(from: 1);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final color = Color.lerp(widget.emptyColor, widget.fillColor, t)!;
        final dropY = widget.reduceMotion ? 0.0 : -8 * (1 - t) * t * 4;
        return Transform.translate(
          offset: Offset(0, dropY),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: widget.filled ? IeumColors.indigoDeep : IeumColors.sand,
                width: 1,
              ),
              boxShadow: widget.filled
                  ? const [
                      BoxShadow(
                        color: IeumColors.blockShadow,
                        offset: Offset(0, 2),
                        blurRadius: 0,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      },
    );
  }
}
