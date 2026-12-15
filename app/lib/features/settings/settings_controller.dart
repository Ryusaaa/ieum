import 'dart:async';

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
  });

  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool voiceOverEnabled;
  final bool reduceMotion;

  AppSettingsState copyWith({
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? voiceOverEnabled,
    bool? reduceMotion,
  }) {
    return AppSettingsState(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      voiceOverEnabled: voiceOverEnabled ?? this.voiceOverEnabled,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }
}

class SettingsController extends Notifier<AppSettingsState> {
  static const String _sfxKey = 'ieum.settings.sfx';
  static const String _hapticsKey = 'ieum.settings.haptics';
  static const String _voiceKey = 'ieum.settings.voice_over';
  static const String _motionKey = 'ieum.settings.reduce_motion';

  @override
  AppSettingsState build() {
    unawaited(_loadFromPrefs());
    return const AppSettingsState(
      sfxEnabled: true,
      hapticsEnabled: true,
      voiceOverEnabled: true,
      reduceMotion: false,
    );
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final next = AppSettingsState(
        sfxEnabled: prefs.getBool(_sfxKey) ?? state.sfxEnabled,
        hapticsEnabled: prefs.getBool(_hapticsKey) ?? state.hapticsEnabled,
        voiceOverEnabled: prefs.getBool(_voiceKey) ?? state.voiceOverEnabled,
        reduceMotion: prefs.getBool(_motionKey) ?? state.reduceMotion,
      );
      state = next;
      _syncFeedbackService(next);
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
    unawaited(_saveBool(_motionKey, enabled));
  }

  void _syncFeedbackService(AppSettingsState current) {
    IeumFeedback.instance.setSfxEnabled(current.sfxEnabled);
    IeumFeedback.instance.setHapticsEnabled(current.hapticsEnabled);
  }

  Future<void> _saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettingsState>(
    SettingsController.new);
