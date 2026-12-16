// The one place allowed to call the protected `emit`.
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
import 'package:flutter_bloc/flutter_bloc.dart';

/// `emit` throws when the cubit was closed while an `await` was pending (the
/// user left the screen). Cubits always call [safeEmit] instead.
extension SafeEmit<S> on Cubit<S> {
  void safeEmit(S state) {
    if (!isClosed) emit(state);
  }
}
