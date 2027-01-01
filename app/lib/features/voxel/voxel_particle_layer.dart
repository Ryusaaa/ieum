import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';

class VoxelParticleLayer extends StatelessWidget {
  const VoxelParticleLayer({
    super.key,
    required this.state,
    required this.phase,
    this.pokePulse = 0,
  });

  final IeumCharacterState state;
  final double phase;
  final double pokePulse;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return IgnorePointer(
      child: CustomPaint(
        painter: _VoxelParticlePainter(
          state: state,
          phase: phase,
          pokePulse: pokePulse,
          accentColor: tokens.badgeAccent,
          primaryColor: tokens.primaryAction,
          successColor: tokens.successFill,
        ),
      ),
    );
  }
}

class _VoxelParticlePainter extends CustomPainter {
  const _VoxelParticlePainter({
    required this.state,
    required this.phase,
    required this.pokePulse,
    required this.accentColor,
    required this.primaryColor,
    required this.successColor,
  });

  final IeumCharacterState state;
  final double phase;
  final double pokePulse;
  final Color accentColor;
  final Color primaryColor;
  final Color successColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (state == IeumCharacterState.celebrate ||
        state == IeumCharacterState.cheer) {
      _drawSparkles(canvas, size);
    } else if (state == IeumCharacterState.think) {
      _drawThinkingCubes(canvas, size);
    } else if (state == IeumCharacterState.listen) {
      _drawListenRings(canvas, size);
    } else if (state == IeumCharacterState.sleep) {
      _drawSleepCubes(canvas, size);
    }

    if (pokePulse > 0.02) {
      _drawPokeDust(canvas, size);
    }
  }

  void _drawSparkles(Canvas canvas, Size size) {
    final palette = [accentColor, primaryColor, successColor];
    for (var i = 0; i < 6; i++) {
      final angle = (i / 6) * math.pi * 2 + phase * math.pi;
      final radius = size.width * (0.30 + 0.14 * phase);
      final gravityY = phase * phase * 8.0;
      final x = size.width * 0.5 + math.cos(angle) * radius;
      final y = size.height * 0.28 + math.sin(angle) * radius * 0.5 + gravityY;
      final paint = Paint()
        ..color = palette[i % palette.length].withValues(
          alpha: (1.0 - phase * 0.4).clamp(0.2, 1.0),
        );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 6, height: 6),
        paint,
      );
    }
  }

  void _drawThinkingCubes(Canvas canvas, Size size) {
    final paint = Paint()..color = primaryColor.withValues(alpha: 0.85);
    for (var i = 0; i < 3; i++) {
      final bounce = math.sin((phase + i * 0.2) * math.pi * 2).abs() * 4;
      final x = size.width * (0.72 + i * 0.08);
      final y = size.height * 0.18 - bounce;
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 5, height: 5),
        paint,
      );
    }
  }

  void _drawListenRings(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color =
          accentColor.withValues(alpha: (0.75 - phase * 0.5).clamp(0.1, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final radius = size.width * (0.34 + 0.14 * phase);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.48),
      radius,
      ringPaint,
    );
  }

  void _drawSleepCubes(Canvas canvas, Size size) {
    final paint = Paint()..color = primaryColor.withValues(alpha: 0.72);
    for (var i = 0; i < 2; i++) {
      final lift = ((phase + i * 0.5) % 1.0) * 14;
      final x = size.width * (0.70 + i * 0.09);
      final y = size.height * 0.24 - lift;
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 6, height: 6),
        paint,
      );
    }
  }

  void _drawPokeDust(Canvas canvas, Size size) {
    final paint = Paint()
      ..color =
          accentColor.withValues(alpha: (pokePulse * 0.85).clamp(0.0, 1.0));
    final spread = (1.0 - pokePulse) * 18.0;
    for (var i = 0; i < 4; i++) {
      final side = i.isEven ? -1.0 : 1.0;
      final x = size.width * 0.5 + side * (10.0 + spread + i * 2);
      final y = size.height * 0.86 - pokePulse * 6.0;
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 5, height: 5),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_VoxelParticlePainter old) =>
      old.state != state ||
      old.phase != phase ||
      old.pokePulse != pokePulse ||
      old.accentColor != accentColor ||
      old.primaryColor != primaryColor;
}
