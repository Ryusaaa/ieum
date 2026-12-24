import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:speech_to_text/speech_to_text.dart';

class TtsDiagnostics {
  const TtsDiagnostics({
    this.koreanAvailable = true,
    this.activeVoiceName = '',
    this.lastSpokenText = '',
  });

  final bool koreanAvailable;
  final String activeVoiceName;
  final String lastSpokenText;
}

abstract interface class VoiceOverService {
  Future<void> speakKorean(String text, {double rate = 1.0});
  Future<void> stop();
}

class TtsVoiceOverService implements VoiceOverService {
  TtsVoiceOverService() : _tts = FlutterTts();

  static const double _baselineRate = 0.48;
  static const double _minRate = 0.28;
  static const double _maxRate = 0.9;

  final FlutterTts _tts;
  final ValueNotifier<TtsDiagnostics> diagnostics =
      ValueNotifier<TtsDiagnostics>(const TtsDiagnostics());
  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);
  bool _configured = false;
  Future<void>? _configuring;
  int _speakSeq = 0;

  Future<void> init() => _ensureConfigured();

  Future<void> _ensureConfigured() {
    if (_configured) {
      return Future<void>.value();
    }
    return _configuring ??= _configureInternal();
  }

  Future<void> _configureInternal() async {
    try {
      final avail = await _tts.isLanguageAvailable('ko-KR');
      final isKoreanAvailable = avail == true || avail == 1;
      await _tts.setLanguage('ko-KR');
      final voiceName = await _selectLocalKoreanVoice();
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(false);
      _tts.setStartHandler(() => isSpeaking.value = true);
      _tts.setCompletionHandler(() => isSpeaking.value = false);
      _tts.setCancelHandler(() => isSpeaking.value = false);
      _tts.setErrorHandler((_) => isSpeaking.value = false);
      diagnostics.value = TtsDiagnostics(
        koreanAvailable: isKoreanAvailable,
        activeVoiceName: voiceName,
      );
      _configured = true;
    } on MissingPluginException {
      _configured = true;
    } on PlatformException {
      _configured = true;
    } finally {
      _configuring = null;
    }
  }

  Future<String> _selectLocalKoreanVoice() async {
    final rawVoices = await _tts.getVoices;
    if (rawVoices is! List) {
      return '';
    }
    Map<String, String>? chosen;
    var bestScore = -1;
    for (final entry in rawVoices) {
      if (entry is! Map) {
        continue;
      }
      final rawLocale = (entry['locale'] ?? '').toString();
      final locale = rawLocale.toLowerCase();
      final name = (entry['name'] ?? '').toString();
      if (!locale.startsWith('ko') || name.isEmpty) {
        continue;
      }
      var score = 1;
      if (locale == 'ko-kr' || locale == 'ko_kr') {
        score += 3;
      }
      final lowerName = name.toLowerCase();
      final netRequired = entry['network_required'] == true ||
          entry['isNetworkConnectionRequired'] == true ||
          lowerName.contains('network');
      if (!netRequired) {
        score += 5;
      }
      if (lowerName.contains('-local') || lowerName.contains('smtg')) {
        score += 2;
      }
      if (score > bestScore) {
        bestScore = score;
        chosen = {'name': name, 'locale': rawLocale};
      }
    }
    if (chosen != null) {
      await _tts.setVoice(chosen);
      return chosen['name'] ?? '';
    }
    return '';
  }

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    final spoken = KoreanSpeechNormalizer.normalizeForTts(text);
    if (spoken.isEmpty) {
      return;
    }
    final seq = ++_speakSeq;
    final duckDuration = Duration(
      milliseconds: (spoken.length * 130 ~/ rate).clamp(700, 6000),
    );
    await _ensureConfigured();
    if (seq != _speakSeq) {
      return;
    }
    try {
      await _tts.stop();
      if (seq != _speakSeq) {
        return;
      }
      await _tts.setLanguage('ko-KR');
      await _tts
          .setSpeechRate((_baselineRate * rate).clamp(_minRate, _maxRate));
      if (seq != _speakSeq) {
        return;
      }
      diagnostics.value = TtsDiagnostics(
        koreanAvailable: diagnostics.value.koreanAvailable,
        activeVoiceName: diagnostics.value.activeVoiceName,
        lastSpokenText: spoken,
      );
      isSpeaking.value = true;
      unawaited(IeumFeedback.instance.duckFor(duckDuration));
      await _tts.speak(spoken);
    } on MissingPluginException {
      if (seq == _speakSeq) {
        isSpeaking.value = false;
      }
      return;
    } on PlatformException {
      if (seq == _speakSeq) {
        isSpeaking.value = false;
      }
      return;
    }
  }

  @override
  Future<void> stop() async {
    _speakSeq++;
    isSpeaking.value = false;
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
