import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/models/profile_models.dart';

class BookTranslatorService {
  BookTranslatorService(this._ref);

  static const String translateMode = 'translate';

  final Ref _ref;
  final Map<String, String> _cache = <String, String>{};

  String? cached(String cacheKey) => _cache[cacheKey];

  Stream<String> streamTranslation({
    required String cacheKey,
    required String sourceText,
    required PreferredLanguage targetLanguage,
  }) async* {
    final trimmed = sourceText.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final existing = _cache[cacheKey];
    if (existing != null && existing.isNotEmpty) {
      yield existing;
      return;
    }

    final auth = _ref.read(authProvider);
    if (auth.isOfflineMode || auth.accessToken.isEmpty) {
      throw const ApiException(
        503,
        'Terjemahan real-time membutuhkan koneksi ke server.',
      );
    }

    final api = _ref.read(ieumApiClientProvider);
    final buffer = StringBuffer();
    await for (final token in api.streamTutor(
      accessToken: auth.accessToken,
      prompt: trimmed,
      languageCode: targetLanguage.code,
      mode: translateMode,
    )) {
      buffer.write(token);
      yield buffer.toString();
    }

    final finalResult = buffer.toString().trim();
    if (finalResult.isNotEmpty) {
      _cache[cacheKey] = finalResult;
    }
  }
}

final bookTranslatorProvider = Provider<BookTranslatorService>((ref) {
  return BookTranslatorService(ref);
});
