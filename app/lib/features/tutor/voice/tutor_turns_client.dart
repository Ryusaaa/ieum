import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';

enum TutorTurnEventType {
  token,
  clause,
  correction,
  translation,
  usage,
  error,
  done,
}

class TutorCorrectionCard {
  const TutorCorrectionCard({
    required this.original,
    required this.corrected,
    required this.explanationId,
    required this.pattern,
    required this.topikLevel,
    required this.exampleKo,
    required this.exampleId,
  });

  final String original;
  final String corrected;
  final String explanationId;
  final String pattern;
  final int topikLevel;
  final String exampleKo;
  final String exampleId;

  factory TutorCorrectionCard.fromJson(Map<String, dynamic> json) {
    return TutorCorrectionCard(
      original: (json['original'] as String? ?? '').trim(),
      corrected: (json['corrected'] as String? ?? '').trim(),
      explanationId: (json['explanation_id'] as String? ?? '').trim(),
      pattern: (json['pattern'] as String? ?? '').trim(),
      topikLevel: (json['topik_level'] as num?)?.toInt() ?? 1,
      exampleKo: (json['example_ko'] as String? ?? '').trim(),
      exampleId: (json['example_id'] as String? ?? '').trim(),
    );
  }
}

class TutorQuotaStatus {
  const TutorQuotaStatus({
    required this.chatRemainingToday,
    required this.chatLimitToday,
    required this.cascadeMinutesRemaining,
    required this.cascadeMinutesLimit,
    required this.premiumMinutesRemaining,
    required this.premiumMinutesLimit,
    required this.premiumEnabled,
    required this.fallbackOnly,
  });

  final int chatRemainingToday;
  final int chatLimitToday;
  final int cascadeMinutesRemaining;
  final int cascadeMinutesLimit;
  final int premiumMinutesRemaining;
  final int premiumMinutesLimit;
  final bool premiumEnabled;
  final bool fallbackOnly;

  factory TutorQuotaStatus.fromJson(Map<String, dynamic> json) {
    return TutorQuotaStatus(
      chatRemainingToday: (json['chat_remaining_today'] as num?)?.toInt() ?? 0,
      chatLimitToday: (json['chat_limit_today'] as num?)?.toInt() ?? 200,
      cascadeMinutesRemaining:
          (json['cascade_minutes_remaining'] as num?)?.toInt() ?? 0,
      cascadeMinutesLimit:
          (json['cascade_minutes_limit'] as num?)?.toInt() ?? 30,
      premiumMinutesRemaining:
          (json['premium_minutes_remaining'] as num?)?.toInt() ?? 0,
      premiumMinutesLimit:
          (json['premium_minutes_limit'] as num?)?.toInt() ?? 5,
      premiumEnabled: json['premium_enabled'] != false,
      fallbackOnly: json['fallback_only'] == true,
    );
  }
}

class TutorTurnEvent {
  const TutorTurnEvent({
    required this.type,
    this.token = '',
    this.seq = 0,
    this.text = '',
    this.lang = 'ko',
    this.correction,
    this.quota,
    this.errorMessage = '',
  });

  final TutorTurnEventType type;
  final String token;
  final int seq;
  final String text;
  final String lang;
  final TutorCorrectionCard? correction;
  final TutorQuotaStatus? quota;
  final String errorMessage;
}

abstract interface class TutorTurnsClient {
  Stream<TutorTurnEvent> streamTurn({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String mode = 'cascade',
  });

  Future<TutorQuotaStatus> fetchQuota({required String accessToken});
}

