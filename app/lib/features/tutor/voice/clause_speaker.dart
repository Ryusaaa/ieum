import 'dart:async';
import 'dart:collection';

import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/features/tutor/voice/audio_level_source.dart';

class VoiceClause {
  const VoiceClause({
    required this.seq,
    required this.text,
    required this.lang,
  });

  final int seq;
  final String text;
  final String lang;
}

class ClauseSpeaker {
  ClauseSpeaker({
    required this.voiceOver,
    required this.levelSource,
    this.onSpeakingStateChanged,
  });

  final VoiceOverService voiceOver;
  final AudioLevelSource levelSource;
  final void Function(bool speaking)? onSpeakingStateChanged;

  final Queue<VoiceClause> _queue = Queue<VoiceClause>();
  int _generation = 0;
  bool _draining = false;

  int get pendingCount => _queue.length;
  bool get isSpeaking => _draining;

  void enqueue(VoiceClause clause) {
    final cleaned = clause.text.trim();
    if (cleaned.isEmpty) {
      return;
    }
    _queue.add(VoiceClause(seq: clause.seq, text: cleaned, lang: clause.lang));
    if (!_draining) {
      unawaited(_drain(_generation));
    }
  }

  Future<void> interrupt() async {
    _generation++;
    _queue.clear();
    _draining = false;
    levelSource.setSyntheticSpeaking(false);
    onSpeakingStateChanged?.call(false);
    await voiceOver.stop();
  }

  Future<void> _drain(int gen) async {
    _draining = true;
    onSpeakingStateChanged?.call(true);
    levelSource.setSyntheticSpeaking(true);

    while (_queue.isNotEmpty && gen == _generation) {
      final next = _queue.removeFirst();
      await _speakSingle(next, gen);
    }

    if (gen == _generation) {
      _draining = false;
      levelSource.setSyntheticSpeaking(false);
      onSpeakingStateChanged?.call(false);
    }
  }

  Future<void> _speakSingle(VoiceClause clause, int gen) async {
    if (gen != _generation) {
      return;
    }
    final service = voiceOver;
    if (service is TtsVoiceOverService) {
      final completer = Completer<void>();
      void listener() {
        if (!service.isSpeaking.value && !completer.isCompleted) {
          completer.complete();
        }
      }

      service.isSpeaking.addListener(listener);
      try {
        await service.speakKorean(clause.text);
        if (service.isSpeaking.value && gen == _generation) {
          await completer.future.timeout(
            const Duration(seconds: 12),
            onTimeout: () {},
          );
        }
      } finally {
        service.isSpeaking.removeListener(listener);
      }
      return;
    }

    await service.speakKorean(clause.text);
  }
}
