import 'dart:math' as math;

String localDateKey(DateTime localTime) {
  final local = localTime.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

int calendarDayDifference(String fromDateKey, String toDateKey) {
  final from = _parseDateKey(fromDateKey);
  final to = _parseDateKey(toDateKey);
  if (from == null || to == null) {
    return 0;
  }
  return to.difference(from).inDays;
}

DateTime? _parseDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) {
    return null;
  }
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) {
    return null;
  }
  return DateTime.utc(y, m, d);
}

class StudyStreakState {
  const StudyStreakState({
    this.streakDays = 0,
    this.longestStreakDays = 0,
    this.lastStudyDateKey,
  });

  final int streakDays;
  final int longestStreakDays;
  final String? lastStudyDateKey;

  StudyStreakState recordSession(DateTime now) {
    final today = localDateKey(now);
    final last = lastStudyDateKey;
    if (last == null || last.isEmpty) {
      return StudyStreakState(
        streakDays: 1,
        longestStreakDays: math.max(longestStreakDays, 1),
        lastStudyDateKey: today,
      );
    }
    final diff = calendarDayDifference(last, today);
    if (diff <= 0) {
      return this;
    }
    final next = diff == 1 ? streakDays + 1 : 1;
    return StudyStreakState(
      streakDays: next,
      longestStreakDays: math.max(longestStreakDays, next),
      lastStudyDateKey: today,
    );
  }

  StudyStreakState mergeWithRemote({
    required int remoteStreak,
    required int remoteLongest,
  }) {
    final mergedStreak = math.max(streakDays, remoteStreak);
    final mergedLongest = math.max(
      math.max(longestStreakDays, remoteLongest),
      mergedStreak,
    );
    return StudyStreakState(
      streakDays: mergedStreak,
      longestStreakDays: mergedLongest,
      lastStudyDateKey: lastStudyDateKey,
    );
  }
}

enum StudyActivityKind { hangul, vocab, grammar, topik, tutor }

class DailyActivityRecord {
  const DailyActivityRecord({
    required this.dateKey,
    this.studySeconds = 0,
    this.correctByKind = const {},
    this.wrongByKind = const {},
    this.expEarned = 0,
    this.sessionsCompleted = 0,
  });

  final String dateKey;
  final int studySeconds;
  final Map<String, int> correctByKind;
  final Map<String, int> wrongByKind;
  final int expEarned;
  final int sessionsCompleted;

  DailyActivityRecord addResult({
    required StudyActivityKind kind,
    required bool correct,
    int seconds = 0,
    int exp = 0,
    bool completedSession = false,
  }) {
    final nextCorrect = Map<String, int>.from(correctByKind);
    final nextWrong = Map<String, int>.from(wrongByKind);
    if (correct) {
      nextCorrect[kind.name] = (nextCorrect[kind.name] ?? 0) + 1;
    } else {
      nextWrong[kind.name] = (nextWrong[kind.name] ?? 0) + 1;
    }
    return DailyActivityRecord(
      dateKey: dateKey,
      studySeconds: studySeconds + math.max(0, seconds),
      correctByKind: nextCorrect,
      wrongByKind: nextWrong,
      expEarned: expEarned + math.max(0, exp),
      sessionsCompleted: sessionsCompleted + (completedSession ? 1 : 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studySeconds': studySeconds,
      'correctByKind': correctByKind,
      'wrongByKind': wrongByKind,
      'expEarned': expEarned,
      'sessionsCompleted': sessionsCompleted,
    };
  }

  factory DailyActivityRecord.fromJson(
    String dateKey,
    Map<String, dynamic> json,
  ) {
    return DailyActivityRecord(
      dateKey: dateKey,
      studySeconds: (json['studySeconds'] as num?)?.toInt() ?? 0,
      correctByKind: _parseCountMap(json['correctByKind']),
      wrongByKind: _parseCountMap(json['wrongByKind']),
      expEarned: (json['expEarned'] as num?)?.toInt() ?? 0,
      sessionsCompleted: (json['sessionsCompleted'] as num?)?.toInt() ?? 0,
    );
  }

  static Map<String, int> _parseCountMap(dynamic raw) {
    if (raw is! Map) {
      return const {};
    }
    final result = <String, int>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is num) {
        result[entry.key.toString()] = value.toInt();
      }
    }
    return result;
  }
}

class DailyExpLedger {
  const DailyExpLedger({
    this.dateKey = '',
    this.claimedItemKeys = const {},
  });

  final String dateKey;
  final Set<String> claimedItemKeys;

  ({DailyExpLedger ledger, bool awarded}) tryClaim(
    String itemKey,
    DateTime now,
  ) {
    final today = localDateKey(now);
    if (dateKey != today) {
      return (
        ledger: DailyExpLedger(
          dateKey: today,
          claimedItemKeys: {itemKey},
        ),
        awarded: true,
      );
    }
    if (claimedItemKeys.contains(itemKey)) {
      return (ledger: this, awarded: false);
    }
    return (
      ledger: DailyExpLedger(
        dateKey: today,
        claimedItemKeys: {...claimedItemKeys, itemKey},
      ),
      awarded: true,
    );
  }
}
