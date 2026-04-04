import 'package:flutter/foundation.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../config/api_config.dart';

class SocketService {
  StompClient? _client;

  static String get _wsUrl {
    final base = ApiConfig.baseUrl;

    final ws = base
        .replaceFirst('https://', 'wss://')
        .replaceFirst('http://', 'ws://');
    return '$ws/ws/websocket';
  }

  void connect({required Function() onConnected}) {
    _client = StompClient(
      config: StompConfig(
        url: _wsUrl,
        onConnect: (frame) {
          debugPrint('STOMP Connected to $_wsUrl');
          onConnected();
        },
        onWebSocketError: (error) {
          debugPrint('WebSocket Error: $error');
        },
        onStompError: (frame) {
          debugPrint('STOMP Error: ${frame.body}');
        },
        onDisconnect: (_) {
          debugPrint('STOMP Disconnected');
        },
      ),
    );

    _client!.activate();
  }

  void subscribeToRoom(int roomId, Function(StompFrame) onMessage) {
    _client?.subscribe(
      destination: '/topic/room/$roomId',
      callback: onMessage,
    );
  }

  void disconnect() {
    _client?.deactivate();
  }
}
