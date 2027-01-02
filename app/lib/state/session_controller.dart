import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/progress_store.dart';

class ProfileController extends Notifier<UserProfile> {
  bool _disposed = false;
  bool _hasLocalGoalEdit = false;
  String _accountKey = 'local';
  StudyStreakState _streakState = const StudyStreakState();
  DailyExpLedger _expLedger = const DailyExpLedger();
  Future<void> _hydrateFuture = Future<void>.value();

  @override
  UserProfile build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _accountKey = ref.read(progressAccountIdProvider);
    ref.listen<String>(progressAccountIdProvider, (prev, next) {
      if (prev != next) {
        _switchAccount(next);
      }
    });
    _hydrateFuture = _hydrateAccount(_accountKey, resetBeforeLoad: false);
    return _defaultProfile();
  }

  static UserProfile _defaultProfile() {
    return const UserProfile(
      userId: 'local-preview',
      username: 'pembelajar_ieum',
      displayName: 'Pembelajar Ieum',
      targetTopikLevel: 1,
      preferredLanguage: PreferredLanguage.id,
      avatarConfig: AvatarConfig(
        base: 'default',
        preset: 'preset_01',
        palette: {'background': '#26346E', 'accent': '#F7D46E'},
        layers: AvatarLayers(),
      ),
      stats: ProfileStats(
        level: 1,
        exp: 0,
        streakDays: 0,
        longestStreakDays: 0,
      ),
    );
  }

  Future<void> ensureHydrated() => _hydrateFuture;

  void _switchAccount(String nextAccount) {
    _accountKey = nextAccount;
    _streakState = const StudyStreakState();
    _expLedger = const DailyExpLedger();
    state = state.copyWith(
      stats: const ProfileStats(
        level: 1,
        exp: 0,
        streakDays: 0,
        longestStreakDays: 0,
      ),
    );
    _hydrateFuture = _hydrateAccount(nextAccount, resetBeforeLoad: false);
  }

  Future<void> _hydrateAccount(
    String accountKey, {
    required bool resetBeforeLoad,
  }) async {
    final store = ref.read(progressStoreProvider);
    final saved = await store.loadStats(accountKey);
    final savedGoal = await store.loadStudyGoal(accountKey);
    if (_disposed || _accountKey != accountKey) {
      return;
    }
    if (savedGoal != null && !_hasLocalGoalEdit) {
      state = state.copyWith(
        targetTopikLevel: savedGoal.targetTopikLevel.clamp(1, 6),
        targetExamDate: savedGoal.targetExamDate,
        clearTargetExamDate: savedGoal.targetExamDate == null,
      );
    }
    if (saved == null) {
      return;
    }
    if (resetBeforeLoad) {
      _streakState = StudyStreakState(
        streakDays: saved.streakDays,
        longestStreakDays: saved.longestStreakDays,
        lastStudyDateKey: saved.lastStudyDateKey,
      );
      _expLedger = DailyExpLedger(
        dateKey: saved.claimedExpDateKey ?? '',
        claimedItemKeys: saved.claimedExpItems,
      );
      state = state.copyWith(
        stats: ProfileStats(
          level: math.max(saved.level, (saved.exp ~/ 100) + 1),
          exp: saved.exp,
          streakDays: saved.streakDays,
          longestStreakDays: saved.longestStreakDays,
        ),
      );
      return;
    }
    _mergeSavedStats(saved);
  }

  void _mergeSavedStats(PersistedStatsData saved) {
    final mergedExp = math.max(state.stats.exp, saved.exp);
    final mergedStreak = math.max(state.stats.streakDays, saved.streakDays);
    final mergedLongest = math.max(
      math.max(state.stats.longestStreakDays, saved.longestStreakDays),
      mergedStreak,
    );
    final mergedLevel = math.max(
      math.max(state.stats.level, saved.level),
      (mergedExp ~/ 100) + 1,
    );
    _streakState = StudyStreakState(
      streakDays: mergedStreak,
      longestStreakDays: mergedLongest,
      lastStudyDateKey: _streakState.lastStudyDateKey ?? saved.lastStudyDateKey,
    );
    _expLedger = _mergeLedger(_expLedger, saved);
    state = state.copyWith(
      stats: ProfileStats(
        level: mergedLevel,
        exp: mergedExp,
        streakDays: mergedStreak,
        longestStreakDays: mergedLongest,
      ),
    );
  }

  DailyExpLedger _mergeLedger(
    DailyExpLedger current,
    PersistedStatsData saved,
  ) {
    final savedDate = saved.claimedExpDateKey ?? '';
    if (savedDate.isEmpty) {
      return current;
    }
    if (current.dateKey.isEmpty) {
      return DailyExpLedger(
        dateKey: savedDate,
        claimedItemKeys: saved.claimedExpItems,
      );
    }
    if (current.dateKey == savedDate) {
      return DailyExpLedger(
        dateKey: current.dateKey,
        claimedItemKeys: {
          ...current.claimedItemKeys,
          ...saved.claimedExpItems,
        },
      );
    }
    return calendarDayDifference(savedDate, current.dateKey) > 0
        ? current
        : DailyExpLedger(
            dateKey: savedDate,
            claimedItemKeys: saved.claimedExpItems,
          );
  }

  void selectPreset(String preset) {
    state = state.copyWith(
      avatarConfig: state.avatarConfig.copyWith(
        preset: preset,
        layers: AvatarLayers.fromPreset(preset),
      ),
    );
  }

  void updateAvatarLayers(AvatarLayers layers) {
    state = state.copyWith(
      avatarConfig: state.avatarConfig.copyWith(layers: layers),
    );
  }

  void setSkinTone(String skinId) {
    final nextPalette = Map<String, String>.from(state.avatarConfig.palette);
    nextPalette['skin'] = skinId;
    state = state.copyWith(
      avatarConfig: state.avatarConfig.copyWith(palette: nextPalette),
    );
  }

  void setLanguage(PreferredLanguage language) {
    state = state.copyWith(preferredLanguage: language);
  }

  void setTargetTopikLevel(int level) {
    final clamped = level.clamp(1, 6);
    _hasLocalGoalEdit = true;
    state = state.copyWith(targetTopikLevel: clamped);
    unawaited(_persistStudyGoal());
  }

  void setTargetExamDate(DateTime? date) {
    final normalized =
        date == null ? null : DateTime(date.year, date.month, date.day);
    _hasLocalGoalEdit = true;
    state = state.copyWith(
      targetExamDate: normalized,
      clearTargetExamDate: normalized == null,
    );
    unawaited(_persistStudyGoal());
  }

  Future<void> _persistStudyGoal() {
    return ref.read(progressStoreProvider).saveStudyGoal(
          _accountKey,
          PersistedStudyGoal(
            targetTopikLevel: state.targetTopikLevel,
            targetExamDate: state.targetExamDate,
          ),
        );
  }

  void applyProfile(UserProfile profile, {bool fromServer = false}) {
    final auth = ref.read(authProvider);
    final targetAccount = ProgressStore.resolveAccountKey(
      isSignedIn: auth.isSignedIn || profile.userId != 'local-preview',
      isOfflineMode: fromServer ? false : auth.isOfflineMode,
      userId: profile.userId,
      email: auth.email,
    );
    if (!fromServer) {
      _accountKey = targetAccount;
      state = profile;
      _streakState = StudyStreakState(
        streakDays: profile.stats.streakDays,
        longestStreakDays: profile.stats.longestStreakDays,
        lastStudyDateKey: _streakState.lastStudyDateKey,
      );
      _hydrateFuture = _hydrateAccount(targetAccount, resetBeforeLoad: false);
      return;
    }
    final sameAccount = targetAccount == _accountKey;
    final baseExp = sameAccount ? state.stats.exp : 0;
    final baseLongest = sameAccount ? state.stats.longestStreakDays : 0;
    final baseStreak = sameAccount ? state.stats.streakDays : 0;
    final baseLevel = sameAccount ? state.stats.level : 1;
    final mergedExp = math.max(baseExp, profile.stats.exp);
    final mergedLongest =
        math.max(baseLongest, profile.stats.longestStreakDays);
    final mergedStreak = math.max(baseStreak, profile.stats.streakDays);
    final mergedLevel = math.max(
      math.max(baseLevel, profile.stats.level),
      (mergedExp ~/ 100) + 1,
    );
    final preservedExamDate = profile.targetExamDate ?? state.targetExamDate;
    _accountKey = targetAccount;
    _streakState = StudyStreakState(
      streakDays: mergedStreak,
      longestStreakDays: math.max(mergedLongest, mergedStreak),
      lastStudyDateKey: sameAccount ? _streakState.lastStudyDateKey : null,
    );
    state = profile.copyWith(
      targetExamDate: preservedExamDate,
      clearTargetExamDate: preservedExamDate == null,
      stats: ProfileStats(
        level: mergedLevel,
        exp: mergedExp,
        streakDays: mergedStreak,
        longestStreakDays: _streakState.longestStreakDays,
      ),
    );
    if (preservedExamDate != null) {
      unawaited(_persistStudyGoal());
    }
    _hydrateFuture = _mergeServerWithDisk(targetAccount, profile.stats);
  }

  Future<void> _mergeServerWithDisk(
    String accountKey,
    ProfileStats remoteStats,
  ) async {
    final store = ref.read(progressStoreProvider);
    final saved = await store.loadStats(accountKey);
    final savedGoal = await store.loadStudyGoal(accountKey);
    if (_disposed || _accountKey != accountKey) {
      return;
    }
    if (savedGoal != null && !_hasLocalGoalEdit) {
      state = state.copyWith(
        targetTopikLevel: savedGoal.targetTopikLevel.clamp(1, 6),
        targetExamDate: savedGoal.targetExamDate,
        clearTargetExamDate: savedGoal.targetExamDate == null,
      );
    }
    if (saved != null) {
      final mergedExp = math.max(state.stats.exp, saved.exp);
      final mergedLongest = math.max(
        math.max(state.stats.longestStreakDays, saved.longestStreakDays),
        remoteStats.longestStreakDays,
      );
      final mergedStreak = math.max(state.stats.streakDays, saved.streakDays);
      final mergedLevel = math.max(
        math.max(state.stats.level, saved.level),
        (mergedExp ~/ 100) + 1,
      );
      _streakState = StudyStreakState(
        streakDays: mergedStreak,
        longestStreakDays: math.max(mergedLongest, mergedStreak),
        lastStudyDateKey:
            _streakState.lastStudyDateKey ?? saved.lastStudyDateKey,
      );
      _expLedger = _mergeLedger(_expLedger, saved);
      state = state.copyWith(
        stats: ProfileStats(
          level: mergedLevel,
          exp: mergedExp,
          streakDays: mergedStreak,
          longestStreakDays: _streakState.longestStreakDays,
        ),
      );
    }
    await _persistCurrentStats();
  }

  bool addExp(int delta, {String? itemKey, DateTime? now}) {
    if (delta <= 0) {
      return false;
    }
    final timestamp = now ?? ref.read(progressClockProvider)();
    if (itemKey != null && itemKey.isNotEmpty) {
      final claim = _expLedger.tryClaim(itemKey, timestamp);
      if (!claim.awarded) {
        return false;
      }
      _expLedger = claim.ledger;
    }
    final nextExp = state.stats.exp + delta;
    final nextLevel = (nextExp ~/ 100) + 1;
    state = state.copyWith(
      stats: state.stats.copyWith(
        exp: nextExp,
        level: nextLevel > state.stats.level ? nextLevel : state.stats.level,
      ),
    );
    unawaited(_persistCurrentStats());
    return true;
  }

  void recordStudySession({DateTime? now}) {
    final timestamp = now ?? ref.read(progressClockProvider)();
    final nextStreak = _streakState.recordSession(timestamp);
    _streakState = nextStreak;
    state = state.copyWith(
      stats: state.stats.copyWith(
        streakDays: nextStreak.streakDays,
        longestStreakDays: nextStreak.longestStreakDays,
      ),
    );
    unawaited(_persistCurrentStats());
  }

  void incrementStreak({DateTime? now}) {
    recordStudySession(now: now);
  }

  Future<void> _persistCurrentStats() {
    return ref.read(progressStoreProvider).saveStats(
          _accountKey,
          PersistedStatsData(
            exp: state.stats.exp,
            level: state.stats.level,
            streakDays: state.stats.streakDays,
            longestStreakDays: state.stats.longestStreakDays,
            lastStudyDateKey: _streakState.lastStudyDateKey,
            claimedExpDateKey: _expLedger.dateKey,
            claimedExpItems: _expLedger.claimedItemKeys,
          ),
        );
  }
}

final profileProvider =
    NotifierProvider<ProfileController, UserProfile>(ProfileController.new);
