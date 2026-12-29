import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

class AudioLevelSource {
  static const double _attackRate = 0.55;
  static const double _decayRate = 0.14;
  static const Duration _syntheticTick = Duration(milliseconds: 33);

  final ValueNotifier<double> _level = ValueNotifier<double>(0.0);
  Timer? _syntheticTimer;
  double _phase = 0;
  bool _disposed = false;

  ValueListenable<double> get level => _level;

  void pushRawLevel(double raw) {
    if (_disposed) {
      return;
    }
    final clamped = raw.clamp(0.0, 1.0);
    final current = _level.value;
    final rate = clamped > current ? _attackRate : _decayRate;
    final next = current + (clamped - current) * rate;
    _level.value = next < 0.01 ? 0.0 : next.clamp(0.0, 1.0);
  }

  void setSyntheticSpeaking(bool active) {
    if (_disposed) {
      return;
    }
    if (!active) {
      _syntheticTimer?.cancel();
      _syntheticTimer = null;
      _level.value = 0.0;
      return;
    }
    if (_syntheticTimer != null) {
      return;
    }
    _syntheticTimer = Timer.periodic(_syntheticTick, (_) {
      if (_disposed) {
        return;
      }
      _phase += 0.35;
      final envelope = 0.45 + 0.35 * math.sin(_phase).abs();
      pushRawLevel(envelope);
    });
  }

  void reset() {
    _syntheticTimer?.cancel();
    _syntheticTimer = null;
    if (!_disposed) {
      _level.value = 0.0;
    }
  }

  void dispose() {
    _disposed = true;
    _syntheticTimer?.cancel();
    _syntheticTimer = null;
    _level.dispose();
  }
}
