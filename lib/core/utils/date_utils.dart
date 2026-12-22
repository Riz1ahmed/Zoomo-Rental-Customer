import 'package:intl/intl.dart';

/// Compare calendar days, independently of daylight saving time.
int calendarDaysUntil(DateTime target, DateTime now) =>
    DateTime.utc(target.year, target.month, target.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;

String monthLabel(String month) {
  final parsed = DateTime.tryParse('$month-01');
  return parsed == null ? month : DateFormat('MMMM yyyy').format(parsed);
}
