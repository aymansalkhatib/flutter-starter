import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/error/error_guard.dart';
import 'package:flutter_starter/core/session/session_manager.dart';
import 'package:flutter_starter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required this._remote, required this._session});

  final AuthRemoteDataSource _remote;
  final SessionManager _session;

  @override
  Future<Result<void>> signIn({
    required String username,
    required String password,
  }) => guard(() async {
    final tokens = await _remote.signIn(username: username, password: password);
    await _session.start(tokens.toSessionTokens());
  });

  @override
  Future<Result<void>> signOut() => guard(_session.end);
}
