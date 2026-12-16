import 'package:flutter_starter/core/session/session_tokens.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_tokens_model.freezed.dart';
part 'auth_tokens_model.g.dart';

/// The tokens in the bodies of `POST /auth/login` and `POST /auth/refresh`.
/// They go straight into the session and never reach the domain.
@freezed
abstract class AuthTokensModel with _$AuthTokensModel {
  const factory AuthTokensModel({
    required String accessToken,
    String? refreshToken,
  }) = _AuthTokensModel;

  const AuthTokensModel._();

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) =>
      _$AuthTokensModelFromJson(json);

  SessionTokens toSessionTokens() =>
      SessionTokens(accessToken: accessToken, refreshToken: refreshToken);
}
