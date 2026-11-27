import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../data/models.dart';

String tr(BuildContext c, String fa, String en) => isFa(c) ? fa : en;
bool isFa(BuildContext c) => Localizations.localeOf(c).languageCode == 'fa';
String digits(BuildContext c, Object value) {
  final text = value.toString();
  return isFa(c)
      ? text.replaceAllMapped(
          RegExp('[0-9]'),
          (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)],
        )
      : text;
}

String latinDigits(String value) =>
    value.replaceAllMapped(RegExp('[۰-۹٠-٩]'), (m) {
      final code = m[0]!.codeUnitAt(0);
      return (code >= 0x6f0 ? code - 0x6f0 : code - 0x660).toString();
    });

const _persianMonths = [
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
const _englishMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _persianDays = [
  'شنبه',
  'یکشنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
];
const _englishDays = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

String weekDay(BuildContext c, int day, {bool short = false}) => isFa(c)
    ? (short ? ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'][day] : _persianDays[day])
    : _englishDays[day];
String clock(BuildContext c, int mins) => digits(
  c,
  '${(mins ~/ 60).toString().padLeft(2, '0')}:${(mins % 60).toString().padLeft(2, '0')}',
);
String dateText(
  BuildContext c,
  DateTime? d, {
  bool year = false,
  bool time = false,
  bool dayName = false,
}) {
  if (d == null) return '—';
  final j = Jalali.fromDateTime(d);
  final text = isFa(c)
      ? '${digits(c, j.day)} ${_persianMonths[j.month - 1]}${year ? ' ${digits(c, j.year)}' : ''}'
      : '${d.day} ${_englishMonths[d.month - 1]}${year ? ' ${d.year}' : ''}';
  return '${dayName ? '${weekDay(c, weekdayIndex(d))} ' : ''}$text${time ? ' • ${clock(c, d.hour * 60 + d.minute)}' : ''}';
}

String monthText(BuildContext c, DateTime d) {
  final j = Jalali.fromDateTime(d);
  return isFa(c)
      ? '${_persianMonths[j.month - 1]} ${digits(c, j.year)}'
      : '${_englishMonths[d.month - 1]} ${d.year}';
}

DateTime monthStart(BuildContext c, DateTime d, [int offset = 0]) {
  if (!isFa(c)) return DateTime(d.year, d.month + offset);
  final j = Jalali.fromDateTime(d);
  return Jalali(j.year, j.month, 1).addMonths(offset).toDateTime();
}

int monthDay(BuildContext c, DateTime d) =>
    isFa(c) ? Jalali.fromDateTime(d).day : d.day;
DateTime atTime(DateTime d, TimeOfDay time) =>
    DateTime(d.year, d.month, d.day, time.hour, time.minute);
String stamp(DateTime d) => d.toUtc().toIso8601String();