class HttpTutorTurnsClient implements TutorTurnsClient {
  HttpTutorTurnsClient({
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
  Stream<TutorTurnEvent> streamTurn({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String mode = 'cascade',
  }) async* {
    final payload = jsonEncode({
      'prompt': prompt,
      'language': languageCode,
      'mode': mode,
      if (history.isNotEmpty) 'history': history,
      if (sandbox != null) 'sandbox': sandbox.toJson(),
    });
    final response = await _authRetry.sendStreamWithRetry(
      accessToken: accessToken,
      execute: (token) {
        final request =
            http.Request('POST', Uri.parse('$baseUrl/v1/tutor/turns'))
              ..headers['Content-Type'] = 'application/json'
              ..headers['Accept'] = 'text/event-stream'
              ..headers['Authorization'] = 'Bearer $token'
              ..body = payload;
        return _client.send(request).timeout(const Duration(seconds: 30));
      },
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final raw = await response.stream.bytesToString();
      throw ApiException(
          response.statusCode, raw.isEmpty ? 'Turn failed' : raw);
    }

    var currentEvent = 'token';
    final dataLines = <String>[];
    await for (final line in response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
      if (line.isEmpty) {
        if (dataLines.isNotEmpty) {
          final event = _parseEvent(currentEvent, dataLines.join('\n'));
          if (event != null) {
            yield event;
          }
          currentEvent = 'token';
          dataLines.clear();
        }
        continue;
      }
      if (line.startsWith('event:')) {
        currentEvent = line.substring(6).trim();
        continue;
      }
      if (line.startsWith('data:')) {
        dataLines.add(line.substring(5).trim());
      }
    }
    if (dataLines.isNotEmpty) {
      final event = _parseEvent(currentEvent, dataLines.join('\n'));
      if (event != null) {
        yield event;
      }
    }
  }

  @override
  Future<TutorQuotaStatus> fetchQuota({required String accessToken}) async {
    final res = await _authRetry.sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client.get(
        Uri.parse('$baseUrl/v1/tutor/quota'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 10)),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(res.statusCode, 'Failed to fetch tutor quota');
    }
    final decoded = jsonDecode(utf8.decode(res.bodyBytes));
    if (decoded is Map<String, dynamic>) {
      return TutorQuotaStatus.fromJson(decoded);
    }
    return const TutorQuotaStatus(
      chatRemainingToday: 0,
      chatLimitToday: 200,
      cascadeMinutesRemaining: 0,
      cascadeMinutesLimit: 30,
      premiumMinutesRemaining: 0,
      premiumMinutesLimit: 5,
      premiumEnabled: true,
      fallbackOnly: false,
    );
  }

  TutorTurnEvent? _parseEvent(String eventName, String rawData) {
    if (rawData == '[DONE]') {
      return const TutorTurnEvent(type: TutorTurnEventType.done);
    }
    final decoded = jsonDecode(rawData);
    if (decoded is! Map) {
      return null;
    }
    final map = Map<String, dynamic>.from(decoded);
    switch (eventName) {
      case 'token':
        return TutorTurnEvent(
          type: TutorTurnEventType.token,
          token: map['token'] as String? ?? '',
        );
      case 'clause':
        return TutorTurnEvent(
          type: TutorTurnEventType.clause,
          seq: (map['seq'] as num?)?.toInt() ?? 0,
          text: map['text'] as String? ?? '',
          lang: map['lang'] as String? ?? 'ko',
        );
      case 'correction':
        return TutorTurnEvent(
          type: TutorTurnEventType.correction,
          correction: TutorCorrectionCard.fromJson(map),
        );
      case 'translation':
        return TutorTurnEvent(
          type: TutorTurnEventType.translation,
          text: map['text'] as String? ?? '',
        );
      case 'usage':
        final rawQuota = map['quota'];
        return TutorTurnEvent(
          type: TutorTurnEventType.usage,
          quota: rawQuota is Map
              ? TutorQuotaStatus.fromJson(Map<String, dynamic>.from(rawQuota))
              : null,
        );
      case 'error':
        return TutorTurnEvent(
          type: TutorTurnEventType.error,
          errorMessage: map['message'] as String? ?? 'Tutor turn error',
        );
      case 'done':
        return const TutorTurnEvent(type: TutorTurnEventType.done);
      default:
        return null;
    }
  }
}

final tutorTurnsClientProvider = Provider<TutorTurnsClient>(
  (ref) => HttpTutorTurnsClient(
    tokenRefresher: ref.read(authTokenRefresherProvider),
  ),
);
