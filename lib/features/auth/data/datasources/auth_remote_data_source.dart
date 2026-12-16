import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/features/auth/data/models/auth_tokens_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthTokensModel> signIn({
    required String username,
    required String password,
  });

  Future<AuthTokensModel> refresh(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._api);

  /// Public: these calls create tokens, they never send one.
  final PublicApiClient _api;

  static const String _signInPath = '/auth/login';
  static const String _refreshPath = '/auth/refresh';

  @override
  Future<AuthTokensModel> signIn({
    required String username,
    required String password,
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      _signInPath,
      body: {'username': username, 'password': password},
    );
    return AuthTokensModel.fromJson(json);
  }

  @override
  Future<AuthTokensModel> refresh(String refreshToken) async {
    final json = await _api.post<Map<String, dynamic>>(
      _refreshPath,
      body: {'refreshToken': refreshToken},
    );
    return AuthTokensModel.fromJson(json);
  }
}
