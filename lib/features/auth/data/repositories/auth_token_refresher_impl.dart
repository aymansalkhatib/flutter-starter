import 'package:flutter_starter/core/session/session_tokens.dart';
import 'package:flutter_starter/core/session/token_refresher.dart';
import 'package:flutter_starter/features/auth/data/datasources/auth_remote_data_source.dart';

/// Lets the network layer renew tokens through this feature's API. Throws
/// on failure: `AuthInterceptor` decides what a failure means.
class AuthTokenRefresherImpl implements TokenRefresher {
  const AuthTokenRefresherImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<SessionTokens> refresh(String refreshToken) async =>
      (await _remote.refresh(refreshToken)).toSessionTokens();
}
