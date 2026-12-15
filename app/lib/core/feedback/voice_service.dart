import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:speech_to_text/speech_to_text.dart';

abstract interface class VoiceOverService {
  Future<void> speakKorean(String text, {double rate = 1.0});
  Future<void> stop();
}

class TtsVoiceOverService implements VoiceOverService {
  TtsVoiceOverService() : _tts = FlutterTts();

  static const double _baselineRate = 0.5;
  static const double _minRate = 0.3;
  static const double _maxRate = 0.95;

  final FlutterTts _tts;
  bool _configured = false;
  Future<void>? _configuring;

  Future<void> init() => _ensureConfigured();

  Future<void> _ensureConfigured() {
    if (_configured) {
      return Future<void>.value();
    }
    return _configuring ??= _configureInternal();
  }

  Future<void> _configureInternal() async {
    try {
      await _tts.setLanguage('ko-KR');
      await _selectKoreanVoice();
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      _configured = true;
    } on MissingPluginException {
      _configured = true;
    } on PlatformException {
      _configured = true;
    } finally {
      _configuring = null;
    }
  }

  Future<void> _selectKoreanVoice() async {
    final rawVoices = await _tts.getVoices;
    if (rawVoices is! List) {
      return;
    }
    Map<String, String>? best;
    for (final entry in rawVoices) {
      if (entry is! Map) {
        continue;
      }
      final locale = (entry['locale'] ?? '').toString().toLowerCase();
      final name = (entry['name'] ?? '').toString();
      if (!locale.startsWith('ko') || name.isEmpty) {
        continue;
      }
      best = {'name': name, 'locale': (entry['locale'] ?? 'ko-KR').toString()};
      if (locale == 'ko-kr' || locale == 'ko_kr') {
        break;
      }
    }
    if (best != null) {
      await _tts.setVoice(best);
    }
  }

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    final spoken = KoreanSpeechNormalizer.normalizeForTts(text);
    if (spoken.isEmpty) {
      return;
    }
    final duckDuration = Duration(
      milliseconds: (spoken.length * 130 ~/ rate).clamp(700, 6000),
    );
    unawaited(IeumFeedback.instance.duckFor(duckDuration));
    await _ensureConfigured();
    try {
      await _tts.stop();
      await _tts
          .setSpeechRate((_baselineRate * rate).clamp(_minRate, _maxRate));
      await _tts.speak(spoken);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

abstract interface class SpeechCaptureService {
  Future<bool> startListening({
    required void Function(String recognized) onResult,
    required void Function(double level) onSoundLevel,
  });
  Future<void> stopListening();
}

class SttSpeechCaptureService implements SpeechCaptureService {
  SttSpeechCaptureService() : _stt = SpeechToText();

  final SpeechToText _stt;
  bool _initialized = false;

  @override
  Future<bool> startListening({
    required void Function(String recognized) onResult,
    required void Function(double level) onSoundLevel,
  }) async {
    try {
      if (!_initialized) {
        _initialized = await _stt.initialize();
      }
      if (!_initialized) {
        return false;
      }
      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: 'ko_KR',
          partialResults: true,
          listenMode: ListenMode.dictation,
        ),
        onResult: (res) => onResult(res.recognizedWords),
        onSoundLevelChange: (lvl) =>
            onSoundLevel(((lvl + 2) / 12).clamp(0.0, 1.0)),
      );
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

final voiceOverProvider = Provider<VoiceOverService>(
  (_) => TtsVoiceOverService()..init(),
);

final speechCaptureProvider = Provider<SpeechCaptureService>(
  (_) => SttSpeechCaptureService(),
);
