import 'dart:math';

import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/content/book_content_organizer.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/models/profile_models.dart';

class TopikContentAdaptationReport {
  const TopikContentAdaptationReport({
    required this.questions,
    required this.unkeyedCount,
    required this.skippedCount,
  });

  final List<TopikQuestion> questions;
  final int unkeyedCount;
  final int skippedCount;
}

class TopikContentAdapter {
  TopikContentAdapter._();

  static const int _minOptionCount = 2;
  static const int _vocabOptionCount = 4;

  static TopikContentAdaptationReport adaptBookItems({
    required String bookSlug,
    required List<ContentItem> items,
    TopikSection? sectionFilter,
    int? maxQuestions,
    Random? random,
    PreferredLanguage language = PreferredLanguage.id,
  }) {
    final questions = <TopikQuestion>[];
    final vocabItems = <ContentItem>[];
    final grammarPatternItems = <ContentItem>[];
    var unkeyedCount = 0;
    var skippedCount = 0;

    for (final item in items) {
      final reviewReason =
          (item.payload['review_reason'] as String? ?? '').trim();
      if (reviewReason.isNotEmpty) {
        skippedCount++;
        continue;
      }
      if (item.type == 'soal_pilihan' || item.type == 'soal_tata_bahasa') {
        final adapted = _adaptMultipleChoice(bookSlug, item);
        if (adapted != null) {
          if (sectionFilter == null || adapted.section == sectionFilter) {
            if (!adapted.hasAnswerKey) {
              unkeyedCount++;
            }
            questions.add(adapted);
          }
        } else if (item.type == 'soal_tata_bahasa') {
          grammarPatternItems.add(item);
        } else {
          skippedCount++;
        }
      } else if (item.type == 'teks_bacaan') {
        final adaptedReading = _adaptReadingQuestion(bookSlug, item);
        if (adaptedReading != null &&
            (sectionFilter == null ||
                adaptedReading.section == sectionFilter)) {
          questions.add(adaptedReading);
        } else {
          skippedCount++;
        }
      } else if (item.type == 'kartu_kosakata') {
        vocabItems.add(item);
      }
    }

    if (grammarPatternItems.length >= _vocabOptionCount &&
        (sectionFilter == null || sectionFilter == TopikSection.reading)) {
      questions
          .addAll(_buildGrammarPatternQuestions(bookSlug, grammarPatternItems));
    }

    if (vocabItems.length >= _vocabOptionCount &&
        (sectionFilter == null || sectionFilter == TopikSection.reading)) {
      questions.addAll(
        _buildVocabQuestions(bookSlug, vocabItems, language: language),
      );
    }

    if (random != null && questions.length > 1) {
      questions.shuffle(random);
    }

    final limited = (maxQuestions != null &&
            maxQuestions > 0 &&
            questions.length > maxQuestions)
        ? questions.sublist(0, maxQuestions)
        : questions;

    return TopikContentAdaptationReport(
      questions: limited,
      unkeyedCount: unkeyedCount,
      skippedCount: skippedCount,
    );
  }

  static TopikQuestion? _adaptMultipleChoice(
    String bookSlug,
    ContentItem item,
  ) {
    final prompt = (item.payload['prompt'] as String? ??
            item.payload['question'] as String? ??
            item.koreanText)
        .trim();
    if (prompt.isEmpty) {
      return null;
    }

    final rawOptions = item.payload['options'] ?? item.payload['choices'];
    if (rawOptions is! List) {
      return null;
    }
    final options = rawOptions
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    if (options.length < _minOptionCount) {
      return null;
    }

    final resolvedKey = _resolveAnswerKeyIndex(item.payload, options);
    final section = _resolveSection(item.payload, item.type);
    final explanation = (item.payload['explanation'] as String? ?? '').trim();
    final script = (item.payload['transcript'] as String? ??
            item.payload['audio_script'] as String? ??
            '')
        .trim();
    final rawWeight = item.payload['points'] ?? item.payload['point_weight'];
    final weight =
        rawWeight is num && rawWeight > 0 ? rawWeight.toDouble() : null;

    return TopikQuestion(
      id: '${bookSlug}_${item.effectiveKey}',
      section: section,
      prompt: prompt,
      options: options,
      correctIndex: resolvedKey,
      speechScript: script.isEmpty ? null : script,
      explanationId: explanation,
      explanationEn: explanation,
      explanationKo: explanation,
      pointWeight: weight,
      sourceBookSlug: bookSlug,
    );
  }

