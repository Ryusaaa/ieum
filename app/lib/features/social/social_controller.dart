import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SocialFriend {
  const SocialFriend({
    required this.username,
    required this.displayName,
    required this.level,
    required this.streakDays,
  });

  final String username;
  final String displayName;
  final int level;
  final int streakDays;

  Map<String, dynamic> toJson() => {
        'username': username,
        'display_name': displayName,
        'level': level,
        'streak_days': streakDays,
      };

  factory SocialFriend.fromJson(Map<String, dynamic> json) => SocialFriend(
        username: json['username'] as String? ?? '',
        displayName: json['display_name'] as String? ?? '',
        level: json['level'] as int? ?? 1,
        streakDays: json['streak_days'] as int? ?? 0,
      );
}

class SocialFeedPost {
  const SocialFeedPost({
    required this.id,
    required this.username,
    required this.displayName,
    required this.body,
    required this.cheers,
    this.cheeredByMe = false,
  });

  final String id;
  final String username;
  final String displayName;
  final String body;
  final int cheers;
  final bool cheeredByMe;

  SocialFeedPost copyWith({int? cheers, bool? cheeredByMe}) {
    return SocialFeedPost(
      id: id,
      username: username,
      displayName: displayName,
      body: body,
      cheers: cheers ?? this.cheers,
      cheeredByMe: cheeredByMe ?? this.cheeredByMe,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'display_name': displayName,
        'body': body,
        'cheers': cheers,
        'cheered_by_me': cheeredByMe,
      };

  factory SocialFeedPost.fromJson(Map<String, dynamic> json) => SocialFeedPost(
        id: json['id'] as String? ?? '',
        username: json['username'] as String? ?? '',
        displayName: json['display_name'] as String? ?? '',
        body: json['body'] as String? ?? '',
        cheers: json['cheers'] as int? ?? 0,
        cheeredByMe: json['cheered_by_me'] as bool? ?? false,
      );
}

class SocialState {
  const SocialState({
    required this.friends,
    required this.posts,
    this.errorMessage,
    this.isBusy = false,
  });

  final List<SocialFriend> friends;
  final List<SocialFeedPost> posts;
  final String? errorMessage;
  final bool isBusy;

