// Format teks tanggal dan waktu Klima, Bahasa Indonesia, tanpa paket intl.
// Contoh dari Figma: "Sab, 7 Nov · 07.30–10.30", "SAB, 31 OKT", "Mulai 9 hari lagi".

import '../widgets/elements/klima_date.dart';

abstract final class KlimaFormat {
  /// Senin = 1 (DateTime.monday) ... Minggu = 7.
  static const List<String> weekdaysShort = [
    'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', //
  ];

  static const List<String> weekdaysLong = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu', //
  ];

  /// Huruf kolom kalender, Senin dulu (Figma 38:497: S S R K J S M).
  static const List<String> weekdayLetters = [
    'S',
    'S',
    'R',
    'K',
    'J',
    'S',
    'M',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// "Sab".
  static String weekdayShort(DateTime d) => weekdaysShort[d.weekday - 1];

  /// "Nov" (bulan singkat, huruf awal kapital).
  static String monthShort(DateTime d) {
    final m = KlimaDateText.monthShort(d);
    return m[0] + m.substring(1).toLowerCase();
  }

  /// "07.30" (jam Indonesia memakai titik).
  static String time(DateTime d) => '${_two(d.hour)}.${_two(d.minute)}';

  /// "07.30–10.30".
  static String timeRange(DateTime start, DateTime end) =>
      '${time(start)}–${time(end)}';

  /// "7 Nov".
  static String dayMonth(DateTime d) => '${d.day} ${monthShort(d)}';

  /// "Sab, 7 Nov".
  static String weekdayDayMonth(DateTime d) =>
      '${weekdayShort(d)}, ${dayMonth(d)}';

  /// "SAB, 31 OKT" (label kapital di banner).
  static String bannerDate(DateTime d) => weekdayDayMonth(d).toUpperCase();

  /// "Sab, 7 Nov · 07.30–10.30".
  static String eventWhen(DateTime start, DateTime end) =>
      '${weekdayDayMonth(start)} · ${timeRange(start, end)}';

  /// "Oktober 2026".
  static String monthYear(DateTime d) =>
      '${KlimaDateText.monthsLong[d.month - 1]} ${d.year}';

  /// "OKT 2026".
  static String monthYearCaps(DateTime d) =>
      '${KlimaDateText.monthShort(d)} ${d.year}';

  /// Selisih hari kalender dari [now] ke [d] (bukan 24 jam).
  static int daysUntil(DateTime d, DateTime now) =>
      dateOnly(d).difference(dateOnly(now)).inDays;

  /// "Mulai 9 hari lagi", "Mulai besok", "Hari ini", "Selesai".
  static String startsIn(DateTime start, DateTime end, DateTime now) {
    if (!end.isAfter(now)) return 'Selesai';
    if (!start.isAfter(now)) return 'Sedang berlangsung';
    final days = daysUntil(start, now);
    return switch (days) {
      0 => 'Hari ini',
      1 => 'Mulai besok',
      _ => 'Mulai $days hari lagi',
    };
  }

  /// Event dianggap "Segera" bila mulai dalam 3 hari (Figma: tag merah "Segera"
  /// muncul pada event 2 hari lagi, tidak pada 9 hari lagi).
  static bool isSoon(DateTime start, DateTime now) {
    final days = daysUntil(start, now);
    return days >= 0 && days <= 3;
  }
}
