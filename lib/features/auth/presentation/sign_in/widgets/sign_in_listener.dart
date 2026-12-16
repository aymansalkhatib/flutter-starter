import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/failure_message.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_snackbar.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_state.dart';
import 'package:material_ui/material_ui.dart';

/// Side effects of [SignInCubit]. Success needs none: the session starts and
/// the router redirects.
class SignInListener extends StatelessWidget {
  const SignInListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignInCubit, SignInState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final failure = state.failure;
        if (state.status.isFailure && failure != null) {
          AppSnackbar.showError(context, failure.message(context.l10n));
        }
      },
      child: child,
    );
  }
}
