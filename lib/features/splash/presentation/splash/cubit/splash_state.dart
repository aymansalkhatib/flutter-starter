import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'splash_state.freezed.dart';

@freezed
abstract class SplashState with _$SplashState {
  const factory SplashState({@Default(ViewStatus.initial) ViewStatus status}) =
      _SplashState;
}
