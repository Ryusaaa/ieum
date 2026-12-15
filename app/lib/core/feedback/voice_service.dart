import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:speech_to_text/speech_to_text.dart';

abstract interface class VoiceOverService {
  Future<void> speakKorean(String text, {double rate = 1.0});
  Future<void> stop();
}

class TtsVoiceOverService implements VoiceOverService {
  TtsVoiceOverService() : _tts = FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;

  Future<void> _ensureConfigured() async {
    if (_configured) {
      return;
    }
    _configured = true;
    try {
      await _tts.setLanguage('ko-KR');
      await _tts.setVolume(1.0);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final duckDuration = Duration(
      milliseconds: (trimmed.length * 140 ~/ rate).clamp(900, 6000),
    );
    unawaited(IeumFeedback.instance.duckFor(duckDuration));
    await _ensureConfigured();
    try {
      await _tts.setSpeechRate((0.45 * rate).clamp(0.25, 0.9));
      await _tts.speak(trimmed);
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
        listenOptions: SpeechListenOptions(localeId: 'ko_KR'),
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
  (_) => TtsVoiceOverService(),
);

final speechCaptureProvider = Provider<SpeechCaptureService>(
  (_) => SttSpeechCaptureService(),
);
