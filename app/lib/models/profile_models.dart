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

class AvatarConfig {
  const AvatarConfig({
    required this.base,
    required this.preset,
    required this.palette,
  });

  final String base;
  final String preset;
  final Map<String, String> palette;

  static const List<String> allowedPresets = [
    'preset_01',
    'preset_02',
    'preset_03'
  ];

  String assetId() {
    if (preset == 'default') {
      return 'characters.avatar_base_default';
    }
    return 'characters.avatar_$preset';
  }

  AvatarConfig copyWith({String? preset, Map<String, String>? palette}) {
    return AvatarConfig(
      base: base,
      preset: preset ?? this.preset,
      palette: palette ?? this.palette,
    );
  }

  factory AvatarConfig.fromJson(Map<String, dynamic> json) {
    final rawPalette = (json['palette'] as Map<String, dynamic>? ?? {});
    return AvatarConfig(
      base: json['base'] as String? ?? 'default',
      preset: json['preset'] as String? ?? 'preset_01',
      palette: rawPalette.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base': base,
      'preset': preset,
      'palette': palette,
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

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      level: json['level'] as int? ?? 1,
      exp: json['exp'] as int? ?? 0,
      streakDays: json['streak_days'] as int? ?? 0,
      longestStreakDays: json['longest_streak_days'] as int? ?? 0,
    );
  }
}

class UserProfile {
  const UserProfile({
    required this.userId,
    required this.displayName,
    required this.targetTopikLevel,
    required this.preferredLanguage,
    required this.avatarConfig,
    required this.stats,
  });

  final String userId;
  final String displayName;
  final int targetTopikLevel;
  final PreferredLanguage preferredLanguage;
  final AvatarConfig avatarConfig;
  final ProfileStats stats;

  UserProfile copyWith({
    String? displayName,
    int? targetTopikLevel,
    PreferredLanguage? preferredLanguage,
    AvatarConfig? avatarConfig,
  }) {
    return UserProfile(
      userId: userId,
      displayName: displayName ?? this.displayName,
      targetTopikLevel: targetTopikLevel ?? this.targetTopikLevel,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      avatarConfig: avatarConfig ?? this.avatarConfig,
      stats: stats,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['user_id'] as String,
      displayName: json['display_name'] as String,
      targetTopikLevel: json['target_topik_level'] as int,
      preferredLanguage:
          PreferredLanguage.fromCode(json['preferred_language'] as String),
      avatarConfig:
          AvatarConfig.fromJson(json['avatar_config'] as Map<String, dynamic>),
      stats: ProfileStats.fromJson(json['stats'] as Map<String, dynamic>),
    );
  }
}
