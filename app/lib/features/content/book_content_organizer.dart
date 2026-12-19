import 'package:ieum_app/features/content/content_models.dart';

enum BookLearningCategory {
  all('all', 'Semua'),
  vocab('kartu_kosakata', 'Kosakata'),
  grammar('soal_tata_bahasa', 'Tata Bahasa'),
  reading('teks_bacaan', 'Bacaan'),
  quiz('soal_pilihan', 'Latihan');

  const BookLearningCategory(this.typeCode, this.label);

  final String typeCode;
  final String label;
}

class StructuredBookText {
  const StructuredBookText({
    required this.headline,
    required this.paragraphs,
    required this.examples,
  });

  final String headline;
  final List<String> paragraphs;
  final List<String> examples;

  String get fullCleanText {
    final buffer = <String>[];
    if (headline.isNotEmpty) {
      buffer.add(headline);
    }
    buffer.addAll(paragraphs);
    buffer.addAll(examples);
    return buffer.join('\n');
  }
}

class BookContentOrganizer {
  BookContentOrganizer._();

  static const Map<String, int> _typeOrder = {
    'kartu_kosakata': 0,
    'soal_tata_bahasa': 1,
    'teks_bacaan': 2,
    'soal_pilihan': 3,
  };

  static List<ContentItem> sortForLearning(List<ContentItem> items) {
    final sorted = List<ContentItem>.from(items);
    sorted.sort((a, b) {
      final typeA = _typeOrder[a.type] ?? 99;
      final typeB = _typeOrder[b.type] ?? 99;
      if (typeA != typeB) {
        return typeA.compareTo(typeB);
      }
      final chapterCmp = a.chapter.compareTo(b.chapter);
      if (chapterCmp != 0) {
        return chapterCmp;
      }
      return a.position.compareTo(b.position);
    });
    return sorted;
  }

  static List<BookLearningCategory> availableCategories(
    List<ContentItem> items,
  ) {
    final presentTypes = items.map((e) => e.type).toSet();
    final categories = <BookLearningCategory>[BookLearningCategory.all];
    for (final category in BookLearningCategory.values) {
      if (category == BookLearningCategory.all) {
        continue;
      }
      if (presentTypes.contains(category.typeCode)) {
        categories.add(category);
      }
    }
    return categories;
  }

  static List<ContentItem> filterByCategory(
    List<ContentItem> items,
    BookLearningCategory category,
  ) {
    if (category == BookLearningCategory.all) {
      return items;
    }
    return items
        .where((item) => item.type == category.typeCode)
        .toList(growable: false);
  }

  static StructuredBookText structureExplanation(ContentItem item) {
    final headline = cleanMarkdown(item.koreanText);
    final rawBody = cleanMarkdown(item.secondaryText);
    final rawExample = cleanMarkdown(item.payload['example'] as String? ?? '');

    final paragraphs = <String>[];
    final examples = <String>[];

    if (rawBody.isNotEmpty) {
      final chunks = rawBody
          .replaceAll('•', '\n• ')
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty);

      for (final line in chunks) {
        if (line.startsWith('•') ||
            line.startsWith('가:') ||
            line.startsWith('- ')) {
          examples.add(line.replaceFirst(RegExp(r'^[•\-]\s*'), '').trim());
        } else {
          paragraphs.add(line);
        }
      }
    }

    if (rawExample.isNotEmpty) {
      examples.add(rawExample);
    }

    return StructuredBookText(
      headline: headline,
      paragraphs: paragraphs,
      examples: examples,
    );
  }

  static String cleanMarkdown(String raw) {
    if (raw.trim().isEmpty) {
      return '';
    }
    return raw
        .replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => m.group(1)!)
        .replaceAll(RegExp(r'#{1,6}\s*'), '')
        .replaceAll(RegExp(r'\r\n?'), '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
