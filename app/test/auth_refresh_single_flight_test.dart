import 'dart:ui' show Locale;
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';
import 'package:ieum_app/features/content/content_repository.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/features/social/social_socket_client.dart';
import 'package:ieum_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _sampleProfileJson() {
  return {
    'user_id': 'user-1',
    'username': 'minji_kr',
    'display_name': 'Minji',
    'target_topik_level': 2,
    'preferred_language': 'id',
    'avatar_config': {
      'base': 'default',
      'preset': 'preset_01',
      'palette': {'background': '#26346E', 'accent': '#F7D46E'},
    },
    'stats': {
      'level': 3,
      'exp': 240,
      'streak_days': 5,
      'longest_streak_days': 7,
    },
  };
}

class _FakeAuthSocketClient implements SocialSocketClient {
  final List<String> connectedTokens = [];
  StreamController<Map<String, dynamic>>? _controller;
  bool failFirstWith401 = true;

  @override
  Stream<Map<String, dynamic>> connect({
    required String baseUrl,
    required String accessToken,
  }) {
    connectedTokens.add(accessToken);
    final controller = StreamController<Map<String, dynamic>>();
    _controller = controller;
    Future<void>.microtask(() {
      if (failFirstWith401 && connectedTokens.length == 1) {
        controller.addError(
          const HttpException('Connection closed with HTTP status 401'),
        );
        unawaited(controller.close());
        return;
      }
      controller.add({'type': 'connected'});
    });
    return controller.stream;
  }

  @override
  Future<void> disconnect() async {
    final controller = _controller;
    _controller = null;
    if (controller != null && !controller.isClosed) {
      await controller.close();
    }
  }
}

