import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_import_models.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';

abstract interface class ContentImportClient {
  Future<ImportJob> uploadImport({
    required String accessToken,
    required ImportUploadRequest request,
  });

  Future<List<ImportJob>> listImports({required String accessToken});

  Future<ImportJob> getImport({
    required String accessToken,
    required String jobId,
  });

  Future<ImportReviewPage> listReviewItems({
    required String accessToken,
    required String jobId,
    int after = 0,
    int limit = defaultContentPageLimit,
  });

  Future<ImportJobCounts> patchReviewItem({
    required String accessToken,
    required String jobId,
    required String itemKey,
    String action = '',
    Map<String, dynamic>? payload,
  });

  Future<ContentBook> publishImport({
    required String accessToken,
    required String jobId,
  });

  Future<void> cancelImport({
    required String accessToken,
    required String jobId,
  });
}

class HttpContentImportClient implements ContentImportClient {
  HttpContentImportClient({
    String? baseUrl,
    http.Client? httpClient,
    SingleFlightTokenRefresher? tokenRefresher,
  })  : baseUrl = baseUrl ?? defaultContentApiBaseUrl,
        _client = httpClient ?? http.Client(),
        _authRetry = AuthRetryInterceptor(tokenRefresher);

  final String baseUrl;
  final http.Client _client;
  final AuthRetryInterceptor _authRetry;

