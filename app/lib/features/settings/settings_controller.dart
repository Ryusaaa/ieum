import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsState {
  const AppSettingsState({
    required this.sfxEnabled,
    required this.hapticsEnabled,
    required this.voiceOverEnabled,
    required this.reduceMotion,
    this.themeMode = ThemeMode.system,
  });

  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool voiceOverEnabled;
  final bool reduceMotion;
  final ThemeMode themeMode;

  AppSettingsState copyWith({
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? voiceOverEnabled,
    bool? reduceMotion,
    ThemeMode? themeMode,
  }) {
    return AppSettingsState(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      voiceOverEnabled: voiceOverEnabled ?? this.voiceOverEnabled,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class SettingsController extends Notifier<AppSettingsState> {
  static const String _sfxKey = 'ieum.settings.sfx';
  static const String _hapticsKey = 'ieum.settings.haptics';
  static const String _voiceKey = 'ieum.settings.voice_over';
  static const String _reduceMotionKey = 'ieum.settings.reduce_motion';
  static const String _themeModeKey = 'ieum.settings.theme_mode';

  bool _disposed = false;
  Future<void> _writeQueue = Future<void>.value();

  @override
  AppSettingsState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(Future<void>(_loadFromPrefs));
    return const AppSettingsState(
      sfxEnabled: true,
      hapticsEnabled: true,
      voiceOverEnabled: true,
      reduceMotion: true,
      themeMode: ThemeMode.system,
    );
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) {
        return;
      }
      final rawTheme = prefs.getString(_themeModeKey);
      final parsedTheme = switch (rawTheme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      final next = AppSettingsState(
        sfxEnabled: prefs.getBool(_sfxKey) ?? state.sfxEnabled,
        hapticsEnabled: prefs.getBool(_hapticsKey) ?? state.hapticsEnabled,
        voiceOverEnabled: prefs.getBool(_voiceKey) ?? state.voiceOverEnabled,
        reduceMotion: prefs.getBool(_reduceMotionKey) ?? state.reduceMotion,
        themeMode: parsedTheme,
      );
      _syncFeedbackService(next);
      final changed = next.sfxEnabled != state.sfxEnabled ||
          next.hapticsEnabled != state.hapticsEnabled ||
          next.voiceOverEnabled != state.voiceOverEnabled ||
          next.reduceMotion != state.reduceMotion ||
          next.themeMode != state.themeMode;
      if (changed) {
        state = next;
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  void setSfxEnabled(bool enabled) {
    final next = state.copyWith(sfxEnabled: enabled);
    state = next;
    _syncFeedbackService(next);
    IeumFeedback.play(enabled ? FeedbackType.toggle : FeedbackType.toggleOff);
    unawaited(_saveBool(_sfxKey, enabled));
  }

  void setHapticsEnabled(bool enabled) {
    final next = state.copyWith(hapticsEnabled: enabled);
    state = next;
    _syncFeedbackService(next);
    IeumFeedback.play(enabled ? FeedbackType.toggle : FeedbackType.toggleOff);
    unawaited(_saveBool(_hapticsKey, enabled));
  }

  void setVoiceOverEnabled(bool enabled) {
    state = state.copyWith(voiceOverEnabled: enabled);
    IeumFeedback.play(enabled ? FeedbackType.toggle : FeedbackType.toggleOff);
    unawaited(_saveBool(_voiceKey, enabled));
  }

  void setReduceMotion(bool enabled) {
    state = state.copyWith(reduceMotion: enabled);
    IeumFeedback.play(enabled ? FeedbackType.toggle : FeedbackType.toggleOff);
    unawaited(_saveBool(_reduceMotionKey, enabled));
  }

  void setThemeMode(ThemeMode mode) {
    if (state.themeMode == mode) {
      return;
    }
    state = state.copyWith(themeMode: mode);
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    unawaited(_saveString(_themeModeKey, raw));
  }

  Future<void> _saveString(String key, String value) {
    return _enqueueWrite((prefs) => prefs.setString(key, value));
  }

  void _syncFeedbackService(AppSettingsState current) {
    IeumFeedback.instance.setSfxEnabled(current.sfxEnabled);
    IeumFeedback.instance.setHapticsEnabled(current.hapticsEnabled);
  }

  Future<void> _saveBool(String key, bool value) {
    return _enqueueWrite((prefs) => prefs.setBool(key, value));
  }

  Future<void> _enqueueWrite(
    Future<void> Function(SharedPreferences prefs) action,
  ) {
    _writeQueue = _writeQueue.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await action(prefs);
      } on MissingPluginException {
        return;
      } on PlatformException {
        return;
      }
    });
    return _writeQueue;
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettingsState>(
    SettingsController.new);
