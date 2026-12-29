import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/features/content/content_models.dart';

const String defaultContentApiBaseUrl = String.fromEnvironment(
  'IEUM_API_URL',
  defaultValue: 'https://ieum-backend-production.up.railway.app',
);
const Duration contentRequestTimeout = Duration(seconds: 15);
const int defaultContentPageLimit = 50;

class RemoteCatalogResult {
  const RemoteCatalogResult({
    required this.books,
    required this.etag,
    required this.notModified,
  });

  final List<ContentBook> books;
  final String etag;
  final bool notModified;
}

abstract interface class ContentRemoteClient {
  Future<RemoteCatalogResult> fetchBooks({
    required String accessToken,
    String ifNoneMatch = '',
  });

  Future<ContentItemsPage> fetchBookItems({
    required String accessToken,
    required String slug,
    int after = 0,
    int limit = defaultContentPageLimit,
    int sinceVersion = 0,
    String ifNoneMatch = '',
  });
}

class HttpContentRemoteClient implements ContentRemoteClient {
  HttpContentRemoteClient({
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
  Future<RemoteCatalogResult> fetchBooks({
    required String accessToken,
    String ifNoneMatch = '',
  }) async {
    final uri = Uri.parse('$baseUrl/v1/content/books');
    final response = await _sendGet(
      uri: uri,
      accessToken: accessToken,
      ifNoneMatch: ifNoneMatch,
    );
    final etag = _readEtag(response);
    if (response.statusCode == HttpStatus.notModified) {
      return RemoteCatalogResult(
        books: const [],
        etag: etag,
        notModified: true,
      );
    }
    final body = _decodeJsonBody(response);
    final rawBooks = body['books'] as List<dynamic>? ?? const [];
    final books = rawBooks
        .whereType<Map>()
        .map((entry) => ContentBook.fromJson(Map<String, dynamic>.from(entry)))
        .toList(growable: false);
    return RemoteCatalogResult(
      books: books,
      etag: etag,
      notModified: false,
    );
  }

  @override
  Future<ContentItemsPage> fetchBookItems({
    required String accessToken,
    required String slug,
    int after = 0,
    int limit = defaultContentPageLimit,
    int sinceVersion = 0,
    String ifNoneMatch = '',
  }) async {
    final query = <String, String>{
      'after': after.toString(),
      'limit': limit.toString(),
      if (sinceVersion > 0) 'since_version': sinceVersion.toString(),
    };
    final uri = Uri.parse('$baseUrl/v1/content/books/$slug/items')
        .replace(queryParameters: query);
    final response = await _sendGet(
      uri: uri,
      accessToken: accessToken,
      ifNoneMatch: ifNoneMatch,
    );
    final etag = _readEtag(response);
    if (response.statusCode == HttpStatus.notModified) {
      return ContentItemsPage(
        bookSlug: slug,
        bookVersion: 0,
        items: const [],
        nextAfter: after,
        hasMore: false,
        etag: etag,
        notModified: true,
      );
    }
    final body = _decodeJsonBody(response);
    return ContentItemsPage.fromJson(body, etag: etag);
  }

  Future<http.Response> _sendGet({
    required Uri uri,
    required String accessToken,
    required String ifNoneMatch,
  }) async {
    try {
      final attempt = await _authRetry.sendWithRetryOutcome(
        accessToken: accessToken,
        execute: (token) {
          final headers = <String, String>{
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Accept-Encoding': 'gzip',
            if (ifNoneMatch.isNotEmpty) 'If-None-Match': ifNoneMatch,
          };
          return _client
              .get(uri, headers: headers)
              .timeout(contentRequestTimeout);
        },
      );
      if (attempt.refreshOutcome?.status == TokenRefreshStatus.networkError) {
        throw const ContentException(
          ContentErrorKind.offline,
          'Network unavailable',
        );
      }
      final response = attempt.response;
      if (response.statusCode != HttpStatus.notModified &&
          (response.statusCode < 200 || response.statusCode >= 300)) {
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

  String _readEtag(http.Response response) {
    return response.headers['etag'] ?? '';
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
