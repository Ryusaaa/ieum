enum PreferredLanguage {
  id('id', 'Indonesia'),
  en('en', 'English'),
  ko('ko', '한국어');

  const PreferredLanguage(this.code, this.label);

  final String code;
  final String label;

  static PreferredLanguage fromCode(String code) {
    return PreferredLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => throw ArgumentError('Unsupported language: $code'),
    );
  }
}

class AvatarLayers {
  const AvatarLayers({
    this.hair = 'short_01',
    this.outfit = 'casual_01',
    this.accessory = 'none',
    this.expression = 'happy',
  });

  final String hair;
  final String outfit;
  final String accessory;
  final String expression;

  AvatarLayers copyWith({
    String? hair,
    String? outfit,
    String? accessory,
    String? expression,
  }) {
    return AvatarLayers(
      hair: hair ?? this.hair,
      outfit: outfit ?? this.outfit,
      accessory: accessory ?? this.accessory,
      expression: expression ?? this.expression,
    );
  }

  factory AvatarLayers.fromPreset(String preset) {
    return switch (preset) {
      'preset_02' => const AvatarLayers(
          hair: 'bob_01',
          outfit: 'hoodie_01',
          accessory: 'glasses_01',
          expression: 'happy',
        ),
      'preset_03' => const AvatarLayers(
          hair: 'parted_01',
          outfit: 'hanbok_01',
          accessory: 'cap_01',
          expression: 'proud',
        ),
      _ => const AvatarLayers(),
    };
  }

  factory AvatarLayers.fromJson(Map<String, dynamic> json, String preset) {
    final fallback = AvatarLayers.fromPreset(preset);
    return AvatarLayers(
      hair: json['hair'] as String? ?? fallback.hair,
      outfit: json['outfit'] as String? ?? fallback.outfit,
      accessory: json['accessory'] as String? ?? fallback.accessory,
      expression: json['expression'] as String? ?? fallback.expression,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hair': hair,
      'outfit': outfit,
      'accessory': accessory,
      'expression': expression,
    };
  }
}

class AvatarConfig {
  const AvatarConfig({
    required this.base,
    required this.preset,
    required this.palette,
    AvatarLayers? layers,
  }) : _layers = layers;

  final String base;
  final String preset;
  final Map<String, String> palette;
  final AvatarLayers? _layers;

  AvatarLayers get layers => _layers ?? AvatarLayers.fromPreset(preset);

  static const List<String> allowedPresets = [
    'preset_01',
    'preset_02',
    'preset_03',
  ];

  String assetId() {
    if (preset == 'default') {
      return 'characters.avatar_base_default';
    }
    return 'characters.avatar_$preset';
  }

  AvatarConfig copyWith({
    String? preset,
    Map<String, String>? palette,
    AvatarLayers? layers,
  }) {
    return AvatarConfig(
      base: base,
      preset: preset ?? this.preset,
      palette: palette ?? this.palette,
      layers: layers ?? _layers,
    );
  }

  factory AvatarConfig.fromJson(Map<String, dynamic> json) {
    final rawPalette = json['palette'] as Map<String, dynamic>? ?? {};
    final preset = json['preset'] as String? ?? 'preset_01';
    final rawLayers = json['layers'] as Map<String, dynamic>?;
    return AvatarConfig(
      base: json['base'] as String? ?? 'default',
      preset: preset,
      palette: rawPalette.map((k, v) => MapEntry(k, v.toString())),
      layers: rawLayers != null
          ? AvatarLayers.fromJson(rawLayers, preset)
          : AvatarLayers.fromPreset(preset),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base': base,
      'preset': preset,
      'palette': palette,
      'layers': layers.toJson(),
    };
  }
}

class ProfileStats {
  const ProfileStats({
    required this.level,
    required this.exp,
    required this.streakDays,
    required this.longestStreakDays,
  });

  final int level;
  final int exp;
  final int streakDays;
  final int longestStreakDays;

  ProfileStats copyWith({
    int? level,
    int? exp,
    int? streakDays,
    int? longestStreakDays,
  }) {
    return ProfileStats(
      level: level ?? this.level,
      exp: exp ?? this.exp,
      streakDays: streakDays ?? this.streakDays,
      longestStreakDays: longestStreakDays ?? this.longestStreakDays,
    );
  }

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      level: json['level'] as int? ?? 1,
      exp: json['exp'] as int? ?? 0,
      streakDays: json['streak_days'] as int? ?? 0,
      longestStreakDays: json['longest_streak_days'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'exp': exp,
      'streak_days': streakDays,
      'longest_streak_days': longestStreakDays,
    };
  }
}

class UserProfile {
  const UserProfile({
    required this.userId,
    this.username = '',
    required this.displayName,
    required this.targetTopikLevel,
    required this.preferredLanguage,
    required this.avatarConfig,
    required this.stats,
    this.targetExamDate,
  });

  final String userId;
  final String username;
  final String displayName;
  final int targetTopikLevel;
  final PreferredLanguage preferredLanguage;
  final AvatarConfig avatarConfig;
  final ProfileStats stats;
  final DateTime? targetExamDate;

  int? daysUntilExam(DateTime now) {
    final exam = targetExamDate;
    if (exam == null) {
      return null;
    }
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(exam.year, exam.month, exam.day);
    return examDay.difference(today).inDays;
  }

  String get effectiveUsername {
    if (username.trim().isNotEmpty) {
      return username.trim();
    }
    final cleaned = displayName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return cleaned.isEmpty ? 'pembelajar_ieum' : cleaned;
  }

  UserProfile copyWith({
    String? userId,
    String? username,
    String? displayName,
    int? targetTopikLevel,
    PreferredLanguage? preferredLanguage,
    AvatarConfig? avatarConfig,
    ProfileStats? stats,
    DateTime? targetExamDate,
    bool clearTargetExamDate = false,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      targetTopikLevel: targetTopikLevel ?? this.targetTopikLevel,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      avatarConfig: avatarConfig ?? this.avatarConfig,
      stats: stats ?? this.stats,
      targetExamDate:
          clearTargetExamDate ? null : (targetExamDate ?? this.targetExamDate),
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawExamDate = json['target_exam_date']?.toString();
    final parsedExamDate =
        rawExamDate == null ? null : DateTime.tryParse(rawExamDate);
    return UserProfile(
      userId: json['user_id'] as String,
      username: json['username'] as String? ?? '',
      displayName: json['display_name'] as String,
      targetTopikLevel: json['target_topik_level'] as int,
      preferredLanguage:
          PreferredLanguage.fromCode(json['preferred_language'] as String),
      avatarConfig:
          AvatarConfig.fromJson(json['avatar_config'] as Map<String, dynamic>),
      stats: ProfileStats.fromJson(json['stats'] as Map<String, dynamic>),
      targetExamDate: parsedExamDate == null
          ? null
          : DateTime(
              parsedExamDate.year,
              parsedExamDate.month,
              parsedExamDate.day,
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'username': username,
      'display_name': displayName,
      'target_topik_level': targetTopikLevel,
      'preferred_language': preferredLanguage.code,
      'avatar_config': avatarConfig.toJson(),
      'stats': stats.toJson(),
      if (targetExamDate != null)
        'target_exam_date': targetExamDate!.toIso8601String(),
    };
  }
}
