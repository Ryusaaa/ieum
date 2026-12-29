import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/models/profile_models.dart';

const String defaultGoogleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '',
);

class GoogleSignInResult {
  const GoogleSignInResult({
    this.idToken = '',
    this.email = '',
    this.cancelled = false,
  });

  final String idToken;
  final String email;
  final bool cancelled;
}

abstract interface class GoogleIdentityAdapter {
  bool get isConfigured;
  Future<GoogleSignInResult> authenticate();
  Future<void> signOut();
}

class NativeGoogleIdentityAdapter implements GoogleIdentityAdapter {
  NativeGoogleIdentityAdapter({
    this.serverClientId = defaultGoogleServerClientId,
    GoogleSignIn? googleSignIn,
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final String serverClientId;
  final GoogleSignIn _googleSignIn;
  Future<void>? _initFuture;
  bool _initialized = false;

  @override
  bool get isConfigured => serverClientId.trim().isNotEmpty;

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    _initFuture ??= _googleSignIn
        .initialize(serverClientId: serverClientId.trim())
        .then((_) {
      _initialized = true;
    });
    await _initFuture;
  }

  @override
  Future<GoogleSignInResult> authenticate() async {
    if (!isConfigured) {
      throw const ApiException(503, 'google_sign_in_not_configured');
    }
    try {
      await _ensureInitialized();
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken ?? '';
      return GoogleSignInResult(
        idToken: idToken,
        email: account.email,
        cancelled: idToken.isEmpty,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const GoogleSignInResult(cancelled: true);
      }
      throw ApiException(502, e.description ?? e.code.name);
    }
  }

  @override
  Future<void> signOut() async {
    if (!isConfigured || !_initialized) {
      return;
    }
    await _googleSignIn.signOut();
  }
}

class GoogleLinkRequiredException implements Exception {
  const GoogleLinkRequiredException([this.message = 'link_required']);

  final String message;

  @override
  String toString() => message;
}

abstract interface class GoogleAuthApiClient {
  Future<AuthResultDto> loginWithGoogle(String idToken);
  Future<AuthResultDto> linkGoogleAccount({
    required String idToken,
    required String password,
  });
}

class HttpGoogleAuthApiClient implements GoogleAuthApiClient {
  HttpGoogleAuthApiClient({
    String? baseUrl,
    http.Client? httpClient,
  })  : baseUrl = baseUrl ??
            const String.fromEnvironment(
              'IEUM_API_URL',
              defaultValue: 'https://ieum-backend-production.up.railway.app',
            ),
        _client = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  @override
  Future<AuthResultDto> loginWithGoogle(String idToken) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/v1/auth/google'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'id_token': idToken}),
        )
        .timeout(const Duration(seconds: 10));
    return _decodeAuthResult(res);
  }

  @override
  Future<AuthResultDto> linkGoogleAccount({
    required String idToken,
    required String password,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/v1/auth/google/link'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'id_token': idToken, 'password': password}),
        )
        .timeout(const Duration(seconds: 10));
    return _decodeAuthResult(res);
  }

  AuthResultDto _decodeAuthResult(http.Response res) {
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode == 409) {
      throw GoogleLinkRequiredException(
        body['error'] as String? ?? 'link_required',
      );
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        res.statusCode,
        body['error'] as String? ?? 'Google sign-in failed',
      );
    }
    return AuthResultDto(
      tokens: AuthTokensDto.fromJson(body['tokens'] as Map<String, dynamic>),
      profile: UserProfile.fromJson(body['profile'] as Map<String, dynamic>),
    );
  }
}

final googleIdentityAdapterProvider = Provider<GoogleIdentityAdapter>(
  (_) => NativeGoogleIdentityAdapter(),
);

final googleAuthApiClientProvider = Provider<GoogleAuthApiClient>(
  (_) => HttpGoogleAuthApiClient(),
);
