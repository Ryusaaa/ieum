import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

enum TokenRefreshStatus {
  refreshed,
  unauthorized,
  networkError,
}

class TokenRefreshOutcome {
  const TokenRefreshOutcome({
    required this.status,
    this.accessToken = '',
  });

  final TokenRefreshStatus status;
  final String accessToken;

  bool get succeeded =>
      status == TokenRefreshStatus.refreshed && accessToken.isNotEmpty;
}

typedef TokenRefreshHandler = Future<TokenRefreshOutcome> Function();
typedef CurrentAccessTokenReader = String Function();

class SingleFlightTokenRefresher {
  SingleFlightTokenRefresher({
    required CurrentAccessTokenReader readCurrentAccessToken,
    required TokenRefreshHandler performRefresh,
  })  : _readCurrentAccessToken = readCurrentAccessToken,
        _performRefresh = performRefresh;

  final CurrentAccessTokenReader _readCurrentAccessToken;
  final TokenRefreshHandler _performRefresh;
  Future<TokenRefreshOutcome>? _inFlight;

  Future<TokenRefreshOutcome> refreshFor(String failedAccessToken) {
    final existing = _inFlight;
    if (existing != null) {
      return existing;
    }
    final current = _readCurrentAccessToken();
    if (current.isNotEmpty &&
        failedAccessToken.isNotEmpty &&
        current != failedAccessToken) {
      return Future<TokenRefreshOutcome>.value(
        TokenRefreshOutcome(
          status: TokenRefreshStatus.refreshed,
          accessToken: current,
        ),
      );
    }
    final next = _runRefresh();
    _inFlight = next;
    return next;
  }

  Future<TokenRefreshOutcome> _runRefresh() async {
    try {
      return await _performRefresh();
    } finally {
      _inFlight = null;
    }
  }
}

class AuthRetryInterceptor {
  const AuthRetryInterceptor(this._refresher);

  final SingleFlightTokenRefresher? _refresher;

  Future<({http.Response response, TokenRefreshOutcome? refreshOutcome})>
      sendWithRetryOutcome({
    required String accessToken,
    required Future<http.Response> Function(String token) execute,
  }) async {
    final first = await execute(accessToken);
    final refresher = _refresher;
    if (first.statusCode != HttpStatus.unauthorized ||
        refresher == null ||
        accessToken.isEmpty) {
      return (response: first, refreshOutcome: null);
    }
    final outcome = await refresher.refreshFor(accessToken);
    if (!outcome.succeeded) {
      return (response: first, refreshOutcome: outcome);
    }
    final retried = await execute(outcome.accessToken);
    return (response: retried, refreshOutcome: outcome);
  }

  Future<http.Response> sendWithRetry({
    required String accessToken,
    required Future<http.Response> Function(String token) execute,
  }) async {
    final result = await sendWithRetryOutcome(
      accessToken: accessToken,
      execute: execute,
    );
    return result.response;
  }

  Future<http.StreamedResponse> sendStreamWithRetry({
    required String accessToken,
    required Future<http.StreamedResponse> Function(String token) execute,
  }) async {
    final first = await execute(accessToken);
    final refresher = _refresher;
    if (first.statusCode != HttpStatus.unauthorized ||
        refresher == null ||
        accessToken.isEmpty) {
      return first;
    }
    unawaited(first.stream.drain<void>().catchError((_) {}));
    final outcome = await refresher.refreshFor(accessToken);
    if (!outcome.succeeded) {
      return first;
    }
    return execute(outcome.accessToken);
  }

  Future<TokenRefreshOutcome> refreshAfterUnauthorized(
    String failedAccessToken,
  ) {
    final refresher = _refresher;
    if (refresher == null) {
      return Future<TokenRefreshOutcome>.value(
        const TokenRefreshOutcome(status: TokenRefreshStatus.unauthorized),
      );
    }
    return refresher.refreshFor(failedAccessToken);
  }
}