  static int _resolveAnswerKeyIndex(
    Map<String, dynamic> payload,
    List<String> options,
  ) {
    final rawIndex = payload['answer_index'] ?? payload['correct_index'];
    if (rawIndex is num) {
      final idx = rawIndex.toInt();
      if (idx >= 0 && idx < options.length) {
        return idx;
      }
      return TopikQuestion.unkeyedIndex;
    }

    final rawAnswer =
        (payload['answer'] as String? ?? payload['correct_answer'] as String?)
            ?.trim();
    if (rawAnswer == null || rawAnswer.isEmpty) {
      return TopikQuestion.unkeyedIndex;
    }

    final matched = options.indexWhere((opt) => opt == rawAnswer);
    return matched >= 0 ? matched : TopikQuestion.unkeyedIndex;
  }

  static TopikSection _resolveSection(
    Map<String, dynamic> payload,
    String itemType,
  ) {
    final raw = (payload['section'] as String? ?? '').toLowerCase().trim();
    if (raw == 'listening' || raw == '듣기') {
      return TopikSection.listening;
    }
    if (raw == 'writing' || raw == '쓰기') {
      return TopikSection.writing;
    }
    if (itemType == 'soal_tata_bahasa') {
      return TopikSection.reading;
    }
    return TopikSection.reading;
  }

  static List<TopikQuestion> _buildGrammarPatternQuestions(
    String bookSlug,
    List<ContentItem> grammarItems,
  ) {
    final valid = grammarItems.where((item) {
      final pattern = BookContentOrganizer.cleanMarkdown(item.koreanText);
      final structured = BookContentOrganizer.structureExplanation(item);
      final hasContext =
          structured.examples.isNotEmpty || structured.paragraphs.isNotEmpty;
      return pattern.isNotEmpty && hasContext;
    }).toList(growable: false);

    if (valid.length < _vocabOptionCount) {
      return const [];
    }

    final results = <TopikQuestion>[];
    for (var i = 0; i < valid.length; i++) {
      final target = valid[i];
      final targetPattern =
          BookContentOrganizer.cleanMarkdown(target.koreanText);
      final structured = BookContentOrganizer.structureExplanation(target);
      final sampleLine = structured.examples.isNotEmpty
          ? structured.examples.first
          : structured.paragraphs.first;
      final prompt = 'Pilih pola tata bahasa yang sesuai:\n"$sampleLine"';

      final distractors = <String>[];
      for (var offset = 1;
          offset < valid.length && distractors.length < _vocabOptionCount - 1;
          offset++) {
        final candidate = BookContentOrganizer.cleanMarkdown(
          valid[(i + offset) % valid.length].koreanText,
        );
        if (candidate != targetPattern && !distractors.contains(candidate)) {
          distractors.add(candidate);
        }
      }
      if (distractors.length < _vocabOptionCount - 1) {
        continue;
      }
      final insertSlot = i % _vocabOptionCount;
      final options = <String>[...distractors]
        ..insert(insertSlot, targetPattern);
      final explanation = structured.fullCleanText;
      results.add(
        TopikQuestion(
          id: '${bookSlug}_grammar_${target.effectiveKey}',
          section: TopikSection.reading,
          prompt: prompt,
          options: options,
          correctIndex: insertSlot,
          speechScript: sampleLine,
          explanationId: explanation,
          explanationEn: explanation,
          explanationKo: explanation,
          sourceBookSlug: bookSlug,
        ),
      );
    }
    return results;
  }

