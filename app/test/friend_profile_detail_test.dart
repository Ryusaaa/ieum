import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/social/friend_profile_models.dart';
import 'package:ieum_app/features/social/friend_profile_screen.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/features/social/social_feeds_screen.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OnlineAuthController extends AuthController {
  @override
  AuthSessionState build() => const AuthSessionState(
        isSignedIn: true,
        isOfflineMode: false,
        userId: 'user-viewer',
        email: 'viewer@ieum.test',
        accessToken: 'token-viewer',
        refreshToken: 'refresh-viewer',
        isLoading: false,
      );
}

class _OfflineAuthController extends AuthController {
  @override
  AuthSessionState build() => const AuthSessionState(
        isSignedIn: true,
        isOfflineMode: true,
        userId: '',
        email: '',
        accessToken: '',
        refreshToken: '',
        isLoading: false,
      );
}

class _FakeFriendApiClient extends HttpIeumApiClient {
  _FakeFriendApiClient({
    this.throwForbidden = false,
  }) : super(baseUrl: 'https://api.example.test');

  final bool throwForbidden;
  int profileFetches = 0;

  @override
  Future<List<FriendDto>> listFriends(String accessToken) async => const [
        FriendDto(
          userId: 'u-minji',
          username: 'minji_kr',
          displayName: 'Minji Kim',
          level: 4,
          streakDays: 9,
          status: 'accepted',
          direction: 'friend',
        ),
        FriendDto(
          userId: 'u-pending',
          username: 'pending_friend',
          displayName: 'Pending Friend',
          level: 2,
          streakDays: 1,
          status: 'pending',
          direction: 'outgoing',
        ),
      ];

  @override
  Future<List<FeedPostDto>> listFeeds(String accessToken) async => const [];

