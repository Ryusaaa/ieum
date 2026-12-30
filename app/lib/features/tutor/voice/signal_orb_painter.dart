import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum OrbState { idle, listening, thinking, speaking, paused, offline }

class SignalOrbPainter extends CustomPainter {
  SignalOrbPainter(
    this.state,
    this.phase,
    this.level,
    this.primaryColor,
    this.accentColor,
    this.speakingColor,
    this.mutedColor,
    this.reduceMotion,
  ) : super(repaint: Listenable.merge([phase, level]));

  final OrbState state;
  final Animation<double> phase;
  final ValueListenable<double> level;
  final Color primaryColor;
  final Color accentColor;
  final Color speakingColor;
  final Color mutedColor;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide * 0.28;

    if (reduceMotion || state == OrbState.paused || state == OrbState.offline) {
      _paintStatic(canvas, center, base);
      return;
    }

    if (state == OrbState.thinking) {
      _paintThinkingWave(canvas, center, base);
      return;
    }

    final amplitudeScale = switch (state) {
      OrbState.listening => 0.48 + level.value * 0.85,
      OrbState.speaking => 0.40 + level.value * 0.90,
      _ => 0.16,
    };

    final ringColor = switch (state) {
      OrbState.listening => primaryColor,
      OrbState.speaking => speakingColor,
      OrbState.thinking || OrbState.idle => accentColor,
      OrbState.paused || OrbState.offline => mutedColor,
    };
    for (var ring = 0; ring < 4; ring++) {
      final t = (phase.value + ring / 4) % 1.0;
      final radius = base + base * t * amplitudeScale;
      final alpha = ((1.0 - t) * 0.85).clamp(0.05, 0.85);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = state == OrbState.speaking ? 3.5 : 3.0
          ..color = ringColor.withValues(alpha: alpha),
      );
    }

    final corePulse = 1.0 + math.sin(phase.value * math.pi * 2) * 0.06;
    canvas.drawCircle(
      center,
      base * 0.72 * corePulse,
      Paint()
        ..style = PaintingStyle.fill
        ..color = state == OrbState.speaking
            ? speakingColor.withValues(alpha: 0.9)
            : ringColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      center,
      base * 0.72 * corePulse,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = ringColor,
    );
  }

  void _paintThinkingWave(Canvas canvas, Offset center, double base) {
    canvas.drawCircle(
      center,
      base * 1.15,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = primaryColor.withValues(alpha: 0.45),
    );

    const barCount = 5;
    final totalWidth = base * 1.3;
    final step = totalWidth / (barCount - 1);
    for (var i = 0; i < barCount; i++) {
      final wave = math.sin((phase.value * 2 * math.pi) - i * 0.75);
      final height = base * (0.28 + 0.35 * wave.abs());
      final x = center.dx - totalWidth / 2 + i * step;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, center.dy),
          width: base * 0.16,
          height: height,
        ),
        Radius.circular(base * 0.08),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.fill
          ..color = accentColor.withValues(alpha: 0.85),
      );
    }
  }

  void _paintStatic(Canvas canvas, Offset center, double base) {
    final stroke = switch (state) {
      OrbState.listening => 5.0,
      OrbState.speaking => 4.5,
      OrbState.thinking => 4.0,
      OrbState.paused => 2.5,
      OrbState.offline => 2.0,
      OrbState.idle => 3.0,
    };
    final ringColor = switch (state) {
      OrbState.listening => primaryColor,
      OrbState.speaking => speakingColor,
      OrbState.thinking || OrbState.idle => accentColor,
      OrbState.paused || OrbState.offline => mutedColor,
    };

    canvas.drawCircle(
      center,
      base * 1.2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = ringColor,
    );
    canvas.drawCircle(
      center,
      base * 0.72,
      Paint()
        ..style = PaintingStyle.fill
        ..color = ringColor.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(SignalOrbPainter old) =>
      old.state != state ||
      old.primaryColor != primaryColor ||
      old.accentColor != accentColor ||
      old.speakingColor != speakingColor ||
      old.mutedColor != mutedColor ||
      old.reduceMotion != reduceMotion;
}
