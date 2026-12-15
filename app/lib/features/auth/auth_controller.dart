import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/state/session_controller.dart';

class AuthSessionState {
  const AuthSessionState({
    required this.isSignedIn,
    required this.isOfflineMode,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.isLoading,
    this.errorMessage,
    this.usedOfflineFallback = false,
  });

  final bool isSignedIn;
  final bool isOfflineMode;
  final String email;
  final String accessToken;
  final String refreshToken;
  final bool isLoading;
  final String? errorMessage;
  final bool usedOfflineFallback;

  AuthSessionState copyWith({
    bool? isSignedIn,
    bool? isOfflineMode,
    String? email,
    String? accessToken,
    String? refreshToken,
    bool? isLoading,
    String? errorMessage,
    bool? usedOfflineFallback,
    bool clearError = false,
  }) {
    return AuthSessionState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
      email: email ?? this.email,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      usedOfflineFallback: usedOfflineFallback ?? this.usedOfflineFallback,
    );
  }
}

class AuthController extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    return const AuthSessionState(
      isSignedIn: false,
      isOfflineMode: true,
      email: 'learner@ieum.id',
      accessToken: '',
      refreshToken: '',
      isLoading: false,
    );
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
      ref.read(profileProvider.notifier).applyProfile(res.profile);
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: false,
        email: trimmed,
        accessToken: res.tokens.accessToken,
        refreshToken: res.tokens.refreshToken,
        isLoading: false,
        usedOfflineFallback: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      final name = trimmed.split('@').first;
      ref.read(profileProvider.notifier).applyProfile(
            ref.read(profileProvider).copyWith(
                  username: name.toLowerCase(),
                  displayName: name,
                ),
          );
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: true,
        email: trimmed,
        isLoading: false,
        usedOfflineFallback: true,
      );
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
      ref.read(profileProvider.notifier).applyProfile(res.profile);
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: false,
        email: trimmed,
        accessToken: res.tokens.accessToken,
        refreshToken: res.tokens.refreshToken,
        isLoading: false,
        usedOfflineFallback: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      final handle = trimmed.split('@').first.toLowerCase();
      ref.read(profileProvider.notifier).applyProfile(
            ref.read(profileProvider).copyWith(
                  username: handle,
                  displayName: name,
                ),
          );
      state = state.copyWith(
        isSignedIn: true,
        isOfflineMode: true,
        email: trimmed,
        isLoading: false,
        usedOfflineFallback: true,
      );
      return true;
    }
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
    state = build();
    if (refresh.isNotEmpty) {
      unawaited(ref.read(ieumApiClientProvider).logout(refresh));
    }
  }
}

final authProvider = NotifierProvider<AuthController, AuthSessionState>(
  AuthController.new,
);
