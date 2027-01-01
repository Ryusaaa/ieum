import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/voxel/voxel_mesh.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';

class RigPartTransform {
  const RigPartTransform({
    this.dx = 0,
    this.dy = 0,
    this.rotation = 0,
    this.scaleX = 1,
    this.scaleY = 1,
  });

  final double dx;
  final double dy;
  final double rotation;
  final double scaleX;
  final double scaleY;

  static RigPartTransform lerp(
    RigPartTransform a,
    RigPartTransform b,
    double t,
  ) {
    final k = t.clamp(0.0, 1.0);
    return RigPartTransform(
      dx: ui.lerpDouble(a.dx, b.dx, k) ?? b.dx,
      dy: ui.lerpDouble(a.dy, b.dy, k) ?? b.dy,
      rotation: ui.lerpDouble(a.rotation, b.rotation, k) ?? b.rotation,
      scaleX: ui.lerpDouble(a.scaleX, b.scaleX, k) ?? b.scaleX,
      scaleY: ui.lerpDouble(a.scaleY, b.scaleY, k) ?? b.scaleY,
    );
  }
}

class AvatarRigPose {
  const AvatarRigPose({
    required this.leftLeg,
    required this.rightLeg,
    required this.torsoOutfit,
    required this.leftArm,
    required this.rightArm,
    required this.headFace,
    required this.hairAccessory,
    required this.isBlinking,
    required this.shadowScale,
  });

  final RigPartTransform leftLeg;
  final RigPartTransform rightLeg;
  final RigPartTransform torsoOutfit;
  final RigPartTransform leftArm;
  final RigPartTransform rightArm;
  final RigPartTransform headFace;
  final RigPartTransform hairAccessory;
  final bool isBlinking;
  final double shadowScale;

  static AvatarRigPose lerp(AvatarRigPose a, AvatarRigPose b, double t) {
    return AvatarRigPose(
      leftLeg: RigPartTransform.lerp(a.leftLeg, b.leftLeg, t),
      rightLeg: RigPartTransform.lerp(a.rightLeg, b.rightLeg, t),
      torsoOutfit: RigPartTransform.lerp(a.torsoOutfit, b.torsoOutfit, t),
      leftArm: RigPartTransform.lerp(a.leftArm, b.leftArm, t),
      rightArm: RigPartTransform.lerp(a.rightArm, b.rightArm, t),
      headFace: RigPartTransform.lerp(a.headFace, b.headFace, t),
      hairAccessory: RigPartTransform.lerp(a.hairAccessory, b.hairAccessory, t),
      isBlinking: b.isBlinking,
      shadowScale:
          ui.lerpDouble(a.shadowScale, b.shadowScale, t) ?? b.shadowScale,
    );
  }
}

class AvatarRigPoseSolver {
  AvatarRigPoseSolver._();

  static const double blinkIntervalSeconds = 3.6;
  static const double blinkDurationSeconds = 0.12;
  static const double headLagSeconds = 0.10;

  static bool shouldBlinkAt(double elapsedSeconds) {
    if (elapsedSeconds < 0) {
      return false;
    }
    final phase = elapsedSeconds % blinkIntervalSeconds;
    return phase >= blinkIntervalSeconds - blinkDurationSeconds;
  }

