import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

class BreakIntoBlocksOverlay extends StatefulWidget {
  const BreakIntoBlocksOverlay({
    super.key,
    required this.child,
    this.active = true,
  });

  final Widget child;
  final bool active;

  @override
  State<BreakIntoBlocksOverlay> createState() => _BreakIntoBlocksOverlayState();
}

class _BreakIntoBlocksOverlayState extends State<BreakIntoBlocksOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: IeumMotion.slow,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.active || MotionScope.of(context).reduceMotion) {
      _controller.value = 1;
    } else if (_controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = MotionScope.of(context);
    if (!widget.active || motion.reduceMotion) {
      return widget.child;
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        FadeTransition(
          opacity: CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(
                parent: _controller,
                curve: IeumMotion.easeOutExpo,
              ),
            ),
            child: widget.child,
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) => CustomPaint(
                  painter: _BlockBurstPainter(progress: _controller.value),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BlockBurstPainter extends CustomPainter {
  const _BlockBurstPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress >= 0.98) {
      return;
    }
    const palette = [
      IeumColors.ochre,
      IeumColors.inkSoft,
      IeumColors.moss,
      IeumColors.surface,
      IeumColors.clay,
    ];
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 5; col++) {
        final idx = row * 5 + col;
        final originX = size.width * (0.15 + col * 0.175);
        final originY = size.height * (0.20 + row * 0.15);
        final angle = ((idx % 7) - 3) * 0.45;
        final drop = progress * progress * 120 + (row * 10 * progress);
        final spread = math.sin(angle) * 48 * progress;
        final cubeSize = 14.0 * (1.0 - progress * 0.35);
        final paint = Paint()
          ..color = palette[idx % palette.length].withValues(alpha: alpha);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(originX + spread, originY + drop),
              width: cubeSize,
              height: cubeSize,
            ),
            const Radius.circular(IeumRadius.xs),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BlockBurstPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
