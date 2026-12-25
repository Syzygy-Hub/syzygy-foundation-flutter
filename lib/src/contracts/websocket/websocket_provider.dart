import 'websocket_connection_state.dart';
import 'websocket_message.dart';

/// Abstract WebSocket contract.
///
/// Implementations live in syzygy-services-flutter. [messages] and
/// [connectionStateStream] are broadcast streams that stay open across
/// [disconnect] and a later [connect], and close on [dispose].
abstract class WebSocketProvider {
  /// Connects to [url]. Completes once connected and fails if the connection
  /// cannot be established. After [dispose] it fails with a `WebSocketError`.
  Future<void> connect(String url);

  /// Sends a text frame. Fails with a `WebSocketError` when not connected.
  Future<void> sendText(String text);

  /// Sends a binary frame. Fails with a `WebSocketError` when not connected.
  Future<void> sendBinary(List<int> data);

  /// Incoming text and binary frames.
  Stream<WebSocketMessage> get messages;

  /// The current connection state.
  WebSocketConnectionState get connectionState;

  /// State changes. Read [connectionState] for the current value; it is not
  /// replayed to new listeners.
  Stream<WebSocketConnectionState> get connectionStateStream;

  /// Closes the connection. Must not trigger automatic reconnection.
  Future<void> disconnect();

  /// Releases all resources. Safe to call more than once. A later [connect]
  /// fails.
  void dispose();
}
