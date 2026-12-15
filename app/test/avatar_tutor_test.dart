import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar_builder.dart';
import 'package:ieum_app/features/avatar/voxel_character_motion.dart';
import 'package:ieum_app/features/debug/avatar_debug_screen.dart';
import 'package:ieum_app/models/profile_models.dart';

void main() {
  test(
      'VoxelPoseCalculator keeps squash & stretch within limits for all states',
      () {
    for (final state in IeumCharacterState.values) {
      final pose = VoxelPoseCalculator.compute(state, 0.25, amplitude: 0.8);
      expect(pose.scaleX, inInclusiveRange(0.88, 1.12));
      expect(pose.scaleY, inInclusiveRange(0.88, 1.12));
    }

    final reduced = VoxelPoseCalculator.compute(
      IeumCharacterState.celebrate,
      0.5,
      reduceMotion: true,
    );
    expect(reduced.dy, 0);
    expect(reduced.scaleY, 1.0);
  });

  testWidgets('AvatarDebugScreen triggers every character state cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AvatarDebugScreen()));
    await tester.pump();

    for (final state in IeumCharacterState.values) {
      final chip = find.byKey(ValueKey('state_${state.name}'));
      expect(chip, findsOneWidget);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pump();
      expect(find.text('Avatar (${state.name})'), findsOneWidget);
      expect(find.text('Tutor (${state.name})'), findsOneWidget);
    }
  });

  testWidgets('VoxelAvatarBuilder switches category and updates AvatarLayers',
      (WidgetTester tester) async {
    var current = const AvatarLayers();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: VoxelAvatarBuilder(
              layers: current,
              onChanged: (next) => current = next,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('wave'));
    await tester.tap(find.text('wave'));
    await tester.pump();
    expect(current.hair, 'wave_01');

    await tester.ensureVisible(find.text('Outfit'));
    await tester.tap(find.text('Outfit'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('hanbok'));
    await tester.tap(find.text('hanbok'));
    await tester.pump();
    expect(current.outfit, 'hanbok_01');
  });
}
