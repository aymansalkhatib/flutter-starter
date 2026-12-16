import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/features/splash/presentation/splash/cubit/splash_state.dart';

/// Startup work that must finish before the first real screen.
///
/// The session and settings are already restored by `configureDependencies`,
/// so today this only keeps the brand on screen for [minimumDuration], long
/// enough for its entrance animation (`AppDurations.entrance`). Add
/// work such as remote config or a forced-update check here, and run it in
/// parallel with that delay (`Future.wait`).
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({this.minimumDuration = const Duration(milliseconds: 1100)})
    : super(const SplashState());

  final Duration minimumDuration;

  Future<void> start() async {
    if (!state.status.isInitial) return;
    safeEmit(state.copyWith(status: ViewStatus.loading));
    await Future<void>.delayed(minimumDuration);
    safeEmit(state.copyWith(status: ViewStatus.success));
  }
}
