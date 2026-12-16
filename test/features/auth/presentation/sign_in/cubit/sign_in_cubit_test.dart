import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSignInUseCase extends Mock implements SignInUseCase {}

void main() {
  late MockSignInUseCase signIn;

  setUpAll(() {
    registerFallbackValue(const SignInParams(username: '', password: ''));
  });

  setUp(() => signIn = MockSignInUseCase());

  SignInCubit build() => SignInCubit(signIn: signIn);

  blocTest<SignInCubit, SignInState>(
    'emits loading, then success when the credentials are accepted',
    setUp: () {
      when(() => signIn(any())).thenAnswer((_) async => const Ok(null));
    },
    build: build,
    act: (cubit) => cubit.submit(username: 'user', password: 'secret'),
    expect: () => const [
      SignInState(status: ViewStatus.loading),
      SignInState(status: ViewStatus.success),
    ],
  );

  blocTest<SignInCubit, SignInState>(
    'emits loading, then the failure when the credentials are rejected',
    setUp: () {
      when(
        () => signIn(any()),
      ).thenAnswer((_) async => const Err(UnauthorizedFailure()));
    },
    build: build,
    act: (cubit) => cubit.submit(username: 'user', password: 'wrong'),
    expect: () => const [
      SignInState(status: ViewStatus.loading),
      SignInState(status: ViewStatus.failure, failure: UnauthorizedFailure()),
    ],
  );

  blocTest<SignInCubit, SignInState>(
    'ignores a second submit while the first one runs',
    setUp: () {
      when(() => signIn(any())).thenAnswer((_) async => const Ok(null));
    },
    build: build,
    seed: () => const SignInState(status: ViewStatus.loading),
    act: (cubit) => cubit.submit(username: 'user', password: 'secret'),
    expect: () => const <SignInState>[],
    verify: (_) => verifyNever(() => signIn(any())),
  );
}
