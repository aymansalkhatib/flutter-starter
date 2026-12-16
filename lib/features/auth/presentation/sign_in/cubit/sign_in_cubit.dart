import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit({required this._signIn}) : super(const SignInState());

  final SignInUseCase _signIn;

  /// On success the session starts and the router leaves this screen.
  Future<void> submit({
    required String username,
    required String password,
  }) async {
    if (state.status.isLoading) return;
    safeEmit(state.copyWith(status: ViewStatus.loading, failure: null));
    final result = await _signIn(
      SignInParams(username: username, password: password),
    );
    switch (result) {
      case Ok():
        safeEmit(state.copyWith(status: ViewStatus.success));
      case Err(:final failure):
        safeEmit(state.copyWith(status: ViewStatus.failure, failure: failure));
    }
  }
}
