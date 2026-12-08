import 'package:intl/intl.dart';

/// Date helpers. All "days" are local calendar dates with the time stripped.
abstract final class Dates {
  static const locale = 'pt_BR';

  static DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime today([DateTime? now]) => dayOf(now ?? DateTime.now());

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Calendar-day difference, immune to DST (computed in UTC).
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Stable storage key, e.g. `2026-11-30`.
  static String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime parseKey(String key) {
    final p = key.split('-');
    return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  }

  /// Monday-based start of week.
  static DateTime startOfWeek(DateTime d) =>
      addDays(dayOf(d), -(d.weekday - DateTime.monday));

  static String weekdayLetter(int weekday) =>
      const ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'][weekday - 1];

  static String weekdayShort(int weekday) =>
      const ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'][weekday - 1];

  static String weekdayLong(int weekday) => const [
    'segunda',
    'terça',
    'quarta',
    'quinta',
    'sexta',
    'sábado',
    'domingo',
  ][weekday - 1];

  static String monthShort(int month) => const [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ][month - 1];

  /// "08:30" for minutes after midnight.
  static String clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  /// "12 de nov"
  static String dayMonth(DateTime d) => '${d.day} de ${monthShort(d.month)}';

  static String heroDate(DateTime d) {
    final s = DateFormat("EEEE, d 'de' MMMM", locale).format(d);
    return s[0].toUpperCase() + s.substring(1);
  }

  static String relative(DateTime d, {DateTime? now}) {
    final diff = daysBetween(today(now), d);
    return switch (diff) {
      0 => 'Hoje',
      1 => 'Amanhã',
      -1 => 'Ontem',
      > 1 && < 7 => _cap(DateFormat('EEEE', locale).format(d)),
      < -1 && > -7 => 'Há ${-diff} dias',
      _ => DateFormat('d MMM', locale).format(d),
    };
  }

  static String _cap(String s) => s[0].toUpperCase() + s.substring(1);

  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h < 5) return 'Boa madrugada';
    if (h < 12) return 'Bom dia';
    if (h < 18) return 'Boa tarde';
    return 'Boa noite';
  }
}
