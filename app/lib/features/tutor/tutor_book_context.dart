import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/models/profile_models.dart';

const int tutorOfflineMaxSnippets = 5;
const int tutorOfflineMaxSnippetRunes = 450;
const int tutorOfflineMaxTotalRunes = 2000;
const int tutorOfflineMaxTerms = 12;

final RegExp _hangulWordRegex = RegExp(r'[가-힣]+');
final RegExp _latinWordRegex = RegExp(r'[a-z0-9]{2,}');

const Set<String> _offlineStopwords = {
  'yang',
  'dan',
  'atau',
  'dari',
  'untuk',
  'pada',
  'dengan',
  'ini',
  'itu',
  'apa',
  'bagaimana',
  'jelaskan',
  'tolong',
  'buku',
  'bab',
  'the',
  'and',
  'for',
  'from',
  'with',
  'what',
  'how',
  'this',
  'that',
  'explain',
  'book',
  'chapter',
  'about',
  'please',
  '책',
  '장',
  '에서',
  '으로',
  '그리고',
  '무엇',
  '설명',
};

class TutorBookContextDto {
  const TutorBookContextDto({
    required this.bookSlug,
    this.chapter = '',
  });

  final String bookSlug;
  final String chapter;

  Map<String, dynamic> toJson() {
    final trimmedChapter = chapter.trim();
    return {
      'book_slug': bookSlug.trim(),
      if (trimmedChapter.isNotEmpty) 'chapter': trimmedChapter,
    };
  }
}

class TutorBookCitation {
  const TutorBookCitation({
    required this.bookSlug,
    required this.bookTitle,
    required this.chapter,
    required this.itemKey,
    required this.itemType,
  });

  final String bookSlug;
  final String bookTitle;
  final String chapter;
  final String itemKey;
  final String itemType;

  Map<String, dynamic> toJson() {
    return {
      'book_slug': bookSlug,
      'book_title': bookTitle,
      'chapter': chapter,
      'item_key': itemKey,
      'item_type': itemType,
    };
  }

  factory TutorBookCitation.fromJson(Map<String, dynamic> json) {
    return TutorBookCitation(
      bookSlug: (json['book_slug'] as String? ?? '').trim(),
      bookTitle: (json['book_title'] as String? ?? '').trim(),
      chapter: (json['chapter'] as String? ?? '').trim(),
      itemKey: (json['item_key'] as String? ?? '').trim(),
      itemType: (json['item_type'] as String? ?? '').trim(),
    );
  }
}

class SelectedTutorBook {
  const SelectedTutorBook({
    required this.slug,
    required this.title,
    required this.visibility,
    this.ownerId = '',
    this.chapter = '',
  });

  final String slug;
  final String title;
  final String visibility;
  final String ownerId;
  final String chapter;

  bool get isPrivate => visibility == 'private';

  TutorBookContextDto toDto() {
    return TutorBookContextDto(bookSlug: slug, chapter: chapter);
  }
}

List<ContentBook> filterAccessibleBooksForUser(
  List<ContentBook> books,
  String currentUserId,
) {
  final trimmedUser = currentUserId.trim();
  return books.where((book) {
    if (book.visibility == 'public') {
      return true;
    }
    if (book.ownerId.trim().isNotEmpty) {
      return trimmedUser.isNotEmpty && book.ownerId.trim() == trimmedUser;
    }
    return !book.isPrivate;
  }).toList(growable: false);
}

String sanitizeUntrustedBookText(String raw, int maxRunes) {
  final buffer = StringBuffer();
  for (final code in raw.runes) {
    if (code == 0x3C) {
      buffer.write('‹');
      continue;
    }
    if (code == 0x3E) {
      buffer.write('›');
      continue;
    }
    if ((code < 0x20 && code != 0x0A && code != 0x09) || code == 0x7F) {
      continue;
    }
    buffer.writeCharCode(code);
  }
  final cleaned = buffer.toString().replaceAll('\r\n', '\n').trim();
  if (maxRunes <= 0) {
    return cleaned;
  }
  final runes = cleaned.runes.toList(growable: false);
  if (runes.length <= maxRunes) {
    return cleaned;
  }
  return '${String.fromCharCodes(runes.take(maxRunes)).trim()}…';
}

