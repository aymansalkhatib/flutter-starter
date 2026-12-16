import 'package:flutter/widgets.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/utils/digits.dart';
import 'package:flutter_starter/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('phone', () {
    final phone = Validators.phone(l10n);

    test('accepts international and local numbers', () {
      expect(phone('+966 50 123 4567'), isNull);
      expect(phone('0501234567'), isNull);
      expect(phone('(050) 123-4567'), isNull);
    });

    test('accepts Arabic-Indic digits', () {
      expect(phone('٠٥٠١٢٣٤٥٦٧'), isNull);
    });

    test('rejects letters and wrong lengths', () {
      expect(phone('05012'), l10n.validationPhone);
      expect(phone('05012abc67'), l10n.validationPhone);
      expect(phone(''), l10n.validationPhone);
    });
  });

  test('matches compares with the other field', () {
    var password = 'secret1';
    final confirm = Validators.matches(l10n, () => password);

    expect(confirm('secret1'), isNull);
    password = 'changed';
    expect(confirm('secret1'), l10n.validationMismatch);
  });

  test('length rules', () {
    expect(Validators.minLength(l10n, 3)('ab'), l10n.validationMinLength(3));
    expect(Validators.maxLength(l10n, 3)('abcd'), l10n.validationMaxLength(3));
    expect(Validators.maxLength(l10n, 3)('abc'), isNull);
  });

  test('all returns the first error', () {
    final validator = Validators.all([
      Validators.required(l10n),
      Validators.email(l10n),
    ]);

    expect(validator(''), l10n.validationRequired);
    expect(validator('nope'), l10n.validationEmail);
    expect(validator('a@b.co'), isNull);
  });

  test('toLatinDigits converts Arabic-Indic and Persian digits', () {
    expect(toLatinDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    expect(toLatinDigits('۱۲۳ abc'), '123 abc');
  });
}
