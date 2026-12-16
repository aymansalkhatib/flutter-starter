import 'package:flutter_starter/core/session/session_tokens.dart';

/// Renews an expired access token.
///
/// Declared in core because the network layer needs it; implemented by the
/// auth feature, which knows the endpoint (`AuthTokenRefresherImpl`), and
/// wired in `configureDependencies`.
abstract interface class TokenRefresher {
  /// Returns new tokens. Throws a `DioException` when the server rejects
  /// [refreshToken] (400, 401, 403) or cannot be reached.
  Future<SessionTokens> refresh(String refreshToken);
}