({String reply, List<TutorBookCitation> citations, bool matched})
    selectOfflineBookReply({
  required ContentBook book,
  required List<ContentItem> items,
  required String prompt,
  required PreferredLanguage language,
  String? chapter,
}) {
  final terms = _extractTerms(prompt);
  final filterChapter = (chapter ?? '').trim().toLowerCase();
  final safeTitle = sanitizeUntrustedBookText(book.title, 120);
  final scored = <_ScoredOfflineSnippet>[];

  for (final item in items) {
    final normalizedChapter = _normalizeChapter(item.chapter, language);
    if (filterChapter.isNotEmpty &&
        normalizedChapter.toLowerCase() != filterChapter) {
      continue;
    }
    final score = _scoreOfflineItem(item, normalizedChapter, terms);
    if (score <= 0) {
      continue;
    }
    final snippet = _formatOfflineSnippet(item, normalizedChapter);
    if (snippet.isEmpty) {
      continue;
    }
    scored.add(
      _ScoredOfflineSnippet(
        item: item,
        chapter: normalizedChapter,
        text: snippet,
        score: score,
      ),
    );
  }

  scored.sort((a, b) {
    if (a.score != b.score) {
      return b.score.compareTo(a.score);
    }
    return a.item.position.compareTo(b.item.position);
  });

  final chosen = <_ScoredOfflineSnippet>[];
  var totalRunes = 0;
  for (final cand in scored) {
    if (chosen.length >= tutorOfflineMaxSnippets) {
      break;
    }
    final len = cand.text.runes.length;
    if (totalRunes + len > tutorOfflineMaxTotalRunes) {
      continue;
    }
    totalRunes += len;
    chosen.add(cand);
  }

  if (chosen.isEmpty) {
    final noMatchReply = switch (language) {
      PreferredLanguage.id =>
        '안녕하세요! Saya sudah memeriksa "$safeTitle", tetapi belum menemukan potongan yang cocok dengan pertanyaanmu.\n'
            'Feedback: Coba pakai kata kunci Hangul lain atau pilih bab berbeda.',
      PreferredLanguage.en =>
        '안녕하세요! I checked "$safeTitle", but found no matching section for your question.\n'
            'Feedback: Try another Korean keyword or pick a different chapter.',
      PreferredLanguage.ko => '안녕하세요! "$safeTitle"에서 질문과 일치하는 내용을 찾지 못했습니다.\n'
          '피드백: 다른 한국어 키워드나 장을 선택해 보세요.',
    };
    return (reply: noMatchReply, citations: const [], matched: false);
  }

  final citations = [
    for (final c in chosen)
      TutorBookCitation(
        bookSlug: book.slug,
        bookTitle: safeTitle,
        chapter: c.chapter,
        itemKey: c.item.effectiveKey,
        itemType: c.item.type,
      ),
  ];
  final chapterNames = citations.map((c) => c.chapter).toSet().join(', ');
  final summaryBody = chosen.map((c) => c.text).join('\n');
  final matchedReply = switch (language) {
    PreferredLanguage.id =>
      '안녕하세요! Dari **$safeTitle** ($chapterNames):\n$summaryBody\n'
          'Feedback: Pelajari materi di $chapterNames lalu coba buat satu kalimat latihan.',
    PreferredLanguage.en =>
      '안녕하세요! From **$safeTitle** ($chapterNames):\n$summaryBody\n'
          'Feedback: Review $chapterNames and try writing one practice sentence.',
    PreferredLanguage.ko =>
      '안녕하세요! **$safeTitle** ($chapterNames) 기준 내용입니다:\n$summaryBody\n'
          '피드백: $chapterNames 내용을 복습하고 짧은 예문을 만들어 보세요.',
  };
  return (reply: matchedReply, citations: citations, matched: true);
}