  static AvatarRigPose solve(
    IeumCharacterState state,
    double elapsedSeconds, {
    double amplitude = 0,
    double pokePulse = 0,
  }) {
    final t = elapsedSeconds;
    final laggedT = math.max(0.0, t - headLagSeconds);
    final breath = math.sin(t * 2.8) * 0.016;
    final laggedBreath = math.sin(laggedT * 2.8) * 0.016;
    final amp = amplitude.clamp(0.0, 1.0);
    final poke = pokePulse.clamp(0.0, 1.0);
    final isBlinking = state == IeumCharacterState.sleep || shouldBlinkAt(t);

    final double torsoDy;
    final double torsoTilt;
    final double leftLegDy;
    final double rightLegDy;
    final double leftArmRot;
    final double rightArmRot;
    final double leftArmDy;
    final double rightArmDy;
    final double headRot;
    final double headDy;
    final double shadowScale;

    switch (state) {
      case IeumCharacterState.idle:
        torsoDy = -math.sin(t * 2.8) * 0.6;
        torsoTilt = 0.0;
        leftLegDy = 0.0;
        rightLegDy = 0.0;
        leftArmRot = math.sin(t * 2.8) * 0.05;
        rightArmRot = -math.sin(t * 2.8) * 0.05;
        leftArmDy = torsoDy;
        rightArmDy = torsoDy;
        headRot = math.sin(laggedT * 1.4) * 0.03;
        headDy = -math.sin(laggedT * 2.8) * 0.7;
        shadowScale = 1.0;
      case IeumCharacterState.wave:
        torsoDy = -math.sin(t * 5.0).abs() * 1.2;
        torsoTilt = math.sin(t * 5.0) * 0.04;
        leftLegDy = 0.0;
        rightLegDy = 0.0;
        leftArmRot = 0.08;
        rightArmRot = -0.75 + math.sin(t * 8.0) * 0.35;
        leftArmDy = torsoDy;
        rightArmDy = torsoDy - 1.2;
        headRot = math.sin(laggedT * 5.0) * 0.06;
        headDy = -math.sin(laggedT * 5.0).abs() * 1.3;
        shadowScale = 0.96;
      case IeumCharacterState.cheer:
      case IeumCharacterState.celebrate:
        final jump = math.sin(t * 6.4).abs();
        torsoDy = -jump * 3.5;
        torsoTilt = math.sin(t * 3.2) * 0.05;
        leftLegDy = -jump * 2.2;
        rightLegDy = -jump * 2.2;
        leftArmRot = 0.65 + math.sin(t * 6.4) * 0.15;
        rightArmRot = -0.65 - math.sin(t * 6.4) * 0.15;
        leftArmDy = torsoDy - 1.0;
        rightArmDy = torsoDy - 1.0;
        headRot = math.sin(laggedT * 3.2) * 0.06;
        headDy = -math.sin(laggedT * 6.4).abs() * 3.6;
        shadowScale = (1.0 - jump * 0.18).clamp(0.76, 1.0);
      case IeumCharacterState.think:
      case IeumCharacterState.sadSoft:
        torsoDy = -math.sin(t * 2.2) * 0.4;
        torsoTilt = -0.04;
        leftLegDy = 0.0;
        rightLegDy = 0.0;
        leftArmRot = 0.10;
        rightArmRot = -0.45 + math.sin(t * 2.2) * 0.04;
        leftArmDy = torsoDy;
        rightArmDy = torsoDy - 0.6;
        headRot = -0.08 + math.sin(laggedT * 1.6) * 0.03;
        headDy = -math.sin(laggedT * 2.2) * 0.5;
        shadowScale = 1.0;
      case IeumCharacterState.talk:
        final pulse = (math.sin(t * 10.0).abs() * 0.6 + 0.4) * amp;
        torsoDy = -pulse * 1.2;
        torsoTilt = math.sin(t * 3.5) * 0.03;
        leftLegDy = 0.0;
        rightLegDy = 0.0;
        leftArmRot = 0.12 + math.sin(t * 7.0) * 0.14 * amp;
        rightArmRot = -0.12 - math.sin(t * 7.0) * 0.14 * amp;
        leftArmDy = torsoDy;
        rightArmDy = torsoDy;
        headRot = math.sin(laggedT * 5.0) * 0.05;
        headDy = -pulse * 1.4;
        shadowScale = 1.0;
      case IeumCharacterState.listen:
        torsoDy = -math.sin(t * 3.0) * 0.5;
        torsoTilt = 0.03;
        leftLegDy = 0.0;
        rightLegDy = 0.0;
        leftArmRot = 0.04;
        rightArmRot = -0.04;
        leftArmDy = torsoDy;
        rightArmDy = torsoDy;
        headRot = 0.09 + math.sin(laggedT * 2.0) * 0.02;
        headDy = -math.sin(laggedT * 3.0) * 0.6;
        shadowScale = 1.0;
      case IeumCharacterState.sleep:
        torsoDy = 0.8 + math.sin(t * 1.8) * 0.4;
        torsoTilt = 0.03;
        leftLegDy = 0.4;
        rightLegDy = 0.4;
        leftArmRot = 0.02;
        rightArmRot = -0.02;
        leftArmDy = torsoDy;
        rightArmDy = torsoDy;
        headRot = 0.10;
        headDy = 0.9 + math.sin(laggedT * 1.8) * 0.45;
        shadowScale = 1.04;
      case IeumCharacterState.tryOn:
        final walk = math.sin(t * 8.0);
        torsoDy = -walk.abs() * 1.5;
        torsoTilt = walk * 0.04;
        leftLegDy = math.max(0.0, walk) * 1.6;
        rightLegDy = math.max(0.0, -walk) * 1.6;
        leftArmRot = -walk * 0.45;
        rightArmRot = walk * 0.45;
        leftArmDy = torsoDy;
        rightArmDy = torsoDy;
        headRot = math.sin(laggedT * 4.0) * 0.04;
        headDy = -math.sin(laggedT * 8.0).abs() * 1.6;
        shadowScale = 0.94;
    }

    final hairBounceDy = headDy - laggedBreath * 8.0 - poke * 2.4;

    return AvatarRigPose(
      leftLeg: RigPartTransform(dy: leftLegDy),
      rightLeg: RigPartTransform(dy: rightLegDy),
      torsoOutfit: RigPartTransform(
        dy: torsoDy - poke * 1.5,
        rotation: torsoTilt,
        scaleX: 1.0 - breath * 0.5 + poke * 0.05,
        scaleY: 1.0 + breath - poke * 0.05,
      ),
      leftArm: RigPartTransform(dy: leftArmDy, rotation: leftArmRot),
      rightArm: RigPartTransform(dy: rightArmDy, rotation: rightArmRot),
      headFace: RigPartTransform(
        dy: headDy - poke * 1.8,
        rotation: headRot,
      ),
      hairAccessory: RigPartTransform(
        dy: hairBounceDy,
        rotation: headRot * 1.15,
        scaleY: 1.0 + poke * 0.04,
      ),
      isBlinking: isBlinking,
      shadowScale: shadowScale,
    );
  }
}