  static List<TopikQuestion> _buildVocabQuestions(
    String bookSlug,
    List<ContentItem> vocabItems, {
    PreferredLanguage language = PreferredLanguage.id,
  }) {
    final valid = vocabItems.where((item) {
      final k = item.koreanText.trim();
      final m = _meaningForLanguage(item, language);
      return k.isNotEmpty && m.isNotEmpty;
    }).toList(growable: false);

    if (valid.length < _vocabOptionCount) {
      return const [];
    }

    final results = <TopikQuestion>[];
    for (var i = 0; i < valid.length; i++) {
      final target = valid[i];
      final targetMeaning = _meaningForLanguage(target, language);
      final distractors = <String>[];
      for (var offset = 1;
          offset < valid.length && distractors.length < _vocabOptionCount - 1;
          offset++) {
        final candidate = _meaningForLanguage(
          valid[(i + offset) % valid.length],
          language,
        );
        if (candidate != targetMeaning && !distractors.contains(candidate)) {
          distractors.add(candidate);
        }
      }
      if (distractors.length < _vocabOptionCount - 1) {
        continue;
      }
      final insertSlot = i % _vocabOptionCount;
      final options = <String>[...distractors]
        ..insert(insertSlot, targetMeaning);
      final hangul = target.koreanText.trim();
      final prompt = switch (language) {
        PreferredLanguage.en => 'Word meaning: $hangul',
        PreferredLanguage.ko => '단어 뜻: $hangul',
        PreferredLanguage.id => 'Arti kata: $hangul',
      };
      results.add(
        TopikQuestion(
          id: '${bookSlug}_vocab_${target.effectiveKey}',
          section: TopikSection.reading,
          prompt: prompt,
          options: options,
          correctIndex: insertSlot,
          speechScript: hangul,
          explanationId: '$hangul = $targetMeaning',
          explanationEn: '$hangul = $targetMeaning',
          explanationKo: '$hangul = $targetMeaning',
          sourceBookSlug: bookSlug,
        ),
      );
    }
    return results;
  }

  static String _meaningForLanguage(
    ContentItem item,
    PreferredLanguage language,
  ) {
    final meaningId = (item.payload['meaning_id'] as String? ?? '').trim();
    final meaningEn = (item.payload['meaning_en'] as String? ?? '').trim();
    final meaningKo = (item.payload['meaning_ko'] as String? ?? '').trim();
    final fallback = item.secondaryText.trim();
    return switch (language) {
      PreferredLanguage.id => meaningId.isNotEmpty
          ? meaningId
          : (fallback.isNotEmpty ? fallback : meaningEn),
      PreferredLanguage.en => meaningEn.isNotEmpty
          ? meaningEn
          : (fallback.isNotEmpty ? fallback : meaningId),
      PreferredLanguage.ko => meaningKo.isNotEmpty
          ? meaningKo
          : (fallback.isNotEmpty ? fallback : meaningEn),
    };
  }

  static TopikQuestion? _adaptReadingQuestion(
    String bookSlug,
    ContentItem item,
  ) {
    final title = (item.payload['title'] as String? ?? '').trim();
    final body = (item.payload['body'] as String? ?? '').trim();
    final question = (item.payload['question'] as String? ??
            item.payload['prompt'] as String? ??
            '')
        .trim();
    final rawOptions = item.payload['options'] ?? item.payload['choices'];
    if (body.isEmpty || question.isEmpty || rawOptions is! List) {
      return null;
    }
    final options = rawOptions
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    if (options.length < _minOptionCount) {
      return null;
    }
    final resolvedKey = _resolveAnswerKeyIndex(item.payload, options);
    if (resolvedKey == TopikQuestion.unkeyedIndex) {
      return null;
    }
    final fullPrompt =
        title.isNotEmpty ? '$title\n$body\n\n$question' : '$body\n\n$question';
    final explanation = (item.payload['explanation'] as String? ?? '').trim();
    return TopikQuestion(
      id: '${bookSlug}_reading_${item.effectiveKey}',
      section: TopikSection.reading,
      prompt: fullPrompt,
      options: options,
      correctIndex: resolvedKey,
      speechScript: body,
      explanationId: explanation,
      explanationEn: explanation,
      explanationKo: explanation,
      sourceBookSlug: bookSlug,
    );
  }
}
