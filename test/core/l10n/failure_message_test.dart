import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/l10n/failure_message.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('prefers the server message', () {
    expect(
      const ServerFailure(statusCode: 400, serverMessage: 'Bad email').message(
        en,
      ),
      'Bad email',
    );
  });

  test('gives the limit of a file that is too large', () {
    expect(
      const FileTooLargeFailure(maxBytes: 10 * 1024 * 1024).message(en),
      'The file must be smaller than 10 MB.',
    );
    expect(
      const FileTooLargeFailure(maxBytes: 1536 * 1024).message(ar),
      'يجب أن يكون حجم الملف أقل من 1.5 MB.',
    );
    expect(const FileTooLargeFailure().message(en), 'The file is too large.');
  });

  test('never shows a cancelled request as an error text of its own', () {
    expect(
      const CancelledFailure().message(en),
      const UnexpectedFailure().message(en),
    );
  });
}
