import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum Period { today, week, month, custom, none }

class PeriodProvider with ChangeNotifier {
  Period _selectedPeriod = Period.none;
  DateTimeRange? _selectedDateRange; // Initialize as null

  Period get selectedPeriod => _selectedPeriod;
  DateTimeRange? get selectedDateRange => _selectedDateRange;

  String get formattedStartDate => _selectedDateRange != null
      ? DateFormat('yyyy-MM-dd').format(_selectedDateRange!.start)
      : '';
  String get formattedEndDate => _selectedDateRange != null
      ? DateFormat('yyyy-MM-dd').format(_selectedDateRange!.end)
      : '';

  void setPeriod(Period period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;

    final now = DateTime.now();
    switch (period) {
      case Period.today:
        _selectedDateRange = DateTimeRange(
          start: DateTime(now.year, now.month, now.day),
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
        break;
      case Period.week:
        _selectedDateRange = DateTimeRange(
          start: now.subtract(const Duration(days: 7)),
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
        break;
      case Period.month:
        _selectedDateRange = DateTimeRange(
          start: now.subtract(const Duration(days: 30)),
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
        break;
      case Period.custom:
      case Period.none:
        _selectedDateRange = null; // Clear date range
        break;
    }
    notifyListeners();
  }

  void setCustomDateRange(DateTimeRange? range) {
    if (_selectedDateRange == range) return;
    _selectedPeriod = range != null ? Period.custom : Period.none;
    _selectedDateRange = range != null
        ? DateTimeRange(
            start:
                DateTime(range.start.year, range.start.month, range.start.day),
            end: DateTime(
                range.end.year, range.end.month, range.end.day, 23, 59, 59),
          )
        : null;
    notifyListeners();
  }
}
