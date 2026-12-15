import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/features/rewards/celebration_dialog.dart';
import 'package:ieum_app/models/profile_models.dart';

class _SpyFeedback implements FeedbackService {
  final List<FeedbackType> played = [];

  @override
  bool get sfxEnabled => true;

  @override
  bool get hapticsEnabled => true;

  @override
  Future<void> init() async {}

  @override
  Future<void> duckFor(Duration duration) async {}

  @override
  void play(FeedbackType type) => played.add(type);

  @override
  void setHapticsEnabled(bool enabled) {}

  @override
  void setSfxEnabled(bool enabled) {}
}

void main() {
  const sampleProfile = UserProfile(
    userId: 'u-1',
    displayName: 'Minji',
    targetTopikLevel: 2,
    preferredLanguage: PreferredLanguage.id,
    avatarConfig: AvatarConfig(
      base: 'default',
      preset: 'preset_01',
      palette: {'background': '#26346E'},
    ),
    stats: ProfileStats(
      level: 2,
      exp: 120,
      streakDays: 7,
      longestStreakDays: 10,
    ),
  );

  testWidgets('triggers levelUp, streakUp, and rewardChest moments cleanly',
      (WidgetTester tester) async {
    final spy = _SpyFeedback();
    IeumFeedback.install(spy);
    final l10n = IeumL10n.of(PreferredLanguage.id);
    var chestOpened = false;

    await tester.pumpWidget(
      MotionScope(
        reduceMotionOverride: true,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () => showCelebrationMoment(
                      context: context,
                      kind: CelebrationKind.levelUp,
                      profile: sampleProfile,
                      l10n: l10n,
                    ),
                    child: const Text('Level'),
                  ),
                  ElevatedButton(
                    onPressed: () => showCelebrationMoment(
                      context: context,
                      kind: CelebrationKind.streakUp,
                      profile: sampleProfile,
                      l10n: l10n,
                    ),
                    child: const Text('Streak'),
                  ),
                  ElevatedButton(
                    onPressed: () => showCelebrationMoment(
                      context: context,
                      kind: CelebrationKind.rewardChest,
                      profile: sampleProfile,
                      l10n: l10n,
                      onChestOpened: () => chestOpened = true,
                    ),
                    child: const Text('Chest'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Level'));
    await tester.pumpAndSettle();
    expect(find.text('Naik ke Level 2!'), findsOneWidget);
    expect(spy.played, contains(FeedbackType.levelUp));
    await tester.tap(find.text('LANJUTKAN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Streak'));
    await tester.pumpAndSettle();
    expect(find.text('Streak 7 Hari!'), findsOneWidget);
    expect(spy.played, contains(FeedbackType.streak));
    await tester.tap(find.text('LANJUTKAN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ketuk untuk Membuka Peti'));
    await tester.pumpAndSettle();
    expect(chestOpened, isTrue);
    expect(spy.played, contains(FeedbackType.chest));
  });
}
