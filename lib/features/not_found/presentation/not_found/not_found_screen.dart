import 'package:flutter_starter/features/not_found/presentation/not_found/widgets/not_found_body.dart';
import 'package:material_ui/material_ui.dart';

/// Shown by the router's `errorBuilder` for any location that matches no
/// route. Has no route of its own.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: NotFoundBody());
  }
}
