import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/widgets/sign_in_body.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/widgets/sign_in_listener.dart';
import 'package:material_ui/material_ui.dart';

/// Route: `SignInRoute` (`/sign-in`), public.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignInCubit>(),
      child: const SignInListener(child: Scaffold(body: SignInBody())),
    );
  }
}
