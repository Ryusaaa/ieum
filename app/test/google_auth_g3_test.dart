import 'dart:ui' show Locale;
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/auth/auth_screen.dart';
import 'package:ieum_app/features/auth/google_auth_client.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubGoogleIdentity implements GoogleIdentityAdapter {
  _StubGoogleIdentity({
    this.cancelled = false,
  });

  final bool cancelled;
  final String idToken = 'google-id-token';
  final String email = 'learner@gmail.com';
  int signOutCalls = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<GoogleSignInResult> authenticate() async {
    return GoogleSignInResult(
      idToken: idToken,
      email: email,
      cancelled: cancelled,
    );
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

class _StubGoogleApiClient implements GoogleAuthApiClient {
  _StubGoogleApiClient({this.requireLink = false});

  final bool requireLink;

  Map<String, dynamic> _authPayload(String username) => {
        'tokens': {
          'access_token': 'acc-google',
          'refresh_token': 'ref-google',
        },
        'profile': {
          'user_id': 'u-google',
          'username': username,
          'display_name': 'Google Learner',
          'target_topik_level': 1,
          'preferred_language': 'id',
          'avatar_config': {
            'base': 'default',
            'preset': 'preset_01',
            'palette': <String, String>{},
          },
          'stats': {
            'level': 1,
            'exp': 0,
            'streak_days': 0,
            'longest_streak_days': 0,
          },
        },
      };

  @override
  Future<AuthResultDto> loginWithGoogle(String idToken) async {
    if (requireLink) {
      throw const GoogleLinkRequiredException('link_required');
    }
    final body = _authPayload('glearner');
    return HttpGoogleAuthApiClient(
      httpClient: MockClient(
        (_) async => http.Response(jsonEncode(body), 200),
      ),
    ).loginWithGoogle(idToken);
  }

  @override
  Future<AuthResultDto> linkGoogleAccount({
    required String idToken,
    required String password,
  }) async {
    final body = _authPayload('linked_user');
    return HttpGoogleAuthApiClient(
      httpClient: MockClient(
        (_) async => http.Response(jsonEncode(body), 200),
      ),
    ).linkGoogleAccount(idToken: idToken, password: password);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({});
  });

  test('HttpGoogleAuthApiClient handles 200, 409 link_required, and /link',
      () async {
    final client = HttpGoogleAuthApiClient(
      baseUrl: 'https://api.example.test',
      httpClient: MockClient((request) async {
        if (request.url.path == '/v1/auth/google') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['id_token'] == 'collide') {
            return http.Response('{"error":"link_required"}', 409);
          }
          return http.Response(
            jsonEncode({
              'tokens': {'access_token': 'a1', 'refresh_token': 'r1'},
              'profile': {
                'user_id': 'u1',
                'username': 'g_u1',
                'display_name': 'G',
                'target_topik_level': 1,
                'preferred_language': 'id',
                'avatar_config': {
                  'base': 'default',
                  'preset': 'preset_01',
                  'palette': <String, String>{},
                },
                'stats': {
                  'level': 1,
                  'exp': 0,
                  'streak_days': 0,
                  'longest_streak_days': 0,
                },
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'tokens': {'access_token': 'a2', 'refresh_token': 'r2'},
            'profile': {
              'user_id': 'u2',
              'username': 'linked',
              'display_name': 'Linked',
              'target_topik_level': 1,
              'preferred_language': 'id',
              'avatar_config': {
                'base': 'default',
                'preset': 'preset_01',
                'palette': <String, String>{},
              },
              'stats': {
                'level': 1,
                'exp': 0,
                'streak_days': 0,
                'longest_streak_days': 0,
              },
            },
          }),
          200,
        );
      }),
    );

    final ok = await client.loginWithGoogle('valid');
    expect(ok.tokens.accessToken, 'a1');

    expect(
      () => client.loginWithGoogle('collide'),
      throwsA(isA<GoogleLinkRequiredException>()),
    );

    final linked = await client.linkGoogleAccount(
      idToken: 'collide',
      password: 'secret',
    );
    expect(linked.tokens.accessToken, 'a2');
  });

  test('AuthController handles cancel silently, links on 409, and signs out',
      () async {
    final cancelledIdentity = _StubGoogleIdentity(cancelled: true);
    final cancelContainer = ProviderContainer(
      overrides: [
        googleIdentityAdapterProvider.overrideWithValue(cancelledIdentity),
        googleAuthApiClientProvider.overrideWithValue(_StubGoogleApiClient()),
      ],
    );
    addTearDown(cancelContainer.dispose);

    final cancelOk =
        await cancelContainer.read(authProvider.notifier).loginWithGoogle();
    expect(cancelOk, isFalse);
    expect(cancelContainer.read(authProvider).errorMessage, isNull);

    final identity = _StubGoogleIdentity();
    final linkContainer = ProviderContainer(
      overrides: [
        googleIdentityAdapterProvider.overrideWithValue(identity),
        googleAuthApiClientProvider
            .overrideWithValue(_StubGoogleApiClient(requireLink: true)),
      ],
    );
    addTearDown(linkContainer.dispose);

    final firstAttempt = await linkContainer
        .read(authProvider.notifier)
        .loginWithGoogleToken('tok-collide');
    expect(firstAttempt, isFalse);
    expect(
      linkContainer.read(authProvider).pendingGoogleIdToken,
      'tok-collide',
    );

    final linked = await linkContainer
        .read(authProvider.notifier)
        .linkGoogleWithPassword('secret123');
    expect(linked, isTrue);
    expect(linkContainer.read(authProvider).isSignedIn, isTrue);

    await linkContainer.read(authProvider.notifier).logout();
    expect(identity.signOutCalls, 1);
  });

  test('loginWithGoogle captures real idToken on 409 link_required', () async {
    final identity = _StubGoogleIdentity();
    final container = ProviderContainer(
      overrides: [
        googleIdentityAdapterProvider.overrideWithValue(identity),
        googleAuthApiClientProvider
            .overrideWithValue(_StubGoogleApiClient(requireLink: true)),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container.read(authProvider.notifier).loginWithGoogle();
    expect(ok, isFalse);
    expect(
      container.read(authProvider).pendingGoogleIdToken,
      'google-id-token',
    );

    final linked = await container
        .read(authProvider.notifier)
        .linkGoogleWithPassword('secret123');
    expect(linked, isTrue);
    expect(container.read(authProvider).isSignedIn, isTrue);
  });

  test('NativeGoogleIdentityAdapter guards unconfigured state', () async {
    final adapter = NativeGoogleIdentityAdapter(serverClientId: '');
    expect(adapter.isConfigured, isFalse);
    expect(
      () => adapter.authenticate(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 503)),
    );
    await adapter.signOut();
  });

  testWidgets('AuthScreen renders Continue with Google button', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TickerMode(
          enabled: false,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const AuthScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lanjutkan dengan Google'), findsOneWidget);
    expect(find.text('Lanjut Mode Offline'), findsOneWidget);
  });
}
