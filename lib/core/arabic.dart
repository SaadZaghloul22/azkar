import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import '../l10n/lang.dart';

const _western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
const _eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Number text in the app language: Arabic-Indic digits in Arabic, Western digits otherwise.
String arNum(Object input) {
  var s = input.toString();
  if (!Lang.isAr) return s;
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(_western[i], _eastern[i]);
  }
  return s;
}

/// Always Arabic-Indic digits (for the mushaf page, which stays Arabic in every language).
String arDigits(Object input) {
  var s = input.toString();
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(_western[i], _eastern[i]);
  }
  return s;
}

final _tashkeel = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');

/// Normalises Arabic text for search: strips diacritics/tatweel and unifies letters.
String normalizeArabic(String s) {
  return s
      .replaceAll(_tashkeel, '')
      .replaceAll(RegExp('[إأآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll(RegExp(r'[﴿﴾۝ۚۖۗ،,.:؛]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

List<String> get hijriMonths => [
  tr('arabic_1'), tr('arabic_2'), tr('arabic_3'), tr('arabic_4'), tr('arabic_5'), tr('arabic_6'),
  tr('arabic_7'), tr('arabic_8'), tr('arabic_9'), tr('arabic_10'), tr('arabic_11'), tr('arabic_12'),
];

String hijriDateText(DateTime d) {
  final h = HijriCalendar.fromDate(d);
  return tr('arabic_13', [arNum(h.hDay), hijriMonths[h.hMonth - 1], arNum(h.hYear)]);
}

String gregorianDateText(DateTime d) {
  if (Lang.isAr) return arNum(DateFormat('EEEE، d MMMM y', 'ar').format(d));
  try {
    return DateFormat.yMMMMEEEEd(Lang.intlLocale).format(d);
  } catch (_) {
    return DateFormat.yMMMMEEEEd('en').format(d);
  }
}

/// Clock time: 12-hour with AM/PM in Arabic, English and Urdu, 24-hour elsewhere.
String timeText(DateTime d) {
  final m = d.minute.toString().padLeft(2, '0');
  switch (Lang.current) {
    case 'id':
    case 'tr':
    case 'fr':
      return '${d.hour.toString().padLeft(2, '0')}:$m';
  }
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final suffix = d.hour < 12 ? tr('arabic_14') : tr('arabic_15');
  // Urdu shows "5:43 AM" kept left-to-right inside its right-to-left text.
  if (Lang.current == 'ur') return '\u2066$h:$m $suffix\u2069';
  return arNum('$h:$m $suffix');
}

String durationText(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return arNum('${two(h)}:${two(m)}:${two(s)}');
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String timesText(int n) {
  if (n == 1) return tr('arabic_16');
  if (n == 2) return tr('arabic_17');
  if (n >= 3 && n <= 10) return tr('arabic_18', [arNum(n)]);
  return tr('arabic_19', [arNum(n)]);
}
