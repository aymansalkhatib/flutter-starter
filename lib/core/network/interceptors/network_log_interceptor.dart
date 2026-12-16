import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_starter/core/logging/app_logger.dart';
import 'package:flutter_starter/core/logging/json_log_formatter.dart';
import 'package:flutter_starter/core/logging/log_masking.dart';
import 'package:flutter_starter/core/logging/log_style.dart';
import 'package:flutter_starter/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_starter/core/network/interceptors/retry_interceptor.dart';

/// How much of each HTTP call the debug console shows: `LOG_HTTP` in
/// env/*.json.
enum NetworkLogLevel {
  /// Nothing.
  none,

  /// One line per request and per response: method, URL, status, time,
  /// size.
  basic,

  /// A box per request and response, with headers.
  headers,

  /// Headers and bodies: JSON pretty-printed and colored, form fields and
  /// files listed, secrets masked.
  body;

  /// Unknown values fall back to [basic].
  static NetworkLogLevel parse(String value) => values.firstWhere(
    (level) => level.name == value.trim().toLowerCase(),
    orElse: () => basic,
  );
}

/// Logs every HTTP call to the debug console, in color:
///
/// ```
/// HTTP  ┌─ → POST #4 https://dummyjson.com/auth/login
///       ├─ Headers
///       │ Accept: application/json
///       ├─ Body · application/json
///       │ {
///       │   "username": "emilys",
///       │   "password": "••••••"
///       │ }
///       └─
/// HTTP  ┌─ ← 200 OK · POST #4 · 412 ms · 1.2 KB
///       ...
/// ```
///
/// Each call gets a number, so a response or an error is easy to pair with
/// its request when several run at once; a retried or re-sent request keeps
/// its number and says why it ran again. Tokens, passwords, codes and
/// cookies are masked ([LogMasking]) in headers, bodies, forms and URLs.
///
/// `dio_factory.dart` adds two to each Dio, in debug builds only: one that
/// logs outcomes first in the chain, so it sees every error before another
/// interceptor handles it (a 401 before the token refresh, a lost
/// connection before a retry), and one that logs requests last, so it shows
/// the headers that are really sent. One instance with both flags (the
/// default) logs everything from where it stands.
class NetworkLogInterceptor extends Interceptor {
  NetworkLogInterceptor({
    required this.level,
    this.formatter = const JsonLogFormatter(),
    this.logRequests = true,
    this.logOutcomes = true,
  });

  final NetworkLogLevel level;
  final JsonLogFormatter formatter;

  /// Logs each request (and numbers it).
  final bool logRequests;

  /// Logs each response and error.
  final bool logOutcomes;

  /// Shared by every Dio, so numbers never repeat.
  static int _lastId = 0;
  static const String _idKey = 'log_id';
  static const String _startedAtKey = 'log_started_at';

  /// Response headers about transport, the server, the CDN or browser
  /// security: they never explain an app bug.
  static const Set<String> _noisyHeaders = {
    'alt-svc',
    'cf-cache-status',
    'cf-ray',
    'connection',
    'content-encoding',
    'content-security-policy',
    'date',
    'expect-ct',
    'keep-alive',
    'nel',
    'permissions-policy',
    'referrer-policy',
    'report-to',
    'server',
    'server-timing',
    'strict-transport-security',
    'transfer-encoding',
    'vary',
    'via',
    'x-content-type-options',
    'x-dns-prefetch-control',
    'x-download-options',
    'x-frame-options',
    'x-permitted-cross-domain-policies',
    'x-powered-by',
    'x-xss-protection',
  };

  static bool _isNoisy(String header) {
    final name = header.toLowerCase();
    return _noisyHeaders.contains(name) || name.startsWith('access-control-');
  }

