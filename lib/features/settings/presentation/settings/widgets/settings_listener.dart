import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/failure_message.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_snackbar.dart';
import 'package:flutter_starter/features/settings/presentation/settings/cubit/settings_cubit.dart';
import 'package:flutter_starter/features/settings/presentation/settings/cubit/settings_state.dart';
import 'package:material_ui/material_ui.dart';

/// Side effects of [SettingsCubit]. A successful sign-out needs none: the
/// router reacts to the ended session.
class SettingsListener extends StatelessWidget {
  const SettingsListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) =>
          previous.signOutStatus != current.signOutStatus,
      listener: (context, state) {
        final failure = state.failure;
        if (state.signOutStatus.isFailure && failure != null) {
          AppSnackbar.showError(context, failure.message(context.l10n));
        }
      },
      child: child,
    );
  }
}
