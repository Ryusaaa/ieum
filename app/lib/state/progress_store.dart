import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PersistedSrsData {
  const PersistedSrsData({
    required this.cards,
    required this.archived,
  });

  final Map<String, SrsCardState> cards;
  final Map<String, SrsCardState> archived;
}

class PersistedStatsData {
  const PersistedStatsData({
    required this.exp,
    required this.level,
    required this.streakDays,
    required this.longestStreakDays,
    this.lastStudyDateKey,
    this.claimedExpDateKey,
    this.claimedExpItems = const {},
  });

  final int exp;
  final int level;
  final int streakDays;
  final int longestStreakDays;
  final String? lastStudyDateKey;
  final String? claimedExpDateKey;
  final Set<String> claimedExpItems;
}

class PersistedHangulRecord {
  const PersistedHangulRecord({
    required this.stage,
    this.nextReviewAt,
  });

  final int stage;
  final DateTime? nextReviewAt;

  Map<String, dynamic> toJson() => {
        'stage': stage,
        if (nextReviewAt != null)
          'nextReviewAt': nextReviewAt!.toUtc().toIso8601String(),
      };

  factory PersistedHangulRecord.fromJson(Map<String, dynamic> raw) {
    final stage = ((raw['stage'] as num?)?.toInt() ?? 0).clamp(0, 4);
    final reviewRaw = raw['nextReviewAt']?.toString();
    final nextReview = reviewRaw == null ? null : DateTime.tryParse(reviewRaw);
    return PersistedHangulRecord(
      stage: stage,
      nextReviewAt: nextReview,
    );
  }
}

class PersistedTopikResult {
  const PersistedTopikResult({
    required this.score,
    required this.maxScore,
    required this.tierCode,
    required this.passed,
    required this.completedAt,
  });

  final int score;
  final int maxScore;
  final String tierCode;
  final bool passed;
  final DateTime completedAt;

  int get percent =>
      maxScore <= 0 ? 0 : ((score * 100) ~/ maxScore).clamp(0, 100);

  Map<String, dynamic> toJson() => {
        'score': score,
        'maxScore': maxScore,
        'tierCode': tierCode,
        'passed': passed,
        'completedAt': completedAt.toUtc().toIso8601String(),
      };

