import 'package:material_ui/material_ui.dart';

/// Calls [onLoadMore] when less than [screensAhead] screen heights of
/// content remain below the visible part of the scroll view in [child],
/// and when the content is too short to scroll at all.
///
/// It fires often, on purpose: `PaginationController.loadNextPage` ignores
/// the calls that cannot load anything (a page loading, no more pages, a
/// failed page waiting for retry).
///
/// ```dart
/// AppInfiniteScroll(
///   onLoadMore: cubit.loadMore,
///   child: CustomScrollView(slivers: [..., AppLoadMoreFooter(...)]),
/// )
/// ```
class AppInfiniteScroll extends StatelessWidget {
  const AppInfiniteScroll({
    required this.onLoadMore,
    required this.child,
    this.screensAhead = 1.5,
    super.key,
  });

  final VoidCallback onLoadMore;
  final Widget child;

  /// How early the next page starts loading, in screen heights: raise it
  /// for slow networks or fast scrolling.
  final double screensAhead;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) _check(notification.metrics);
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.depth == 0) _check(notification.metrics);
          return false;
        },
        child: child,
      ),
    );
  }

  void _check(ScrollMetrics metrics) {
    final remaining = metrics.extentAfter;
    if (metrics.axis == Axis.vertical &&
        remaining < metrics.viewportDimension * screensAhead) {
      onLoadMore();
    }
  }
}
