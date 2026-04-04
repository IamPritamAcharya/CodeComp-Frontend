import 'package:flutter/foundation.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

class SocketService {
  StompClient? _client;

  void connect({required Function() onConnected}) {
    _client = StompClient(
      config: StompConfig(
        url: 'ws://localhost:8081/ws/websocket',

        onConnect: (frame) {
          debugPrint("STOMP Connected");
          onConnected();
        },

        onWebSocketError: (error) {
          debugPrint("WebSocket Error: $error");
        },

        onStompError: (frame) {
          debugPrint("STOMP Error: ${frame.body}");
        },
      ),
    );

    _client!.activate();
  }

  void subscribeToRoom(int roomId, Function(StompFrame) onMessage) {
    _client?.subscribe(destination: '/topic/room/$roomId', callback: onMessage);
  }

  void disconnect() {
    _client?.deactivate();
  }
}
