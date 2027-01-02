import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/social/friend_profile_models.dart';
import 'package:ieum_app/features/social/social_socket_client.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SocialFriend {
  const SocialFriend({
    required this.username,
    required this.displayName,
    required this.level,
    required this.streakDays,
    this.status = 'accepted',
    this.direction = 'friend',
  });

  final String username;
  final String displayName;
  final int level;
  final int streakDays;
  final String status;
  final String direction;

  bool get isAccepted => status == 'accepted';
  bool get isIncomingRequest => status == 'pending' && direction == 'incoming';
  bool get isOutgoingRequest => status == 'pending' && direction != 'incoming';

  SocialFriend copyWith({String? status, String? direction}) {
    return SocialFriend(
      username: username,
      displayName: displayName,
      level: level,
      streakDays: streakDays,
      status: status ?? this.status,
      direction: direction ?? this.direction,
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'display_name': displayName,
        'level': level,
        'streak_days': streakDays,
        'status': status,
        'direction': direction,
      };

  factory SocialFriend.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'accepted';
    final rawDirection = json['direction'] as String?;
    return SocialFriend(
      username: json['username'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      level: json['level'] as int? ?? 1,
      streakDays: json['streak_days'] as int? ?? 0,
      status: status,
      direction: rawDirection ?? (status == 'accepted' ? 'friend' : 'outgoing'),
    );
  }
}

class SocialFeedPost {
  const SocialFeedPost({
    required this.id,
    required this.username,
    required this.displayName,
    required this.body,
    required this.cheers,
    this.postType = 'note',
    this.cheeredByMe = false,
  });

  final String id;
  final String username;
  final String displayName;
  final String body;
  final int cheers;
  final String postType;
  final bool cheeredByMe;

  SocialFeedPost copyWith({int? cheers, bool? cheeredByMe, String? postType}) {
    return SocialFeedPost(
      id: id,
      username: username,
      displayName: displayName,
      body: body,
      cheers: cheers ?? this.cheers,
      postType: postType ?? this.postType,
      cheeredByMe: cheeredByMe ?? this.cheeredByMe,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'display_name': displayName,
        'body': body,
        'cheers': cheers,
        'post_type': postType,
        'cheered_by_me': cheeredByMe,
      };

  factory SocialFeedPost.fromJson(Map<String, dynamic> json) => SocialFeedPost(
        id: json['id'] as String? ?? '',
        username: json['username'] as String? ?? '',
        displayName: json['display_name'] as String? ?? '',
        body: json['body'] as String? ?? '',
        cheers: json['cheers'] as int? ?? 0,
        postType: json['post_type'] as String? ?? 'note',
        cheeredByMe: json['cheered_by_me'] as bool? ?? false,
      );
}

class SocialState {
  const SocialState({
    required this.friends,
    required this.posts,
    this.errorMessage,
    this.isBusy = false,
    this.isLiveConnected = false,
  });

  final List<SocialFriend> friends;
  final List<SocialFeedPost> posts;
  final String? errorMessage;
  final bool isBusy;
  final bool isLiveConnected;

  List<SocialFriend> get acceptedFriends =>
      friends.where((f) => f.isAccepted).toList(growable: false);
  List<SocialFriend> get incomingRequests =>
      friends.where((f) => f.isIncomingRequest).toList(growable: false);
  List<SocialFriend> get outgoingRequests =>
      friends.where((f) => f.isOutgoingRequest).toList(growable: false);

  SocialState copyWith({
    List<SocialFriend>? friends,
    List<SocialFeedPost>? posts,
    String? errorMessage,
    bool clearError = false,
    bool? isBusy,
    bool? isLiveConnected,
  }) {
    return SocialState(
      friends: friends ?? this.friends,
      posts: posts ?? this.posts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isBusy: isBusy ?? this.isBusy,
      isLiveConnected: isLiveConnected ?? this.isLiveConnected,
    );
  }
}

class SocialController extends Notifier<SocialState> {
  static const String _friendsKey = 'ieum.social.friends';
  static const String _feedsKey = 'ieum.social.feeds';
  static const int maxCachedFriends = 50;
  static const int maxCachedFeedPosts = 30;

  bool _disposed = false;
  bool _realtimeActive = false;
  late SocialSocketClient _socketClient;
  StreamSubscription<Map<String, dynamic>>? _wsSub;
  Timer? _reconnectTimer;
  final FriendProfileMemoryCache _profileCache = FriendProfileMemoryCache();
  String _cachedAccountId = '';

