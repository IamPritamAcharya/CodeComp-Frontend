import 'package:stomp_dart_client/stomp_dart_client.dart';

class SocketService {
  StompClient? _client;

  void connect({
    required Function(StompFrame frame) onMessage,
  }) {
    _client = StompClient(
      config: StompConfig.sockJS(
        url: 'http://localhost:8081/ws',
        onConnect: (frame) {
          print("Connected to WebSocket");
        },
        onStompError: (frame) {
          print("STOMP error: ${frame.body}");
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