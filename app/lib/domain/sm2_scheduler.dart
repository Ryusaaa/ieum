class SrsCardState {
  const SrsCardState({
    required this.easeFactor,
    required this.intervalDays,
    required this.repetitions,
    required this.dueAt,
  });

  final double easeFactor;
  final int intervalDays;
  final int repetitions;
  final DateTime dueAt;
}

abstract interface class SrsScheduler {
  SrsCardState schedule(SrsCardState current, int grade, DateTime reviewedAt);
}

class Sm2Scheduler implements SrsScheduler {
  const Sm2Scheduler();

  static const double minEaseFactor = 1.3;
  static const double defaultEaseFactor = 2.5;
  static const int passingGrade = 3;
  static const int maxGrade = 5;

  @override
  SrsCardState schedule(SrsCardState current, int grade, DateTime reviewedAt) {
    if (grade < 0 || grade > maxGrade) {
      throw ArgumentError.value(
          grade, 'grade', 'Grade must be between 0 and 5');
    }
    final ease = current.easeFactor < minEaseFactor
        ? defaultEaseFactor
        : current.easeFactor;
    final int reps;
    final int interval;
    if (grade < passingGrade) {
      reps = 0;
      interval = 1;
    } else {
      reps = current.repetitions + 1;
      interval = switch (current.repetitions) {
        0 => 1,
        1 => 6,
        _ => (current.intervalDays * ease).round(),
      };
    }
    final delta = 0.1 - (maxGrade - grade) * (0.08 + (maxGrade - grade) * 0.02);
    final nextEase =
        (ease + delta) < minEaseFactor ? minEaseFactor : (ease + delta);
    final roundedEase = (nextEase * 1000).round() / 1000;
    return SrsCardState(
      easeFactor: roundedEase,
      intervalDays: interval,
      repetitions: reps,
      dueAt: reviewedAt.toUtc().add(Duration(days: interval)),
    );
  }
}