class AvatarRigSpring {
  AvatarRigPose? _current;
  IeumCharacterState? _lastState;
  double _blend = 1.0;

  AvatarRigPose step({
    required IeumCharacterState targetState,
    required double elapsedSeconds,
    required double dtSeconds,
    double amplitude = 0,
    double pokePulse = 0,
  }) {
    final target = AvatarRigPoseSolver.solve(
      targetState,
      elapsedSeconds,
      amplitude: amplitude,
      pokePulse: pokePulse,
    );
    if (_lastState != targetState) {
      _lastState = targetState;
      if (_current != null) {
        _blend = 0.0;
      }
    }
    if (_current == null || _blend >= 1.0) {
      _current = target;
      _blend = 1.0;
      return target;
    }
    _blend = (_blend + dtSeconds * 6.5).clamp(0.0, 1.0);
    final eased = 1.0 - math.pow(1.0 - _blend, 3).toDouble();
    final next = AvatarRigPose.lerp(_current!, target, eased);
    _current = next;
    return next;
  }
}

class VoxelAvatarRigPainter extends CustomPainter {
  VoxelAvatarRigPainter({
    required this.scene,
    required this.look,
    required this.poseName,
    required this.world,
    required this.poseNotifier,
  }) : super(repaint: poseNotifier);

  final VoxelScene scene;
  final AvatarLook look;
  final String poseName;
  final ui.Rect world;
  final ValueNotifier<AvatarRigPose> poseNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    final parts = scene.composeAvatarParts(look, poseName, 0);
    final rig = poseNotifier.value;
    final viewport =
        VoxelViewport(world, size, padding: VoxelStyle.avatarPadding);
    viewport.apply(canvas);

    final torsoPivot = projectVoxel(4.5, 3.5, 11.0);
    final leftShoulderPivot = projectVoxel(1.5, 3.5, 14.0);
    final rightShoulderPivot = projectVoxel(7.5, 3.5, 14.0);
    final neckPivot = projectVoxel(4.5, 3.5, 16.0);
    final hipLeftPivot = projectVoxel(2.5, 3.5, 5.0);
    final hipRightPivot = projectVoxel(6.5, 3.5, 5.0);

    _drawPart(canvas, 'leftLeg', parts.leftLeg, rig.leftLeg, hipLeftPivot);
    _drawPart(canvas, 'rightLeg', parts.rightLeg, rig.rightLeg, hipRightPivot);
    _drawPart(
      canvas,
      'torso',
      parts.torsoOutfit,
      rig.torsoOutfit,
      torsoPivot,
    );
    _drawPart(
      canvas,
      'leftArm',
      parts.leftArm,
      rig.leftArm,
      leftShoulderPivot,
    );
    _drawPart(canvas, 'head', parts.headFace, rig.headFace, neckPivot);
    if (rig.isBlinking && parts.eyesBlink.isNotEmpty) {
      _drawPart(canvas, 'blink', parts.eyesBlink, rig.headFace, neckPivot);
    }
    _drawPart(
      canvas,
      'hair',
      parts.hairAccessory,
      rig.hairAccessory,
      neckPivot,
    );
    _drawPart(
      canvas,
      'rightArm',
      parts.rightArm,
      rig.rightArm,
      rightShoulderPivot,
    );
  }

  void _drawPart(
    Canvas canvas,
    String partKey,
    VoxelMap voxels,
    RigPartTransform transform,
    Offset pivot,
  ) {
    if (voxels.isEmpty) {
      return;
    }
    final mesh = VoxelMesh.cached(
      'rig|${look.key}|$poseName|$partKey',
      () => buildFaces(scene, voxels),
    );
    canvas.save();
    canvas.translate(pivot.dx + transform.dx, pivot.dy + transform.dy);
    if (transform.rotation != 0) {
      canvas.rotate(transform.rotation);
    }
    if (transform.scaleX != 1 || transform.scaleY != 1) {
      canvas.scale(transform.scaleX, transform.scaleY);
    }
    canvas.translate(-pivot.dx, -pivot.dy);
    canvas.drawPicture(mesh.picture);
    canvas.restore();
  }

  @override
  bool shouldRepaint(VoxelAvatarRigPainter old) =>
      old.scene != scene ||
      old.look.key != look.key ||
      old.poseName != poseName;
}
