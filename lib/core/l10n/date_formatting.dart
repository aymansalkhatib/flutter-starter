import 'package:flutter/widgets.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:intl/intl.dart';

/// Locale-aware dates for the UI, in the device's time zone. Widgets never
/// show `DateTime.toString()`.
///
/// ```dart
/// Text(context.formatDate(order.createdAt))      // Dec 16, 2026 / ١٦ ديسمبر ٢٠٢٦
/// Text(context.formatRelative(review.date))      // 5 minutes ago / منذ 5 دقائق
/// ```
extension DateFormatting on BuildContext {
  String formatDate(DateTime date) =>
      DateFormat.yMMMd(_localeTag).format(date.toLocal());

  String formatTime(DateTime time) =>
      DateFormat.jm(_localeTag).format(time.toLocal());

  String formatDateTime(DateTime dateTime) =>
      DateFormat.yMMMd(_localeTag).add_jm().format(dateTime.toLocal());

  /// "just now", "5 minutes ago", "3 days ago"; the date after a week.
  String formatRelative(DateTime date, {DateTime? now}) {
    final l10n = AppLocalizations.of(this);
    final elapsed = (now ?? DateTime.now()).difference(date);
    if (elapsed.inMinutes < 1) return l10n.timeJustNow;
    if (elapsed.inHours < 1) return l10n.timeMinutesAgo(elapsed.inMinutes);
    if (elapsed.inDays < 1) return l10n.timeHoursAgo(elapsed.inHours);
    if (elapsed.inDays < 7) return l10n.timeDaysAgo(elapsed.inDays);
    return formatDate(date);
  }

  String get _localeTag => Localizations.localeOf(this).toLanguageTag();
}
