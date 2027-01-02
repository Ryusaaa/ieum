import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/google_auth_client.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthSessionState {
  const AuthSessionState({
    required this.isSignedIn,
    required this.isOfflineMode,
    this.userId = '',
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.isLoading,
    this.errorMessage,
    this.usedOfflineFallback = false,
    this.pendingGoogleIdToken,
  });

  final bool isSignedIn;
  final bool isOfflineMode;
  final String userId;
  final String email;
  final String accessToken;
  final String refreshToken;
  final bool isLoading;
  final String? errorMessage;
  final bool usedOfflineFallback;
  final String? pendingGoogleIdToken;

  AuthSessionState copyWith({
    bool? isSignedIn,
    bool? isOfflineMode,
    String? userId,
    String? email,
    String? accessToken,
    String? refreshToken,
    bool? isLoading,
    String? errorMessage,
    bool? usedOfflineFallback,
    String? pendingGoogleIdToken,
    bool clearError = false,
    bool clearPendingGoogleLink = false,
  }) {
    return AuthSessionState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      usedOfflineFallback: usedOfflineFallback ?? this.usedOfflineFallback,
      pendingGoogleIdToken: clearPendingGoogleLink
          ? null
          : (pendingGoogleIdToken ?? this.pendingGoogleIdToken),
    );
  }
}

class AuthController extends Notifier<AuthSessionState> {
  static const String _signedInKey = 'ieum.auth.signed_in';
  static const String _offlineModeKey = 'ieum.auth.offline_mode';
  static const String _userIdKey = 'ieum.auth.user_id';
  static const String _emailKey = 'ieum.auth.email';
  static const String _accessTokenKey = 'ieum.auth.access_token';
  static const String _refreshTokenKey = 'ieum.auth.refresh_token';
  static const String _profileJsonKey = 'ieum.auth.profile_json';

  static const AuthSessionState _signedOutState = AuthSessionState(
    isSignedIn: false,
    isOfflineMode: true,
    email: '',
    accessToken: '',
    refreshToken: '',
    isLoading: false,
  );

  bool _disposed = false;

