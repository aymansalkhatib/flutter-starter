import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignInUseCase signIn;

  setUp(() {
    repository = MockAuthRepository();
    signIn = SignInUseCase(repository);
    when(
      () => repository.signIn(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Ok(null));
  });

  test('trims the username but never the password', () async {
    await signIn(const SignInParams(username: '  user ', password: ' pass '));

    verify(
      () => repository.signIn(username: 'user', password: ' pass '),
    ).called(1);
  });
}
