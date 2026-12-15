import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/count_up.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/debug/widget_gallery_screen.dart';

class _SpyFeedbackService implements FeedbackService {
  final List<FeedbackType> played = [];
  bool _sfx = true;
  bool _haptics = true;

  @override
  bool get sfxEnabled => _sfx;

  @override
  bool get hapticsEnabled => _haptics;

  @override
  Future<void> init() async {}

  @override
  Future<void> duckFor(Duration duration) async {}

  @override
  void play(FeedbackType type) {
    played.add(type);
  }

  @override
  void setHapticsEnabled(bool enabled) {
    _haptics = enabled;
  }

  @override
  void setSfxEnabled(bool enabled) {
    _sfx = enabled;
  }
}

void main() {
  testWidgets('VoxelButton triggers feedback and onTap callback',
      (WidgetTester tester) async {
    final spy = _SpyFeedbackService();
    IeumFeedback.install(spy);
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: MotionScope(
          child: Scaffold(
            body: VoxelButton(
              label: 'Aksi',
              feedbackType: FeedbackType.correct,
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Aksi'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
    expect(spy.played, contains(FeedbackType.correct));
  });

  testWidgets('CountUp updates value and respects reduce motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MotionScope(
          reduceMotionOverride: true,
          child: Scaffold(body: CountUp(value: 250, suffix: ' EXP')),
        ),
      ),
    );
    expect(find.text('250 EXP'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: MotionScope(
          reduceMotionOverride: true,
          child: Scaffold(body: CountUp(value: 300, suffix: ' EXP')),
        ),
      ),
    );
    expect(find.text('300 EXP'), findsOneWidget);
  });

  testWidgets('BlockProgress and StaggerIn render cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MotionScope(
          child: Scaffold(
            body: Column(
              children: [
                BlockProgress(
                  value: 0.6,
                  totalBlocks: 5,
                  semanticLabel: 'Progres',
                ),
                StaggerIn(index: 1, child: Text('Item Stagger')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Item Stagger'), findsOneWidget);
    expect(find.bySemanticsLabel('Progres'), findsOneWidget);
  });

  testWidgets('WidgetGalleryScreen renders primitives and opens IeumSheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WidgetGalleryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Widget Gallery'), findsOneWidget);
    expect(find.text('Reduce Motion'), findsOneWidget);

    await tester.tap(find.text('+50 EXP'));
    await tester.pumpAndSettle();
    expect(find.text('170 EXP'), findsOneWidget);

    await tester.tap(find.text('Buka IeumSheet'));
    await tester.pumpAndSettle();
    expect(find.text('IeumSheet Detent'), findsOneWidget);
  });
}
