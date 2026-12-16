import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/widgets/app_max_width.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/widgets/sign_in_form.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/widgets/sign_in_header.dart';
import 'package:material_ui/material_ui.dart';

class SignInBody extends StatelessWidget {
  const SignInBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.screen,
          child: AppMaxWidth(
            maxWidth: AppMaxWidth.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xl,
              children: [SignInHeader(), SignInForm()],
            ),
          ),
        ),
      ),
    );
  }
}
