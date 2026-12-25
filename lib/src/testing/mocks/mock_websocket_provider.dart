import 'dart:async';
import 'dart:typed_data';
import '../../contracts/websocket/websocket_connection_state.dart';
import '../../contracts/websocket/websocket_message.dart';
import '../../contracts/websocket/websocket_provider.dart';
import '../../contracts/websocket/websocket_error.dart';

/// Test double for [WebSocketProvider]. Records sent frames and lets tests
/// inject incoming ones with [receive].
class MockWebSocketProvider implements WebSocketProvider {
  final _messages = StreamController<WebSocketMessage>.broadcast();
  final _states = StreamController<WebSocketConnectionState>.broadcast();
  WebSocketConnectionState _state = WebSocketConnectionState.disconnected;
  bool _disposed = false;

  /// Frames passed to [sendText] and [sendBinary], in order.
  final List<WebSocketMessage> sentMessages = [];

  /// URLs passed to successful [connect] calls.
  final List<String> connectedUrls = [];

  /// When set, [connect] fails with this error.
  Object? connectError;

  @override
  Stream<WebSocketMessage> get messages => _messages.stream;

  @override
  WebSocketConnectionState get connectionState => _state;

  @override
  Stream<WebSocketConnectionState> get connectionStateStream => _states.stream;

  @override
  Future<void> connect(String url) async {
    if (_disposed) {
      throw const WebSocketError('WebSocket is disposed');
    }
    _setState(WebSocketConnectionState.connecting);
    final error = connectError;
    if (error != null) {
      _setState(WebSocketConnectionState.disconnected);
      throw error;
    }
    connectedUrls.add(url);
    _setState(WebSocketConnectionState.connected);
  }

  @override
  Future<void> sendText(String text) async => _send(WebSocketTextMessage(text));

  @override
  Future<void> sendBinary(List<int> data) async =>
      _send(WebSocketBinaryMessage(Uint8List.fromList(data)));

  /// Emits [message] on [messages], as if the server had sent it.
  void receive(WebSocketMessage message) => _messages.add(message);

  @override
  Future<void> disconnect() async =>
      _setState(WebSocketConnectionState.disconnected);

  @override
  void dispose() {
    if (_disposed) return;
    _setState(WebSocketConnectionState.disconnected);
    _disposed = true;
    _messages.close();
    _states.close();
  }

  void _send(WebSocketMessage message) {
    if (_state != WebSocketConnectionState.connected) {
      throw const WebSocketError('WebSocket is not connected');
    }
    sentMessages.add(message);
  }

  void _setState(WebSocketConnectionState state) {
    if (_disposed || state == _state) return;
    _state = state;
    _states.add(state);
  }
}
