class KoreanSpeechNormalizer {
  KoreanSpeechNormalizer._();

  static const Map<String, String> _jamoPronunciation = {
    'ㄱ': '기역',
    'ㄲ': '쌍기역',
    'ㄴ': '니은',
    'ㄷ': '디귿',
    'ㄸ': '쌍디귿',
    'ㄹ': '리을',
    'ㅁ': '미음',
    'ㅂ': '비읍',
    'ㅃ': '쌍비읍',
    'ㅅ': '시옷',
    'ㅆ': '쌍시옷',
    'ㅇ': '이응',
    'ㅈ': '지읒',
    'ㅉ': '쌍지읒',
    'ㅊ': '치읓',
    'ㅋ': '키읔',
    'ㅌ': '티읕',
    'ㅍ': '피읖',
    'ㅎ': '히읗',
    'ㅏ': '아',
    'ㅑ': '야',
    'ㅓ': '어',
    'ㅕ': '여',
    'ㅗ': '오',
    'ㅛ': '요',
    'ㅜ': '우',
    'ㅠ': '유',
    'ㅡ': '으',
    'ㅣ': '이',
    'ㅐ': '애',
    'ㅒ': '얘',
    'ㅔ': '에',
    'ㅖ': '예',
    'ㅘ': '와',
    'ㅙ': '왜',
    'ㅚ': '외',
    'ㅝ': '워',
    'ㅞ': '웨',
    'ㅟ': '위',
    'ㅢ': '의',
  };

  static final RegExp _blankPattern = RegExp(r'\(\s*\)|_+');
  static final RegExp _hangulCharPattern =
      RegExp(r'[\uAC00-\uD7A3\u1100-\u11FF\u3130-\u318F]');
  static final RegExp _koreanSegmentPattern =
      RegExp(r'[\uAC00-\uD7A3\u1100-\u11FF\u3130-\u318F0-9\s.,!?~]+');

  static String normalizeForTts(String raw) {
    final cleaned = raw.replaceAll(_blankPattern, ' ').trim();
    if (cleaned.isEmpty) {
      return '';
    }
    final jamo = _jamoPronunciation[cleaned];
    if (jamo != null) {
      return jamo;
    }
    if (!_hangulCharPattern.hasMatch(cleaned)) {
      return cleaned;
    }

    final segments = _koreanSegmentPattern
        .allMatches(cleaned)
        .map((m) => m.group(0)?.trim() ?? '')
        .where((s) => s.isNotEmpty && _hangulCharPattern.hasMatch(s))
        .map(_replaceStandaloneJamoInText)
        .toList();

    if (segments.isEmpty) {
      return cleaned;
    }
    final deduped = <String>[];
    for (final segment in segments) {
      if (deduped.isEmpty || deduped.last != segment) {
        deduped.add(segment);
      }
    }
    return deduped.join(', ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String extractKoreanPreview(String raw) {
    final normalized = normalizeForTts(raw);
    if (!_hangulCharPattern.hasMatch(normalized)) {
      return '';
    }
    return normalized;
  }

  static String _replaceStandaloneJamoInText(String text) {
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_jamoPronunciation[ch] ?? ch);
    }
    return buffer.toString();
  }
}
