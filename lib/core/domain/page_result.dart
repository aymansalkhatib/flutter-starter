/// One page of a paginated list, as a repository returns it.
///
/// Repositories build it from the API's paging fields (`total`, `skip`,
/// `next`...), so `PaginationController` only needs [hasMore] to know
/// whether to ask for the next page. [total] is the size of the whole list
/// when the API says; [nextCursor] is for APIs that page with a cursor
/// (`?after=abc`).
final class PageResult<T> {
  const PageResult({
    required this.items,
    required this.hasMore,
    this.total,
    this.nextCursor,
  });

  final List<T> items;
  final bool hasMore;
  final int? total;
  final String? nextCursor;
}
