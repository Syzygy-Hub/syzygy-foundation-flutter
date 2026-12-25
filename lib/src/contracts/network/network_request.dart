import 'dart:typed_data';
import '../../internal/deep_equality.dart';
import 'network_method.dart';

/// Represents an outgoing HTTP request.
class NetworkRequest {
  final String url;
  final NetworkMethod method;
  final Map<String, String> headers;

  /// Raw request body bytes. Compared byte by byte in equality.
  final Uint8List? body;
  final double timeoutSeconds;

  const NetworkRequest({
    required this.url,
    required this.method,
    this.headers = const {},
    this.body,
    this.timeoutSeconds = 30.0,
  });

  @override
  bool operator ==(Object other) =>
      other is NetworkRequest &&
      url == other.url &&
      method == other.method &&
      deepEquals(headers, other.headers) &&
      deepEquals(body, other.body) &&
      timeoutSeconds == other.timeoutSeconds;

  @override
  int get hashCode => Object.hash(
      url, method, deepHash(headers), deepHash(body), timeoutSeconds);
}