  SocialState copyWith({
    List<SocialFriend>? friends,
    List<SocialFeedPost>? posts,
    String? errorMessage,
    bool clearError = false,
    bool? isBusy,
  }) {
    return SocialState(
      friends: friends ?? this.friends,
      posts: posts ?? this.posts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

class SocialController extends Notifier<SocialState> {
  static const String _friendsKey = 'ieum.social.friends';
  static const String _feedsKey = 'ieum.social.feeds';

  bool _disposed = false;

  @override
  SocialState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(Future<void>(_loadLocal));
    return const SocialState(
      friends: [
        SocialFriend(
          username: 'minji_kr',
          displayName: 'Minji Kim',
          level: 4,
          streakDays: 9,
        ),
        SocialFriend(
          username: 'hana_topik',
          displayName: 'Hana Park',
          level: 3,
          streakDays: 6,
        ),
      ],
      posts: [
        SocialFeedPost(
          id: 'seed-feed-1',
          username: 'minji_kr',
          displayName: 'Minji Kim',
          body: '오늘 한국어 단어 20개를 복습했어요! (Review 20 kosakata hari ini)',
          cheers: 3,
        ),
        SocialFeedPost(
          id: 'seed-feed-2',
          username: 'hana_topik',
          displayName: 'Hana Park',
          body: 'TOPIK I 듣기 연습 완료 — 목표까지 화이팅!',
          cheers: 2,
        ),
      ],
    );
  }

  Future<void> syncFromBackend() async {
    final auth = ref.read(authProvider);
    if (auth.isOfflineMode || auth.accessToken.isEmpty) {
      return;
    }
    try {
      final api = ref.read(ieumApiClientProvider);
      final remoteFriends = await api.listFriends(auth.accessToken);
      final remoteFeeds = await api.listFeeds(auth.accessToken);
      state = state.copyWith(
        friends: remoteFriends
            .map(
              (f) => SocialFriend(
                username: f.username,
                displayName: f.displayName,
                level: f.level,
                streakDays: f.streakDays,
              ),
            )
            .toList(),
        posts: remoteFeeds
            .map(
              (p) => SocialFeedPost(
                id: p.id,
                username: p.username,
                displayName: p.displayName,
                body: p.body,
                cheers: 0,
              ),
            )
            .toList(),
        clearError: true,
      );
    } catch (_) {}
  }

  Future<bool> addFriendByUsername(String rawUsername) async {
    final normalized =
        rawUsername.trim().replaceFirst(RegExp(r'^@+'), '').toLowerCase();
    if (normalized.isEmpty) {
      state = state.copyWith(errorMessage: 'Username wajib diisi');
      return false;
    }
    final myUsername =
        ref.read(profileProvider).effectiveUsername.toLowerCase();
    if (normalized == myUsername) {
      state =
          state.copyWith(errorMessage: 'Tidak bisa menambahkan diri sendiri');
      return false;
    }
    if (state.friends.any((f) => f.username.toLowerCase() == normalized)) {
      state = state.copyWith(clearError: true);
      return true;
    }

    state = state.copyWith(isBusy: true, clearError: true);
    final auth = ref.read(authProvider);
    if (!auth.isOfflineMode && auth.accessToken.isNotEmpty) {
      try {
        final dto = await ref.read(ieumApiClientProvider).addFriend(
              accessToken: auth.accessToken,
              username: normalized,
            );
        final updated = [
          SocialFriend(
            username: dto.username,
            displayName: dto.displayName,
            level: dto.level,
            streakDays: dto.streakDays,
          ),
          ...state.friends,
        ];
        state = state.copyWith(friends: updated, isBusy: false);
        unawaited(_saveLocal());
        return true;
      } catch (err) {
        state = state.copyWith(isBusy: false, errorMessage: err.toString());
        return false;
      }
    }

    final display = normalized
        .split('_')
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase() + s.substring(1))
        .join(' ');
    final updated = [
      SocialFriend(
        username: normalized,
        displayName: display.isEmpty ? normalized : display,
        level: 2,
        streakDays: 3,
      ),
      ...state.friends,
    ];
    state = state.copyWith(friends: updated, isBusy: false, clearError: true);
    unawaited(_saveLocal());
    return true;
  }

  Future<bool> publishFeed(String rawBody) async {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    final profile = ref.read(profileProvider);
    final auth = ref.read(authProvider);
    if (!auth.isOfflineMode && auth.accessToken.isNotEmpty) {
      try {
        final dto = await ref.read(ieumApiClientProvider).createFeedPost(
              accessToken: auth.accessToken,
              postType: 'note',
              body: trimmed,
            );
        final post = SocialFeedPost(
          id: dto.id,
          username: dto.username,
          displayName: dto.displayName,
          body: dto.body,
          cheers: 0,
        );
        state = state.copyWith(posts: [post, ...state.posts], clearError: true);
        unawaited(_saveLocal());
        return true;
      } catch (_) {}
    }
    final localPost = SocialFeedPost(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      username: profile.effectiveUsername,
      displayName: profile.displayName,
      body: trimmed,
      cheers: 0,
    );
    state =
        state.copyWith(posts: [localPost, ...state.posts], clearError: true);
    unawaited(_saveLocal());
    return true;
  }

  void toggleCheer(String postId) {
    final next = state.posts.map((post) {
      if (post.id != postId) {
        return post;
      }
      final cheered = !post.cheeredByMe;
      return post.copyWith(
        cheeredByMe: cheered,
        cheers: cheered ? post.cheers + 1 : (post.cheers - 1).clamp(0, 9999),
      );
    }).toList();
    state = state.copyWith(posts: next);
    unawaited(_saveLocal());
  }

  Future<void> _loadLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) {
        return;
      }
      final fRaw = prefs.getString(_friendsKey);
      final pRaw = prefs.getString(_feedsKey);
      if ((fRaw == null || fRaw.isEmpty) && (pRaw == null || pRaw.isEmpty)) {
        return;
      }
      final friends = fRaw == null || fRaw.isEmpty
          ? state.friends
          : (jsonDecode(fRaw) as List<dynamic>)
              .map((e) => SocialFriend.fromJson(e as Map<String, dynamic>))
              .toList();
      final posts = pRaw == null || pRaw.isEmpty
          ? state.posts
          : (jsonDecode(pRaw) as List<dynamic>)
              .map((e) => SocialFeedPost.fromJson(e as Map<String, dynamic>))
              .toList();
      if (!_disposed) {
        state = state.copyWith(friends: friends, posts: posts);
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  Future<void> _saveLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _friendsKey,
        jsonEncode(state.friends.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _feedsKey,
        jsonEncode(state.posts.map((e) => e.toJson()).toList()),
      );
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

final socialProvider =
    NotifierProvider<SocialController, SocialState>(SocialController.new);