class _ScoredOfflineSnippet {
  const _ScoredOfflineSnippet({
    required this.item,
    required this.chapter,
    required this.text,
    required this.score,
  });

  final ContentItem item;
  final String chapter;
  final String text;
  final int score;
}

List<String> _extractTerms(String prompt) {
  final terms = <String>[];
  final seen = <String>{};
  for (final m in _hangulWordRegex.allMatches(prompt)) {
    final w = m.group(0) ?? '';
    if (w.isNotEmpty && !_offlineStopwords.contains(w) && seen.add(w)) {
      terms.add(w);
      if (terms.length >= tutorOfflineMaxTerms) {
        return terms;
      }
    }
  }
  final lower = prompt.toLowerCase();
  for (final m in _latinWordRegex.allMatches(lower)) {
    final w = m.group(0) ?? '';
    if (w.isNotEmpty && !_offlineStopwords.contains(w) && seen.add(w)) {
      terms.add(w);
      if (terms.length >= tutorOfflineMaxTerms) {
        return terms;
      }
    }
  }
  return terms;
}

String _normalizeChapter(String raw, PreferredLanguage language) {
  final cleaned = sanitizeUntrustedBookText(raw, 120);
  if (cleaned.isNotEmpty) {
    return cleaned;
  }
  return switch (language) {
    PreferredLanguage.en => 'General Section',
    PreferredLanguage.ko => '일반 섹션',
    PreferredLanguage.id => 'Bagian Umum',
  };
}

int _scoreOfflineItem(
  ContentItem item,
  String chapter,
  List<String> terms,
) {
  var score = 0;
  final primary = _firstPayloadText(
    item.payload,
    const ['korean', 'hangul', 'pattern', 'title', 'title_ko'],
  ).toLowerCase();
  final secondary = _firstPayloadText(
    item.payload,
    const [
      'meaning',
      'meaning_en',
      'meaning_id',
      'explanation',
      'body',
      'body_ko',
      'prompt',
      'prompt_ko',
      'translation',
      'usage_notes',
    ],
  ).toLowerCase();
  final exampleKo = (item.payload['example_ko'] as String? ?? '').toLowerCase();
  final lowerChapter = chapter.toLowerCase();

  for (final term in terms) {
    final isHangul = _hangulWordRegex.hasMatch(term);
    if (isHangul && primary == term) {
      score += 5;
    } else if (isHangul &&
        (primary.contains(term) || exampleKo.contains(term))) {
      score += 3;
    }
    if (lowerChapter.contains(term)) {
      score += 3;
    }
    if (secondary.contains(term) || (!isHangul && primary.contains(term))) {
      score += 2;
    }
  }
  return score;
}

String _formatOfflineSnippet(ContentItem item, String chapter) {
  final primary = _firstPayloadText(
    item.payload,
    const ['korean', 'hangul', 'pattern', 'title', 'title_ko'],
  );
  final secondary = _firstPayloadText(
    item.payload,
    const [
      'meaning',
      'meaning_en',
      'meaning_id',
      'explanation',
      'body',
      'body_ko',
      'prompt',
      'prompt_ko',
      'translation',
    ],
  );
  final parts = <String>[
    if (primary.isNotEmpty) sanitizeUntrustedBookText(primary, 160),
    if (secondary.isNotEmpty) sanitizeUntrustedBookText(secondary, 240),
  ];
  if (parts.isEmpty) {
    return '';
  }
  return sanitizeUntrustedBookText(
    '[$chapter] ${parts.join(' — ')}',
    tutorOfflineMaxSnippetRunes,
  );
}

String _firstPayloadText(Map<String, dynamic> payload, List<String> keys) {
  for (final key in keys) {
    final value = payload[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  return '';
}
