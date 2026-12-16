import 'package:flutter_starter/core/logging/log_masking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recognizes credentials, tokens and codes', () {
    for (final key in [
      'password',
      'newPassword',
      'accessToken',
      'refresh_token',
      'client_secret',
      'x-api-key',
      'Authorization',
      'Set-Cookie',
      'otp',
      'PIN',
    ]) {
      expect(LogMasking.isSensitive(key), isTrue, reason: key);
    }
    expect(LogMasking.isSensitive('username'), isFalse);
    expect(LogMasking.isSensitive('title'), isFalse);
  });

  test('masks a code only in requests', () {
    expect(LogMasking.isSensitive('code'), isTrue);
    expect(LogMasking.isSensitive('code', inRequest: false), isFalse);
  });

  test('keeps the scheme of an Authorization header', () {
    expect(LogMasking.header('Authorization', 'Bearer abc'), 'Bearer ••••••');
    expect(LogMasking.header('Accept', 'application/json'), 'application/json');
  });

  test('masks cookies whole, whatever their shape', () {
    expect(LogMasking.header('Cookie', 'sid=abc'), '••••••');
    expect(
      LogMasking.header(
        'set-cookie',
        'accessToken=eyJhbGci; Path=/; Expires=Tue, 16 Dec 2026',
      ),
      '••••••',
    );
    expect(LogMasking.header('x-api-key', 'key 123'), '••••••');
  });

  test('masks one-time codes under any name in requests', () {
    for (final key in ['otpCode', 'sms_code', 'verification_code', 'jwt']) {
      expect(LogMasking.isSensitive(key), isTrue, reason: key);
    }
    expect(LogMasking.isSensitive('errorCode', inRequest: false), isFalse);
  });

  test('masks sensitive values in free text', () {
    expect(
      LogMasking.text('SignIn(username: emily, password: hunter2)'),
      'SignIn(username: emily, password: ••••••)',
    );
    expect(
      LogMasking.text('Connection reset, uri = https://a.test/r?token=abc&a=1'),
      'Connection reset, uri = https://a.test/r?token=••••••&a=1',
    );
    expect(
      LogMasking.text('grant_type=password&password=x'),
      'grant_type=password&password=••••••',
    );
  });

  test('masks sensitive query values in a URL', () {
    expect(
      LogMasking.url(Uri.parse('https://a.test/reset?token=abc&step=2')),
      'https://a.test/reset?token=••••••&step=2',
    );
    expect(LogMasking.url(Uri.parse('/products?page=2')), '/products?page=2');
  });
}