  factory PersistedTopikResult.fromJson(Map<String, dynamic> raw) {
    return PersistedTopikResult(
      score: (raw['score'] as num?)?.toInt() ?? 0,
      maxScore: (raw['maxScore'] as num?)?.toInt() ?? 0,
      tierCode: raw['tierCode']?.toString() ?? 'topik1',
      passed: raw['passed'] as bool? ?? false,
      completedAt: DateTime.tryParse(raw['completedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class PersistedStudyGoal {
  const PersistedStudyGoal({
    required this.targetTopikLevel,
    this.targetExamDate,
  });

  final int targetTopikLevel;
  final DateTime? targetExamDate;
}

class ProgressStore {
  static const int _schemaVersion = 1;
  static const int _hangulStageSchemaVersion = 2;
  static const int maxTutorMessages = 50;
  static const String legacyHangulMasteryKey = 'ieum.hangul.mastery';

  static int stageToPercent(int stage) => switch (stage.clamp(0, 4)) {
        1 => 20,
        2 => 60,
        3 => 80,
        4 => 100,
        _ => 0,
      };

  static int migrateLegacyPercentToStage(int percent) {
    if (percent >= 80) {
      return 2;
    }
    if (percent > 0) {
      return 1;
    }
    return 0;
  }

  Future<void> _writeQueue = Future<void>.value();

  static String resolveAccountKey({
    required bool isSignedIn,
    required bool isOfflineMode,
    required String userId,
    required String email,
  }) {
    if (!isSignedIn || isOfflineMode) {
      return 'local';
    }
    final cleanId = userId.trim();
    if (cleanId.isNotEmpty && cleanId != 'local-preview') {
      return _fnv1aHex(cleanId);
    }
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isNotEmpty) {
      return _fnv1aHex(cleanEmail);
    }
    return 'local';
  }

  static String _fnv1aHex(String input) {
    var hash = 0x811c9dc5;
    for (final unit in utf8.encode(input)) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static String srsCardsKey(String accountKey) =>
      'ieum.srs.cards.v1.$accountKey';

  static String statsKey(String accountKey) => 'ieum.stats.v1.$accountKey';

  static String activityKey(String accountKey) =>
      'ieum.activity.v1.$accountKey';

  static String hangulMasteryKey(String accountKey) =>
      'ieum.hangul.mastery.v1.$accountKey';

  static String dailyQuestKey(String accountKey, String dateKey) =>
      'ieum.quests.v1.$accountKey.$dateKey';

  static String tutorHistoryKey(String accountKey) =>
      'ieum.tutor.history.v1.$accountKey';

  static String grammarProgressKey(String accountKey) =>
      'ieum.grammar.progress.v1.$accountKey';

  static String learningPathKey(String accountKey) =>
      'ieum.learning_path.v1.$accountKey';

  static String topikHistoryKey(String accountKey) =>
      'ieum.topik.history.v1.$accountKey';

  static String studyGoalKey(String accountKey) =>
      'ieum.study_goal.v1.$accountKey';

  Future<PersistedStudyGoal?> loadStudyGoal(String accountKey) async {
    final decoded = await _readJsonMap(studyGoalKey(accountKey));
    if (decoded == null) {
      return null;
    }
    final level =
        ((decoded['targetTopikLevel'] as num?)?.toInt() ?? 1).clamp(1, 6);
    final rawDate = decoded['targetExamDate']?.toString();
    final parsed = rawDate == null ? null : DateTime.tryParse(rawDate);
    return PersistedStudyGoal(
      targetTopikLevel: level,
      targetExamDate: parsed == null
          ? null
          : DateTime(parsed.year, parsed.month, parsed.day),
    );
  }

  Future<bool> saveStudyGoal(
    String accountKey,
    PersistedStudyGoal goal,
  ) {
    final normalizedDate = goal.targetExamDate == null
        ? null
        : DateTime(
            goal.targetExamDate!.year,
            goal.targetExamDate!.month,
            goal.targetExamDate!.day,
          );
    return _writeString(
      studyGoalKey(accountKey),
      jsonEncode({
        'version': _schemaVersion,
        'targetTopikLevel': goal.targetTopikLevel.clamp(1, 6),
        if (normalizedDate != null)
          'targetExamDate': normalizedDate.toIso8601String(),
      }),
    );
  }

  Future<List<PersistedTopikResult>> loadTopikHistory(
    String accountKey,
  ) async {
    final decoded = await _readJsonMap(topikHistoryKey(accountKey));
    if (decoded == null) {
      return const [];
    }
    final raw = decoded['results'];
    if (raw is! List) {
      return const [];
    }
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>) PersistedTopikResult.fromJson(item),
    ];
  }

  Future<bool> appendTopikResult(
    String accountKey,
    PersistedTopikResult result,
  ) async {
    final existing = await loadTopikHistory(accountKey);
    final next = [...existing, result];
    final trimmed = next.length > 50 ? next.sublist(next.length - 50) : next;
    return _writeString(
      topikHistoryKey(accountKey),
      jsonEncode({
        'version': _schemaVersion,
        'results': [for (final r in trimmed) r.toJson()],
      }),
    );
  }

  Future<Map<String, dynamic>?> loadGrammarProgress(String accountKey) {
    return _readJsonMap(grammarProgressKey(accountKey));
  }

  Future<bool> saveGrammarProgress(
    String accountKey,
    Map<String, dynamic> data,
  ) {
    return _writeString(
      grammarProgressKey(accountKey),
      jsonEncode({
        'version': _schemaVersion,
        'categories': data,
      }),
    );
  }

  Future<({Set<String> placementUnlocked, Set<String> claimedRewards})>
      loadLearningPath(String accountKey) async {
    final decoded = await _readJsonMap(learningPathKey(accountKey));
    if (decoded == null) {
      return (
        placementUnlocked: const <String>{},
        claimedRewards: const <String>{},
      );
    }
    final placement =
        (decoded['placementUnlocked'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toSet();
    final rewards = (decoded['claimedRewards'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toSet();
    return (placementUnlocked: placement, claimedRewards: rewards);
  }

  Future<bool> saveLearningPath(
    String accountKey, {
    required Set<String> placementUnlocked,
    required Set<String> claimedRewards,
  }) {
    return _writeString(
      learningPathKey(accountKey),
      jsonEncode({
        'version': _schemaVersion,
        'placementUnlocked': placementUnlocked.toList(growable: false),
        'claimedRewards': claimedRewards.toList(growable: false),
      }),
    );
  }

  Future<List<Map<String, dynamic>>> loadTutorMessages(
    String accountKey,
  ) async {
    final decoded = await _readJsonMap(tutorHistoryKey(accountKey));
    if (decoded == null) {
      return const [];
    }
    final rawList = decoded['messages'];
    if (rawList is! List) {
      return const [];
    }
    return [
      for (final item in rawList)
        if (item is Map<String, dynamic>) item,
    ];
  }

  Future<bool> saveTutorMessages(
    String accountKey,
    List<Map<String, dynamic>> items,
  ) {
    final trimmed = items.length > maxTutorMessages
        ? items.sublist(items.length - maxTutorMessages)
        : items;
    return _writeString(
      tutorHistoryKey(accountKey),
      jsonEncode({
        'version': _schemaVersion,
        'messages': trimmed,
      }),
    );
  }

  Future<bool> clearTutorMessages(String accountKey) {
    return _enqueue((prefs) => prefs.remove(tutorHistoryKey(accountKey)));
  }

  Future<PersistedSrsData?> loadSrsCards(String accountKey) async {
    final decoded = await _readJsonMap(srsCardsKey(accountKey));
    if (decoded == null) {
      return null;
    }
    return PersistedSrsData(
      cards: _decodeCardMap(decoded['cards']),
      archived: _decodeCardMap(decoded['archived']),
    );
  }

  Future<bool> saveSrsCards(String accountKey, PersistedSrsData data) {
    final payload = jsonEncode({
      'version': _schemaVersion,
      'cards': _encodeCardMap(data.cards),
      'archived': _encodeCardMap(data.archived),
    });
    return _writeString(srsCardsKey(accountKey), payload);
  }

  Future<void> clearSrsCards(String accountKey) {
    return _enqueue((prefs) => prefs.remove(srsCardsKey(accountKey)));
  }

  Future<PersistedStatsData?> loadStats(String accountKey) async {
    final decoded = await _readJsonMap(statsKey(accountKey));
    if (decoded == null) {
      return null;
    }
    final rawClaimed = decoded['claimedExpItems'];
    final claimedItems = rawClaimed is List
        ? rawClaimed.map((e) => e.toString()).toSet()
        : const <String>{};
    return PersistedStatsData(
      exp: (decoded['exp'] as num?)?.toInt() ?? 0,
      level: (decoded['level'] as num?)?.toInt() ?? 1,
      streakDays: (decoded['streak'] as num?)?.toInt() ?? 0,
      longestStreakDays: (decoded['longestStreak'] as num?)?.toInt() ?? 0,
      lastStudyDateKey: decoded['lastStudyDate'] as String?,
      claimedExpDateKey: decoded['claimedExpDate'] as String?,
      claimedExpItems: claimedItems,
    );
  }

  Future<bool> saveStats(String accountKey, PersistedStatsData data) {
    final payload = jsonEncode({
      'version': _schemaVersion,
      'exp': data.exp,
      'level': data.level,
      'streak': data.streakDays,
      'longestStreak': data.longestStreakDays,
      'lastStudyDate': data.lastStudyDateKey,
      'claimedExpDate': data.claimedExpDateKey,
      'claimedExpItems': data.claimedExpItems.toList(growable: false),
    });
    return _writeString(statsKey(accountKey), payload);
  }

  Future<Map<String, DailyActivityRecord>> loadActivity(
    String accountKey,
  ) async {
    final decoded = await _readJsonMap(activityKey(accountKey));
    if (decoded == null) {
      return const {};
    }
    final rawDays = decoded['days'];
    if (rawDays is! Map) {
      return const {};
    }
    final result = <String, DailyActivityRecord>{};
    for (final entry in rawDays.entries) {
      final value = entry.value;
      if (value is Map<String, dynamic>) {
        final key = entry.key.toString();
        result[key] = DailyActivityRecord.fromJson(key, value);
      }
    }
    return result;
  }

  Future<bool> saveActivity(
    String accountKey,
    Map<String, DailyActivityRecord> days,
  ) {
    final encodedDays = <String, dynamic>{
      for (final entry in days.entries) entry.key: entry.value.toJson(),
    };
    final payload = jsonEncode({
      'version': _schemaVersion,
      'days': encodedDays,
    });
    return _writeString(activityKey(accountKey), payload);
  }

  Future<Map<String, PersistedHangulRecord>?> loadHangulStagesWithMigration(
    String accountKey,
  ) async {
    final scopedKey = hangulMasteryKey(accountKey);
    final existing = await _readJsonMap(scopedKey);
    if (existing != null) {
      if (existing['version'] == _hangulStageSchemaVersion &&
          existing['records'] is Map) {
        return _parseStageRecords(existing['records'] as Map);
      }
      final migrated = _migratePercentMap(_parseMasteryMap(existing));
      await saveHangulStages(accountKey, migrated);
      return migrated;
    }
    final legacy = await _readJsonMap(legacyHangulMasteryKey);
    if (legacy == null) {
      return null;
    }
    final migrated = _migratePercentMap(_parseMasteryMap(legacy));
    final ok = await saveHangulStages(accountKey, migrated);
    if (ok) {
      await _enqueue((prefs) => prefs.remove(legacyHangulMasteryKey));
    }
    return migrated;
  }

  Future<bool> saveHangulStages(
    String accountKey,
    Map<String, PersistedHangulRecord> records,
  ) {
    return _writeString(
      hangulMasteryKey(accountKey),
      jsonEncode({
        'version': _hangulStageSchemaVersion,
        'records': {
          for (final e in records.entries) e.key: e.value.toJson(),
        },
      }),
    );
  }

  Map<String, PersistedHangulRecord> _parseStageRecords(Map raw) {
    final result = <String, PersistedHangulRecord>{};
    for (final entry in raw.entries) {
      final val = entry.value;
      if (val is Map<String, dynamic>) {
        result[entry.key.toString()] = PersistedHangulRecord.fromJson(val);
      } else if (val is Map) {
        result[entry.key.toString()] = PersistedHangulRecord.fromJson(
          Map<String, dynamic>.from(val),
        );
      }
    }
    return result;
  }

  Map<String, PersistedHangulRecord> _migratePercentMap(
    Map<String, int> legacy,
  ) {
    return {
      for (final e in legacy.entries)
        if (e.value > 0)
          e.key: PersistedHangulRecord(
            stage: migrateLegacyPercentToStage(e.value),
          ),
    };
  }

  Future<String?> readRawString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<bool> writeRawString(String key, String value) {
    return _writeString(key, value);
  }

  Future<Map<String, dynamic>?> _readJsonMap(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<bool> _writeString(String key, String value) {
    return _enqueue((prefs) => prefs.setString(key, value));
  }

  Future<bool> _enqueue(
    Future<bool> Function(SharedPreferences prefs) action,
  ) {
    final completer = Completer<bool>();
    _writeQueue = _writeQueue.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final ok = await action(prefs);
        if (!completer.isCompleted) {
          completer.complete(ok);
        }
      } on MissingPluginException {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      } on PlatformException {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      }
    });
    return completer.future;
  }

  Map<String, int> _parseMasteryMap(Map<String, dynamic> raw) {
    final parsed = <String, int>{};
    for (final entry in raw.entries) {
      final pct = int.tryParse(entry.value.toString());
      if (pct != null) {
        parsed[entry.key] = pct.clamp(0, 100);
      }
    }
    return parsed;
  }

  Map<String, SrsCardState> _decodeCardMap(dynamic raw) {
    if (raw is! Map) {
      return const {};
    }
    final result = <String, SrsCardState>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is! Map) {
        continue;
      }
      final dueAtRaw = value['dueAt']?.toString();
      final dueAt = dueAtRaw == null ? null : DateTime.tryParse(dueAtRaw);
      if (dueAt == null) {
        continue;
      }
      result[entry.key.toString()] = SrsCardState(
        easeFactor: (value['ease'] as num?)?.toDouble() ??
            Sm2Scheduler.defaultEaseFactor,
        intervalDays: (value['interval'] as num?)?.toInt() ?? 0,
        repetitions: (value['reps'] as num?)?.toInt() ?? 0,
        dueAt: dueAt.toUtc(),
      );
    }
    return result;
  }

  Map<String, dynamic> _encodeCardMap(Map<String, SrsCardState> cards) {
    return {
      for (final entry in cards.entries)
        entry.key: {
          'ease': entry.value.easeFactor,
          'interval': entry.value.intervalDays,
          'reps': entry.value.repetitions,
          'dueAt': entry.value.dueAt.toUtc().toIso8601String(),
        },
    };
  }
}

class StudyActivityController
    extends Notifier<Map<String, DailyActivityRecord>> {
  bool _disposed = false;
  String _accountKey = 'local';

  @override
  Map<String, DailyActivityRecord> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _accountKey = ref.watch(progressAccountIdProvider);
    unawaited(_load(_accountKey));
    return const {};
  }

  Future<void> _load(String accountKey) async {
    final loaded = await ref.read(progressStoreProvider).loadActivity(
          accountKey,
        );
    if (_disposed || _accountKey != accountKey || loaded.isEmpty) {
      return;
    }
    final merged = Map<String, DailyActivityRecord>.from(loaded);
    for (final entry in state.entries) {
      final existing = merged[entry.key];
      if (existing == null) {
        merged[entry.key] = entry.value;
      } else {
        merged[entry.key] = DailyActivityRecord(
          dateKey: entry.key,
          studySeconds: existing.studySeconds + entry.value.studySeconds,
          correctByKind: _sumCounts(
            existing.correctByKind,
            entry.value.correctByKind,
          ),
          wrongByKind: _sumCounts(
            existing.wrongByKind,
            entry.value.wrongByKind,
          ),
          expEarned: existing.expEarned + entry.value.expEarned,
          sessionsCompleted:
              existing.sessionsCompleted + entry.value.sessionsCompleted,
        );
      }
    }
    state = merged;
  }

  Map<String, int> _sumCounts(Map<String, int> a, Map<String, int> b) {
    final out = Map<String, int>.from(a);
    for (final e in b.entries) {
      out[e.key] = (out[e.key] ?? 0) + e.value;
    }
    return out;
  }

  void recordActivity({
    required StudyActivityKind kind,
    required bool correct,
    int durationSeconds = 0,
    int expEarned = 0,
    bool completedSession = false,
    DateTime? now,
  }) {
    final timestamp = now ?? ref.read(progressClockProvider)();
    final key = localDateKey(timestamp);
    final current = state[key] ?? DailyActivityRecord(dateKey: key);
    final updatedRecord = current.addResult(
      kind: kind,
      correct: correct,
      seconds: durationSeconds,
      exp: expEarned,
      completedSession: completedSession,
    );
    final nextState = Map<String, DailyActivityRecord>.from(state)
      ..[key] = updatedRecord;
    state = nextState;
    unawaited(
      ref.read(progressStoreProvider).saveActivity(_accountKey, nextState),
    );
  }
}

final progressClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final progressStoreProvider = Provider<ProgressStore>(
  (ref) => ProgressStore(),
);

class ProgressAccountController extends Notifier<String> {
  @override
  String build() => 'local';

  void syncFromAuth({
    required bool isSignedIn,
    required bool isOfflineMode,
    required String userId,
    required String email,
  }) {
    final next = ProgressStore.resolveAccountKey(
      isSignedIn: isSignedIn,
      isOfflineMode: isOfflineMode,
      userId: userId,
      email: email,
    );
    if (state != next) {
      state = next;
    }
  }
}

final progressAccountIdProvider =
    NotifierProvider<ProgressAccountController, String>(
  ProgressAccountController.new,
);

final studyActivityProvider =
    NotifierProvider<StudyActivityController, Map<String, DailyActivityRecord>>(
  StudyActivityController.new,
);
