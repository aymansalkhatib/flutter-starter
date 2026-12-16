import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/app/router/app_routes.dart';
import 'package:flutter_starter/features/splash/presentation/splash/cubit/splash_cubit.dart';
import 'package:flutter_starter/features/splash/presentation/splash/cubit/splash_state.dart';
import 'package:material_ui/material_ui.dart';

/// Side effects of [SplashCubit]: leaves for the home screen when startup is
/// done. Without a session, the router guard sends the user to sign-in.
class SplashListener extends StatelessWidget {
  const SplashListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status.isSuccess) const ProductsRoute().go(context);
      },
      child: child,
    );
  }
}
