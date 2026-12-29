import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum IeumThemePreference { system, light, dark, sky }

class AppSettingsState {
  const AppSettingsState({
    required this.sfxEnabled,
    required this.hapticsEnabled,
    required this.voiceOverEnabled,
    required this.reduceMotion,
    this.themePreference = IeumThemePreference.system,
  });

  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool voiceOverEnabled;
  final bool reduceMotion;
  final IeumThemePreference themePreference;

  ThemeMode get themeMode => switch (themePreference) {
        IeumThemePreference.system => ThemeMode.system,
        IeumThemePreference.light => ThemeMode.light,
        IeumThemePreference.dark => ThemeMode.dark,
        IeumThemePreference.sky => ThemeMode.light,
      };

  AppSettingsState copyWith({
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? voiceOverEnabled,
    bool? reduceMotion,
    IeumThemePreference? themePreference,
  }) {
    return AppSettingsState(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      voiceOverEnabled: voiceOverEnabled ?? this.voiceOverEnabled,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      themePreference: themePreference ?? this.themePreference,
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
      themePreference: IeumThemePreference.system,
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
        'light' => IeumThemePreference.light,
        'dark' => IeumThemePreference.dark,
        'sky' => IeumThemePreference.sky,
        _ => IeumThemePreference.system,
      };
      final next = AppSettingsState(
        sfxEnabled: prefs.getBool(_sfxKey) ?? state.sfxEnabled,
        hapticsEnabled: prefs.getBool(_hapticsKey) ?? state.hapticsEnabled,
        voiceOverEnabled: prefs.getBool(_voiceKey) ?? state.voiceOverEnabled,
        reduceMotion: prefs.getBool(_reduceMotionKey) ?? state.reduceMotion,
        themePreference: parsedTheme,
      );
      _syncFeedbackService(next);
      final changed = next.sfxEnabled != state.sfxEnabled ||
          next.hapticsEnabled != state.hapticsEnabled ||
          next.voiceOverEnabled != state.voiceOverEnabled ||
          next.reduceMotion != state.reduceMotion ||
          next.themePreference != state.themePreference;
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

  void setThemePreference(IeumThemePreference preference) {
    if (state.themePreference == preference) {
      return;
    }
    state = state.copyWith(themePreference: preference);
    final raw = switch (preference) {
      IeumThemePreference.light => 'light',
      IeumThemePreference.dark => 'dark',
      IeumThemePreference.sky => 'sky',
      IeumThemePreference.system => 'system',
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
