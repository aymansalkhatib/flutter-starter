import 'package:flutter/services.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_radius.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/utils/digits.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';

/// One-time code input: one box per digit, paste, SMS autofill
/// (`AutofillHints.oneTimeCode`), digits only (Arabic ٠-٩ become 0-9), and
/// always left to right (a code reads the same in Arabic). [onCompleted]
/// receives the full code; a tap outside closes the keyboard.
///
/// Give it a `controller` to clear it after a wrong code. Inside a `Form`,
/// [validator] runs on `validate()` and when the code is complete; its
/// message shows like [errorText].
class AppOtpField extends StatelessWidget {
  const AppOtpField({
    required this.onCompleted,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.errorText,
    this.validator,
    this.obscureText = false,
    this.readOnly = false,
    this.showCursor = true,
    this.enabled = true,
    this.autofocus = true,
    this.smsRetriever,
    super.key,
  });

  final ValueChanged<String> onCompleted;
  final int length;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  /// Shown under the boxes, which turn to the error color; null hides it.
  final String? errorText;

  /// Form validation, e.g. `Validators.required(l10n)`.
  final FormFieldValidator<String>? validator;

  /// Shows dots instead of the digits (PINs, codes read over a shoulder).
  final bool obscureText;

  /// Shows the code without letting the user change it.
  final bool readOnly;

  final bool showCursor;
  final bool enabled;
  final bool autofocus;

  /// Reads the code from the SMS on Android without a tap (SMS Retriever
  /// or User Consent API, e.g. with `smart_auth`). Without it, Android
  /// keyboards that support [AutofillHints.oneTimeCode] suggest the code,
  /// as iOS always does from Messages.
  final SmsRetriever? smsRetriever;

  static const double _boxWidth = 48;
  static const double _boxHeight = 56;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    // The boxes are always left to right; messages keep the app's direction.
    final textDirection = Directionality.of(context);
    final box = PinTheme(
      width: _boxWidth,
      height: _boxHeight,
      textStyle: textTheme.titleLarge,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.sm,
        border: Border.all(color: colors.border),
      ),
    );
    return Semantics(
      label: context.l10n.commonOtpLabel,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Pinput(
          length: length,
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          readOnly: readOnly,
          autofocus: autofocus,
          obscureText: obscureText,
          showCursor: showCursor,
          onChanged: onChanged,
          onCompleted: onCompleted,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          // SMS autofill lives here. Pinput's default autofillHints is
          // [AutofillHints.oneTimeCode]: the keyboard offers the code from
          // the message. smsRetriever reads it on Android without a tap.
          smsRetriever: smsRetriever,
          inputFormatters: [
            TextInputFormatter.withFunction(
              (oldValue, newValue) =>
                  newValue.copyWith(text: toLatinDigits(newValue.text)),
            ),
            FilteringTextInputFormatter.digitsOnly,
          ],
          defaultPinTheme: box,
          focusedPinTheme: box.copyBorderWith(
            border: Border.all(color: colors.primary, width: 2),
          ),
          errorPinTheme: box.copyBorderWith(
            border: Border.all(color: colors.error, width: 2),
          ),
          validator: validator,
          errorText: errorText,
          forceErrorState: errorText != null,
          crossAxisAlignment: CrossAxisAlignment.center,
          errorBuilder: (message, pin) => message == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsetsDirectional.only(
                    top: AppSpacing.xs,
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    textDirection: textDirection,
                    style: textTheme.bodySmall?.copyWith(color: colors.error),
                  ),
                ),
        ),
      ),
    );
  }
}
