/// The page `PaginationController` asks for, in every form an API may
/// want: a page number (`?page=3`), an offset (`?skip=20`) or a cursor
/// (`?after=abc`). The fetcher uses the one its API understands.
final class PageRequest {
  const PageRequest({
    required this.page,
    required this.offset,
    required this.limit,
    this.cursor,
  });

  /// 1 for the first page.
  final int page;

  /// Items loaded before this page.
  final int offset;

  /// Items per page.
  final int limit;

  /// `PageResult.nextCursor` of the previous page; null for the first.
  final String? cursor;

  bool get isFirst => page == 1;

  @override
  bool operator ==(Object other) =>
      other is PageRequest &&
      other.page == page &&
      other.offset == offset &&
      other.limit == limit &&
      other.cursor == cursor;

  @override
  int get hashCode => Object.hash(page, offset, limit, cursor);

  @override
  String toString() =>
      'PageRequest(page: $page, offset: $offset, limit: $limit'
      '${cursor == null ? '' : ', cursor: $cursor'})';
}