  @override
  Future<ImportJob> uploadImport({
    required String accessToken,
    required ImportUploadRequest request,
  }) async {
    final uri = Uri.parse('$baseUrl/v1/content/imports');
    final response = await _sendWithRetry(
      accessToken: accessToken,
      execute: (token) async {
        final multipart = http.MultipartRequest('POST', uri)
          ..headers['Authorization'] = 'Bearer $token'
          ..headers['Accept'] = 'application/json'
          ..fields['title'] = request.title
          ..fields['kind'] = request.kind
          ..fields['level'] = request.level
          ..fields['rights_basis'] = request.rightsBasis
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              request.bytes,
              filename: request.filename,
            ),
          );
        final streamed =
            await _client.send(multipart).timeout(contentRequestTimeout);
        return http.Response.fromStream(streamed);
      },
    );
    final body = _decodeJsonBody(response);
    return ImportJob(
      jobId: (body['job_id'] as String? ?? '').trim(),
      ownerId: '',
      bookSlug: (body['book_slug'] as String? ?? '').trim(),
      sourceChecksum: '',
      title: request.title,
      kind: request.kind,
      level: request.level,
      rightsBasis: request.rightsBasis,
      status: (body['status'] as String? ?? 'queued').trim(),
      stageProgress: (body['stage_progress'] as num?)?.toInt() ?? 0,
      counts: const ImportJobCounts(ok: 0, needsReview: 0, total: 0),
    );
  }

  @override
  Future<List<ImportJob>> listImports({required String accessToken}) async {
    final uri = Uri.parse('$baseUrl/v1/content/imports');
    final response = await _sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .get(
            uri,
            headers: _jsonHeaders(token),
          )
          .timeout(contentRequestTimeout),
    );
    final body = _decodeJsonBody(response);
    final rawJobs = body['jobs'] as List<dynamic>? ?? const [];
    return rawJobs
        .whereType<Map>()
        .map((entry) => ImportJob.fromJson(Map<String, dynamic>.from(entry)))
        .toList(growable: false);
  }

  @override
  Future<ImportJob> getImport({
    required String accessToken,
    required String jobId,
  }) async {
    final uri = Uri.parse('$baseUrl/v1/content/imports/$jobId');
    final response = await _sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .get(
            uri,
            headers: _jsonHeaders(token),
          )
          .timeout(contentRequestTimeout),
    );
    return ImportJob.fromJson(_decodeJsonBody(response));
  }

  @override
  Future<ImportReviewPage> listReviewItems({
    required String accessToken,
    required String jobId,
    int after = 0,
    int limit = defaultContentPageLimit,
  }) async {
    final uri = Uri.parse('$baseUrl/v1/content/imports/$jobId/review').replace(
      queryParameters: {
        'after': after.toString(),
        'limit': limit.toString(),
      },
    );
    final response = await _sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .get(
            uri,
            headers: _jsonHeaders(token),
          )
          .timeout(contentRequestTimeout),
    );
    return ImportReviewPage.fromJson(_decodeJsonBody(response));
  }

  @override
  Future<ImportJobCounts> patchReviewItem({
    required String accessToken,
    required String jobId,
    required String itemKey,
    String action = '',
    Map<String, dynamic>? payload,
  }) async {
    final encodedKey = Uri.encodeComponent(itemKey);
    final uri =
        Uri.parse('$baseUrl/v1/content/imports/$jobId/items/$encodedKey');
    final requestBody = jsonEncode({
      if (action.isNotEmpty) 'action': action,
      if (payload != null) 'payload': payload,
    });
    final response = await _sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .patch(
            uri,
            headers: {
              ..._jsonHeaders(token),
              'Content-Type': 'application/json',
            },
            body: requestBody,
          )
          .timeout(contentRequestTimeout),
    );
    final decoded = _decodeJsonBody(response);
    final rawCounts = decoded['counts'];
    if (rawCounts is Map) {
      return ImportJobCounts.fromJson(Map<String, dynamic>.from(rawCounts));
    }
    return const ImportJobCounts(ok: 0, needsReview: 0, total: 0);
  }

  @override
  Future<ContentBook> publishImport({
    required String accessToken,
    required String jobId,
  }) async {
    final uri = Uri.parse('$baseUrl/v1/content/imports/$jobId/publish');
    final response = await _sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .post(
            uri,
            headers: _jsonHeaders(token),
          )
          .timeout(contentRequestTimeout),
    );
    final decoded = _decodeJsonBody(response);
    final rawBook = decoded['book'];
    if (rawBook is Map) {
      return ContentBook.fromJson(Map<String, dynamic>.from(rawBook));
    }
    throw const ContentException(
      ContentErrorKind.serverError,
      'Invalid publish response',
    );
  }

  @override
  Future<void> cancelImport({
    required String accessToken,
    required String jobId,
  }) async {
    final uri = Uri.parse('$baseUrl/v1/content/imports/$jobId');
    await _sendWithRetry(
      accessToken: accessToken,
      execute: (token) => _client
          .delete(
            uri,
            headers: _jsonHeaders(token),
          )
          .timeout(contentRequestTimeout),
    );
  }

  Map<String, String> _jsonHeaders(String token) => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      };

  Future<http.Response> _sendWithRetry({
    required String accessToken,
    required Future<http.Response> Function(String token) execute,
  }) async {
    try {
      final attempt = await _authRetry.sendWithRetryOutcome(
        accessToken: accessToken,
        execute: execute,
      );
      if (attempt.refreshOutcome?.status == TokenRefreshStatus.networkError) {
        throw const ContentException(
          ContentErrorKind.offline,
          'Network unavailable',
        );
      }
      final response = attempt.response;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        _throwForStatus(response);
      }
      return response;
    } on ContentException {
      rethrow;
    } on SocketException {
      throw const ContentException(
        ContentErrorKind.offline,
        'Network unavailable',
      );
    } on http.ClientException {
      throw const ContentException(
        ContentErrorKind.offline,
        'Network request failed',
      );
    } on TimeoutException {
      throw const ContentException(
        ContentErrorKind.offline,
        'Request timed out',
      );
    }
  }

  Map<String, dynamic> _decodeJsonBody(http.Response response) {
    final text = utf8.decode(response.bodyBytes);
    if (text.trim().isEmpty) {
      return const {};
    }
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return const {};
  }

  Never _throwForStatus(http.Response response) {
    final message = _extractErrorMessage(response);
    switch (response.statusCode) {
      case HttpStatus.unauthorized:
        throw ContentException(ContentErrorKind.unauthorized, message);
      case HttpStatus.forbidden:
        throw ContentException(ContentErrorKind.forbidden, message);
      case HttpStatus.notFound:
        throw ContentException(ContentErrorKind.notFound, message);
      case HttpStatus.tooManyRequests:
        throw ContentException(ContentErrorKind.rateLimited, message);
      default:
        throw ContentException(ContentErrorKind.serverError, message);
    }
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final body = _decodeJsonBody(response);
      final rawError = body['error'] as String?;
      if (rawError != null && rawError.isNotEmpty) {
        return rawError;
      }
    } on FormatException {
      return 'HTTP ${response.statusCode}';
    }
    return 'HTTP ${response.statusCode}';
  }
}

final contentImportClientProvider = Provider<ContentImportClient>(
  (ref) => HttpContentImportClient(
    tokenRefresher: ref.read(authTokenRefresherProvider),
  ),
);
