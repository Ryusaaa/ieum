import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';

class CharacterPose {
  const CharacterPose({
    required this.dx,
    required this.dy,
    required this.scaleX,
    required this.scaleY,
    required this.tiltZ,
    required this.turnYaw,
  });

  final double dx;
  final double dy;
  final double scaleX;
  final double scaleY;
  final double tiltZ;
  final double turnYaw;
}

class VoxelPoseCalculator {
  VoxelPoseCalculator._();

  static const double _maxDistort = 0.10;
  static const int _blockSteps = 3;

  static double _stepped(double raw) {
    final s = (raw * _blockSteps).round() / _blockSteps;
    return s;
  }

  static CharacterPose compute(
    IeumCharacterState state,
    double phase, {
    double amplitude = 0,
    bool reduceMotion = false,
  }) {
    if (reduceMotion) {
      return const CharacterPose(
        dx: 0,
        dy: 0,
        scaleX: 1,
        scaleY: 1,
        tiltZ: 0,
        turnYaw: 0,
      );
    }
    final wave = math.sin(phase * math.pi * 2);
    final absWave = wave.abs();
    return switch (state) {
      IeumCharacterState.idle => CharacterPose(
          dx: math.sin(phase * math.pi) * 1.5,
          dy: -_stepped(absWave) * 2.0,
          scaleX: 1.0,
          scaleY: 1.0,
          tiltZ: 0.0,
          turnYaw: 0.0,
        ),
      IeumCharacterState.wave => CharacterPose(
          dx: 0,
          dy: -_stepped(absWave) * 4.0,
          scaleX: 1.0,
          scaleY: 1.0 + _stepped(absWave) * 0.04,
          tiltZ: math.sin(phase * math.pi * 4) * 0.07,
          turnYaw: 0.0,
        ),
      IeumCharacterState.cheer => CharacterPose(
          dx: 0,
          dy: -_stepped(absWave) * 10.0,
          scaleX: 1.0 - _stepped(absWave) * 0.06,
          scaleY: 1.0 + _stepped(absWave) * _maxDistort,
          tiltZ: wave * 0.04,
          turnYaw: 0.0,
        ),
      IeumCharacterState.celebrate => CharacterPose(
          dx: wave * 3.0,
          dy: -_stepped(absWave) * 14.0,
          scaleX: 1.0 - _stepped(absWave) * 0.08,
          scaleY: 1.0 + _stepped(absWave) * _maxDistort,
          tiltZ: wave * 0.06,
          turnYaw: math.sin(phase * math.pi * 2) * 0.16,
        ),
      IeumCharacterState.think => CharacterPose(
          dx: -1.5,
          dy: -_stepped(absWave) * 1.5,
          scaleX: 1.0,
          scaleY: 1.0,
          tiltZ: -0.05 + wave * 0.02,
          turnYaw: -0.08,
        ),
      IeumCharacterState.sadSoft => CharacterPose(
          dx: math.sin(phase * math.pi * 4) * 2.5,
          dy: 3.0,
          scaleX: 1.03,
          scaleY: 0.94,
          tiltZ: math.sin(phase * math.pi * 4) * 0.03,
          turnYaw: 0.0,
        ),
      IeumCharacterState.talk => _computeTalkPose(phase, amplitude),
      IeumCharacterState.listen => CharacterPose(
          dx: 0,
          dy: -_stepped(absWave) * 2.0,
          scaleX: 1.02,
          scaleY: 1.02,
          tiltZ: 0.04,
          turnYaw: 0.06,
        ),
      IeumCharacterState.sleep => CharacterPose(
          dx: 0,
          dy: 4.0 + _stepped(absWave) * 1.5,
          scaleX: 1.03,
          scaleY: 0.95,
          tiltZ: 0.04,
          turnYaw: 0.0,
        ),
      IeumCharacterState.tryOn => CharacterPose(
          dx: 0,
          dy: -math.sin(phase * math.pi).abs() * 6.0,
          scaleX: 1.04,
          scaleY: 1.04,
          tiltZ: 0.0,
          turnYaw: phase * math.pi * 2,
        ),
    };
  }

  static CharacterPose _computeTalkPose(double phase, double amplitude) {
    final amp = amplitude.clamp(0.0, 1.0);
    final mouthPulse = (math.sin(phase * math.pi * 6).abs() * 0.5 + 0.5) * amp;
    return CharacterPose(
      dx: 0,
      dy: -_stepped(mouthPulse) * 3.0,
      scaleX: 1.0 - mouthPulse * 0.03,
      scaleY: 1.0 + mouthPulse * 0.06,
      tiltZ: math.sin(phase * math.pi * 2) * 0.025,
      turnYaw: 0.0,
    );
  }
}

class VoxelCharacterStage extends StatefulWidget {
  const VoxelCharacterStage({
    super.key,
    required this.size,
    required this.state,
    required this.child,
    this.amplitude = 0,
    this.enableRotateDrag = false,
    this.onTap,
    this.semanticLabel,
  });

  final double size;
  final IeumCharacterState state;
  final Widget child;
  final double amplitude;
  final bool enableRotateDrag;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<VoxelCharacterStage> createState() => _VoxelCharacterStageState();
}

