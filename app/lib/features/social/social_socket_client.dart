import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class SocialSocketClient {
  Stream<Map<String, dynamic>> connect({
    required String baseUrl,
    required String accessToken,
  });

  Future<void> disconnect();
}

class IoSocialSocketClient implements SocialSocketClient {
  WebSocket? _socket;
  StreamController<Map<String, dynamic>>? _controller;

  @override
  Stream<Map<String, dynamic>> connect({
    required String baseUrl,
    required String accessToken,
  }) {
    unawaited(disconnect());
    final controller = StreamController<Map<String, dynamic>>();
    _controller = controller;
    unawaited(_open(baseUrl, accessToken, controller));
    return controller.stream;
  }

  Future<void> _open(
    String baseUrl,
    String accessToken,
    StreamController<Map<String, dynamic>> controller,
  ) async {
    try {
      final parsed = Uri.parse(baseUrl);
      final wsScheme = parsed.scheme == 'https' ? 'wss' : 'ws';
      final basePath = parsed.path.endsWith('/')
          ? parsed.path.substring(0, parsed.path.length - 1)
          : parsed.path;
      final uri = parsed.replace(
        scheme: wsScheme,
        path: '$basePath/v1/social/ws',
      );
      final socket = await WebSocket.connect(
        uri.toString(),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (controller.isClosed) {
        await socket.close();
        return;
      }
      socket.pingInterval = const Duration(seconds: 25);
      _socket = socket;
      socket.listen(
        (raw) {
          if (raw is! String || controller.isClosed) {
            return;
          }
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            controller.add(decoded);
          } else if (decoded is Map) {
            controller.add(Map<String, dynamic>.from(decoded));
          }
        },
        onError: (Object error, StackTrace stack) {
          if (!controller.isClosed) {
            controller.addError(error, stack);
          }
        },
        onDone: () {
          if (!controller.isClosed) {
            unawaited(controller.close());
          }
        },
        cancelOnError: false,
      );
    } catch (err, stack) {
      if (!controller.isClosed) {
        controller.addError(err, stack);
        await controller.close();
      }
    }
  }

  @override
  Future<void> disconnect() async {
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      try {
        await socket.close();
      } catch (_) {}
    }
    final controller = _controller;
    _controller = null;
    if (controller != null && !controller.isClosed) {
      await controller.close();
    }
  }
}

final socialSocketClientProvider = Provider<SocialSocketClient>(
  (_) => IoSocialSocketClient(),
);