  @override
  SocialState build() {
    _disposed = false;
    final currentUserId = ref.watch(authProvider.select((a) => a.userId));
    if (_cachedAccountId != currentUserId) {
      _cachedAccountId = currentUserId;
      _profileCache.clear();
    }
    _socketClient = ref.read(socialSocketClientProvider);
    ref.onDispose(() {
      _disposed = true;
      _realtimeActive = false;
      _profileCache.clear();
      _reconnectTimer?.cancel();
      unawaited(_wsSub?.cancel());
      unawaited(_socketClient.disconnect());
    });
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

  Future<void> connectRealtime({bool allowAuthRetry = true}) async {
    final auth = ref.read(authProvider);
    if (_disposed || auth.isOfflineMode || auth.accessToken.isEmpty) {
      return;
    }
    _realtimeActive = true;
    _reconnectTimer?.cancel();
    await _wsSub?.cancel();
    final tokenUsed = auth.accessToken;
    final baseUrl = ref.read(ieumApiClientProvider).apiBaseUrl;
    _wsSub =
        _socketClient.connect(baseUrl: baseUrl, accessToken: tokenUsed).listen(
              _handleRealtimeEvent,
              onError: (Object error) =>
                  _handleRealtimeError(error, tokenUsed, allowAuthRetry),
              onDone: _scheduleReconnect,
            );
  }

  Future<void> _handleRealtimeError(
    Object error,
    String tokenUsed,
    bool allowAuthRetry,
  ) async {
    if (_disposed) {
      return;
    }
    if (allowAuthRetry && _isUnauthorizedSocketError(error)) {
      final outcome =
          await ref.read(authTokenRefresherProvider).refreshFor(tokenUsed);
      if (_disposed) {
        return;
      }
      if (outcome.succeeded && _realtimeActive) {
        unawaited(connectRealtime(allowAuthRetry: false));
        return;
      }
      if (outcome.status == TokenRefreshStatus.unauthorized) {
        unawaited(disconnectRealtime());
        return;
      }
    }
    _scheduleReconnect();
  }

  bool _isUnauthorizedSocketError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('401') || text.contains('unauthorized');
  }

  Future<void> disconnectRealtime() async {
    _realtimeActive = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _wsSub?.cancel();
    _wsSub = null;
    await _socketClient.disconnect();
    if (!_disposed && state.isLiveConnected) {
      state = state.copyWith(isLiveConnected: false);
    }
  }

