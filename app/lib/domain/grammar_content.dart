import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:ieum_app/models/profile_models.dart';

class GrammarExample {
  const GrammarExample({
    required this.id,
    required this.ko,
    required this.idText,
    required this.en,
  });

  final String id;
  final String ko;
  final String idText;
  final String en;

  String translationFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => idText,
        PreferredLanguage.en => en,
        PreferredLanguage.ko => ko,
      };

  factory GrammarExample.fromJson(Map<String, dynamic> raw) {
    return GrammarExample(
      id: (raw['id'] ?? '').toString(),
      ko: (raw['ko'] ?? '').toString(),
      idText: (raw['idText'] ?? '').toString(),
      en: (raw['en'] ?? '').toString(),
    );
  }
}

class GrammarQuestion {
  const GrammarQuestion({
    required this.id,
    required this.patternId,
    required this.kind,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.hintId,
    required this.hintEn,
    required this.hintKo,
  });

  final String id;
  final String patternId;
  final String kind;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String hintId;
  final String hintEn;
  final String hintKo;

  String hintFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => hintId,
        PreferredLanguage.en => hintEn,
        PreferredLanguage.ko => hintKo,
      };

  factory GrammarQuestion.fromJson(
    Map<String, dynamic> raw,
    String patternId,
  ) {
    final rawOptions = (raw['options'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false);
    return GrammarQuestion(
      id: (raw['id'] ?? '').toString(),
      patternId: patternId,
      kind: (raw['kind'] ?? '').toString(),
      prompt: (raw['prompt'] ?? '').toString(),
      options: rawOptions,
      correctIndex: (raw['correctIndex'] as num?)?.toInt() ?? 0,
      hintId: (raw['hintId'] ?? '').toString(),
      hintEn: (raw['hintEn'] ?? '').toString(),
      hintKo: (raw['hintKo'] ?? '').toString(),
    );
  }
}

class GrammarPattern {
  const GrammarPattern({
    required this.id,
    required this.pattern,
    required this.ruleId,
    required this.ruleEn,
    required this.ruleKo,
    required this.examples,
    required this.questions,
  });

  final String id;
  final String pattern;
  final String ruleId;
  final String ruleEn;
  final String ruleKo;
  final List<GrammarExample> examples;
  final List<GrammarQuestion> questions;

  String ruleFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => ruleId,
        PreferredLanguage.en => ruleEn,
        PreferredLanguage.ko => ruleKo,
      };

  factory GrammarPattern.fromJson(Map<String, dynamic> raw) {
    final id = (raw['id'] ?? '').toString();
    final examples = [
      for (final e in raw['examples'] as List<dynamic>? ?? const [])
        GrammarExample.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
    final questions = [
      for (final q in raw['questions'] as List<dynamic>? ?? const [])
        GrammarQuestion.fromJson(Map<String, dynamic>.from(q as Map), id),
    ];
    return GrammarPattern(
      id: id,
      pattern: (raw['pattern'] ?? '').toString(),
      ruleId: (raw['ruleId'] ?? '').toString(),
      ruleEn: (raw['ruleEn'] ?? '').toString(),
      ruleKo: (raw['ruleKo'] ?? '').toString(),
      examples: examples,
      questions: questions,
    );
  }
}

class GrammarCategory {
  const GrammarCategory({
    required this.id,
    required this.titleId,
    required this.titleEn,
    required this.titleKo,
    required this.patterns,
  });

  final String id;
  final String titleId;
  final String titleEn;
  final String titleKo;
  final List<GrammarPattern> patterns;

  String titleFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => titleId,
        PreferredLanguage.en => titleEn,
        PreferredLanguage.ko => titleKo,
      };

  List<GrammarQuestion> get allQuestions => [
        for (final p in patterns) ...p.questions,
      ];

  factory GrammarCategory.fromJson(Map<String, dynamic> raw) {
    return GrammarCategory(
      id: (raw['id'] ?? '').toString(),
      titleId: (raw['titleId'] ?? '').toString(),
      titleEn: (raw['titleEn'] ?? '').toString(),
      titleKo: (raw['titleKo'] ?? '').toString(),
      patterns: [
        for (final p in raw['patterns'] as List<dynamic>? ?? const [])
          GrammarPattern.fromJson(Map<String, dynamic>.from(p as Map)),
      ],
    );
  }
}

class GrammarContentBundle {
  const GrammarContentBundle({
    required this.version,
    required this.status,
    required this.categories,
  });

  final int version;
  final String status;
  final List<GrammarCategory> categories;

  GrammarCategory? byId(String id) {
    for (final c in categories) {
      if (c.id == id) {
        return c;
      }
    }
    return null;
  }
}

class GrammarContentRepository {
  GrammarContentRepository._();

  static const String assetPath = 'assets/learning/grammar_v1.json';

  static GrammarContentBundle parseJson(String raw) {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final categories = [
      for (final c in decoded['categories'] as List<dynamic>? ?? const [])
        GrammarCategory.fromJson(Map<String, dynamic>.from(c as Map)),
    ];
    return GrammarContentBundle(
      version: (decoded['version'] as num?)?.toInt() ?? 1,
      status: (decoded['status'] ?? 'Proposed').toString(),
      categories: categories,
    );
  }

  static Future<GrammarContentBundle> loadDefaultAsset() async {
    final raw = await rootBundle.loadString(assetPath);
    return parseJson(raw);
  }
}
