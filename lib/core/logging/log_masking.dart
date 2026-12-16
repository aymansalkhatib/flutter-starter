/// Decides which values a log must hide: credentials, tokens, one-time
/// codes. Every logger goes through it: network bodies, form fields,
/// headers and URLs, bloc events and state changes, routes.
abstract final class LogMasking {
  /// What a hidden value prints as.
  static const String mask = '••••••';

  static const List<String> _sensitiveParts = [
    'token',
    'password',
    'passwd',
    'secret',
    'apikey',
    'api_key',
    'api-key',
    'credential',
    'cookie',
    'authorization',
    'session',
    'jwt',
  ];

  static const Set<String> _sensitiveKeys = {
    'otp',
    'pin',
    'cvv',
    'cvc',
    'refresh',
  };

  static bool isSensitive(String key, {bool inRequest = true}) {
    final lower = key.toLowerCase();
    return _sensitiveKeys.contains(lower) ||
        _sensitiveParts.any(lower.contains) ||
        // One-time codes travel as `code`, `otpCode`, `sms_code` in
        // requests; in responses a `code` is usually an error code worth
        // reading, so it stays visible there.
        (inRequest && (lower.endsWith('code') || lower.endsWith('otp')));
  }

  /// A header value as logs show it. An `Authorization` value keeps its
  /// scheme (`Bearer ••••••`), so the log still tells a token from Basic
  /// credentials; every other sensitive header (cookies, API keys) is
  /// masked whole.
  static String header(String name, String value) {
    if (!isSensitive(name)) return value;
    final lower = name.toLowerCase();
    final scheme = RegExp(r'^([A-Za-z]+) \S').firstMatch(value)?.group(1);
    final keepsScheme =
        lower == 'authorization' || lower == 'proxy-authorization';
    return keepsScheme && scheme != null ? '$scheme $mask' : mask;
  }

  /// A URL with sensitive query values masked: `/reset?token=••••••&a=1`.
  static String url(Uri uri) {
    final query = uri.queryParametersAll;
    if (!query.keys.any(isSensitive)) return '$uri';
    final masked = [
      for (final MapEntry(:key, :value) in query.entries)
        for (final item in value) '$key=${isSensitive(key) ? mask : item}',
    ].join('&');
    return '${'$uri'.split('?').first}?$masked';
  }

  /// Free text with `key=value` and `key: value` pairs, masked where the key
  /// is sensitive: error messages that quote a URL, URL-encoded bodies,
  /// `toString()` of events and states (`SignIn(password: ••••••)`).
  static String text(String text) => text.replaceAllMapped(_pair, (match) {
    final key = match.group(1)!;
    if (!isSensitive(key)) return match.group(0)!;
    return '$key${match.group(2)}$mask';
  });

  /// `key=value` up to `&`, whitespace or `;`; `key: value` up to `,` or a
  /// closing bracket.
  static final RegExp _pair = RegExp(
    r'\b([A-Za-z_][\w-]*)(=|: )((?<==)[^&\s;]*|(?<=: )[^,)\]}]*)',
  );
}
