import '../../../../core/utils/date_boundaries.dart';

enum ReportsTimeframe {
  thisMonth,
  lastMonth,
  last3Months,
  yearToDate,
  custom;

  String get label {
    switch (this) {
      case ReportsTimeframe.thisMonth:
        return 'This Month';
      case ReportsTimeframe.lastMonth:
        return 'Last Month';
      case ReportsTimeframe.last3Months:
        return 'Last 3 Months';
      case ReportsTimeframe.yearToDate:
        return 'Year-to-Date';
      case ReportsTimeframe.custom:
        return 'Custom';
    }
  }

  DateRange computeRange({
    DateTime? now,
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final current = now ?? DateTime.now();

    switch (this) {
      case ReportsTimeframe.thisMonth:
        return DateBoundaries.localMonthRange(current.year, current.month);

      case ReportsTimeframe.lastMonth:
        final start = DateTime(current.year, current.month - 1, 1);
        final end = DateTime(current.year, current.month, 0, 23, 59, 59, 999);
        return DateRange(start: start, end: end);

      case ReportsTimeframe.last3Months:
        final start = DateTime(current.year, current.month - 2, 1);
        final end = DateTime(current.year, current.month + 1, 0, 23, 59, 59, 999);
        return DateRange(start: start, end: end);

      case ReportsTimeframe.yearToDate:
        final start = DateTime(current.year, 1, 1);
        final end = DateTime(current.year, current.month + 1, 0, 23, 59, 59, 999);
        return DateRange(start: start, end: end);

      case ReportsTimeframe.custom:
        final start = customStart != null
            ? DateBoundaries.startOfLocalDay(customStart)
            : DateTime(current.year, current.month, 1);
        final end = customEnd != null
            ? DateBoundaries.endOfLocalDay(customEnd)
            : DateTime(current.year, current.month + 1, 0, 23, 59, 59, 999);
        return DateRange(start: start, end: end);
    }
  }
}
