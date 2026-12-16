import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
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
        distance = initialDistance,
        _gestureStartDistance = initialDistance;

  static const double orbitSensitivity = 0.014;
  static const double tiltSensitivity = 0.014;
  static const double zoomStepFactor = 0.84;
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
  double _gestureStartDistance;
  Offset _lastFocalPoint = Offset.zero;

  bool get canZoomIn => distance > minDistance + 0.02;
  bool get canZoomOut => distance < maxDistance - 0.02;

  void beginGesture(Offset focalPoint) {
    _gestureStartDistance = distance;
    _lastFocalPoint = focalPoint;
  }

  void updateGesture({
    required Offset focalPoint,
    required double scale,
    required int pointerCount,
  }) {
    final delta = focalPoint - _lastFocalPoint;
    _lastFocalPoint = focalPoint;
    azimuth += delta.dx * orbitSensitivity;
    elevation = (elevation + delta.dy * tiltSensitivity)
        .clamp(minElevation, maxElevation);
    if (pointerCount >= 2 && scale > 0.05) {
      distance =
          (_gestureStartDistance / scale).clamp(minDistance, maxDistance);
    }
  }

  void applyWheelZoom(double scrollDeltaY) {
    final factor = (1.0 + scrollDeltaY * wheelZoomSensitivity).clamp(0.75, 1.3);
    distance = (distance * factor).clamp(minDistance, maxDistance);
  }

  void zoomIn() {
    distance = (distance * zoomStepFactor).clamp(minDistance, maxDistance);
  }

  void zoomOut() {
    distance = (distance / zoomStepFactor).clamp(minDistance, maxDistance);
  }

  void reset() {
    azimuth = initialAzimuth;
    elevation = initialElevation;
    distance = initialDistance;
    _gestureStartDistance = initialDistance;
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

class VoxelCameraControls extends StatelessWidget {
  const VoxelCameraControls({
    super.key,
    required this.keyPrefix,
    required this.canZoomIn,
    required this.canZoomOut,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  final String keyPrefix;
  final bool canZoomIn;
  final bool canZoomOut;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildButton(
          key: ValueKey('${keyPrefix}_zoom_in'),
          icon: Icons.add_rounded,
          enabled: canZoomIn,
          onTap: onZoomIn,
        ),
        const SizedBox(height: IeumSpace.xs),
        _buildButton(
          key: ValueKey('${keyPrefix}_zoom_out'),
          icon: Icons.remove_rounded,
          enabled: canZoomOut,
          onTap: onZoomOut,
        ),
        const SizedBox(height: IeumSpace.xs),
        _buildButton(
          key: ValueKey('${keyPrefix}_camera_reset'),
          icon: Icons.refresh_rounded,
          enabled: true,
          onTap: onReset,
        ),
      ],
    );
  }

  Widget _buildButton({
    required Key key,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return PressableBlock(
      key: key,
      onTap: enabled
          ? () {
              IeumFeedback.play(FeedbackType.tap);
              onTap();
            }
          : null,
      backgroundColor: IeumColors.indigoDeep.withValues(alpha: 0.84),
      borderColor: enabled ? IeumColors.indigoTop : IeumColors.indigoRight,
      shadowColor: IeumColors.indigoRight,
      borderRadius: IeumRadius.s,
      shadowDepth: 1,
      padding: const EdgeInsets.all(5),
      child: Icon(
        icon,
        size: 16,
        color: enabled
            ? IeumColors.cream
            : IeumColors.cream.withValues(alpha: 0.4),
      ),
    );
  }
}
