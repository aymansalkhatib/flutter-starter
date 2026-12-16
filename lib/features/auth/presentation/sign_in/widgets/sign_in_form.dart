import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/config/env.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/utils/validators.dart';
import 'package:flutter_starter/core/widgets/app_text_field.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/widgets/sign_in_submit_button.dart';
import 'package:material_ui/material_ui.dart';

/// Owns the form's UI state (key, controllers) and hands plain values to
/// the cubit on submit.
class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  static const int _minPasswordLength = 4;

  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController(text: Env.demoUsername);
  final _password = TextEditingController(text: Env.demoPassword);

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();
    context.read<SignInCubit>().submit(
      username: _username.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            AppTextField(
              controller: _username,
              label: l10n.signInUsernameLabel,
              hint: l10n.signInUsernameHint,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: Validators.required(l10n),
            ),
            AppTextField(
              controller: _password,
              label: l10n.signInPasswordLabel,
              hint: l10n.signInPasswordHint,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
              validator: Validators.all([
                Validators.required(l10n),
                Validators.minLength(l10n, _minPasswordLength),
              ]),
            ),
            const SizedBox(height: AppSpacing.xs),
            SignInSubmitButton(onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