  void _scheduleReconnect() {
    if (_disposed) {
      return;
    }
    if (state.isLiveConnected) {
      state = state.copyWith(isLiveConnected: false);
    }
    if (!_realtimeActive) {
      return;
    }
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (_realtimeActive && !_disposed) {
        unawaited(connectRealtime());
      }
    });
  }

  void _handleRealtimeEvent(Map<String, dynamic> event) {
    if (_disposed) {
      return;
    }
    final type = event['type'] as String? ?? '';
    switch (type) {
      case 'connected':
        state = state.copyWith(isLiveConnected: true);
      case 'feed_created':
        final rawPost = event['post'];
        if (rawPost is Map) {
          final post =
              SocialFeedPost.fromJson(Map<String, dynamic>.from(rawPost));
          if (post.id.isNotEmpty && !state.posts.any((p) => p.id == post.id)) {
            state = state.copyWith(posts: [post, ...state.posts]);
            unawaited(_saveLocal());
          }
        }
      case 'friend_added':
        final rawFriend = event['friend'];
        if (rawFriend is Map) {
          final friend =
              SocialFriend.fromJson(Map<String, dynamic>.from(rawFriend));
          final exists = state.friends.any(
            (f) => f.username.toLowerCase() == friend.username.toLowerCase(),
          );
          if (friend.username.isNotEmpty && !exists) {
            state = state.copyWith(friends: [friend, ...state.friends]);
            unawaited(_saveLocal());
          }
        }
      case 'friend_sync':
        unawaited(syncFromBackend());
    }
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
                status: f.status,
                direction: f.direction,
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
                postType: p.postType,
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
        final incoming = SocialFriend(
          username: dto.username,
          displayName: dto.displayName,
          level: dto.level,
          streakDays: dto.streakDays,
          status: dto.status,
          direction: dto.direction,
        );
        final exists = state.friends.any(
          (f) => f.username.toLowerCase() == incoming.username.toLowerCase(),
        );
        final updated = exists ? state.friends : [incoming, ...state.friends];
        state = state.copyWith(friends: updated, isBusy: false);
        unawaited(_saveLocal());
        unawaited(syncFromBackend());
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
        status: 'pending',
        direction: 'outgoing',
      ),
      ...state.friends,
    ];
    state = state.copyWith(friends: updated, isBusy: false, clearError: true);
    unawaited(_saveLocal());
    return true;
  }

  Future<bool> respondFriendRequest({
    required String username,
    required bool accept,
  }) async {
    final normalized = username.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    final auth = ref.read(authProvider);
    if (!auth.isOfflineMode && auth.accessToken.isNotEmpty) {
      try {
        final dto = await ref.read(ieumApiClientProvider).respondFriendRequest(
              accessToken: auth.accessToken,
              username: normalized,
              accept: accept,
            );
        final next = accept
            ? state.friends
                .map(
                  (f) => f.username.toLowerCase() == normalized
                      ? f.copyWith(status: dto.status, direction: dto.direction)
                      : f,
                )
                .toList()
            : state.friends
                .where((f) => f.username.toLowerCase() != normalized)
                .toList();
        state = state.copyWith(friends: next, isBusy: false);
        unawaited(_saveLocal());
        unawaited(syncFromBackend());
        return true;
      } catch (err) {
        state = state.copyWith(isBusy: false, errorMessage: err.toString());
        return false;
      }
    }

    final next = accept
        ? state.friends
            .map(
              (f) => f.username.toLowerCase() == normalized
                  ? f.copyWith(status: 'accepted', direction: 'friend')
                  : f,
            )
            .toList()
        : state.friends
            .where((f) => f.username.toLowerCase() != normalized)
            .toList();
    state = state.copyWith(friends: next, isBusy: false, clearError: true);
    unawaited(_saveLocal());
    return true;
  }

  Future<bool> publishFeed(String rawBody, {String postType = 'note'}) async {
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
              postType: postType,
              body: trimmed,
            );
        final post = SocialFeedPost(
          id: dto.id,
          username: dto.username,
          displayName: dto.displayName,
          body: dto.body,
          cheers: 0,
          postType: dto.postType,
        );
        final exists = state.posts.any((p) => p.id == post.id);
        state = state.copyWith(
          posts: exists ? state.posts : [post, ...state.posts],
          clearError: true,
        );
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
      postType: postType,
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
        state = state.copyWith(
          friends: friends.take(maxCachedFriends).toList(growable: false),
          posts: posts.take(maxCachedFeedPosts).toList(growable: false),
        );
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  Future<FriendProfileDetail> loadFriendProfile(
    String rawUsername, {
    bool forceRefresh = false,
  }) async {
    final normalized =
        rawUsername.trim().replaceFirst(RegExp(r'^@+'), '').toLowerCase();
    if (!forceRefresh) {
      final fresh = _profileCache.getFresh(normalized);
      if (fresh != null) {
        return fresh;
      }
    }
    final staleEntry = _profileCache.getEntry(normalized);
    final auth = ref.read(authProvider);
    try {
      final result = await ref.read(ieumApiClientProvider).getFriendProfile(
            accessToken: auth.accessToken,
            username: normalized,
            ifNoneMatch: staleEntry?.detail.etag,
          );
      if (result.notModified && staleEntry != null) {
        _profileCache.touch(normalized);
        return staleEntry.detail;
      }
      final detail = result.detail;
      if (detail == null) {
        throw const ApiException(502, 'Empty friend profile response');
      }
      _profileCache.put(normalized, detail);
      return detail;
    } on ApiException catch (e) {
      if (e.statusCode == 403) {
        _profileCache.remove(normalized);
        unawaited(syncFromBackend());
      }
      rethrow;
    }
  }

  void clearFriendProfileCache() {
    _profileCache.clear();
  }

  Future<void> _saveLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final boundedFriends = state.friends.take(maxCachedFriends).toList();
      final boundedPosts = state.posts.take(maxCachedFeedPosts).toList();
      await prefs.setString(
        _friendsKey,
        jsonEncode(boundedFriends.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _feedsKey,
        jsonEncode(boundedPosts.map((e) => e.toJson()).toList()),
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
