import 'package:flutter_starter/core/domain/result.dart';

abstract interface class AuthRepository {
  /// Starts a session. The router leaves the sign-in screen by itself.
  Future<Result<void>> signIn({
    required String username,
    required String password,
  });

  /// Ends the session and wipes cached user data.
  Future<Result<void>> signOut();
}
