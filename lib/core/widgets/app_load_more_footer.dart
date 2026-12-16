import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// The end of a paginated list, as a sliver: a spinner while the next page
/// loads, a retry button when it failed, nothing otherwise. Put it last in
/// the `CustomScrollView`.
class AppLoadMoreFooter extends StatelessWidget {
  const AppLoadMoreFooter({
    required this.status,
    required this.onRetry,
    super.key,
  });

  final ViewStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final content = switch (status) {
      ViewStatus.loading => CircularProgressIndicator(
        semanticsLabel: context.l10n.commonLoading,
      ),
      ViewStatus.failure => AppButton(
        label: context.l10n.commonRetry,
        icon: Icons.refresh,
        variant: AppButtonVariant.text,
        onPressed: onRetry,
      ),
      ViewStatus.initial || ViewStatus.success => null,
    };
    return SliverToBoxAdapter(
      child: content == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Center(child: content),
            ),
    );
  }
}
