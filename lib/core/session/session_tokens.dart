import 'package:flutter/foundation.dart';

/// The credentials of a signed-in user. Only `SessionManager` stores them.
/// The refresh token is optional: some backends do not issue one.
@immutable
final class SessionTokens {
  const SessionTokens({required this.accessToken, this.refreshToken});

  final String accessToken;
  final String? refreshToken;

  @override
  bool operator ==(Object other) =>
      other is SessionTokens &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken;

  @override
  int get hashCode => Object.hash(accessToken, refreshToken);

  /// Never prints the tokens themselves.
  @override
  String toString() => 'SessionTokens(***)';
}