  bool get _boxes => level.index >= NetworkLogLevel.headers.index;
  bool get _bodies => level == NetworkLogLevel.body;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (level != NetworkLogLevel.none && logRequests) {
      final id = options.extra[_idKey] as int? ?? ++_lastId;
      options.extra[_idKey] = id;
      options.extra[_startedAtKey] = DateTime.now();
      _logRequest(options, id);
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (level != NetworkLogLevel.none && logOutcomes) _logResponse(response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (level != NetworkLogLevel.none && logOutcomes) {
      if (err.type == DioExceptionType.cancel) {
        _logCancel(err.requestOptions);
      } else {
        _logError(err);
      }
    }
    handler.next(err);
  }

  // -------------------------------------------------------------------------
  // Request

  void _logRequest(RequestOptions options, int id) {
    final title =
        '${LogStyle.blue('→')} ${_method(options.method)} '
        '${LogStyle.grey('#$id')} ${LogMasking.url(options.uri)}';
    final notes = _notes(options);
    if (!_boxes) {
      _trace(notes.isEmpty ? title : '$title ${LogStyle.grey('· $notes')}');
      return;
    }
    final box = _Box(LogStyle.blue, title);
    if (notes.isNotEmpty) box.line(LogStyle.yellow(notes));
    box.section('Headers');
    final headers = {
      ...options.headers,
      if (options.contentType != null) 'content-type': options.contentType,
    };
    for (final MapEntry(:key, :value) in headers.entries) {
      box.line(
        '${LogStyle.grey('$key:')} ${LogMasking.header(key, '$value')}',
      );
    }
    final data = options.data;
    if (_bodies && data != null) {
      box
        ..section(data is FormData ? 'Form · multipart' : _bodyTitle(options))
        ..lines(_body(data, inRequest: true));
    }
    _trace(box.title, box.closed);
  }

  String _notes(RequestOptions options) {
    final attempt = options.extra[RetryInterceptor.attemptKey] as int?;
    return [
      if (attempt != null && attempt > 0) 'retry $attempt',
      if (options.extra[AuthInterceptor.resentKey] == true)
        'resent after a token refresh',
    ].join(' · ');
  }

  String _bodyTitle(RequestOptions options) {
    final type = options.contentType ?? options.headers['content-type'];
    return type == null ? 'Body' : 'Body · $type';
  }

  // -------------------------------------------------------------------------
  // Response

  void _logResponse(Response<dynamic> response) {
    final options = response.requestOptions;
    final status = response.statusCode ?? 0;
    final title = [
      '${_statusColor(status)('←')} ${_status(status, response.statusMessage)}',
      '${_method(options.method)} ${LogStyle.grey('#${options.extra[_idKey]}')}',
      _elapsed(options),
      ?_size(response),
    ].join(LogStyle.grey(' · '));
    if (!_boxes) {
      _trace('$title ${LogStyle.grey(LogMasking.url(options.uri))}');
      return;
    }
    final box = _Box(_statusColor(status), title)
      ..line(LogStyle.grey(LogMasking.url(options.uri)));
    final headers = response.headers.map.entries.where(
      (header) => !_isNoisy(header.key),
    );
    if (headers.isNotEmpty) {
      box.section('Headers');
      for (final MapEntry(:key, :value) in headers) {
        box.line(
          '${LogStyle.grey('$key:')} ${LogMasking.header(key, value.join(', '))}',
        );
      }
    }
    if (_bodies) {
      final body = _body(response.data, inRequest: false);
      box
        ..section('Body')
        ..lines(body.isEmpty ? [LogStyle.grey('(empty)')] : body);
    }
    _trace(box.title, box.closed);
  }

  // -------------------------------------------------------------------------
  // Errors

  void _logError(DioException error) {
    final options = error.requestOptions;
    final response = error.response;
    final status = response?.statusCode;
    final message = _errorMessage(error);
    final what = status == null
        ? LogStyle.red(error.type.name)
        : _status(status, response?.statusMessage);
    final title = [
      '${LogStyle.red('✕')} $what',
      '${_method(options.method)} ${LogStyle.grey('#${options.extra[_idKey]}')}',
      _elapsed(options),
    ].join(LogStyle.grey(' · '));
    if (!_boxes) {
      _trace(
        '$title ${LogStyle.grey(LogMasking.url(options.uri))}'
        '${message.isEmpty ? '' : ' ${LogStyle.red(message)}'}',
      );
      return;
    }
    final box = _Box(LogStyle.red, title)
      ..line(LogStyle.grey(LogMasking.url(options.uri)));
    if (message.isNotEmpty) box.line(LogStyle.red(message));
    final data = response?.data;
    if (_bodies && data != null) {
      box
        ..section('Body')
        ..lines(_body(data, inRequest: false));
    }
    _trace(box.title, box.closed);
  }

  void _logCancel(RequestOptions options) => _trace(
    LogStyle.grey(
      '⊘ cancelled ${options.method} #${options.extra[_idKey]} '
      '${LogMasking.url(options.uri)} · ${_milliseconds(options)} ms',
    ),
  );

  /// The server's own message when it sent one, else what went wrong (an
  /// `HttpException` may quote the URL: its query is masked).
  String _errorMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (error.response != null) return '';
    return LogMasking.text('${error.error ?? error.message ?? ''}');
  }

  // -------------------------------------------------------------------------
  // Bodies

  List<String> _body(Object? data, {required bool inRequest}) => switch (data) {
    null => const [],
    final FormData form => _form(form),
    Uint8List() ||
    ResponseBody() ||
    Stream<dynamic>() => [LogStyle.grey(_binary(data))],
    final Map<dynamic, dynamic> map => formatter.format(
      map,
      inRequest: inRequest,
    ),
    final List<dynamic> list => formatter.format(list, inRequest: inRequest),
    final String text => _text(text, inRequest: inRequest),
    _ => formatter.format('$data'),
  };