  @override
  AuthSessionState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(Future<void>(_restoreSession));
    return _signedOutState;
  }

  @override
  set state(AuthSessionState value) {
    super.state = value;
    ref.read(progressAccountIdProvider.notifier).syncFromAuth(
          isSignedIn: value.isSignedIn,
          isOfflineMode: value.isOfflineMode,
          userId: value.userId,
          email: value.email,
        );
  }

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed ||
          state.isSignedIn ||
          prefs.getBool(_signedInKey) != true) {
        return;
      }
      final rawProfile = prefs.getString(_profileJsonKey);
      var restoredUserId = prefs.getString(_userIdKey) ?? '';
      if (rawProfile != null && rawProfile.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawProfile) as Map<String, dynamic>;
          final profile = UserProfile.fromJson(decoded);
          if (restoredUserId.isEmpty) {
            restoredUserId = profile.userId;
          }
          ref.read(profileProvider.notifier).applyProfile(profile);
        } catch (_) {}
      }
      final restored = AuthSessionState(
        isSignedIn: true,
        isOfflineMode: prefs.getBool(_offlineModeKey) ?? false,
        userId: restoredUserId,
        email: prefs.getString(_emailKey) ?? '',
        accessToken: prefs.getString(_accessTokenKey) ?? '',
        refreshToken: prefs.getString(_refreshTokenKey) ?? '',
        isLoading: false,
      );
      if (_disposed) {
        return;
      }
      state = restored;
      if (!restored.isOfflineMode && restored.refreshToken.isNotEmpty) {
        unawaited(_refreshOnlineSession(restored.accessToken));
      }
    } catch (_) {
      return;
    }
  }

  Future<TokenRefreshOutcome> refreshSessionToken() async {
    final current = state;
    if (_disposed || !current.isSignedIn || current.refreshToken.isEmpty) {
      return const TokenRefreshOutcome(status: TokenRefreshStatus.unauthorized);
    }
    try {
      final tokens = await ref
          .read(ieumApiClientProvider)
          .refreshTokens(current.refreshToken);
      if (_disposed || !state.isSignedIn) {
        return const TokenRefreshOutcome(
          status: TokenRefreshStatus.unauthorized,
        );
      }
      state = state.copyWith(
        isOfflineMode: false,
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        clearError: true,
      );
      await _persistSession(state, ref.read(profileProvider));
      return TokenRefreshOutcome(
        status: TokenRefreshStatus.refreshed,
        accessToken: tokens.accessToken,
      );
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        if (!_disposed) {
          state = _signedOutState;
          await _clearPersistedSession();
        }
        return const TokenRefreshOutcome(
          status: TokenRefreshStatus.unauthorized,
        );
      }
      if (!_disposed && state.isSignedIn) {
        state = state.copyWith(isOfflineMode: true);
      }
      return const TokenRefreshOutcome(status: TokenRefreshStatus.networkError);
    } catch (_) {
      if (!_disposed && state.isSignedIn) {
        state = state.copyWith(isOfflineMode: true);
      }
      return const TokenRefreshOutcome(status: TokenRefreshStatus.networkError);
    }
  }

  Future<void> _refreshOnlineSession(String failedAccessToken) async {
    try {
      final outcome = await ref
          .read(authTokenRefresherProvider)
          .refreshFor(failedAccessToken);
      if (!outcome.succeeded || _disposed || !state.isSignedIn) {
        return;
      }
      final freshProfile =
          await ref.read(ieumApiClientProvider).getProfile(outcome.accessToken);
      if (_disposed || !state.isSignedIn) {
        return;
      }
      ref.read(profileProvider.notifier).applyProfile(
            freshProfile,
            fromServer: true,
          );
      await _persistSession(state, freshProfile);
    } catch (_) {
      return;
    }
  }

  Future<void> _persistSession(
    AuthSessionState session,
    UserProfile profile,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_signedInKey, true);
      await prefs.setBool(_offlineModeKey, session.isOfflineMode);
      await prefs.setString(_userIdKey, session.userId);
      await prefs.setString(_emailKey, session.email);
      await prefs.setString(_accessTokenKey, session.accessToken);
      await prefs.setString(_refreshTokenKey, session.refreshToken);
      await prefs.setString(_profileJsonKey, jsonEncode(profile.toJson()));
    } catch (_) {
      return;
    }
  }

  Future<void> _clearPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_signedInKey);
      await prefs.remove(_offlineModeKey);
      await prefs.remove(_userIdKey);
      await prefs.remove(_emailKey);
      await prefs.remove(_accessTokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_profileJsonKey);
    } catch (_) {
      return;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    if (!trimmed.contains('@') || password.isEmpty) {
      state = state.copyWith(errorMessage: 'Email & password wajib diisi');
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await ref
          .read(ieumApiClientProvider)
          .login(email: trimmed, password: password);
      ref.read(profileProvider.notifier).applyProfile(
            res.profile,
            fromServer: true,
          );
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: false,
        userId: res.profile.userId,
        email: trimmed,
        accessToken: res.tokens.accessToken,
        refreshToken: res.tokens.refreshToken,
        isLoading: false,
        usedOfflineFallback: false,
      );
      await _persistSession(state, res.profile);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      final name = trimmed.split('@').first;
      final fallbackProfile = ref.read(profileProvider).copyWith(
            username: name.toLowerCase(),
            displayName: name,
          );
      ref.read(profileProvider.notifier).applyProfile(fallbackProfile);
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: true,
        email: trimmed,
        isLoading: false,
        usedOfflineFallback: true,
      );
      await _persistSession(state, fallbackProfile);
      return true;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final trimmed = email.trim();
    final name = displayName.trim().isEmpty
        ? trimmed.split('@').first
        : displayName.trim();
    if (!trimmed.contains('@') || password.length < 6) {
      state = state.copyWith(
        errorMessage: 'Email valid & sandi minimal 6 karakter',
      );
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = ref.read(profileProvider);
      final res = await ref.read(ieumApiClientProvider).register(
            email: trimmed,
            password: password,
            displayName: name,
            targetTopikLevel: profile.targetTopikLevel,
            preferredLanguage: profile.preferredLanguage.code,
          );
      ref.read(profileProvider.notifier).applyProfile(
            res.profile,
            fromServer: true,
          );
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: false,
        userId: res.profile.userId,
        email: trimmed,
        accessToken: res.tokens.accessToken,
        refreshToken: res.tokens.refreshToken,
        isLoading: false,
        usedOfflineFallback: false,
      );
      await _persistSession(state, res.profile);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      final handle = trimmed.split('@').first.toLowerCase();
      final fallbackProfile = ref.read(profileProvider).copyWith(
            username: handle,
            displayName: name,
          );
      ref.read(profileProvider.notifier).applyProfile(fallbackProfile);
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: true,
        email: trimmed,
        isLoading: false,
        usedOfflineFallback: true,
      );
      await _persistSession(state, fallbackProfile);
      return true;
    }
  }

  void clearPendingGoogleLink() {
    state = state.copyWith(clearPendingGoogleLink: true, clearError: true);
  }

  Future<bool> loginWithGoogle() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearPendingGoogleLink: true,
    );
    String? capturedIdToken;
    try {
      final identity =
          await ref.read(googleIdentityAdapterProvider).authenticate();
      if (identity.cancelled || identity.idToken.isEmpty) {
        state = state.copyWith(isLoading: false);
        return false;
      }
      capturedIdToken = identity.idToken;
      final res = await ref
          .read(googleAuthApiClientProvider)
          .loginWithGoogle(identity.idToken);
      return await _completeRemoteSignIn(res, fallbackEmail: identity.email);
    } on GoogleLinkRequiredException {
      state = state.copyWith(
        isLoading: false,
        pendingGoogleIdToken: capturedIdToken,
      );
      return false;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Tidak dapat terhubung untuk masuk dengan Google',
      );
      return false;
    }
  }

  Future<bool> loginWithGoogleToken(String idToken, {String email = ''}) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearPendingGoogleLink: true,
    );
    try {
      final res =
          await ref.read(googleAuthApiClientProvider).loginWithGoogle(idToken);
      return await _completeRemoteSignIn(res, fallbackEmail: email);
    } on GoogleLinkRequiredException {
      state = state.copyWith(
        isLoading: false,
        pendingGoogleIdToken: idToken,
      );
      return false;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<bool> linkGoogleWithPassword(String password) async {
    final pendingToken = state.pendingGoogleIdToken;
    if (pendingToken == null || pendingToken.isEmpty) {
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await ref.read(googleAuthApiClientProvider).linkGoogleAccount(
            idToken: pendingToken,
            password: password,
          );
      return await _completeRemoteSignIn(res);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Tidak dapat terhubung untuk masuk dengan Google',
      );
      return false;
    }
  }

  Future<bool> _completeRemoteSignIn(
    AuthResultDto res, {
    String fallbackEmail = '',
  }) async {
    ref.read(profileProvider.notifier).applyProfile(
          res.profile,
          fromServer: true,
        );
    final email = fallbackEmail.trim().isNotEmpty
        ? fallbackEmail.trim()
        : res.profile.username;
    state = state.copyWith(
      isSignedIn: true,
      isOfflineMode: false,
      userId: res.profile.userId,
      email: email,
      accessToken: res.tokens.accessToken,
      refreshToken: res.tokens.refreshToken,
      isLoading: false,
      usedOfflineFallback: false,
      clearError: true,
      clearPendingGoogleLink: true,
    );
    await _persistSession(state, res.profile);
    return true;
  }

  void enterOfflineDemo() {
    state = state.copyWith(
      isSignedIn: true,
      isOfflineMode: true,
      isLoading: false,
      clearError: true,
    );
  }

  Future<void> logout() async {
    final refresh = state.refreshToken;
    state = _signedOutState;
    unawaited(_clearPersistedSession());
    unawaited(
      ref.read(googleIdentityAdapterProvider).signOut().catchError((_) {}),
    );
    if (refresh.isNotEmpty) {
      unawaited(
        ref.read(ieumApiClientProvider).logout(refresh).catchError((_) {}),
      );
    }
  }
}

final authProvider = NotifierProvider<AuthController, AuthSessionState>(
  AuthController.new,
);

final authTokenRefresherProvider = Provider<SingleFlightTokenRefresher>((ref) {
  return SingleFlightTokenRefresher(
    readCurrentAccessToken: () => ref.read(authProvider).accessToken,
    performRefresh: () => ref.read(authProvider.notifier).refreshSessionToken(),
  );
});
