import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';

void main() {
  const scheduler = Sm2Scheduler();
  final now = DateTime.utc(2026, 12, 15, 10);

  test('schedules 1 day then 6 days then ease-multiplied interval', () {
    final initial = SrsCardState(
      easeFactor: 2.5,
      intervalDays: 0,
      repetitions: 0,
      dueAt: now,
    );
    final first = scheduler.schedule(initial, 4, now);
    expect(first.repetitions, 1);
    expect(first.intervalDays, 1);

    final second = scheduler.schedule(first, 5, now);
    expect(second.repetitions, 2);
    expect(second.intervalDays, 6);

    final third = scheduler.schedule(second, 4, now);
    expect(third.repetitions, 3);
    expect(third.intervalDays, 16);
  });

  test('resets repetitions and interval on failing grade', () {
    final mastered = SrsCardState(
      easeFactor: 2.5,
      intervalDays: 15,
      repetitions: 3,
      dueAt: now,
    );
    final again = scheduler.schedule(mastered, 1, now);
    expect(again.repetitions, 0);
    expect(again.intervalDays, 1);
    expect(again.easeFactor, greaterThanOrEqualTo(Sm2Scheduler.minEaseFactor));
  });

  test('throws ArgumentError on out of range grade', () {
    final initial = SrsCardState(
        easeFactor: 2.5, intervalDays: 0, repetitions: 0, dueAt: now);
    expect(() => scheduler.schedule(initial, 6, now), throwsArgumentError);
  });
}
