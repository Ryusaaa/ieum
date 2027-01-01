import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/voxel/voxel_particle_layer.dart';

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

  static CharacterPose compute(
    IeumCharacterState state,
    double phase, {
    double amplitude = 0,
  }) {
    final wave = math.sin(phase * math.pi * 2);
    final absWave = wave.abs();
    final smoothWave = 0.5 - 0.5 * math.cos(phase * math.pi * 2);
    return switch (state) {
      IeumCharacterState.idle => CharacterPose(
          dx: math.sin(phase * math.pi) * 1.5,
          dy: -smoothWave * 2.0,
          scaleX: 1.0,
          scaleY: 1.0,
          tiltZ: 0.0,
          turnYaw: 0.0,
        ),
      IeumCharacterState.wave => CharacterPose(
          dx: 0,
          dy: -absWave * 4.0,
          scaleX: 1.0,
          scaleY: 1.0 + absWave * 0.04,
          tiltZ: math.sin(phase * math.pi * 4) * 0.07,
          turnYaw: 0.0,
        ),
      IeumCharacterState.cheer => CharacterPose(
          dx: 0,
          dy: -absWave * 10.0,
          scaleX: 1.0 - absWave * 0.06,
          scaleY: 1.0 + absWave * _maxDistort,
          tiltZ: wave * 0.04,
          turnYaw: 0.0,
        ),
      IeumCharacterState.celebrate => CharacterPose(
          dx: wave * 3.0,
          dy: -absWave * 14.0,
          scaleX: 1.0 - absWave * 0.08,
          scaleY: 1.0 + absWave * _maxDistort,
          tiltZ: wave * 0.06,
          turnYaw: math.sin(phase * math.pi * 2) * 0.16,
        ),
      IeumCharacterState.think => CharacterPose(
          dx: -1.5,
          dy: -smoothWave * 1.5,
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
          dy: -smoothWave * 2.0,
          scaleX: 1.02,
          scaleY: 1.02,
          tiltZ: 0.04,
          turnYaw: 0.06,
        ),
      IeumCharacterState.sleep => CharacterPose(
          dx: 0,
          dy: 4.0 + smoothWave * 1.5,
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
      dy: -mouthPulse * 3.0,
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
    _syncTicker();
  }

  void _syncTicker() {
    final enabled = TickerMode.valuesOf(context).enabled;
    if (!enabled && _controller.isAnimating) {
      _controller.stop();
    } else if (enabled &&
        !_controller.isAnimating &&
        widget.state != IeumCharacterState.tryOn) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant VoxelCharacterStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _controller.duration = _durationFor(widget.state);
      if (!TickerMode.valuesOf(context).enabled) {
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
    _syncTicker();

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
                );
                final shadowScale = (1.0 + pose.dy * 0.015).clamp(0.76, 1.08);
                final matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(pose.turnYaw + _dragYaw);
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _VoxelShadowPainter(
                          shadowScale: shadowScale,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: VoxelParticleLayer(
                        state: widget.state,
                        phase: _controller.value,
                      ),
                    ),
                    Transform(
                      alignment: Alignment.center,
                      transform: matrix,
                      child: child,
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

class _VoxelShadowPainter extends CustomPainter {
  const _VoxelShadowPainter({required this.shadowScale});

  final double shadowScale;

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()..color = IeumColors.softShadow;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.90),
        width: size.width * 0.52 * shadowScale,
        height: size.height * 0.10 * shadowScale,
      ),
      shadowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VoxelShadowPainter oldDelegate) {
    return oldDelegate.shadowScale != shadowScale;
  }
}
