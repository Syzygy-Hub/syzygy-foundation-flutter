import 'package:test/test.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter_testing.dart';

final _unavailable = isA<WebSocketError>()
    .having((e) => e.code, 'code', SyzygyErrorCode.networkUnavailable);

void main() {
  group('MockWebSocketProvider', () {
    late MockWebSocketProvider socket;

    setUp(() => socket = MockWebSocketProvider());
    tearDown(() => socket.dispose());

    test('websocket.mock: state goes disconnected->connected->disconnected',
        () async {
      final states = <WebSocketConnectionState>[];
      socket.connectionStateStream.listen(states.add);
      expect(socket.connectionState, WebSocketConnectionState.disconnected);

      await socket.connect('wss://example.com');
      expect(socket.connectionState, WebSocketConnectionState.connected);

      await socket.disconnect();
      expect(socket.connectionState, WebSocketConnectionState.disconnected);
      await Future<void>.delayed(Duration.zero);
      expect(states, [
        WebSocketConnectionState.connecting,
        WebSocketConnectionState.connected,
        WebSocketConnectionState.disconnected,
      ]);
    });

    test('websocket.mock: send before connect fails', () async {
      await expectLater(
          socket.sendText('a'), throwsA(_unavailable));
      await expectLater(
          socket.sendBinary([1]), throwsA(_unavailable));
      expect(socket.sentMessages, isEmpty);
    });

    test('websocket.mock: connect after dispose fails', () async {
      socket.dispose();
      await expectLater(socket.connect('wss://example.com'),
          throwsA(_unavailable));
      expect(socket.connectionState, WebSocketConnectionState.disconnected);
    });

    test('streams survive disconnect and close on dispose', () async {
      final received = <WebSocketMessage>[];
      var messagesDone = false;
      var statesDone = false;
      final states = <WebSocketConnectionState>[];
      socket.messages.listen(received.add, onDone: () => messagesDone = true);
      socket.connectionStateStream
          .listen(states.add, onDone: () => statesDone = true);

      await socket.connect('wss://example.com');
      await socket.disconnect();
      await socket.connect('wss://example.com');
      socket.receive(const WebSocketTextMessage('again'));
      await Future<void>.delayed(Duration.zero);
      expect(received, [const WebSocketTextMessage('again')]);
      expect(states.last, WebSocketConnectionState.connected);
      expect(messagesDone || statesDone, isFalse);

      socket.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(states.last, WebSocketConnectionState.disconnected);
      expect(messagesDone && statesDone, isTrue);
    });

    test('connect failure leaves it disconnected', () async {
      socket.connectError = const FoundationTimeoutError();
      await expectLater(socket.connect('wss://example.com'),
          throwsA(isA<FoundationTimeoutError>()));
      expect(socket.connectionState, WebSocketConnectionState.disconnected);
    });

    test('records sent frames and delivers received ones', () async {
      final received = <WebSocketMessage>[];
      socket.messages.listen(received.add);
      await socket.connect('wss://example.com');
      await socket.sendText('a');
      await socket.sendBinary([1, 2]);
      socket.receive(const WebSocketTextMessage('b'));
      await Future<void>.delayed(Duration.zero);

      expect(socket.sentMessages.first, const WebSocketTextMessage('a'));
      expect((socket.sentMessages.last as WebSocketBinaryMessage).data, [1, 2]);
      expect(received, [const WebSocketTextMessage('b')]);
    });
  });
}
