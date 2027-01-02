import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/social/friend_profile_models.dart';
import 'package:ieum_app/models/profile_models.dart';

class AuthTokensDto {
  const AuthTokensDto({
    required this.accessToken,
    required this.refreshToken,
  });

  final String accessToken;
  final String refreshToken;

  factory AuthTokensDto.fromJson(Map<String, dynamic> json) {
    return AuthTokensDto(
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? '',
    );
  }
}

class AuthResultDto {
  const AuthResultDto({
    required this.tokens,
    required this.profile,
  });

  final AuthTokensDto tokens;
  final UserProfile profile;
}

class TutorSandboxDto {
  const TutorSandboxDto({
    required this.targetLevel,
    required this.focusSkill,
    required this.teachingStyle,
    required this.correctionLevel,
    required this.customPrompt,
    required this.useSandboxMock,
  });

  final int targetLevel;
  final String focusSkill;
  final String teachingStyle;
  final String correctionLevel;
  final String customPrompt;
  final bool useSandboxMock;

  Map<String, dynamic> toJson() {
    return {
      'target_level': targetLevel,
      'focus_skill': focusSkill,
      'teaching_style': teachingStyle,
      'correction_level': correctionLevel,
      'custom_prompt': customPrompt,
      'use_sandbox_mock': useSandboxMock,
    };
  }

  factory TutorSandboxDto.fromJson(Map<String, dynamic> json) {
    return TutorSandboxDto(
      targetLevel: json['target_level'] as int? ?? 1,
      focusSkill: json['focus_skill'] as String? ?? 'general',
      teachingStyle: json['teaching_style'] as String? ?? 'gentle',
      correctionLevel: json['correction_level'] as String? ?? 'detailed',
      customPrompt: json['custom_prompt'] as String? ?? '',
      useSandboxMock: json['use_sandbox_mock'] as bool? ?? false,
    );
  }
}

class FriendDto {
  const FriendDto({
    required this.userId,
    required this.username,
    required this.displayName,
    required this.level,
    required this.streakDays,
    required this.status,
    this.direction = 'friend',
  });

  final String userId;
  final String username;
  final String displayName;
  final int level;
  final int streakDays;
  final String status;
  final String direction;

  factory FriendDto.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'accepted';
    final rawDirection = json['direction'] as String?;
    return FriendDto(
      userId: json['user_id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      level: json['level'] as int? ?? 1,
      streakDays: json['streak_days'] as int? ?? 0,
      status: status,
      direction: rawDirection ?? (status == 'accepted' ? 'friend' : 'outgoing'),
    );
  }
}

