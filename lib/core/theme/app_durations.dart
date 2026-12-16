/// Motion timing. Micro-interactions use [fast], transitions [normal],
/// sequenced entrances (splash, onboarding) [entrance].
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration entrance = Duration(milliseconds: 900);
}
