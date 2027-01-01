import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/voxel/voxel_avatar_rig.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/theme/ieum_theme.dart';

void main() {
  final scene =
      VoxelScene.parse(File('assets/voxel/scene.json').readAsStringSync());

  group('AvatarVoxelParts & Articulated Rig', () {
    test('composeAvatarParts splits body parts and preserves customization',
        () {
      const lookA = AvatarLook(
        outfit: 'hanbok_01',
        expression: 'proud',
        hair: 'long_01',
        accessory: 'glasses_01',
        skin: 'base_skin_4',
      );
      const lookB = AvatarLook(
        outfit: 'hoodie_01',
        expression: 'happy',
        hair: 'short_01',
        accessory: 'none',
        skin: 'base_skin_1',
      );

      final partsA = scene.composeAvatarParts(lookA, 'idle', 0);
      final partsB = scene.composeAvatarParts(lookB, 'idle', 0);

      expect(partsA.leftLeg, isNotEmpty);
      expect(partsA.rightLeg, isNotEmpty);
      expect(partsA.torsoOutfit, isNotEmpty);
      expect(partsA.leftArm, isNotEmpty);
      expect(partsA.rightArm, isNotEmpty);
      expect(partsA.headFace, isNotEmpty);
      expect(partsA.eyesBlink, isNotEmpty);
      expect(partsA.hairAccessory, isNotEmpty);
      expect(partsA.hairAccessory.length, isNot(partsB.hairAccessory.length));
      expect(partsA.torsoOutfit.length, isNot(partsB.torsoOutfit.length));
    });

    test(
        'AvatarRigPoseSolver articulates joints, head lag, and procedural blink',
        () {
      final wavePose = AvatarRigPoseSolver.solve(IeumCharacterState.wave, 0.25);
      final cheerPose =
          AvatarRigPoseSolver.solve(IeumCharacterState.cheer, 0.25);
      final thinkPose =
          AvatarRigPoseSolver.solve(IeumCharacterState.think, 0.25);

      expect(wavePose.rightArm.rotation, isNot(wavePose.leftArm.rotation));
      expect(cheerPose.leftArm.rotation, greaterThan(0.4));
      expect(cheerPose.rightArm.rotation, lessThan(-0.4));
      expect(thinkPose.headFace.rotation, lessThan(0));

      expect(AvatarRigPoseSolver.shouldBlinkAt(1.0), isFalse);
      expect(AvatarRigPoseSolver.shouldBlinkAt(3.55), isTrue);
      expect(
        AvatarRigPoseSolver.solve(IeumCharacterState.sleep, 1.0).isBlinking,
        isTrue,
      );
    });

    test('AvatarRigSpring blends smoothly when state changes', () {
      final spring = AvatarRigSpring();
      final idlePose = spring.step(
        targetState: IeumCharacterState.idle,
        elapsedSeconds: 0.5,
        dtSeconds: 0.016,
      );
      final blendPose = spring.step(
        targetState: IeumCharacterState.cheer,
        elapsedSeconds: 0.516,
        dtSeconds: 0.016,
      );
      final fullCheer = AvatarRigPoseSolver.solve(
        IeumCharacterState.cheer,
        0.516,
      );

      expect(
        blendPose.leftArm.rotation,
        greaterThan(idlePose.leftArm.rotation),
      );
      expect(
        blendPose.leftArm.rotation,
        lessThan(fullCheer.leftArm.rotation),
      );
    });

    testWidgets(
        'VoxelAvatar mounts cleanly with TickerMode enabled and disabled',
        (tester) async {
      const config = AvatarConfig(
        base: 'default',
        preset: 'preset_03',
        palette: {'skin': 'base_skin_2'},
        layers: AvatarLayers(),
      );

      for (final enabled in [true, false]) {
        await tester.pumpWidget(
          TickerMode(
            enabled: enabled,
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: const Scaffold(
                body: Center(
                  child: VoxelAvatar(
                    config: config,
                    size: 112,
                    state: IeumCharacterState.cheer,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }
    });
  });
}
