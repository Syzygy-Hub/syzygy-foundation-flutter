import 'auth_token.dart';
import 'auth_state.dart';

/// Stream-based auth state contract for Flutter.
///
/// Observe changes on [stateStream]; read [state] for the current value.
/// Implementations live in syzygy-services-flutter.
abstract class AuthProvider {
  Stream<AuthState> get stateStream;
  AuthState get state;
  void authenticate(AuthToken token);

  /// The canonical refresh: completes with the new token, or fails with the
  /// cause.
  Future<AuthToken> refresh();
  void signOut();

  /// Returns true if biometric authentication is available and enrolled on this device.
  bool canUseBiometric();

  /// Triggers the system biometric prompt with [reason]. Returns true on success, false on failure or cancellation.
  Future<bool> authenticateWithBiometric(String reason);

  /// Convenience form of [refresh] for callers that only need success: true on
  /// success, false if refresh is unavailable or fails.
  Future<bool> refreshToken();
}