class _VoxelCharacterStageState extends State<VoxelCharacterStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _dragYaw = 0;
  double _cappedAmplitude = 0;
  DateTime _lastAmplitudeUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _cappedAmplitude = widget.amplitude.clamp(0.0, 1.0);
    _controller = AnimationController(
      vsync: this,
      duration: _durationFor(widget.state),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MotionScope.of(context).reduceMotion;
    if (reduced) {
      _controller.stop();
    } else if (!_controller.isAnimating &&
        widget.state != IeumCharacterState.tryOn) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant VoxelCharacterStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _controller.duration = _durationFor(widget.state);
      if (MotionScope.of(context).reduceMotion) {
        _controller.stop();
      } else if (widget.state == IeumCharacterState.tryOn) {
        _controller.forward(from: 0);
      } else {
        _controller.repeat();
      }
    }
    final now = DateTime.now();
    if (now.difference(_lastAmplitudeUpdate).inMilliseconds >= 33) {
      _lastAmplitudeUpdate = now;
      _cappedAmplitude = widget.amplitude.clamp(0.0, 1.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Duration _durationFor(IeumCharacterState state) {
    return switch (state) {
      IeumCharacterState.idle => const Duration(milliseconds: 2200),
      IeumCharacterState.sleep => const Duration(milliseconds: 2600),
      IeumCharacterState.tryOn => const Duration(milliseconds: 720),
      IeumCharacterState.celebrate => const Duration(milliseconds: 950),
      _ => const Duration(milliseconds: 1100),
    };
  }

  void _handleTap() {
    IeumFeedback.play(FeedbackType.avatarPop);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final motion = MotionScope.of(context);
    if (motion.reduceMotion && _controller.isAnimating) {
      _controller.stop();
    } else if (!motion.reduceMotion &&
        !_controller.isAnimating &&
        widget.state != IeumCharacterState.tryOn) {
      _controller.repeat();
    }

    return Semantics(
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null ? null : _handleTap,
        onHorizontalDragUpdate: widget.enableRotateDrag
            ? (details) => setState(
                  () => _dragYaw =
                      (_dragYaw + (details.primaryDelta ?? 0) * 0.02)
                          .clamp(-0.7, 0.7),
                )
            : null,
        onHorizontalDragEnd: widget.enableRotateDrag
            ? (_) => setState(() => _dragYaw = 0)
            : null,
        child: RepaintBoundary(
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final pose = VoxelPoseCalculator.compute(
                  widget.state,
                  _controller.value,
                  amplitude: _cappedAmplitude,
                  reduceMotion: motion.reduceMotion,
                );
                final yaw = pose.turnYaw + _dragYaw;
                final matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(yaw)
                  ..rotateZ(pose.tiltZ);
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _VoxelOverlayPainter(
                          state: widget.state,
                          phase: _controller.value,
                          reduceMotion: motion.reduceMotion,
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(pose.dx, pose.dy),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: matrix,
                        child: Transform.scale(
                          scaleX: pose.scaleX,
                          scaleY: pose.scaleY,
                          child: child,
                        ),
                      ),
                    ),
                  ],
                );
              },
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _VoxelOverlayPainter extends CustomPainter {
  const _VoxelOverlayPainter({
    required this.state,
    required this.phase,
    required this.reduceMotion,
  });

  final IeumCharacterState state;
  final double phase;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()..color = IeumColors.softShadow;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.90),
        width: size.width * 0.52,
        height: size.height * 0.10,
      ),
      shadowPaint,
    );
    if (reduceMotion) {
      return;
    }
    if (state == IeumCharacterState.celebrate ||
        state == IeumCharacterState.cheer) {
      _drawConfettiCubes(canvas, size);
    } else if (state == IeumCharacterState.think) {
      _drawThinkingCubes(canvas, size);
    } else if (state == IeumCharacterState.listen) {
      _drawListenRings(canvas, size);
    } else if (state == IeumCharacterState.sleep) {
      _drawSleepCubes(canvas, size);
    }
  }

  void _drawConfettiCubes(Canvas canvas, Size size) {
    const colors = [IeumColors.gold, IeumColors.terracotta, IeumColors.sage];
    for (var i = 0; i < 6; i++) {
      final angle = (i / 6) * math.pi * 2 + phase * math.pi;
      final radius = size.width * (0.30 + 0.14 * phase);
      final x = size.width * 0.5 + math.cos(angle) * radius;
      final y = size.height * 0.28 + math.sin(angle) * radius * 0.5;
      final paint = Paint()..color = colors[i % colors.length];
      canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: 7, height: 7), paint);
    }
  }

  void _drawThinkingCubes(Canvas canvas, Size size) {
    final paint = Paint()..color = IeumColors.indigoTop;
    for (var i = 0; i < 3; i++) {
      final bounce = math.sin((phase + i * 0.2) * math.pi * 2).abs() * 4;
      final x = size.width * (0.72 + i * 0.08);
      final y = size.height * 0.18 - bounce;
      canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: 6, height: 6), paint);
    }
  }

  void _drawListenRings(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = IeumColors.gold.withValues(alpha: 0.75 - phase * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final radius = size.width * (0.34 + 0.14 * phase);
    canvas.drawCircle(
        Offset(size.width * 0.5, size.height * 0.48), radius, ringPaint);
  }

  void _drawSleepCubes(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = IeumColors.indigoLeft.withValues(alpha: 0.75);
    for (var i = 0; i < 2; i++) {
      final lift = ((phase + i * 0.5) % 1.0) * 14;
      final x = size.width * (0.70 + i * 0.09);
      final y = size.height * 0.24 - lift;
      canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: 7, height: 7), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VoxelOverlayPainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.phase != phase ||
        oldDelegate.reduceMotion != reduceMotion;
  }
}
