import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/study_streak.dart';

void main() {
  group('StudyStreakState', () {
    test('first session sets streak and longestStreak to 1', () {
      const initial = StudyStreakState();
      final next = initial.recordSession(DateTime(2026, 6, 10, 9, 0));

      expect(next.streakDays, 1);
      expect(next.longestStreakDays, 1);
      expect(next.lastStudyDateKey, '2026-06-10');
    });

    test('same local day keeps streak unchanged across UTC midnight', () {
      final t1 = DateTime(2026, 6, 10, 6, 30);
      final t2 = DateTime(2026, 6, 10, 8, 30);
      final afterFirst = const StudyStreakState().recordSession(t1);
      final afterSecond = afterFirst.recordSession(t2);

      expect(afterSecond.streakDays, 1);
      expect(afterSecond.longestStreakDays, 1);
      expect(afterSecond.lastStudyDateKey, '2026-06-10');
    });

    test('consecutive local day increments streak and updates longestStreak',
        () {
      final day1 = const StudyStreakState().recordSession(
        DateTime(2026, 6, 10, 22, 0),
      );
      final day2 = day1.recordSession(DateTime(2026, 6, 11, 7, 15));
      final day3 = day2.recordSession(DateTime(2026, 6, 12, 8, 0));

      expect(day2.streakDays, 2);
      expect(day3.streakDays, 3);
      expect(day3.longestStreakDays, 3);
    });

    test('gap greater than one day resets streak to 1 and keeps longestStreak',
        () {
      var streak = const StudyStreakState();
      streak = streak.recordSession(DateTime(2026, 6, 10, 10, 0));
      streak = streak.recordSession(DateTime(2026, 6, 11, 10, 0));
      streak = streak.recordSession(DateTime(2026, 6, 12, 10, 0));
      expect(streak.longestStreakDays, 3);

      final afterGap = streak.recordSession(DateTime(2026, 6, 14, 10, 0));
      expect(afterGap.streakDays, 1);
      expect(afterGap.longestStreakDays, 3);
      expect(afterGap.lastStudyDateKey, '2026-06-14');
    });

    test('clock moving backwards does not decrement streak', () {
      final day2 = const StudyStreakState()
          .recordSession(DateTime(2026, 6, 10, 10, 0))
          .recordSession(DateTime(2026, 6, 11, 10, 0));
      final earlier = day2.recordSession(DateTime(2026, 6, 9, 10, 0));

      expect(earlier.streakDays, 2);
      expect(earlier.longestStreakDays, 2);
    });
  });

  group('DailyExpLedger', () {
    test('awards once per item per local day and resets next day', () {
      const ledger = DailyExpLedger();
      final day1Morning = DateTime(2026, 6, 10, 9, 0);
      final day1Night = DateTime(2026, 6, 10, 21, 0);
      final day2Morning = DateTime(2026, 6, 11, 8, 0);

      final c1 = ledger.tryClaim('srs:seed-ieum', day1Morning);
      expect(c1.awarded, isTrue);

      final c2 = c1.ledger.tryClaim('srs:seed-ieum', day1Night);
      expect(c2.awarded, isFalse);

      final c3 = c2.ledger.tryClaim('hangul:ㄱ', day1Night);
      expect(c3.awarded, isTrue);

      final c4 = c3.ledger.tryClaim('srs:seed-ieum', day2Morning);
      expect(c4.awarded, isTrue);
    });
  });

  group('DailyActivityRecord', () {
    test('accumulates metrics and round-trips JSON cleanly', () {
      var record = const DailyActivityRecord(dateKey: '2026-06-10');
      record = record.addResult(
        kind: StudyActivityKind.vocab,
        correct: true,
        seconds: 45,
        exp: 10,
        completedSession: true,
      );
      record = record.addResult(
        kind: StudyActivityKind.vocab,
        correct: false,
        seconds: 20,
      );
      record = record.addResult(
        kind: StudyActivityKind.grammar,
        correct: true,
        seconds: 30,
        exp: 5,
        completedSession: true,
      );

      final restored = DailyActivityRecord.fromJson(
        '2026-06-10',
        record.toJson(),
      );
      expect(restored.studySeconds, 95);
      expect(restored.correctByKind['vocab'], 1);
      expect(restored.wrongByKind['vocab'], 1);
      expect(restored.correctByKind['grammar'], 1);
      expect(restored.expEarned, 15);
      expect(restored.sessionsCompleted, 2);
    });
  });
}
