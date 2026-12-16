import 'package:flutter_starter/app/router/app_router.dart';
import 'package:flutter_starter/app/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? redirect(String location, {required bool signedIn}) =>
      redirectFor(isAuthenticated: signedIn, uri: Uri.parse(location));

  group('signed out', () {
    test('opens public routes', () {
      expect(redirect('/splash', signedIn: false), isNull);
      expect(redirect('/sign-in', signedIn: false), isNull);
    });

    test('forgets the location once a session has ended', () {
      final location = redirectFor(
        isAuthenticated: false,
        uri: Uri.parse('/orders/42'),
        rememberLocation: false,
      );
      expect(location, '/sign-in');
    });

    test('sends private routes to sign-in and remembers them', () {
      expect(
        redirect('/products/3', signedIn: false),
        const SignInRoute(from: '/products/3').location,
      );
    });
  });

  group('signed in', () {
    test('opens private routes', () {
      expect(redirect('/settings', signedIn: true), isNull);
    });

    test('skips sign-in and returns to the remembered location', () {
      final location = const SignInRoute(from: '/products/3').location;
      expect(redirect(location, signedIn: true), '/products/3');
    });

    test('skips sign-in to the home screen without a location', () {
      expect(redirect('/sign-in', signedIn: true), '/');
    });

    test('never returns to a location outside the app', () {
      const unsafe = [
        '//evil.example',
        'https://evil.example',
        'x',
        '/sign-in',
      ];
      for (final from in unsafe) {
        final location = SignInRoute(from: from).location;
        expect(redirect(location, signedIn: true), '/', reason: from);
      }
    });
  });
}
