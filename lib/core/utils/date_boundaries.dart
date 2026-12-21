import 'package:equatable/equatable.dart';

/// Pure Dart date range value object (replaces Flutter's Material `DateTimeRange`
/// in domain and data layers).
class DateRange extends Equatable {
  final DateTime start;
  final DateTime end;

  const DateRange({
    required this.start,
    required this.end,
  });

  Duration get duration => end.difference(start);

  @override
  List<Object?> get props => [start, end];
}

/// Centralized timezone-safe calendar boundary calculations.
///
/// Architectural convention (ADR 0008):
/// - All timestamps are persisted in SQLite as UTC epoch milliseconds.
/// - All calendar boundaries (day grouping, monthly budgets, report timeframes,
///   and filter ranges) are computed in the user's **local** timezone and
///   converted to UTC epoch milliseconds when querying SQLite.
/// - All dates are displayed via `date.toLocal()`.
abstract final class DateBoundaries {
  /// Returns the local start (`00:00:00.000`) and end (`23:59:59.999`) of
  /// the given calendar [year] and [month].
  static DateRange localMonthRange(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59, 999);
    return DateRange(start: start, end: end);
  }

  /// Returns local midnight (`00:00:00.000`) for [date] converted to local time.
  static DateTime startOfLocalDay(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Returns local end-of-day (`23:59:59.999`) for [date] converted to local time.
  static DateTime endOfLocalDay(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day, 23, 59, 59, 999);
  }

  /// Returns the local calendar day key (`DateTime(year, month, day)`) for grouping.
  static DateTime localDayKey(DateTime date) => startOfLocalDay(date);
}
