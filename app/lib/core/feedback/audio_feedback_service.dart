import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/sfx_catalog.dart';

abstract interface class AudioPoolBackend {
  Future<void> init(List<String> assetPaths);
  Future<void> play(String assetPath, double volume, double playbackRate);
  Future<void> setVolume(double volume);
  Future<void> dispose();
}

class AudioPlayersPoolBackend implements AudioPoolBackend {
  AudioPlayersPoolBackend({int poolSize = 4}) : _poolSize = poolSize;

  final int _poolSize;
  final List<AudioPlayer> _players = [];
  int _cursor = 0;

  @override
  Future<void> init(List<String> assetPaths) async {
    try {
      for (var i = 0; i < _poolSize; i++) {
        final player = AudioPlayer();
        await player.setReleaseMode(ReleaseMode.stop);
        _players.add(player);
      }
      if (_players.isNotEmpty && assetPaths.isNotEmpty) {
        await _players.first.setSource(AssetSource(assetPaths.first));
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  @override
  Future<void> play(
    String assetPath,
    double volume,
    double playbackRate,
  ) async {
    if (_players.isEmpty) {
      return;
    }
    final player = _players[_cursor];
    _cursor = (_cursor + 1) % _players.length;
    try {
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.setPlaybackRate(playbackRate.clamp(0.5, 2.0));
      await player.play(AssetSource(assetPath));
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    for (final player in _players) {
      try {
        await player.setVolume(clamped);
      } on MissingPluginException {
        return;
      } on PlatformException {
        return;
      }
    }
  }

  @override
  Future<void> dispose() async {
    for (final player in _players) {
      try {
        await player.dispose();
      } on MissingPluginException {
        return;
      }
    }
    _players.clear();
  }
}

class AudioFeedbackService implements FeedbackService {
  AudioFeedbackService({AudioPoolBackend? backend})
      : _backend = backend ?? AudioPlayersPoolBackend();

  static const double _normalVolume = 0.85;
  static const double _duckedVolume = 0.25;
  static const List<double> _tapRates = [0.94, 1.0, 1.07];

  final AudioPoolBackend _backend;
  bool _initialized = false;
  bool _sfxEnabled = true;
  bool _hapticsEnabled = true;
  double _currentVolume = _normalVolume;
  int _tapIndex = 0;
  Timer? _restoreTimer;

  @override
  bool get sfxEnabled => _sfxEnabled;

  @override
  bool get hapticsEnabled => _hapticsEnabled;

  double get currentVolume => _currentVolume;

  @override
  Future<void> init() async {
    if (_initialized) {
      return;
    }
    _initialized = true;
    await _backend.init(SfxCatalog.assetSources.values.toList());
  }

  @override
  void setSfxEnabled(bool enabled) {
    _sfxEnabled = enabled;
  }

  @override
  void setHapticsEnabled(bool enabled) {
    _hapticsEnabled = enabled;
  }

  @override
  void play(FeedbackType type) {
    if (_hapticsEnabled) {
      HapticFeedbackService.triggerHapticFor(type);
    }
    if (!_sfxEnabled) {
      return;
    }
    final rate = type == FeedbackType.tap ? _nextTapRate() : 1.0;
    final asset = SfxCatalog.resolveSource(type);
    unawaited(_backend.play(asset, _currentVolume, rate));
  }

  @override
  Future<void> duckFor(Duration duration) async {
    _restoreTimer?.cancel();
    _currentVolume = _duckedVolume;
    await _backend.setVolume(_currentVolume);
    _restoreTimer = Timer(duration, () {
      _currentVolume = _normalVolume;
      unawaited(_backend.setVolume(_currentVolume));
    });
  }

  double _nextTapRate() {
    final rate = _tapRates[_tapIndex];
    _tapIndex = (_tapIndex + 1) % _tapRates.length;
    return rate;
  }

  Future<void> dispose() async {
    _restoreTimer?.cancel();
    await _backend.dispose();
  }
}
