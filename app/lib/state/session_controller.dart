import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/l10n/device_language_resolver.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/progress_store.dart';

class ProfileController extends Notifier<UserProfile> {
  bool _disposed = false;
  bool _manualLanguageTouched = false;
  PreferredLanguage? _manualLanguage;
  String _accountKey = 'local';
  StudyStreakState _streakState = const StudyStreakState();
  DailyExpLedger _expLedger = const DailyExpLedger();
  Future<void> _hydrateFuture = Future<void>.value();
  Future<void> _languageHydrateFuture = Future<void>.value();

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
    final deviceLang =
        resolveLanguageFromLocale(ref.read(deviceLocaleProvider));
    _hydrateFuture = _hydrateAccount(_accountKey, resetBeforeLoad: false);
    _languageHydrateFuture = _hydrateManualLanguage();
    return _defaultProfile(deviceLang);
  }

  static UserProfile _defaultProfile(PreferredLanguage deviceLang) {
    return UserProfile(
      userId: 'local-preview',
      username: 'pembelajar_ieum',
      displayName: 'Pembelajar Ieum',
      targetTopikLevel: 1,
      preferredLanguage: deviceLang,
      isManualLanguage: false,
      avatarConfig: const AvatarConfig(
        base: 'default',
        preset: 'preset_01',
        palette: {'background': '#26346E', 'accent': '#F7D46E'},
        layers: AvatarLayers(),
      ),
      stats: const ProfileStats(
        level: 1,
        exp: 0,
        streakDays: 0,
        longestStreakDays: 0,
      ),
    );
  }

  Future<void> ensureHydrated() =>
      Future.wait([_hydrateFuture, _languageHydrateFuture]);

  Future<void> _hydrateManualLanguage() async {
    final savedCode =
        await ref.read(progressStoreProvider).loadManualLanguage();
    if (_disposed ||
        _manualLanguageTouched ||
        savedCode == null ||
        savedCode.trim().isEmpty) {
      return;
    }
    try {
      final parsed = PreferredLanguage.fromCode(savedCode.trim());
      _manualLanguage = parsed;
      state = state.copyWith(
        preferredLanguage: parsed,
        isManualLanguage: true,
      );
    } on ArgumentError {
      return;
    }
  }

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
    final saved = await ref.read(progressStoreProvider).loadStats(accountKey);
    if (_disposed || _accountKey != accountKey || saved == null) {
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
    _manualLanguageTouched = true;
    _manualLanguage = language;
    state = state.copyWith(
      preferredLanguage: language,
      isManualLanguage: true,
    );
    unawaited(
      ref.read(progressStoreProvider).saveManualLanguage(language.code),
    );
  }

  void useDeviceLanguage() {
    _manualLanguageTouched = true;
    _manualLanguage = null;
    final deviceLang =
        resolveLanguageFromLocale(ref.read(deviceLocaleProvider));
    state = state.copyWith(
      preferredLanguage: deviceLang,
      isManualLanguage: false,
    );
    unawaited(ref.read(progressStoreProvider).clearManualLanguage());
  }

  void syncDeviceLocale(Locale? locale) {
    if (_manualLanguage != null) {
      return;
    }
    final deviceLang = resolveLanguageFromLocale(locale);
    if (state.preferredLanguage != deviceLang || state.isManualLanguage) {
      state = state.copyWith(
        preferredLanguage: deviceLang,
        isManualLanguage: false,
      );
    }
  }

  void setTargetTopikLevel(int level) {
    state = state.copyWith(targetTopikLevel: level);
  }

  void applyProfile(UserProfile profile, {bool fromServer = false}) {
    final auth = ref.read(authProvider);
    final effectiveLang = _manualLanguage ??
        resolveLanguageFromLocale(ref.read(deviceLocaleProvider));
    final manualActive = _manualLanguage != null;
    final targetAccount = ProgressStore.resolveAccountKey(
      isSignedIn: auth.isSignedIn || profile.userId != 'local-preview',
      isOfflineMode: fromServer ? false : auth.isOfflineMode,
      userId: profile.userId,
      email: auth.email,
    );
    if (!fromServer) {
      _accountKey = targetAccount;
      state = profile.copyWith(
        preferredLanguage: effectiveLang,
        isManualLanguage: manualActive,
      );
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
    _accountKey = targetAccount;
    _streakState = StudyStreakState(
      streakDays: mergedStreak,
      longestStreakDays: math.max(mergedLongest, mergedStreak),
      lastStudyDateKey: sameAccount ? _streakState.lastStudyDateKey : null,
    );
    state = profile.copyWith(
      preferredLanguage: effectiveLang,
      isManualLanguage: manualActive,
      stats: ProfileStats(
        level: mergedLevel,
        exp: mergedExp,
        streakDays: mergedStreak,
        longestStreakDays: _streakState.longestStreakDays,
      ),
    );
    _hydrateFuture = _mergeServerWithDisk(targetAccount, profile.stats);
  }

  Future<void> _mergeServerWithDisk(
    String accountKey,
    ProfileStats remoteStats,
  ) async {
    final store = ref.read(progressStoreProvider);
    final saved = await store.loadStats(accountKey);
    if (_disposed || _accountKey != accountKey) {
      return;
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
