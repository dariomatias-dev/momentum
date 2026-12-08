/// Date math and short pt-BR labels used by the calendar charts.
abstract final class Calendar {
  static DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// Monday of [d]'s week.
  static DateTime startOfWeek(DateTime d) =>
      addDays(dayOf(d), -(d.weekday - DateTime.monday));

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String weekdayShort(int weekday) =>
      const ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'][weekday - 1];

  static String monthShort(int month) => const [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ][month - 1];
}
