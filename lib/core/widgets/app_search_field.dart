import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_radius.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// A search box: magnifier, [hint], a clear button while there is text, and
/// the keyboard's search key. [onChanged] fires on every keystroke: wait
/// for a pause in the bloc (`debounceRestartable`), not here.
///
/// ```dart
/// AppSearchField(
///   hint: l10n.productsSearchHint,
///   autofocus: true,
///   onChanged: (text) => bloc.add(ProductsSearchQueryChanged(text)),
/// )
/// ```
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.onChanged,
    this.hint,
    this.autofocus = false,
    this.onSubmitted,
    super.key,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? hint;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(Icons.search, color: colors.textSecondary),
        suffixIcon: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: context.l10n.commonClear,
                  icon: const Icon(Icons.close),
                  onPressed: _clear,
                ),
        ),
        filled: true,
        fillColor: colors.surfaceMuted,
        // A pill in every state (the theme's field borders are rectangles).
        border: const OutlineInputBorder(
          borderRadius: AppRadius.pill,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.pill,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.pill,
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        isDense: true,
      ),
    );
  }
}
