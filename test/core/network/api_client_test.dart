import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ApiClient api;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.json({'url': 'https://cdn.test/a.png'}),
    );
    api = ApiClient(
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
    );
  });

  test('upload sends files and fields as multipart', () async {
    final json = await api.upload<Map<String, dynamic>>(
      '/documents',
      files: {
        'attachments': [
          LocalFile.fromBytes(
            Uint8List.fromList('hello'.codeUnits),
            name: 'a.txt',
            mimeType: 'text/plain',
          ),
          LocalFile.fromBytes(Uint8List(3), name: 'b.bin'),
        ],
      },
      fields: {
        'title': 'Report',
        'tags': ['x', 'y'],
      },
    );

    expect(json['url'], 'https://cdn.test/a.png');
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.contentType, startsWith('multipart/form-data'));
    final body = adapter.bodyText(0);
    expect(body, contains('name="title"'));
    expect(body, contains('Report'));
    expect('name="tags[]"'.allMatches(body), hasLength(2));
    expect(body, contains('filename="a.txt"'));
    expect(body, contains('content-type: text/plain'));
    expect(body, contains('hello'));
    expect(body, contains('filename="b.bin"'));
  });

  test('upload reports progress up to 100%', () async {
    final progress = <TransferProgress>[];

    await api.upload<Object?>(
      '/documents',
      files: {
        'file': [LocalFile.fromBytes(Uint8List(64 * 1024), name: 'big.bin')],
      },
      onProgress: progress.add,
    );

    expect(progress, isNotEmpty);
    expect(progress.last.isDone, isTrue);
    expect(progress.last.percent, 100);
    final fractions = [for (final p in progress) p.fraction!];
    expect(fractions, orderedEquals([...fractions]..sort()));
  });

  test('upload has no send time limit unless given one', () async {
    await api.upload<Object?>(
      '/big',
      files: {
        'file': [LocalFile.fromBytes(Uint8List(1), name: 'a.bin')],
      },
    );
    await api.upload<Object?>(
      '/big',
      files: {
        'file': [LocalFile.fromBytes(Uint8List(1), name: 'a.bin')],
      },
      sendTimeout: const Duration(minutes: 2),
    );

    expect(adapter.requests[0].sendTimeout, Duration.zero);
    expect(adapter.requests[1].sendTimeout, const Duration(minutes: 2));
  });

  test('progress arrives once per percent, not once per chunk', () async {
    final progress = <TransferProgress>[];

    await api.upload<Object?>(
      '/big',
      files: {
        'file': [LocalFile.fromBytes(Uint8List(1024 * 1024), name: 'a.bin')],
      },
      onProgress: progress.add,
    );

    expect(progress.length, lessThanOrEqualTo(102));
    expect(progress.last.isDone, isTrue);
  });

  test('upload uses the given method', () async {
    await api.upload<Object?>(
      '/me/avatar',
      method: 'PUT',
      files: {
        'avatar': [LocalFile.fromBytes(Uint8List(1), name: 'a.jpg')],
      },
    );

    expect(adapter.requests.single.method, 'PUT');
  });

  test('sendForm sends multipart fields without files', () async {
    await api.sendForm<Object?>(
      '/feedback',
      fields: {'rating': 5, 'comment': 'Great'},
    );

    final request = adapter.requests.single;
    expect(request.contentType, startsWith('multipart/form-data'));
    expect(adapter.bodyText(0), contains('name="comment"'));
    expect(adapter.bodyText(0), contains('Great'));
  });

  test('sendForm can URL-encode the fields', () async {
    await api.sendForm<Object?>(
      '/oauth/token',
      fields: {'grant_type': 'password', 'username': 'emily'},
      urlEncoded: true,
    );

    final request = adapter.requests.single;
    expect(request.contentType, Headers.formUrlEncodedContentType);
    expect(adapter.bodyText(0), 'grant_type=password&username=emily');
  });

  test('get passes the query and returns the decoded body', () async {
    final json = await api.get<Map<String, dynamic>>(
      '/items',
      query: {'limit': 10},
      headers: {'X-Trace': '1'},
    );

    expect(json, {'url': 'https://cdn.test/a.png'});
    final request = adapter.requests.single;
    expect(request.uri.toString(), 'https://api.test/items?limit=10');
    expect(request.headers['X-Trace'], '1');
  });

  test('a cancelled signal stops the request', () async {
    final signal = CancelSignal()..cancel();

    await expectLater(
      api.get<Object?>('/items', cancel: signal),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );
  });

  group('TransferProgress', () {
    test('gives a fraction and a percent when the total is known', () {
      const progress = TransferProgress(25, 100);

      expect(progress.fraction, 0.25);
      expect(progress.percent, 25);
      expect(progress.isDone, isFalse);
    });

    test('has no fraction while the total is unknown', () {
      const progress = TransferProgress(25, -1);

      expect(progress.fraction, isNull);
      expect(progress.percent, isNull);
    });
  });
}
