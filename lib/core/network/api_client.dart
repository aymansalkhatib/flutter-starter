import 'package:dio/dio.dart';
import 'package:flutter_starter/core/domain/cancel_signal.dart';
import 'package:flutter_starter/core/domain/local_file.dart';
import 'package:flutter_starter/core/domain/transfer_progress.dart';

export 'package:flutter_starter/core/domain/cancel_signal.dart';
export 'package:flutter_starter/core/domain/local_file.dart';
export 'package:flutter_starter/core/domain/transfer_progress.dart';

/// Typed facade over a [Dio]. Remote data sources depend on this class,
/// never on Dio directly.
///
/// Methods return the decoded body (`Map<String, dynamic>` for objects,
/// `List<dynamic>` for arrays) and throw `DioException` on failure; the
/// repository's `guard` turns it into a `Failure`.
///
/// | Need | Method |
/// |---|---|
/// | JSON request | [get], [post], [put], [patch], [delete] |
/// | Files, with progress | [upload] (multipart: files and fields) |
/// | A form without files | [sendForm] (multipart, or URL-encoded) |
/// | Save a response to a file | [download] |
///
/// Progress arrives as [TransferProgress] (fraction and percent). Stop a
/// request with a [CancelSignal]: an upload the user abandons (the signal
/// comes from the cubit through the use case), or a search that a newer
/// query replaces (the data source keeps the signal). `guard` maps the
/// cancellation to `CancelledFailure`, which screens ignore.
class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    CancelSignal? cancel,
    ProgressListener? onReceiveProgress,
  }) => _send<T>(
    'GET',
    path,
    query: query,
    headers: headers,
    cancel: cancel,
    onReceiveProgress: onReceiveProgress,
  );

  Future<T> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    CancelSignal? cancel,
    ProgressListener? onSendProgress,
  }) => _send<T>(
    'POST',
    path,
    body: body,
    query: query,
    headers: headers,
    cancel: cancel,
    onSendProgress: onSendProgress,
  );

  Future<T> put<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    CancelSignal? cancel,
    ProgressListener? onSendProgress,
  }) => _send<T>(
    'PUT',
    path,
    body: body,
    query: query,
    headers: headers,
    cancel: cancel,
    onSendProgress: onSendProgress,
  );

  Future<T> patch<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    CancelSignal? cancel,
    ProgressListener? onSendProgress,
  }) => _send<T>(
    'PATCH',
    path,
    body: body,
    query: query,
    headers: headers,
    cancel: cancel,
    onSendProgress: onSendProgress,
  );

  Future<T> delete<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    CancelSignal? cancel,
  }) => _send<T>(
    'DELETE',
    path,
    body: body,
    query: query,
    headers: headers,
    cancel: cancel,
  );

  /// Uploads [files] as `multipart/form-data`, with text [fields] next to
  /// them. Each key of [files] is a form field and can hold several files:
  ///
  /// ```dart
  /// final json = await _api.upload<Map<String, dynamic>>(
  ///   '/documents',
  ///   files: {'attachments': [photo, scan]},
  ///   fields: {'title': 'Report', 'tags': ['a', 'b']},
  ///   onProgress: onProgress, // TransferProgress: 0.45, 45%
  ///   cancel: cancel, // CancelSignal: the user can stop it
  /// );
  /// ```
  ///
  /// A list in [fields] is sent once per item as `tags[]`, which PHP,
  /// Rails and Express read as an array.
  ///
  /// [sendTimeout] bounds the time to send the whole body. The default,
  /// [Duration.zero], waits as long as the upload needs (a large photo on a
  /// slow network takes minutes); the user stops it with [cancel].
  Future<T> upload<T>(
    String path, {
    required Map<String, List<LocalFile>> files,
    Map<String, Object?> fields = const {},
    String method = 'POST',
    Map<String, String>? headers,
    CancelSignal? cancel,
    ProgressListener? onProgress,
    Duration sendTimeout = Duration.zero,
  }) async {
    final form = FormData.fromMap(fields, ListFormat.multiCompatible);
    for (final MapEntry(key: field, value: fieldFiles) in files.entries) {
      for (final file in fieldFiles) {
        form.files.add(MapEntry(field, await _part(file)));
      }
    }
    return _send<T>(
      method,
      path,
      body: form,
      headers: headers,
      sendTimeout: sendTimeout,
      cancel: cancel,
      onSendProgress: onProgress,
    );
  }

  /// Sends a form without files: `multipart/form-data` by default, or
  /// `application/x-www-form-urlencoded` with [urlEncoded] (OAuth token
  /// endpoints and older APIs expect it). A list is sent as `tags[]` per
  /// item in multipart, as `tags=a&tags=b` URL-encoded.
  Future<T> sendForm<T>(
    String path, {
    required Map<String, Object?> fields,
    String method = 'POST',
    bool urlEncoded = false,
    Map<String, String>? headers,
    CancelSignal? cancel,
    ProgressListener? onProgress,
  }) => _send<T>(
    method,
    path,
    body: urlEncoded
        ? fields
        : FormData.fromMap(fields, ListFormat.multiCompatible),
    headers: headers,
    contentType: urlEncoded ? Headers.formUrlEncodedContentType : null,
    cancel: cancel,
    onSendProgress: onProgress,
  );

  /// Saves the response body of [path] to the file at [savePath] (mobile
  /// and desktop only), reporting progress when the server sends a size.
  Future<void> download(
    String path,
    String savePath, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    CancelSignal? cancel,
    ProgressListener? onProgress,
  }) async {
    final (token, release) = _token(cancel);
    try {
      await _dio.download(
        path,
        savePath,
        queryParameters: query,
        options: Options(headers: headers),
        cancelToken: token,
        onReceiveProgress: _listener(onProgress),
      );
    } finally {
      release();
    }
  }

  Future<T> _send<T>(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    String? contentType,
    Duration? sendTimeout,
    CancelSignal? cancel,
    ProgressListener? onSendProgress,
    ProgressListener? onReceiveProgress,
  }) async {
    final (token, release) = _token(cancel);
    try {
      final response = await _dio.request<T>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: headers,
          contentType: contentType,
          sendTimeout: sendTimeout,
        ),
        cancelToken: token,
        onSendProgress: _listener(onSendProgress),
        onReceiveProgress: _listener(onReceiveProgress),
      );
      return response.data as T;
    } finally {
      release();
    }
  }

  static Future<MultipartFile> _part(LocalFile file) async {
    final mimeType = file.mimeType;
    final type = mimeType == null ? null : DioMediaType.parse(mimeType);
    final bytes = file.bytes;
    if (bytes != null) {
      return MultipartFile.fromBytes(
        bytes,
        filename: file.name,
        contentType: type,
      );
    }
    return MultipartFile.fromFile(
      file.path!,
      filename: file.name,
      contentType: type,
    );
  }

  /// A Dio token that [signal] cancels, and the function that detaches it
  /// once the request ends.
  static (CancelToken?, void Function()) _token(CancelSignal? signal) {
    if (signal == null) return (null, _noop);
    final token = CancelToken();
    return (token, signal.onCancel(token.cancel));
  }

  static void _noop() {}

  /// Dio reports every chunk (hundreds for one photo): pass on only a new
  /// percent, or every 64 KB while the total is unknown, so a cubit emits
  /// at most about 100 states per transfer.
  static ProgressCallback? _listener(ProgressListener? listener) {
    if (listener == null) return null;
    var lastPercent = -1;
    var lastSent = -_unknownTotalStep;
    return (sent, total) {
      final progress = TransferProgress(sent, total);
      final percent = progress.percent;
      // The end always goes through: 99.6% already rounds to 100.
      if (!progress.isDone) {
        if (percent != null) {
          if (percent == lastPercent) return;
        } else if (sent - lastSent < _unknownTotalStep) {
          return;
        }
      }
      lastPercent = percent ?? lastPercent;
      lastSent = sent;
      listener(progress);
    };
  }

  static const int _unknownTotalStep = 64 * 1024;
}

/// An [ApiClient] whose requests never carry the user's token and never
/// trigger a token refresh: sign-in, sign-up, password reset, the refresh
/// call itself. Inject it where the session must stay out of the request.
class PublicApiClient extends ApiClient {
  const PublicApiClient(super.dio);
}
