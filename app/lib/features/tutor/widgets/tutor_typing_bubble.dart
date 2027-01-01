import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

class TutorTypingBubble extends StatefulWidget {
  const TutorTypingBubble({
    super.key,
    required this.l10n,
    this.isActive = true,
  });

  final IeumL10n l10n;
  final bool isActive;

  @override
  State<TutorTypingBubble> createState() => _TutorTypingBubbleState();
}

class _TutorTypingBubbleState extends State<TutorTypingBubble>
    with TickerProviderStateMixin {
  static const int _cubeCount = 3;
  static const double _cubeSize = 10;
  static const double _cubeGap = 8;
  static const double _shadowOffset = 3;
  static const double _hopHeight = 8;

  late final AnimationController _hopController;
  late final AnimationController _slowLabelController;
  Timer? _slowTimer;
  bool _showSlowLabel = false;

  @override
  void initState() {
    super.initState();
    _hopController = AnimationController(
      vsync: this,
      duration: IeumMotion.typingCycle,
    );
    _slowLabelController = AnimationController(
      vsync: this,
      duration: IeumMotion.typingFadeOut,
    );
    _startSlowTimer();
  }

  void _startSlowTimer() {
    _slowTimer?.cancel();
    if (!widget.isActive) {
      return;
    }
    _slowTimer = Timer(IeumMotion.typingSlowThreshold, () {
      if (!mounted || !widget.isActive) {
        return;
      }
      setState(() => _showSlowLabel = true);
      _slowLabelController.forward();
    });
  }

  void _syncTicker() {
    final enabled = TickerMode.valuesOf(context).enabled && widget.isActive;
    if (enabled) {
      if (!_hopController.isAnimating) {
        _hopController.repeat();
      }
    } else if (_hopController.isAnimating) {
      _hopController.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant TutorTypingBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        _startSlowTimer();
      } else {
        _slowTimer?.cancel();
      }
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _hopController.dispose();
    _slowLabelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    const totalWidth =
        _cubeCount * _cubeSize + (_cubeCount - 1) * _cubeGap + _shadowOffset;
    const totalHeight = _cubeSize + _hopHeight + _shadowOffset + 2;

    return Semantics(
      liveRegion: true,
      label: widget.l10n.tutorWaitingSemantics,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            child: SizedBox(
              width: totalWidth,
              height: totalHeight,
              child: CustomPaint(
                painter: _VoxelTypingCubesPainter(
                  progress: _hopController,
                  cubeColor: tokens.primaryAction,
                  shadowColor: tokens.primaryActionBorder,
                  cubeCount: _cubeCount,
                  cubeSize: _cubeSize,
                  cubeGap: _cubeGap,
                  shadowOffset: _shadowOffset,
                  hopHeight: _hopHeight,
                ),
              ),
            ),
          ),
          if (_showSlowLabel) ...[
            const SizedBox(width: IeumSpace.sPlus),
            FadeTransition(
              opacity: _slowLabelController,
              child: Text(
                widget.l10n.tutorWaitingSlowLabel,
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VoxelTypingCubesPainter extends CustomPainter {
  _VoxelTypingCubesPainter({
    required this.progress,
    required this.cubeColor,
    required this.shadowColor,
    required this.cubeCount,
    required this.cubeSize,
    required this.cubeGap,
    required this.shadowOffset,
    required this.hopHeight,
  }) : super(repaint: progress);

  static const double _squashScaleY = 0.75;
  static const double _squashDrop = 1.0;

  final Animation<double> progress;
  final Color cubeColor;
  final Color shadowColor;
  final int cubeCount;
  final double cubeSize;
  final double cubeGap;
  final double shadowOffset;
  final double hopHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()..color = shadowColor;
    final cubePaint = Paint()..color = cubeColor;
    final staggerFraction = IeumMotion.typingStagger.inMilliseconds /
        IeumMotion.typingCycle.inMilliseconds;
    final baseBottom = size.height - shadowOffset - _squashDrop;

    for (var i = 0; i < cubeCount; i++) {
      final raw = (progress.value - i * staggerFraction) % 1.0;
      final t = raw < 0 ? raw + 1.0 : raw;
      final (:dy, :scaleY) = _sampleHop(t);
      final left = i * (cubeSize + cubeGap);
      final drawnHeight = cubeSize * scaleY;
      final top = baseBottom - drawnHeight + dy;

      final shadowRect = Rect.fromLTWH(
        left + shadowOffset,
        top + shadowOffset,
        cubeSize,
        drawnHeight,
      );
      canvas.drawRect(shadowRect, shadowPaint);

      final cubeRect = Rect.fromLTWH(left, top, cubeSize, drawnHeight);
      canvas.drawRect(cubeRect, cubePaint);
    }
  }

  ({double dy, double scaleY}) _sampleHop(double t) {
    if (t < 0.30) {
      final local = t / 0.30;
      return (dy: -hopHeight * local, scaleY: 1.0);
    }
    if (t < 0.60) {
      final local = (t - 0.30) / 0.30;
      return (dy: -hopHeight * (1.0 - local), scaleY: 1.0);
    }
    if (t < 0.72) {
      final local = (t - 0.60) / 0.12;
      return (
        dy: _squashDrop * local,
        scaleY: 1.0 - (1.0 - _squashScaleY) * local,
      );
    }
    final local = (t - 0.72) / 0.28;
    return (
      dy: _squashDrop * (1.0 - local),
      scaleY: _squashScaleY + (1.0 - _squashScaleY) * local,
    );
  }

  @override
  bool shouldRepaint(covariant _VoxelTypingCubesPainter oldDelegate) {
    return oldDelegate.cubeColor != cubeColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