  @override
  Future<FriendProfileFetchResult> getFriendProfile({
    required String accessToken,
    required String username,
    String? ifNoneMatch,
  }) async {
    profileFetches++;
    if (throwForbidden) {
      throw const ApiException(403, 'forbidden: accepted friendship required');
    }
    return FriendProfileFetchResult(
      etag: '"friend-etag-1"',
      detail: FriendProfileDetail(
        username: 'minji_kr',
        displayName: 'Minji Kim',
        targetTopikLevel: 3,
        avatarConfig: const AvatarConfig(
          base: 'default',
          preset: 'preset_01',
          palette: {},
        ),
        friendsSince: DateTime.utc(2027, 1, 1),
        etag: '"friend-etag-1"',
        stats: const FriendProfileStats(
          level: 4,
          exp: 1250,
          streakDays: 9,
          longestStreakDays: 14,
          totalCards: 120,
          masteredCards: 84,
          topikAttempts: 5,
          avgTopikScore: 78,
          readinessPercent: 74,
        ),
      ),
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('FriendProfileMemoryCache enforces max 10 LRU entries and 60s TTL', () {
    final cache = FriendProfileMemoryCache();
    final baseTime = DateTime.utc(2027, 1, 2, 10, 0, 0);

    for (var i = 0; i < 12; i++) {
      cache.put(
        'user_$i',
        FriendProfileDetail(
          username: 'user_$i',
          displayName: 'User $i',
          targetTopikLevel: 2,
          avatarConfig: const AvatarConfig(
            base: 'default',
            preset: 'preset_01',
            palette: {},
          ),
          friendsSince: baseTime,
          etag: '"e-$i"',
          stats: const FriendProfileStats(
            level: 1,
            exp: 10,
            streakDays: 1,
            longestStreakDays: 2,
            totalCards: 5,
            masteredCards: 2,
            topikAttempts: 1,
            avgTopikScore: 80,
            readinessPercent: 60,
          ),
        ),
        now: baseTime,
      );
    }

    expect(cache.length, friendProfileMemoryCacheMaxEntries);
    expect(cache.getFresh('user_0', now: baseTime), isNull);
    expect(cache.getFresh('user_11', now: baseTime), isNotNull);
    expect(
      cache.getFresh(
        'user_11',
        now: baseTime.add(const Duration(seconds: 61)),
      ),
      isNull,
    );
    expect(cache.getEntry('user_11')?.detail.etag, '"e-11"');
  });

  test(
      'HttpIeumApiClient.getFriendProfile handles If-None-Match 304 and 403 error',
      () async {
    String? seenIfNoneMatch;
    final mockHttp = MockClient((req) async {
      seenIfNoneMatch = req.headers['If-None-Match'];
      if (req.url.path.endsWith('/unknown_u')) {
        return http.Response(
          jsonEncode({'error': 'forbidden: accepted friendship required'}),
          403,
        );
      }
      if (seenIfNoneMatch == '"etag-minji"') {
        return http.Response('', 304, headers: {'etag': '"etag-minji"'});
      }
      return http.Response(
        jsonEncode({
          'username': 'minji_kr',
          'display_name': 'Minji Kim',
          'target_topik_level': 3,
          'avatar_config': {'base': 'default', 'preset': 'preset_01'},
          'friends_since': '2027-01-01T12:00:00Z',
          'email': 'should_be_ignored@secret.test',
          'stats': {
            'level': 4,
            'exp': 1250,
            'streak_days': 9,
            'longest_streak_days': 14,
            'total_cards': 120,
            'mastered_cards': 84,
            'topik_attempts': 5,
            'avg_topik_score': 78,
            'readiness_percent': 74,
          },
        }),
        200,
        headers: {'etag': '"etag-minji"'},
      );
    });

    final client = HttpIeumApiClient(
      baseUrl: 'https://api.example.test',
      httpClient: mockHttp,
    );

    final first = await client.getFriendProfile(
      accessToken: 'tok',
      username: '@Minji_KR',
    );
    expect(first.notModified, isFalse);
    expect(first.detail?.username, 'minji_kr');
    expect(first.detail?.stats.exp, 1250);

    final second = await client.getFriendProfile(
      accessToken: 'tok',
      username: 'minji_kr',
      ifNoneMatch: first.etag,
    );
    expect(second.notModified, isTrue);
    expect(seenIfNoneMatch, '"etag-minji"');

    expect(
      () => client.getFriendProfile(accessToken: 'tok', username: 'unknown_u'),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
  });

  test(
      'SocialController bounds SharedPreferences cache and never persists friend detail',
      () async {
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(_OnlineAuthController.new),
        ieumApiClientProvider.overrideWithValue(_FakeFriendApiClient()),
      ],
    );
    addTearDown(container.dispose);

    final ctrl = container.read(socialProvider.notifier);
    for (var i = 0; i < 40; i++) {
      await ctrl.publishFeed('Post $i');
    }
    final detail = await ctrl.loadFriendProfile('minji_kr');
    expect(detail.stats.exp, 1250);

    final prefs = await SharedPreferences.getInstance();
    final postsRaw = prefs.getString('ieum.social.feeds') ?? '[]';
    final decodedPosts = jsonDecode(postsRaw) as List<dynamic>;
    expect(decodedPosts.length,
        lessThanOrEqualTo(SocialController.maxCachedFeedPosts));

    for (final key in prefs.getKeys()) {
      final value = prefs.getString(key) ?? '';
      expect(value, isNot(contains('readiness_percent')));
      expect(value, isNot(contains('longest_streak_days')));
    }
  });

  testWidgets(
      'SocialFeedsScreen opens FriendProfileScreen for accepted friend only',
      (WidgetTester tester) async {
    final api = _FakeFriendApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_OnlineAuthController.new),
          ieumApiClientProvider.overrideWithValue(api),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const SocialFeedsScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const ValueKey('social_tab_friends')));
    await tester.pump(const Duration(milliseconds: 200));

    expect(api.profileFetches, 0);

    await tester.tap(find.text('Pending Friend'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Profil Teman'), findsNothing);
    expect(api.profileFetches, 0);

    await tester.tap(find.text('Minji Kim'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Profil Teman'), findsOneWidget);
    expect(find.text('@minji_kr'), findsOneWidget);
    expect(find.text('Target TOPIK 3'), findsOneWidget);
    expect(find.text('1250'), findsOneWidget);
    expect(find.text('74%'), findsOneWidget);
    expect(find.textContaining('@'), findsOneWidget);
  });

  testWidgets(
      'FriendProfileScreen handles 403, offline without fake data, and 360px scale 1.5x',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_OnlineAuthController.new),
          ieumApiClientProvider
              .overrideWithValue(_FakeFriendApiClient(throwForbidden: true)),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const FriendProfileScreen(username: 'stranger_u'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.text(
          'Detail profil hanya dapat dilihat setelah pertemanan diterima.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authProvider.overrideWith(_OfflineAuthController.new),
        ],
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const FriendProfileScreen(
              username: 'minji_kr',
              summary: SocialFriend(
                username: 'minji_kr',
                displayName: 'Minji Kim',
                level: 4,
                streakDays: 9,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    expect(find.text('@minji_kr'), findsOneWidget);
    expect(find.textContaining('Mode offline aktif'), findsOneWidget);
    expect(find.text('1250'), findsNothing);
  });
}
