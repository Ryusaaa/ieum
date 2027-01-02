import 'dart:collection';

import 'package:ieum_app/models/profile_models.dart';

const int friendProfileMemoryCacheMaxEntries = 10;
const Duration friendProfileMemoryCacheTtl = Duration(seconds: 60);

class FriendProfileStats {
  const FriendProfileStats({
    required this.level,
    required this.exp,
    required this.streakDays,
    required this.longestStreakDays,
    required this.totalCards,
    required this.masteredCards,
    required this.topikAttempts,
    required this.avgTopikScore,
    required this.readinessPercent,
  });

  final int level;
  final int exp;
  final int streakDays;
  final int longestStreakDays;
  final int totalCards;
  final int masteredCards;
  final int topikAttempts;
  final int avgTopikScore;
  final int readinessPercent;

  factory FriendProfileStats.fromJson(Map<String, dynamic> json) {
    return FriendProfileStats(
      level: (json['level'] as num?)?.toInt() ?? 1,
      exp: (json['exp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
      longestStreakDays: (json['longest_streak_days'] as num?)?.toInt() ?? 0,
      totalCards: (json['total_cards'] as num?)?.toInt() ?? 0,
      masteredCards: (json['mastered_cards'] as num?)?.toInt() ?? 0,
      topikAttempts: (json['topik_attempts'] as num?)?.toInt() ?? 0,
      avgTopikScore: (json['avg_topik_score'] as num?)?.toInt() ?? 0,
      readinessPercent: (json['readiness_percent'] as num?)?.toInt() ?? 0,
    );
  }
}

class FriendProfileDetail {
  const FriendProfileDetail({
    required this.username,
    required this.displayName,
    required this.targetTopikLevel,
    required this.avatarConfig,
    required this.friendsSince,
    required this.stats,
    this.etag = '',
  });

  final String username;
  final String displayName;
  final int targetTopikLevel;
  final AvatarConfig avatarConfig;
  final DateTime friendsSince;
  final FriendProfileStats stats;
  final String etag;

  factory FriendProfileDetail.fromJson(
    Map<String, dynamic> json, {
    String etag = '',
  }) {
    final rawAvatar = json['avatar_config'];
    final avatarMap = rawAvatar is Map<String, dynamic>
        ? rawAvatar
        : rawAvatar is Map
            ? Map<String, dynamic>.from(rawAvatar)
            : <String, dynamic>{};
    final rawStats = json['stats'];
    final statsMap = rawStats is Map<String, dynamic>
        ? rawStats
        : rawStats is Map
            ? Map<String, dynamic>.from(rawStats)
            : <String, dynamic>{};
    return FriendProfileDetail(
      username: (json['username'] as String? ?? '').trim(),
      displayName: (json['display_name'] as String? ?? '').trim(),
      targetTopikLevel:
          ((json['target_topik_level'] as num?)?.toInt() ?? 1).clamp(1, 6),
      avatarConfig: AvatarConfig.fromJson(avatarMap),
      friendsSince: DateTime.tryParse(json['friends_since'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      stats: FriendProfileStats.fromJson(statsMap),
      etag: etag,
    );
  }
}

class FriendProfileFetchResult {
  const FriendProfileFetchResult({
    this.detail,
    this.etag = '',
    this.notModified = false,
  });

  final FriendProfileDetail? detail;
  final String etag;
  final bool notModified;
}

class FriendProfileCacheEntry {
  const FriendProfileCacheEntry({
    required this.detail,
    required this.storedAt,
  });

  final FriendProfileDetail detail;
  final DateTime storedAt;
}

class FriendProfileMemoryCache {
  FriendProfileMemoryCache({
    this.maxEntries = friendProfileMemoryCacheMaxEntries,
    this.ttl = friendProfileMemoryCacheTtl,
  });

  final int maxEntries;
  final Duration ttl;
  final LinkedHashMap<String, FriendProfileCacheEntry> _entries =
      LinkedHashMap<String, FriendProfileCacheEntry>();

  int get length => _entries.length;

  FriendProfileDetail? getFresh(String username, {DateTime? now}) {
    final key = _normalizeKey(username);
    final entry = _entries[key];
    if (entry == null) {
      return null;
    }
    final current = now ?? DateTime.now().toUtc();
    if (current.difference(entry.storedAt) > ttl) {
      return null;
    }
    _entries.remove(key);
    _entries[key] = entry;
    return entry.detail;
  }

  FriendProfileCacheEntry? getEntry(String username) {
    return _entries[_normalizeKey(username)];
  }

  void put(String username, FriendProfileDetail detail, {DateTime? now}) {
    final key = _normalizeKey(username);
    if (key.isEmpty) {
      return;
    }
    _entries.remove(key);
    _entries[key] = FriendProfileCacheEntry(
      detail: detail,
      storedAt: now ?? DateTime.now().toUtc(),
    );
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  void touch(String username, {DateTime? now}) {
    final key = _normalizeKey(username);
    final existing = _entries.remove(key);
    if (existing == null) {
      return;
    }
    _entries[key] = FriendProfileCacheEntry(
      detail: existing.detail,
      storedAt: now ?? DateTime.now().toUtc(),
    );
  }

  void remove(String username) {
    _entries.remove(_normalizeKey(username));
  }

  void clear() {
    _entries.clear();
  }

  String _normalizeKey(String raw) =>
      raw.trim().replaceFirst(RegExp(r'^@+'), '').toLowerCase();
}
