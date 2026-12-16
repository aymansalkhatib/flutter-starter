import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';

class SignOutUseCase implements UseCase<void, NoParams> {
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.signOut();
}
