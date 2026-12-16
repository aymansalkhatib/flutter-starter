import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_confirm_dialog.dart';
import 'package:flutter_starter/features/settings/presentation/settings/cubit/settings_cubit.dart';
import 'package:flutter_starter/features/settings/presentation/settings/cubit/settings_state.dart';
import 'package:material_ui/material_ui.dart';

/// Signs out after a confirmation. Disabled while the request runs.
class SettingsSignOutTile extends StatelessWidget {
  const SettingsSignOutTile({super.key});

  static const double _spinnerSize = 20;

  Future<void> _confirmAndSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<SettingsCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.settingsSignOutConfirmTitle,
      message: l10n.settingsSignOutConfirmMessage,
      confirmLabel: l10n.settingsSignOut,
      isDestructive: true,
    );
    if (confirmed) await cubit.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final error = context.colors.error;
    return BlocSelector<SettingsCubit, SettingsState, bool>(
      selector: (state) => state.signOutStatus.isLoading,
      builder: (context, isLoading) => ListTile(
        enabled: !isLoading,
        iconColor: error,
        textColor: error,
        leading: const Icon(Icons.logout),
        title: Text(context.l10n.settingsSignOut),
        trailing: isLoading
            ? const SizedBox.square(
                dimension: _spinnerSize,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null,
        onTap: () => _confirmAndSignOut(context),
      ),
    );
  }
}
