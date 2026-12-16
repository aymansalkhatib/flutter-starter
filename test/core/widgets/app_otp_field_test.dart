import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_starter/core/widgets/app_otp_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('reports the code once every digit is in', (tester) async {
    String? completed;
    await tester.pumpApp(
      Scaffold(body: AppOtpField(onCompleted: (code) => completed = code)),
    );

    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pump();

    expect(completed, '123456');
  });

  testWidgets('ignores letters', (tester) async {
    String? completed;
    await tester.pumpApp(
      Scaffold(
        body: AppOtpField(length: 4, onCompleted: (code) => completed = code),
      ),
    );

    await tester.enterText(find.byType(EditableText), '12ab');
    await tester.pump();

    expect(completed, isNull);
  });

  testWidgets('shows the error and stays left to right in Arabic', (
    tester,
  ) async {
    await tester.pumpApp(
      Scaffold(
        body: AppOtpField(onCompleted: (_) {}, errorText: 'رمز غير صحيح'),
      ),
      language: AppLanguage.arabic,
    );

    expect(find.text('رمز غير صحيح'), findsOneWidget);
    final direction = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.byType(EditableText),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(direction.textDirection, TextDirection.ltr);
  });

  testWidgets('reads Arabic digits as the same code', (tester) async {
    String? completed;
    await tester.pumpApp(
      Scaffold(
        body: AppOtpField(length: 4, onCompleted: (code) => completed = code),
      ),
    );

    await tester.enterText(find.byType(EditableText), '١٢٣٤');
    await tester.pump();

    expect(completed, '1234');
  });

  testWidgets('shows dots instead of the digits when obscured', (
    tester,
  ) async {
    await tester.pumpApp(
      Scaffold(
        body: AppOtpField(length: 4, obscureText: true, onCompleted: (_) {}),
      ),
    );

    await tester.enterText(find.byType(EditableText), '1234');
    await tester.pump();

    expect(find.text('1'), findsNothing);
    expect(find.text('•'), findsNWidgets(4));
  });

  testWidgets('asks the keyboard for the code from the SMS', (tester) async {
    await tester.pumpApp(Scaffold(body: AppOtpField(onCompleted: (_) {})));

    final input = tester.widget<EditableText>(find.byType(EditableText));

    expect(input.autofillHints, contains(AutofillHints.oneTimeCode));
  });

  testWidgets('passes read-only to the input', (tester) async {
    await tester.pumpApp(
      Scaffold(body: AppOtpField(readOnly: true, onCompleted: (_) {})),
    );

    final input = tester.widget<EditableText>(find.byType(EditableText));

    expect(input.readOnly, isTrue);
  });

  testWidgets('shows the validator message when its form validates', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpApp(
      Scaffold(
        body: Form(
          key: formKey,
          child: AppOtpField(
            length: 4,
            autofocus: false,
            onCompleted: (_) {},
            validator: (code) =>
                (code ?? '').length < 4 ? 'Enter the code' : null,
          ),
        ),
      ),
    );

    final isValid = formKey.currentState!.validate();
    await tester.pump();

    expect(isValid, isFalse);
    expect(find.text('Enter the code'), findsOneWidget);
  });

  testWidgets('closes the keyboard on a tap outside', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: Column(
          children: [
            AppOtpField(onCompleted: (_) {}),
            const Expanded(child: SizedBox.expand()),
          ],
        ),
      ),
    );
    await tester.pump();
    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.focusNode.hasFocus, isTrue);

    await tester.tapAt(tester.getCenter(find.byType(SizedBox).last));
    await tester.pump();

    expect(input.focusNode.hasFocus, isFalse);
  });
}