class FeedPostDto {
  const FeedPostDto({
    required this.id,
    required this.authorId,
    required this.username,
    required this.displayName,
    required this.postType,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String username;
  final String displayName;
  final String postType;
  final String body;
  final DateTime createdAt;

  factory FeedPostDto.fromJson(Map<String, dynamic> json) {
    return FeedPostDto(
      id: json['id'] as String? ?? '',
      authorId: json['author_id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      postType: json['post_type'] as String? ?? 'note',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

abstract interface class IeumApiClient {
  String get apiBaseUrl;

  Future<AuthResultDto> login({
    required String email,
    required String password,
  });

  Future<AuthResultDto> register({
    required String email,
    required String password,
    required String displayName,
    required int targetTopikLevel,
    required String preferredLanguage,
  });

  Future<AuthTokensDto> refreshTokens(String refreshToken);

  Future<void> logout(String refreshToken);

  Future<UserProfile> getProfile(String accessToken);

  Future<UserProfile> updateProfile({
    required String accessToken,
    required UserProfile profile,
  });

  Future<TutorSandboxDto> saveTutorSandbox({
    required String accessToken,
    required TutorSandboxDto config,
  });

  Stream<String> streamTutor({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String? mode,
  });

  Future<List<FriendDto>> listFriends(String accessToken);

  Future<FriendProfileFetchResult> getFriendProfile({
    required String accessToken,
    required String username,
    String? ifNoneMatch,
  });

  Future<FriendDto> addFriend({
    required String accessToken,
    required String username,
  });

  Future<FriendDto> respondFriendRequest({
    required String accessToken,
    required String username,
    required bool accept,
  });

  Future<List<FeedPostDto>> listFeeds(String accessToken);

  Future<FeedPostDto> createFeedPost({
    required String accessToken,
    required String postType,
    required String body,
  });
}

class HttpIeumApiClient implements IeumApiClient {
  HttpIeumApiClient({
    String? baseUrl,
    http.Client? httpClient,
    SingleFlightTokenRefresher? tokenRefresher,
  })  : baseUrl = baseUrl ??
            const String.fromEnvironment(
              'IEUM_API_URL',
              defaultValue: 'https://ieum-backend-production.up.railway.app',
            ),
        _client = httpClient ?? http.Client(),
        _authRetry = AuthRetryInterceptor(tokenRefresher);

  final String baseUrl;
  final http.Client _client;
  final AuthRetryInterceptor _authRetry;

  @override
  String get apiBaseUrl => baseUrl;

  @override
  Future<AuthResultDto> login({
    required String email,
    required String password,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/v1/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 8));
    return _decodeAuthResponse(res);
  }

  @override
  Future<AuthResultDto> register({
    required String email,
    required String password,
    required String displayName,
    required int targetTopikLevel,
    required String preferredLanguage,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/v1/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': email,
            'password': password,
            'display_name': displayName,
            'target_topik_level': targetTopikLevel,
            'preferred_language': preferredLanguage,
          }),
        )
        .timeout(const Duration(seconds: 8));
    return _decodeAuthResponse(res);
  }

  @override
  Future<AuthTokensDto> refreshTokens(String refreshToken) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/v1/auth/refresh'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refresh_token': refreshToken}),
        )
        .timeout(const Duration(seconds: 8));
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Session refresh failed',
      );
    }
    return AuthTokensDto.fromJson(body);
  }

  @override
  Future<void> logout(String refreshToken) async {
    if (refreshToken.isEmpty) {
      return;
    }
    await _client
        .post(
          Uri.parse('$baseUrl/v1/auth/logout'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refresh_token': refreshToken}),
        )
        .timeout(const Duration(seconds: 5));
  }

  @override
  Future<UserProfile> getProfile(String accessToken) async {
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client.get(
        Uri.parse('$baseUrl/v1/profile'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8)),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Failed to load profile',
      );
    }
    return UserProfile.fromJson(body);
  }

  @override
  Future<UserProfile> updateProfile({
    required String accessToken,
    required UserProfile profile,
  }) async {
    final payload = jsonEncode({
      'display_name': profile.displayName,
      'target_topik_level': profile.targetTopikLevel,
      'preferred_language': profile.preferredLanguage.code,
      'avatar_config': {
        'base': profile.avatarConfig.base,
        'preset': profile.avatarConfig.preset,
        'palette': profile.avatarConfig.palette,
      },
    });
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .patch(
            Uri.parse('$baseUrl/v1/profile'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: payload,
          )
          .timeout(const Duration(seconds: 8)),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Profile update failed',
      );
    }
    return UserProfile.fromJson(body);
  }

  @override
  Future<TutorSandboxDto> saveTutorSandbox({
    required String accessToken,
    required TutorSandboxDto config,
  }) async {
    final payload = jsonEncode(config.toJson());
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .put(
            Uri.parse('$baseUrl/v1/tutor/sandbox'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: payload,
          )
          .timeout(const Duration(seconds: 8)),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Failed to save tutor sandbox',
      );
    }
    return TutorSandboxDto.fromJson(body);
  }

  @override
  Stream<String> streamTutor({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String? mode,
  }) async* {
    final endpoint = (sandbox?.useSandboxMock ?? false)
        ? '$baseUrl/v1/tutor/sandbox/preview'
        : '$baseUrl/v1/tutor/stream';
    final payload = jsonEncode({
      'prompt': prompt,
      'language': languageCode,
      if (history.isNotEmpty) 'history': history,
      if (sandbox != null) 'sandbox': sandbox.toJson(),
      if (mode != null) 'mode': mode,
    });
    final response = await _authRetry.sendStreamWithRetry(
      accessToken: accessToken,
      execute: (token) {
        final request = http.Request('POST', Uri.parse(endpoint))
          ..headers['Content-Type'] = 'application/json'
          ..headers['Accept'] = 'text/event-stream'
          ..headers['Authorization'] = 'Bearer $token'
          ..body = payload;
        return _client.send(request).timeout(const Duration(seconds: 15));
      },
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, 'Tutor stream unavailable');
    }
    final lines =
        response.stream.transform(utf8.decoder).transform(const LineSplitter());
    await for (final line in lines) {
      if (!line.startsWith('data:')) {
        continue;
      }
      final raw = line.substring(5).trim();
      if (raw == '[DONE]' || raw.isEmpty) {
        if (raw == '[DONE]') {
          break;
        }
        continue;
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded.containsKey('error')) {
        throw ApiException(502, decoded['error'].toString());
      }
      final tok = decoded['token'] as String?;
      if (tok != null && tok.isNotEmpty) {
        yield tok;
      }
    }
  }

  @override
  Future<List<FriendDto>> listFriends(String accessToken) async {
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client.get(
        Uri.parse('$baseUrl/v1/social/friends'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8)),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Failed to load friends',
      );
    }
    final rawList = body['friends'] as List<dynamic>? ?? [];
    return rawList
        .map((e) => FriendDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<FriendProfileFetchResult> getFriendProfile({
    required String accessToken,
    required String username,
    String? ifNoneMatch,
  }) async {
    final encoded = Uri.encodeComponent(
      username.trim().replaceFirst(RegExp(r'^@+'), '').toLowerCase(),
    );
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client.get(
        Uri.parse('$baseUrl/v1/social/friends/$encoded'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept-Encoding': 'gzip',
          if (ifNoneMatch != null && ifNoneMatch.isNotEmpty)
            'If-None-Match': ifNoneMatch,
        },
      ).timeout(const Duration(seconds: 8)),
    );
    final resEtag = res.headers['etag'] ?? '';
    if (res.statusCode == 304) {
      return FriendProfileFetchResult(
        notModified: true,
        etag: resEtag.isNotEmpty ? resEtag : (ifNoneMatch ?? ''),
      );
    }
    final decoded = jsonDecode(utf8.decode(res.bodyBytes));
    final body = decoded is Map<String, dynamic>
        ? decoded
        : decoded is Map
            ? Map<String, dynamic>.from(decoded)
            : <String, dynamic>{};
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Failed to load friend profile',
      );
    }
    return FriendProfileFetchResult(
      detail: FriendProfileDetail.fromJson(body, etag: resEtag),
      etag: resEtag,
    );
  }

  @override
  Future<FriendDto> addFriend({
    required String accessToken,
    required String username,
  }) async {
    final payload = jsonEncode({'username': username});
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .post(
            Uri.parse('$baseUrl/v1/social/friends'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: payload,
          )
          .timeout(const Duration(seconds: 8)),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Failed to add friend',
      );
    }
    return FriendDto.fromJson(body);
  }

  @override
  Future<FriendDto> respondFriendRequest({
    required String accessToken,
    required String username,
    required bool accept,
  }) async {
    final payload = jsonEncode({
      'username': username,
      'action': accept ? 'accept' : 'decline',
    });
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .post(
            Uri.parse('$baseUrl/v1/social/friends/respond'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: payload,
          )
          .timeout(const Duration(seconds: 8)),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Failed to respond to friend request',
      );
    }
    return FriendDto.fromJson(body);
  }

  @override
  Future<List<FeedPostDto>> listFeeds(String accessToken) async {
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client.get(
        Uri.parse('$baseUrl/v1/social/feeds'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8)),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Failed to load feeds',
      );
    }
    final rawList = body['posts'] as List<dynamic>? ?? [];
    return rawList
        .map((e) => FeedPostDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<FeedPostDto> createFeedPost({
    required String accessToken,
    required String postType,
    required String body,
  }) async {
    final payload = jsonEncode({'post_type': postType, 'body': body});
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .post(
            Uri.parse('$baseUrl/v1/social/feeds'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: payload,
          )
          .timeout(const Duration(seconds: 8)),
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        decoded['error'] as String? ?? 'Failed to create post',
      );
    }
    return FeedPostDto.fromJson(decoded);
  }

  AuthResultDto _decodeAuthResponse(http.Response res) {
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Authentication failed',
      );
    }
    return AuthResultDto(
      tokens: AuthTokensDto.fromJson(body['tokens'] as Map<String, dynamic>),
      profile: UserProfile.fromJson(body['profile'] as Map<String, dynamic>),
    );
  }
}

final ieumApiClientProvider = Provider<IeumApiClient>(
  (ref) => HttpIeumApiClient(
    tokenRefresher: ref.read(authTokenRefresherProvider),
  ),
);
