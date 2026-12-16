import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/settings/presentation/settings/cubit/settings_cubit.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_app_bar.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_body.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_listener.dart';
import 'package:material_ui/material_ui.dart';

/// Route: `SettingsRoute` (`/settings`).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsCubit>(),
      child: const SettingsListener(
        child: Scaffold(appBar: SettingsAppBar(), body: SettingsBody()),
      ),
    );
  }
}
