/// Connection lifecycle states of a `WebSocketProvider`.
enum WebSocketConnectionState {
  /// No active connection and none being established.
  disconnected,

  /// Establishing the initial connection or reconnecting.
  connecting,

  /// The handshake has completed.
  connected,
}
