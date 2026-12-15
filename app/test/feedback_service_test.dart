import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/audio_feedback_service.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/sfx_catalog.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PlayRecord {
  const _PlayRecord(this.assetPath, this.volume, this.rate);

  final String assetPath;
  final double volume;
  final double rate;
}

class _FakeAudioBackend implements AudioPoolBackend {
  final List<String> initializedAssets = [];
  final List<_PlayRecord> plays = [];
  final List<double> volumeChanges = [];

  @override
  Future<void> init(List<String> assetPaths) async {
    initializedAssets.addAll(assetPaths);
  }

  @override
  Future<void> play(
    String assetPath,
    double volume,
    double playbackRate,
  ) async {
    plays.add(_PlayRecord(assetPath, volume, playbackRate));
  }

  @override
  Future<void> setVolume(double volume) async {
    volumeChanges.add(volume);
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('every FeedbackType has an existing WAV file under assets/audio/sfx',
      () {
    for (final type in FeedbackType.values) {
      final source = SfxCatalog.resolveSource(type);
      final file = File('assets/$source');
      expect(file.existsSync(), isTrue, reason: 'Missing assets/$source');
    }
  });

  test('AudioFeedbackService preloads pool, cycles tap pitch, and ducks',
      () async {
    final backend = _FakeAudioBackend();
    final service = AudioFeedbackService(backend: backend);
    await service.init();

    expect(backend.initializedAssets.length, FeedbackType.values.length);

    service.play(FeedbackType.tap);
    service.play(FeedbackType.tap);
    service.play(FeedbackType.tap);
    expect(backend.plays.map((e) => e.rate).toList(), [0.94, 1.0, 1.07]);

    await service.duckFor(const Duration(milliseconds: 30));
    expect(backend.volumeChanges.first, 0.25);

    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(backend.volumeChanges.last, 0.85);
    await service.dispose();
  });

  test('SettingsController toggles SFX and haptics cleanly', () {
    final backend = _FakeAudioBackend();
    final service = AudioFeedbackService(backend: backend);
    IeumFeedback.install(service);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(settingsProvider.notifier);
    notifier.setSfxEnabled(false);
    expect(service.sfxEnabled, isFalse);

    service.play(FeedbackType.correct);
    expect(backend.plays, isEmpty);

    notifier.setHapticsEnabled(false);
    expect(service.hapticsEnabled, isFalse);
  });
}