class _MidStreamHttpClient extends http.BaseClient {
  int sendCount = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    sendCount++;
    if (request.url.path == '/v1/tutor/stream') {
      final controller = StreamController<List<int>>();
      controller.add(utf8.encode('data: {"token":"안녕하세요"}\n\n'));
      controller
          .addError(const SocketException('Connection dropped mid-stream'));
      unawaited(controller.close());
      return http.StreamedResponse(controller.stream, 200);
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('{}')),
      200,
    );
  }
}

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({
      'ieum.auth.signed_in': true,
      'ieum.auth.offline_mode': false,
      'ieum.auth.email': 'minji@ieum.test',
      'ieum.auth.access_token': 'access-old',
      'ieum.auth.refresh_token': 'refresh-old',
      'ieum.auth.profile_json': jsonEncode(_sampleProfileJson()),
    });
  });

  test(
      '5 parallel 401 requests trigger exactly 1 refresh and all succeed with rotated token',
      () async {
    var refreshCount = 0;
    final authTokensSeen = <String>[];

    final mockClient = MockClient((request) async {
      if (request.url.path == '/v1/auth/refresh') {
        refreshCount++;
        await Future<void>.delayed(const Duration(milliseconds: 25));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['refresh_token'], 'refresh-old');
        return http.Response(
          jsonEncode({
            'access_token': 'access-new',
            'refresh_token': 'refresh-new',
          }),
          200,
        );
      }

      final auth = request.headers['Authorization'] ?? '';
      authTokensSeen.add(auth);
      if (auth != 'Bearer access-new') {
        return http.Response(jsonEncode({'error': 'expired'}), 401);
      }

      switch (request.url.path) {
        case '/v1/profile':
          return http.Response(jsonEncode(_sampleProfileJson()), 200);
        case '/v1/social/friends':
          return http.Response(jsonEncode({'friends': []}), 200);
        case '/v1/social/feeds':
          return http.Response(jsonEncode({'posts': []}), 200);
        case '/v1/content/books':
          return http.Response(
            jsonEncode({
              'books': [
                {
                  'id': 'b1',
                  'slug': 'vocab_1',
                  'title': 'Vocab 1',
                  'kind': 'kosakata',
                  'level': 'basic',
                  'visibility': 'public',
                  'version': 1,
                  'item_count': 1,
                  'payload_bytes': 128,
                  'updated_at': '2026-12-29T00:00:00Z',
                },
              ],
            }),
            200,
          );
        case '/v1/content/books/vocab_1/items':
          return http.Response(
            jsonEncode({
              'book_slug': 'vocab_1',
              'book_version': 1,
              'items': [],
              'next_after': 0,
              'has_more': false,
            }),
            200,
          );
        default:
          return http.Response(jsonEncode({'error': 'unexpected'}), 404);
      }
    });

    final container = ProviderContainer(
      overrides: [
        ieumApiClientProvider.overrideWith(
          (ref) => HttpIeumApiClient(
            baseUrl: 'https://example.test',
            httpClient: mockClient,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
        contentRemoteClientProvider.overrideWith(
          (ref) => HttpContentRemoteClient(
            baseUrl: 'https://example.test',
            httpClient: mockClient,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final authCtrl = container.read(authProvider.notifier);
    authCtrl.state = const AuthSessionState(
      isSignedIn: true,
      isOfflineMode: false,
      email: 'minji@ieum.test',
      accessToken: 'access-old',
      refreshToken: 'refresh-old',
      isLoading: false,
    );

    final api = container.read(ieumApiClientProvider);
    final content = container.read(contentRemoteClientProvider);

    final results = await Future.wait([
      api.getProfile('access-old'),
      api.listFriends('access-old'),
      api.listFeeds('access-old'),
      content.fetchBooks(accessToken: 'access-old'),
      content.fetchBookItems(accessToken: 'access-old', slug: 'vocab_1'),
    ]);

    expect(refreshCount, 1);
    expect(results.length, 5);
    expect(container.read(authProvider).accessToken, 'access-new');
    expect(container.read(authProvider).refreshToken, 'refresh-new');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ieum.auth.access_token'), 'access-new');
    expect(prefs.getString('ieum.auth.refresh_token'), 'refresh-new');

    await api.getProfile('access-old');
    expect(refreshCount, 1);
    expect(
      authTokensSeen.where((header) => header == 'Bearer access-new').length,
      6,
    );
  });

  test('refresh rejected with 401 signs out and clears persisted session',
      () async {
    var refreshCount = 0;
    var profileCallCount = 0;

    final mockClient = MockClient((request) async {
      if (request.url.path == '/v1/auth/refresh') {
        refreshCount++;
        return http.Response(jsonEncode({'error': 'revoked'}), 401);
      }
      if (request.url.path == '/v1/profile') {
        profileCallCount++;
        return http.Response(jsonEncode({'error': 'unauthorized'}), 401);
      }
      return http.Response('{}', 404);
    });

    final container = ProviderContainer(
      overrides: [
        ieumApiClientProvider.overrideWith(
          (ref) => HttpIeumApiClient(
            baseUrl: 'https://example.test',
            httpClient: mockClient,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.read(authProvider.notifier).state = const AuthSessionState(
      isSignedIn: true,
      isOfflineMode: false,
      email: 'minji@ieum.test',
      accessToken: 'access-old',
      refreshToken: 'refresh-old',
      isLoading: false,
    );

    await expectLater(
      container.read(ieumApiClientProvider).getProfile('access-old'),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );

    expect(refreshCount, 1);
    expect(profileCallCount, 1);
    expect(container.read(authProvider).isSignedIn, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('ieum.auth.signed_in'), isNull);
    expect(prefs.getString('ieum.auth.access_token'), isNull);
    expect(prefs.getString('ieum.auth.refresh_token'), isNull);
  });

  testWidgets('IeumApp redirects to login screen when 401 refresh is rejected',
      (tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path == '/v1/auth/refresh') {
        return http.Response(jsonEncode({'error': 'revoked'}), 401);
      }
      return http.Response(jsonEncode(_sampleProfileJson()), 200);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ieumApiClientProvider.overrideWith(
            (ref) => HttpIeumApiClient(
              baseUrl: 'https://example.test',
              httpClient: mockClient,
              tokenRefresher: ref.read(authTokenRefresherProvider),
            ),
          ),
        ],
        child: TickerMode(enabled: false, child: IeumApp()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MASUK & MULAI BELAJAR'), findsOneWidget);
  });

  test(
      'refresh network error keeps user signed in and switches to offline mode',
      () async {
    final mockClient = MockClient((request) async {
      if (request.url.path == '/v1/auth/refresh') {
        throw const SocketException('No internet');
      }
      if (request.url.path == '/v1/content/books') {
        return http.Response(jsonEncode({'error': 'expired'}), 401);
      }
      return http.Response('{}', 404);
    });

    final container = ProviderContainer(
      overrides: [
        ieumApiClientProvider.overrideWith(
          (ref) => HttpIeumApiClient(
            baseUrl: 'https://example.test',
            httpClient: mockClient,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
        contentRemoteClientProvider.overrideWith(
          (ref) => HttpContentRemoteClient(
            baseUrl: 'https://example.test',
            httpClient: mockClient,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.read(authProvider.notifier).state = const AuthSessionState(
      isSignedIn: true,
      isOfflineMode: false,
      email: 'minji@ieum.test',
      accessToken: 'access-old',
      refreshToken: 'refresh-old',
      isLoading: false,
    );

    await expectLater(
      container
          .read(contentRemoteClientProvider)
          .fetchBooks(accessToken: 'access-old'),
      throwsA(
        isA<ContentException>()
            .having((e) => e.kind, 'kind', ContentErrorKind.offline),
      ),
    );

    final auth = container.read(authProvider);
    expect(auth.isSignedIn, isTrue);
    expect(auth.isOfflineMode, isTrue);
  });

  test('streamTutor retries once on initial 401 and never retries mid-stream',
      () async {
    var refreshCount = 0;
    final mockSseClient = MockClient.streaming((request, bodyStream) async {
      if (request.url.path == '/v1/auth/refresh') {
        refreshCount++;
        final bytes = utf8.encode(
          jsonEncode({
            'access_token': 'access-new',
            'refresh_token': 'refresh-new',
          }),
        );
        return http.StreamedResponse(Stream<List<int>>.value(bytes), 200);
      }
      final auth = request.headers['Authorization'] ?? '';
      if (auth != 'Bearer access-new') {
        return http.StreamedResponse(
          Stream<List<int>>.value(utf8.encode('{"error":"expired"}')),
          401,
        );
      }
      final sse = utf8.encode(
        'data: {"token":"안녕"}\n\ndata: {"token":"하세요"}\n\ndata: [DONE]\n\n',
      );
      return http.StreamedResponse(Stream<List<int>>.value(sse), 200);
    });

    final container = ProviderContainer(
      overrides: [
        ieumApiClientProvider.overrideWith(
          (ref) => HttpIeumApiClient(
            baseUrl: 'https://example.test',
            httpClient: mockSseClient,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.read(authProvider.notifier).state = const AuthSessionState(
      isSignedIn: true,
      isOfflineMode: false,
      email: 'minji@ieum.test',
      accessToken: 'access-old',
      refreshToken: 'refresh-old',
      isLoading: false,
    );

    final tokens = await container
        .read(ieumApiClientProvider)
        .streamTutor(
          accessToken: 'access-old',
          prompt: 'Halo',
          languageCode: 'id',
        )
        .toList();

    expect(refreshCount, 1);
    expect(tokens, ['안녕', '하세요']);

    final midStreamHttp = _MidStreamHttpClient();
    final midContainer = ProviderContainer(
      overrides: [
        ieumApiClientProvider.overrideWith(
          (ref) => HttpIeumApiClient(
            baseUrl: 'https://example.test',
            httpClient: midStreamHttp,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
      ],
    );
    addTearDown(midContainer.dispose);

    final received = <String>[];
    Object? caughtError;
    try {
      await for (final tok
          in midContainer.read(ieumApiClientProvider).streamTutor(
                accessToken: 'access-new',
                prompt: 'Halo',
                languageCode: 'id',
              )) {
        received.add(tok);
      }
    } catch (e) {
      caughtError = e;
    }
    expect(received, ['안녕하세요']);
    expect(caughtError, isA<SocketException>());
    expect(midStreamHttp.sendCount, 1);
  });

  test('SocialController refreshes once on 401 WebSocket error and reconnects',
      () async {
    var refreshCount = 0;
    final fakeSocket = _FakeAuthSocketClient();
    final mockClient = MockClient((request) async {
      if (request.url.path == '/v1/auth/refresh') {
        refreshCount++;
        return http.Response(
          jsonEncode({
            'access_token': 'access-new',
            'refresh_token': 'refresh-new',
          }),
          200,
        );
      }
      return http.Response('{}', 200);
    });

    final container = ProviderContainer(
      overrides: [
        ieumApiClientProvider.overrideWith(
          (ref) => HttpIeumApiClient(
            baseUrl: 'https://example.test',
            httpClient: mockClient,
            tokenRefresher: ref.read(authTokenRefresherProvider),
          ),
        ),
        socialSocketClientProvider.overrideWithValue(fakeSocket),
      ],
    );
    addTearDown(container.dispose);

    container.read(authProvider.notifier).state = const AuthSessionState(
      isSignedIn: true,
      isOfflineMode: false,
      email: 'minji@ieum.test',
      accessToken: 'access-old',
      refreshToken: 'refresh-old',
      isLoading: false,
    );

    await container.read(socialProvider.notifier).connectRealtime();
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(refreshCount, 1);
    expect(fakeSocket.connectedTokens, ['access-old', 'access-new']);
    expect(container.read(socialProvider).isLiveConnected, isTrue);

    await container.read(socialProvider.notifier).disconnectRealtime();
  });
}
