import 'package:flutter/widgets.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/utils/digits.dart';

/// Form validators with translated messages. Combine them with [all].
///
/// ```dart
/// AppTextField(
///   validator: Validators.all([
///     Validators.required(l10n),
///     Validators.minLength(l10n, 4),
///   ]),
/// )
/// ```
/// Need a new rule? Add a method here; never inline a regex in a widget.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phone = RegExp(r'^\+?[0-9]{8,15}$');
  static final RegExp _phoneSeparators = RegExp(r'[\s\-().]');

  static FormFieldValidator<String> required(AppLocalizations l10n) =>
      (value) => (value == null || value.trim().isEmpty)
      ? l10n.validationRequired
      : null;

  static FormFieldValidator<String> email(AppLocalizations l10n) =>
      (value) =>
          _email.hasMatch(value?.trim() ?? '') ? null : l10n.validationEmail;

  static FormFieldValidator<String> minLength(AppLocalizations l10n, int min) =>
      (value) =>
          (value?.length ?? 0) >= min ? null : l10n.validationMinLength(min);

  static FormFieldValidator<String> maxLength(AppLocalizations l10n, int max) =>
      (value) =>
          (value?.length ?? 0) <= max ? null : l10n.validationMaxLength(max);

  /// A phone number: an optional `+` and 8 to 15 digits. Spaces, dashes,
  /// dots and brackets are ignored; Arabic-Indic digits are accepted.
  static FormFieldValidator<String> phone(AppLocalizations l10n) => (value) {
    final digits = toLatinDigits(
      value ?? '',
    ).replaceAll(_phoneSeparators, '');
    return _phone.hasMatch(digits) ? null : l10n.validationPhone;
  };

  /// Confirms a repeated value, such as a password: [other] reads the value
  /// of the first field.
  static FormFieldValidator<String> matches(
    AppLocalizations l10n,
    String Function() other,
  ) =>
      (value) => value == other() ? null : l10n.validationMismatch;

  /// Runs [validators] in order and returns the first error.
  static FormFieldValidator<String> all(
    List<FormFieldValidator<String>> validators,
  ) => (value) {
    for (final validator in validators) {
      final error = validator(value);
      if (error != null) return error;
    }
    return null;
  };
}
