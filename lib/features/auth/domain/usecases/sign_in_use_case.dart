import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';

final class SignInParams {
  const SignInParams({required this.username, required this.password});

  final String username;
  final String password;
}

class SignInUseCase implements UseCase<void, SignInParams> {
  const SignInUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call(SignInParams params) => _repository.signIn(
    username: params.username.trim(),
    password: params.password,
  );
}
