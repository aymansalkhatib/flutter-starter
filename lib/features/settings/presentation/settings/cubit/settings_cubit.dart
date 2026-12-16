import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import 'package:flutter_starter/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:flutter_starter/features/settings/presentation/settings/cubit/settings_state.dart';

/// Account actions of the settings screen. Theme and language belong to the
/// app-wide `AppSettingsCubit`, which the sections use directly.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({required this._signOut}) : super(const SettingsState());

  final SignOutUseCase _signOut;

  /// On success the session ends and the router shows the sign-in screen.
  Future<void> signOut() async {
    if (state.signOutStatus.isLoading) return;
    safeEmit(state.copyWith(signOutStatus: ViewStatus.loading, failure: null));
    final result = await _signOut(const NoParams());
    switch (result) {
      case Ok():
        safeEmit(state.copyWith(signOutStatus: ViewStatus.success));
      case Err(:final failure):
        safeEmit(
          state.copyWith(signOutStatus: ViewStatus.failure, failure: failure),
        );
    }
  }
}
