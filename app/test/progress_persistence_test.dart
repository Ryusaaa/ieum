import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/practice/hangul_mastery_controller.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

UserProfile _sampleProfile({
  required String userId,
  required String username,
  int exp = 0,
  int level = 1,
  int streak = 0,
  int longest = 0,
}) {
  return UserProfile(
    userId: userId,
    username: username,
    displayName: username,
    targetTopikLevel: 1,
    preferredLanguage: PreferredLanguage.id,
    avatarConfig: const AvatarConfig(
      base: 'default',
      preset: 'preset_01',
      palette: {'background': '#26346E', 'accent': '#F7D46E'},
      layers: AvatarLayers(),
    ),
    stats: ProfileStats(
      level: level,
      exp: exp,
      streakDays: streak,
      longestStreakDays: longest,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SRS dueAt, EXP, and streak persist across app restarts', () async {
    final now = DateTime(2026, 6, 10, 9, 0);
    final c1 = ProviderContainer(
      overrides: [progressClockProvider.overrideWithValue(() => now)],
    );
    await c1.read(srsProvider.notifier).ensureHydrated();
    await c1.read(profileProvider.notifier).ensureHydrated();

    c1.read(srsProvider.notifier).reviewCard('seed-ieum', 4, now: now);
    final expectedDue =
        c1.read(srsProvider).cards.firstWhere((c) => c.id == 'seed-ieum').state;

    final awarded1 = c1
        .read(profileProvider.notifier)
        .addExp(10, itemKey: 'srs:seed-ieum', now: now);
    final awardedDup = c1
        .read(profileProvider.notifier)
        .addExp(10, itemKey: 'srs:seed-ieum', now: now);
    c1.read(profileProvider.notifier).recordStudySession(now: now);

    expect(awarded1, isTrue);
    expect(awardedDup, isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 20));
    c1.dispose();

    final c2 = ProviderContainer(
      overrides: [progressClockProvider.overrideWithValue(() => now)],
    );
    addTearDown(c2.dispose);
    await c2.read(srsProvider.notifier).ensureHydrated();
    await c2.read(profileProvider.notifier).ensureHydrated();

    final restoredCard =
        c2.read(srsProvider).cards.firstWhere((c) => c.id == 'seed-ieum').state;
    expect(restoredCard.dueAt, expectedDue.dueAt);
    expect(restoredCard.intervalDays, expectedDue.intervalDays);
    expect(restoredCard.repetitions, expectedDue.repetitions);

    final restoredStats = c2.read(profileProvider).stats;
    expect(restoredStats.exp, 10);
    expect(restoredStats.streakDays, 1);
    expect(restoredStats.longestStreakDays, 1);

    final blockedSameDay = c2
        .read(profileProvider.notifier)
        .addExp(10, itemKey: 'srs:seed-ieum', now: now);
    expect(blockedSameDay, isFalse);

    final nextDay = DateTime(2026, 6, 11, 8, 0);
    final allowedNextDay = c2
        .read(profileProvider.notifier)
        .addExp(10, itemKey: 'srs:seed-ieum', now: nextDay);
    c2.read(profileProvider.notifier).recordStudySession(now: nextDay);
    expect(allowedNextDay, isTrue);
    expect(c2.read(profileProvider).stats.exp, 20);
    expect(c2.read(profileProvider).stats.streakDays, 2);
  });

  test('server applyProfile never overwrites higher local EXP or longestStreak',
      () async {
    final now = DateTime(2026, 6, 10, 10, 0);
    final key = ProgressStore.resolveAccountKey(
      isSignedIn: true,
      isOfflineMode: false,
      userId: 'user-1',
      email: 'u1@example.com',
    );
    final store = ProgressStore();
    await store.saveStats(
      key,
      const PersistedStatsData(
        exp: 240,
        level: 3,
        streakDays: 4,
        longestStreakDays: 7,
        lastStudyDateKey: '2026-06-10',
      ),
    );

    final container = ProviderContainer(
      overrides: [progressClockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);

    container.read(profileProvider.notifier).applyProfile(
          _sampleProfile(
            userId: 'user-1',
            username: 'u1',
            exp: 50,
            level: 1,
            streak: 1,
            longest: 2,
          ),
          fromServer: true,
        );
    await container.read(profileProvider.notifier).ensureHydrated();

    final stats = container.read(profileProvider).stats;
    expect(stats.exp, 240);
    expect(stats.level, 3);
    expect(stats.longestStreakDays, 7);
    expect(stats.streakDays, 4);
  });

  test('two accounts do not share SRS, stats, Hangul mastery, or activity',
      () async {
    final now = DateTime(2026, 6, 10, 11, 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ieum.auth.signed_in', true);
    await prefs.setBool('ieum.auth.offline_mode', false);
    await prefs.setString('ieum.auth.user_id', 'account-a');
    await prefs.setString('ieum.auth.email', 'a@example.com');

    final cA = ProviderContainer(
      overrides: [progressClockProvider.overrideWithValue(() => now)],
    );
    cA.read(authProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await cA.read(srsProvider.notifier).ensureHydrated();
    await cA.read(profileProvider.notifier).ensureHydrated();
    await cA.read(hangulMasteryProvider.notifier).ensureHydrated();

    cA.read(srsProvider.notifier).reviewCard('seed-ieum', 4, now: now);
    cA.read(profileProvider.notifier).addExp(30, now: now);
    cA.read(profileProvider.notifier).recordStudySession(now: now);
    cA.read(hangulMasteryProvider.notifier).completeStage('ㄱ', 2, now: now);
    cA.read(studyActivityProvider.notifier).recordActivity(
          kind: StudyActivityKind.vocab,
          correct: true,
          expEarned: 30,
          now: now,
        );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    cA.dispose();

    await prefs.setString('ieum.auth.user_id', 'account-b');
    await prefs.setString('ieum.auth.email', 'b@example.com');

    final cB = ProviderContainer(
      overrides: [progressClockProvider.overrideWithValue(() => now)],
    );
    addTearDown(cB.dispose);
    cB.read(authProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await cB.read(srsProvider.notifier).ensureHydrated();
    await cB.read(profileProvider.notifier).ensureHydrated();
    await cB.read(hangulMasteryProvider.notifier).ensureHydrated();

    final cardB =
        cB.read(srsProvider).cards.firstWhere((c) => c.id == 'seed-ieum').state;
    expect(cardB.repetitions, 0);
    expect(cB.read(profileProvider).stats.exp, 0);
    expect(cB.read(profileProvider).stats.streakDays, 0);
    expect(cB.read(hangulMasteryProvider)['ㄱ'], isNull);
    expect(cB.read(studyActivityProvider), isEmpty);
  });

  test('migrates legacy ieum.hangul.mastery into per-account key safely',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      ProgressStore.legacyHangulMasteryKey,
      jsonEncode({'ㄱ': 75, 'ㅏ': 100}),
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(hangulMasteryProvider.notifier).ensureHydrated();

    expect(container.read(hangulMasteryProvider)['ㄱ']?.stage, 1);
    expect(container.read(hangulMasteryProvider)['ㄱ']?.percent, 20);
    expect(container.read(hangulMasteryProvider)['ㅏ']?.stage, 2);
    expect(container.read(hangulMasteryProvider)['ㅏ']?.percent, 60);
    expect(prefs.getString(ProgressStore.legacyHangulMasteryKey), isNull);
    expect(
      prefs.getString(ProgressStore.hangulMasteryKey('local')),
      isNotNull,
    );
  });

  test('daily quest uses local device date key instead of UTC', () {
    final localEarlyMorning = DateTime(2026, 6, 10, 1, 30);
    final container = ProviderContainer(
      overrides: [
        progressClockProvider.overrideWithValue(() => localEarlyMorning),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(dailyQuestProvider).dateKey,
      localDateKey(localEarlyMorning),
    );
  });
}
