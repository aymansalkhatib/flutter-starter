import 'dart:async';

import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/pagination/page_request.dart';
import 'package:flutter_starter/core/pagination/pagination_controller.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Answers each request from [pages] (index = page - 1) and records it.
  late List<PageRequest> requests;
  late List<PaginationState<int>> emitted;
  late List<Result<PageResult<int>>> pages;

  PaginationController<int> controller({
    int pageSize = 2,
    Object Function(int)? keyOf,
  }) => PaginationController<int>(
    pageSize: pageSize,
    keyOf: keyOf,
    fetchPage: (request) async {
      requests.add(request);
      return pages[request.page - 1];
    },
  );

  Result<PageResult<int>> page(
    List<int> items, {
    bool more = true,
    int? total,
    String? cursor,
  }) => Ok(
    PageResult(items: items, hasMore: more, total: total, nextCursor: cursor),
  );

  setUp(() {
    requests = [];
    emitted = [];
    pages = [];
  });

  test('refresh loads the first page', () async {
    pages = [
      page([1, 2], total: 5),
    ];
    final list = controller();

    await list.refresh(emitted.add);

    expect(emitted.map((s) => s.status), [
      ViewStatus.loading,
      ViewStatus.success,
    ]);
    expect(list.state.items, [1, 2]);
    expect(list.state.hasMore, isTrue);
    expect(list.state.total, 5);
    expect(requests.single, const PageRequest(page: 1, offset: 0, limit: 2));
  });

  test('loadNextPage appends and asks with page, offset and cursor', () async {
    pages = [
      page([1, 2], cursor: 'c1'),
      page([3], more: false),
    ];
    final list = controller();
    await list.refresh(emitted.add);

    await list.loadNextPage(emitted.add);

    expect(list.state.items, [1, 2, 3]);
    expect(list.state.hasMore, isFalse);
    expect(list.state.nextPageStatus, ViewStatus.success);
    expect(
      requests.last,
      const PageRequest(page: 2, offset: 2, limit: 2, cursor: 'c1'),
    );
  });

  test('loadNextPage is ignored before the first page, while loading, '
      'and after the last page', () async {
    final first = Completer<Result<PageResult<int>>>();
    var calls = 0;
    final list = PaginationController<int>(
      pageSize: 2,
      fetchPage: (request) {
        calls++;
        return request.isFirst ? first.future : Future.value(page([3]));
      },
    );

    await list.loadNextPage(emitted.add); // nothing loaded yet
    final refreshing = list.refresh(emitted.add);
    await list.loadNextPage(emitted.add); // first page still loading
    first.complete(page([1, 2], more: false));
    await refreshing;
    await list.loadNextPage(emitted.add); // no more pages

    expect(calls, 1);
  });

  test('a page that arrives after a refresh started is dropped', () async {
    final slowSecondPage = Completer<Result<PageResult<int>>>();
    var firstPages = 0;
    final list = PaginationController<int>(
      pageSize: 2,
      fetchPage: (request) {
        if (request.isFirst) {
          firstPages++;
          return Future.value(page(firstPages == 1 ? [1, 2] : [10, 20]));
        }
        return slowSecondPage.future;
      },
    );
    await list.refresh(emitted.add);

    final loadingMore = list.loadNextPage(emitted.add);
    await list.refresh(emitted.add);
    slowSecondPage.complete(page([3, 4]));
    await loadingMore;

    expect(list.state.items, [10, 20]);
    expect(list.state.nextPageStatus, ViewStatus.initial);
  });

  test('reset drops the page that is still loading', () async {
    final slow = Completer<Result<PageResult<int>>>();
    final list = PaginationController<int>(fetchPage: (_) => slow.future);

    final loading = list.refresh(emitted.add);
    list.reset(emitted.add);
    slow.complete(page([1]));
    await loading;

    expect(list.state, const PaginationState<int>());
    expect(emitted.last, const PaginationState<int>());
  });

  test('keyOf drops items a page repeats', () async {
    pages = [
      page([1, 2]),
      page([2, 3]),
    ];
    final list = controller(keyOf: (item) => item);
    await list.refresh(emitted.add);

    await list.loadNextPage(emitted.add);

    expect(list.state.items, [1, 2, 3]);
  });

  test('a failed refresh keeps the items and records the failure', () async {
    pages = [
      page([1, 2]),
    ];
    final list = controller();
    await list.refresh(emitted.add);
    pages = [const Err(NetworkFailure())];

    await list.refresh(emitted.add);

    expect(list.state.status, ViewStatus.failure);
    expect(list.state.items, [1, 2]);
    expect(list.state.failure, const NetworkFailure());
    expect(list.state.hasFailedEmpty, isFalse);
  });

  test('a failed next page waits for retry, then loads it', () async {
    pages = [
      page([1, 2]),
      const Err(TimeoutFailure()),
    ];
    final list = controller();
    await list.refresh(emitted.add);
    await list.loadNextPage(emitted.add);
    expect(list.state.nextPageStatus, ViewStatus.failure);

    await list.loadNextPage(emitted.add); // scrolling does not retry
    expect(requests, hasLength(2));

    pages[1] = page([3], more: false);
    await list.retry(emitted.add);

    expect(requests, hasLength(3));
    expect(list.state.items, [1, 2, 3]);
    expect(list.state.nextPageStatus, ViewStatus.success);
  });

  test('retry reloads the first page when that is what failed', () async {
    pages = [const Err(NetworkFailure())];
    final list = controller();
    await list.refresh(emitted.add);
    expect(list.state.hasFailedEmpty, isTrue);

    pages = [
      page([1]),
    ];
    await list.retry(emitted.add);

    expect(list.state.items, [1]);
  });

  test('a cancelled request shows no error', () async {
    pages = [const Err(CancelledFailure())];
    final list = controller();

    await list.refresh(emitted.add);

    expect(list.state.status, ViewStatus.initial);
    expect(list.state.failure, isNull);
  });

  test(
    'an empty page ends the list even if the API says there is more',
    () async {
      pages = [page([])];
      final list = controller();

      await list.refresh(emitted.add);

      expect(list.state.hasMore, isFalse);
      expect(list.state.isEmpty, isTrue);
    },
  );

  test('update edits the loaded items', () async {
    pages = [
      page([1, 2, 3]),
    ];
    final list = controller(pageSize: 3);
    await list.refresh(emitted.add);

    list.update(emitted.add, (items) => [...items]..remove(2));

    expect(list.state.items, [1, 3]);
    expect(emitted.last.items, [1, 3]);
  });
}
