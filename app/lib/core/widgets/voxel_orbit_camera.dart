import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

class VoxelOrbitCamera {
  VoxelOrbitCamera({
    required this.initialAzimuth,
    required this.initialElevation,
    required this.initialDistance,
    required this.target,
    required this.minDistance,
    required this.maxDistance,
    required this.minElevation,
    required this.maxElevation,
  })  : azimuth = initialAzimuth,
        elevation = initialElevation,
        distance = initialDistance;

  static const double orbitSensitivity = 0.013;
  static const double tiltSensitivity = 0.012;
  static const double wheelZoomSensitivity = 0.0018;

  final double initialAzimuth;
  final double initialElevation;
  final double initialDistance;
  final vm.Vector3 target;
  final double minDistance;
  final double maxDistance;
  final double minElevation;
  final double maxElevation;

  double azimuth;
  double elevation;
  double distance;

  void orbitBy(Offset delta) {
    azimuth += delta.dx * orbitSensitivity;
    elevation = (elevation + delta.dy * tiltSensitivity)
        .clamp(minElevation, maxElevation);
  }

  void zoomByPinchRatio(double ratio) {
    if (ratio <= 0.05 || !ratio.isFinite) {
      return;
    }
    distance = (distance / ratio).clamp(minDistance, maxDistance);
  }

  void applyWheelZoom(double scrollDeltaY) {
    final factor = (1.0 + scrollDeltaY * wheelZoomSensitivity).clamp(0.75, 1.3);
    distance = (distance * factor).clamp(minDistance, maxDistance);
  }

  void reset() {
    azimuth = initialAzimuth;
    elevation = initialElevation;
    distance = initialDistance;
  }

  PerspectiveCamera toPerspectiveCamera() {
    return PerspectiveCamera(
      position: vm.Vector3(
        distance * math.sin(azimuth),
        elevation,
        distance * math.cos(azimuth),
      ),
      target: target,
    );
  }
}

class _OrbitAndPinchRecognizer extends OneSequenceGestureRecognizer {
  static const double _acceptSlopPx = 6.0;
  static const double _verticalYieldRatio = 1.4;
  static const double _minPinchSpanPx = 10.0;
  static const int _doubleTapWindowMs = 280;
  static const double _tapSlopPx = 18.0;

  void Function(Offset delta)? onOrbit;
  void Function(double ratio)? onPinchRatio;
  VoidCallback? onDoubleTap;

  final Map<int, Offset> _positions = {};
  Offset? _firstOrigin;
  double _singleTravel = 0.0;
  bool _accepted = false;
  DateTime? _lastTapAt;

  @override
  String get debugDescription => 'voxel_orbit_and_pinch';

  @override
  void addAllowedPointer(PointerDownEvent event) {
    startTrackingPointer(event.pointer, event.transform);
    _positions[event.pointer] = event.localPosition;
    if (_positions.length == 1) {
      _firstOrigin = event.localPosition;
      _singleTravel = 0.0;
      _accepted = false;
    } else if (_positions.length >= 2) {
      _accepted = true;
      _firstOrigin = null;
      resolve(GestureDisposition.accepted);
      resolvePointer(event.pointer, GestureDisposition.accepted);
    }
  }

  @override
  void acceptGesture(int pointer) {
    _accepted = true;
  }

  @override
  void rejectGesture(int pointer) {
    _positions.remove(pointer);
    stopTrackingPointer(pointer);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _handleMove(event);
    } else if (event is PointerUpEvent) {
      _handleUp(event);
    } else if (event is PointerCancelEvent) {
      _positions.remove(event.pointer);
      stopTrackingPointer(event.pointer);
    }
  }

  void _handleMove(PointerMoveEvent event) {
    final prev = _positions[event.pointer];
    if (prev == null) {
      return;
    }
    if (_positions.length == 1) {
      final delta = event.localPosition - prev;
      _positions[event.pointer] = event.localPosition;
      _singleTravel += delta.distance;
      if (!_accepted && _firstOrigin != null) {
        final total = event.localPosition - _firstOrigin!;
        final ax = total.dx.abs();
        final ay = total.dy.abs();
        if (ax >= _acceptSlopPx && ax >= ay) {
          _accepted = true;
          resolve(GestureDisposition.accepted);
          onOrbit?.call(Offset(total.dx, 0));
        } else if (ay >= _acceptSlopPx * 1.6 && ay > ax * _verticalYieldRatio) {
          resolve(GestureDisposition.rejected);
          stopTrackingPointer(event.pointer);
          _positions.remove(event.pointer);
        }
        return;
      }
      if (_accepted) {
        onOrbit?.call(Offset(delta.dx, delta.dy * 0.5));
      }
      return;
    }

    final keys = _positions.keys.take(2).toList();
    if (!keys.contains(event.pointer)) {
      _positions[event.pointer] = event.localPosition;
      return;
    }
    final oldA = _positions[keys[0]]!;
    final oldB = _positions[keys[1]]!;
    final oldSpan = (oldA - oldB).distance;
    final oldMid = (oldA + oldB) * 0.5;

    _positions[event.pointer] = event.localPosition;
    final newA = _positions[keys[0]]!;
    final newB = _positions[keys[1]]!;
    final newSpan = (newA - newB).distance;
    final newMid = (newA + newB) * 0.5;

    if (oldSpan >= _minPinchSpanPx && newSpan >= _minPinchSpanPx) {
      onPinchRatio?.call(newSpan / oldSpan);
    }
    onOrbit?.call(newMid - oldMid);
  }

  void _handleUp(PointerUpEvent event) {
    final wasTap = _positions.length == 1 &&
        !_accepted &&
        _firstOrigin != null &&
        _singleTravel < _tapSlopPx;
    _positions.remove(event.pointer);
    stopTrackingPointer(event.pointer);
    if (!wasTap) {
      return;
    }
    final now = DateTime.now();
    final prev = _lastTapAt;
    if (prev != null &&
        now.difference(prev).inMilliseconds <= _doubleTapWindowMs) {
      _lastTapAt = null;
      onDoubleTap?.call();
    } else {
      _lastTapAt = now;
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _positions.clear();
    _firstOrigin = null;
    _accepted = false;
  }
}

class VoxelOrbitTouchSurface extends StatelessWidget {
  const VoxelOrbitTouchSurface({
    super.key,
    required this.camera,
    required this.onCameraChanged,
    required this.child,
  });

  final VoxelOrbitCamera camera;
  final VoidCallback onCameraChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        _OrbitAndPinchRecognizer:
            GestureRecognizerFactoryWithHandlers<_OrbitAndPinchRecognizer>(
          _OrbitAndPinchRecognizer.new,
          (_OrbitAndPinchRecognizer instance) {
            instance
              ..onOrbit = (delta) {
                camera.orbitBy(delta);
                onCameraChanged();
              }
              ..onPinchRatio = (ratio) {
                camera.zoomByPinchRatio(ratio);
                onCameraChanged();
              }
              ..onDoubleTap = () {
                camera.reset();
                onCameraChanged();
              };
          },
        ),
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerSignal: (signal) {
          if (signal is PointerScrollEvent) {
            camera.applyWheelZoom(signal.scrollDelta.dy);
            onCameraChanged();
          }
        },
        child: child,
      ),
    );
  }
}
