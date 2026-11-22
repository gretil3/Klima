// Elemen tanggal. Sumber: Figma section 36:298 "Date, emblem, people".
// Bulan ditulis singkat dalam bahasa Indonesia, huruf kapital (OKT, NOV, ...).
// Pembaca layar membaca tanggal lengkap ("31 Oktober 2026").

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Nama bulan Indonesia. Sengaja tanpa paket intl (cukup 12 nama).
abstract final class KlimaDateText {
  static const List<String> monthsShort = [
    'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN', //
    'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES',
  ];

  static const List<String> monthsLong = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  /// "OKT".
  static String monthShort(DateTime d) => monthsShort[d.month - 1];

  /// "07".
  static String day2(DateTime d) => d.day.toString().padLeft(2, '0');

  /// "31 Oktober 2026" untuk pembaca layar.
  static String spoken(DateTime d) =>
      '${d.day} ${monthsLong[d.month - 1]} ${d.year}';
}

/// Tile tanggal 46 x 50, lime, radius 12, bulan 12/900 di atas angka 20/900.
/// Figma 36:305 ("OKT 31"), 36:308 ("NOV 07").
class KlimaDateTile extends StatelessWidget {
  const KlimaDateTile({super.key, required this.date});

  final DateTime date;

  static const Size size = Size(46, 50);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: KlimaDateText.spoken(date),
      excludeSemantics: true,
      child: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          color: KlimaColors.lime,
          borderRadius: KlimaRadii.tileAll,
        ),
        child: _MonthDay(date: date, dayStyle: KlimaTypography.dateDay),
      ),
    );
  }
}

/// Potongan tanggal di sisi kiri kartu tiket, 64 x 84, sudut kiri radius 18.
/// [highlighted] true = lime (event terdekat), false = mint (event lain).
/// Bulan 12/900 di atas angka 24/900. Figma 36:315 (lime), 36:318 (mint).
class KlimaTicketDateStrip extends StatelessWidget {
  const KlimaTicketDateStrip({
    super.key,
    required this.date,
    this.highlighted = true,
  });

  final DateTime date;
  final bool highlighted;

  static const Size size = Size(64, 84);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: KlimaDateText.spoken(date),
      excludeSemantics: true,
      child: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          color: highlighted ? KlimaColors.lime : KlimaColors.mintShard1,
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(KlimaRadii.card),
          ),
        ),
        child: _MonthDay(
          date: date,
          dayStyle: KlimaTypography.dateDayLarge,
          gap: 2,
        ),
      ),
    );
  }
}

class _MonthDay extends StatelessWidget {
  const _MonthDay({required this.date, required this.dayStyle, this.gap = 0});

  final DateTime date;
  final TextStyle dayStyle;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          KlimaDateText.monthShort(date),
          style: KlimaTypography.caption.copyWith(color: KlimaColors.forest),
        ),
        SizedBox(height: gap),
        Text(
          KlimaDateText.day2(date),
          style: dayStyle.copyWith(color: KlimaColors.forest),
        ),
      ],
    );
  }
}
