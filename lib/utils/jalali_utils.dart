import 'package:shamsi_date/shamsi_date.dart';
import '../theme/app_theme.dart';

class JalaliUtils {
  JalaliUtils._();

  static const List<String> monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const List<String> weekdayNames = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];

  static const List<String> weekdayShort = [
    'ش',
    'ی',
    'د',
    'س',
    'چ',
    'پ',
    'ج',
  ];

  static String todayKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return dateKey(dt);
  }

  static String dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static int daysBetween(String startKey, String endKey) {
    final s = parseDateKey(startKey);
    final e = parseDateKey(endKey);
    final sUtc = DateTime.utc(s.year, s.month, s.day);
    final eUtc = DateTime.utc(e.year, e.month, e.day);
    return eUtc.difference(sUtc).inDays;
  }

  static String addDays(String key, int days) {
    final dt = parseDateKey(key);
    final next = DateTime(dt.year, dt.month, dt.day + days);
    return dateKey(next);
  }

  static Jalali toJalali(String key) {
    final dt = parseDateKey(key);
    return Jalali.fromDateTime(dt);
  }

  static String jalaliToKey(Jalali j) {
    return dateKey(j.toDateTime());
  }

  /// شنبه‌ها در shamsi_date دارای weekDay == 1 هستند
  static int persianWeekdayIndex(Jalali j) {
    return (j.weekDay - 1).clamp(0, 6);
  }

  static String formatFull(String key) {
    final j = toJalali(key);
    final wd = weekdayNames[persianWeekdayIndex(j)];
    final mName = monthNames[j.month - 1];
    return toPersianDigits('$wd ${j.day} $mName ${j.year}');
  }

  static String formatShort(String key) {
    final j = toJalali(key);
    final mName = monthNames[j.month - 1];
    return toPersianDigits('${j.day} $mName');
  }

  static String formatNumeric(String key) {
    final j = toJalali(key);
    final m = j.month.toString().padLeft(2, '0');
    final d = j.day.toString().padLeft(2, '0');
    return toPersianDigits('${j.year}/$m/$d');
  }

  static String formatMonthYear(Jalali j) {
    return toPersianDigits('${monthNames[j.month - 1]} ${j.year}');
  }

  static Jalali addMonths(Jalali j, int delta) {
    var totalMonths = (j.year * 12) + (j.month - 1) + delta;
    final year = totalMonths ~/ 12;
    final month = (totalMonths % 12) + 1;
    return Jalali(year, month, 1);
  }
}
