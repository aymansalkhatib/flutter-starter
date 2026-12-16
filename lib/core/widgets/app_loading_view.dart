import 'package:material_ui/material_ui.dart';

/// Full-area loading state, used by a screen body while it has no data yet.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
