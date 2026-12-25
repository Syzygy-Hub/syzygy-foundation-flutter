import 'dart:typed_data';
import '../../internal/deep_equality.dart';

/// An incoming WebSocket frame: text or binary.
sealed class WebSocketMessage {
  const WebSocketMessage();
}

final class WebSocketTextMessage extends WebSocketMessage {
  final String text;
  const WebSocketTextMessage(this.text);

  @override
  bool operator ==(Object other) =>
      other is WebSocketTextMessage && text == other.text;

  @override
  int get hashCode => text.hashCode;
}

final class WebSocketBinaryMessage extends WebSocketMessage {
  final Uint8List data;
  const WebSocketBinaryMessage(this.data);

  @override
  bool operator ==(Object other) =>
      other is WebSocketBinaryMessage && deepEquals(data, other.data);

  @override
  int get hashCode => deepHash(data);
}
