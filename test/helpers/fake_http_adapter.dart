import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers Dio requests in tests without a network. [respond] receives each
/// request; every request is recorded in [requests], and a copy of its
/// headers as sent in [sentHeaders] (interceptors may change the options
/// object afterwards, when they resend it).
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.respond);

  final Future<ResponseBody> Function(RequestOptions options) respond;
  final List<RequestOptions> requests = [];
  final List<Map<String, dynamic>> sentHeaders = [];

  /// The bytes of each request body, read like a real adapter would (which
  /// is what reports upload progress).
  final List<Uint8List> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    sentHeaders.add(Map.of(options.headers));
    final body = BytesBuilder(copy: false);
    if (requestStream != null) {
      await requestStream.forEach(body.add);
    }
    bodies.add(body.takeBytes());
    final response = respond(options);
    if (cancelFuture == null) return response;
    // Like a real adapter, abort when the request is cancelled.
    return Future.any([
      response,
      cancelFuture.then<ResponseBody>(
        (_) => throw const SocketException('aborted'),
      ),
    ]);
  }

  /// A request body as text (form fields, JSON).
  String bodyText(int index) => latin1.decode(bodies[index]);

  @override
  void close({bool force = false}) {}

  static ResponseBody json(Object body, {int status = 200}) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
}
