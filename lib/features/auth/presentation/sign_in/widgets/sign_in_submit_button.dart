import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_button.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_state.dart';
import 'package:material_ui/material_ui.dart';

/// Rebuilds only when the loading flag changes.
class SignInSubmitButton extends StatelessWidget {
  const SignInSubmitButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SignInCubit, SignInState, bool>(
      selector: (state) => state.status.isLoading,
      builder: (context, isLoading) => AppButton(
        label: context.l10n.signInSubmit,
        isLoading: isLoading,
        onPressed: onPressed,
      ),
    );
  }
}