  List<String> _text(String text, {required bool inRequest}) {
    final trimmed = text.trimLeft();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        return formatter.format(jsonDecode(text), inRequest: inRequest);
      } on FormatException {
        // Not JSON after all: shown as text below.
      }
    }
    // A URL-encoded form (`a=1&password=x`) masks like any other.
    final lines = LogMasking.text(text).split('\n');
    const maxLines = 20;
    return [
      for (final line in lines.take(maxLines))
        line.length > 200 ? '${line.substring(0, 200)}…' : line,
      if (lines.length > maxLines)
        LogStyle.grey('… ${lines.length - maxLines} more lines'),
    ];
  }

  List<String> _form(FormData form) => [
    for (final MapEntry(:key, :value) in form.fields)
      _field(
        key,
        LogMasking.isSensitive(key)
            ? LogStyle.grey(LogMasking.mask)
            : LogStyle.green(_short(value)),
      ),
    for (final MapEntry(:key, :value) in form.files)
      _field(
        key,
        '📎 ${value.filename ?? 'file'} ${LogStyle.grey('· ${value.contentType ?? 'unknown type'} · ${_bytes(value.length)}')}',
      ),
  ];

  String _field(String key, String value) =>
      '${LogStyle.cyan(key)}${LogStyle.grey(':')} $value';

  /// One line, cut like a JSON string: a long or multi-line form value
  /// (base64, a pasted text) never breaks the box.
  String _short(String value) {
    final line = value.replaceAll('\n', r'\n');
    final max = formatter.maxStringLength;
    return line.length <= max ? line : '${line.substring(0, max)}…';
  }

  String _binary(Object data) =>
      data is Uint8List ? '<binary ${_bytes(data.length)}>' : '<stream>';

  // -------------------------------------------------------------------------
  // Pieces

  void _trace(String message, [List<String> details = const []]) =>
      AppLogger.trace(LogStyle.blue('HTTP'), message, details: details);

  String _method(String method) {
    final color = switch (method) {
      'GET' => LogStyle.blue,
      'POST' => LogStyle.green,
      'PUT' => LogStyle.yellow,
      'PATCH' => LogStyle.cyan,
      'DELETE' => LogStyle.red,
      _ => LogStyle.magenta,
    };
    return LogStyle.bold(color(method));
  }

  String Function(String) _statusColor(int status) => switch (status) {
    >= 200 && < 300 => LogStyle.green,
    >= 300 && < 400 => LogStyle.yellow,
    _ => LogStyle.red,
  };

  String _status(int status, String? message) {
    final reason = (message?.isNotEmpty ?? false)
        ? message!
        : _reasons[status] ?? '';
    final text = reason.isEmpty ? '$status' : '$status $reason';
    return status >= 500
        ? LogStyle.alert(' $text ')
        : LogStyle.bold(_statusColor(status)(text));
  }

  static const Map<int, String> _reasons = {
    200: 'OK',
    201: 'Created',
    202: 'Accepted',
    204: 'No Content',
    301: 'Moved Permanently',
    304: 'Not Modified',
    400: 'Bad Request',
    401: 'Unauthorized',
    403: 'Forbidden',
    404: 'Not Found',
    409: 'Conflict',
    413: 'Payload Too Large',
    422: 'Unprocessable Entity',
    429: 'Too Many Requests',
    500: 'Internal Server Error',
    502: 'Bad Gateway',
    503: 'Service Unavailable',
    504: 'Gateway Timeout',
  };

  int _milliseconds(RequestOptions options) {
    final startedAt = options.extra[_startedAtKey];
    return startedAt is DateTime
        ? DateTime.now().difference(startedAt).inMilliseconds
        : 0;
  }

  String _elapsed(RequestOptions options) {
    final ms = _milliseconds(options);
    final color = ms < 300
        ? LogStyle.green
        : ms < 1000
        ? LogStyle.yellow
        : LogStyle.red;
    return color('$ms ms');
  }

  String? _size(Response<dynamic> response) {
    // `headers.value` throws when a header repeats: read the first one.
    final header = int.tryParse(
      response.headers[Headers.contentLengthHeader]?.first ?? '',
    );
    final data = response.data;
    final bytes =
        header ??
        switch (data) {
          final String text => utf8.encode(text).length,
          final Uint8List raw => raw.length,
          // Encoding a large body again only pays off when it is printed.
          final Object json when _bodies && (json is Map || json is List) =>
            _jsonLength(json),
          _ => null,
        };
    return bytes == null ? null : LogStyle.grey(_bytes(bytes));
  }

  int? _jsonLength(Object data) {
    try {
      return utf8.encode(jsonEncode(data)).length;
    } on Object {
      return null;
    }
  }

  static String _bytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// A framed block: a title line, then lines and sections.
final class _Box {
  _Box(this.color, String title) : title = '${color('┌─')} $title';

  final String Function(String) color;
  final String title;
  final List<String> details = [];

  void line(String text) => details.add('${color('│')} $text');

  void lines(List<String> texts) => texts.forEach(line);

  void section(String name) =>
      details.add('${color('├─')} ${LogStyle.bold(name)}');

  List<String> get closed => [...details, color('└─')];
}
