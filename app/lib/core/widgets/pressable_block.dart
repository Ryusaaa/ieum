import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

class PressableBlock extends StatefulWidget {
  const PressableBlock({
    super.key,
    required this.child,
    this.onTap,
    this.backgroundColor = IeumColors.paper,
    this.borderColor = IeumColors.sand,
    this.shadowColor = IeumColors.blockShadow,
    this.borderRadius = IeumRadius.m,
    this.shadowDepth = 4,
    this.borderWidth = 1.5,
    this.padding = EdgeInsets.zero,
    this.feedbackType = FeedbackType.tap,
    this.semanticLabel,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double shadowDepth;
  final double borderWidth;
  final EdgeInsetsGeometry padding;
  final FeedbackType feedbackType;
  final String? semanticLabel;
  final Clip clipBehavior;

  @override
  State<PressableBlock> createState() => _PressableBlockState();
}

class _PressableBlockState extends State<PressableBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double target, SpringDescription spring) {
    final motion = MotionScope.of(context);
    if (motion.reduceMotion) {
      _controller.value = target;
      return;
    }
    final simulation = SpringSimulation(
      spring,
      _controller.value,
      target,
      0,
    );
    _controller.animateWith(simulation);
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null) {
      return;
    }
    _animateTo(1, IeumMotion.snappy);
  }

  void _handleTapUp(TapUpDetails _) {
    _animateTo(0, IeumMotion.bouncy);
  }

  void _handleTapCancel() {
    _animateTo(0, IeumMotion.bouncy);
  }

  void _handleTap() {
    if (widget.onTap == null) {
      return;
    }
    IeumFeedback.play(widget.feedbackType);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final motion = MotionScope.of(context);
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: enabled ? _handleTap : null,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value.clamp(0.0, 1.2);
            final scale = motion.reduceMotion ? 1.0 : lerpDouble(1, 0.97, t)!;
            final shiftY = motion.reduceMotion
                ? 0.0
                : lerpDouble(0, widget.shadowDepth * 0.75, t)!;
            final depth = lerpDouble(widget.shadowDepth, 1, t)!.clamp(0.0, 8.0);
            return Transform.translate(
              offset: Offset(0, shiftY),
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: motion.reduceMotion && t > 0.5 ? 0.85 : 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.backgroundColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      border: Border.all(
                        color: widget.borderColor,
                        width: widget.borderWidth,
                      ),
                      boxShadow: widget.shadowDepth <= 0
                          ? null
                          : [
                              BoxShadow(
                                color: widget.shadowColor,
                                offset: Offset(0, depth),
                                blurRadius: 0,
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      clipBehavior: widget.clipBehavior,
                      borderRadius: BorderRadius.circular(
                        (widget.borderRadius - widget.borderWidth).clamp(
                          0,
                          widget.borderRadius,
                        ),
                      ),
                      child: Padding(
                        padding: widget.padding,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
