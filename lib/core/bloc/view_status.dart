/// Lifecycle of one async operation inside a cubit state.
///
/// A state has one status field per operation: `status` for loading the
/// screen, `submitStatus` for a form submission, and so on. Data fields stay
/// next to it, so a refresh keeps showing the previous data.
enum ViewStatus {
  initial,
  loading,
  success,
  failure;

  bool get isInitial => this == ViewStatus.initial;
  bool get isLoading => this == ViewStatus.loading;
  bool get isSuccess => this == ViewStatus.success;
  bool get isFailure => this == ViewStatus.failure;
}
