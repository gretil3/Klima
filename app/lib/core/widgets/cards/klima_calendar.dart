// Kalender bulanan (Figma 38:493 "Calendar", 358 x 328: hadir · terdaftar ·
// hari ini). Minggu dimulai Senin (kolom S S R K J S M). Isi diukur dari gambar
// acuan 02-inti (kuota Figma habis).

import 'package:material_ui/material_ui.dart';

import '../../format/klima_format.dart';
import '../../theme/theme.dart';
import '../buttons/klima_buttons.dart';
import '../elements/klima_date.dart';
import 'klima_cards.dart';

class KlimaCalendar extends StatelessWidget {
  const KlimaCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.attended,
    required this.registered,
    required this.onPrevious,
    required this.onNext,
  });

  /// Hari mana pun di bulan yang ditampilkan.
  final DateTime month;
  final DateTime today;

  /// Hari hadir (lingkaran forest penuh).
  final Set<DateTime> attended;

  /// Hari terdaftar (lime + garis putus-putus).
  final Set<DateTime> registered;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  static const double cell = 36;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1; // Senin = 0
    final rows = ((leading + daysInMonth) / 7).ceil();
    final todayOnly = KlimaFormat.dateOnly(today);

    return KlimaCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    KlimaFormat.monthYear(month),
                    style: KlimaTypography.section.copyWith(
                      color: KlimaColors.forest,
                    ),
                  ),
                ),
              ),
              KlimaIconButton(
                icon: KlimaIcons.caretLeft,
                semanticLabel: 'Bulan sebelumnya',
                onPressed: onPrevious,
              ),
              const SizedBox(width: 10),
              KlimaIconButton(
                icon: KlimaIcons.caretRight,
                semanticLabel: 'Bulan berikutnya',
                onPressed: onNext,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final l in KlimaFormat.weekdayLetters)
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      l,
                      textAlign: TextAlign.center,
                      style: KlimaTypography.caption.copyWith(
                        color: KlimaColors.greenSoft,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var r = 0; r < rows; r++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final day = r * 7 + c - leading + 1;
                          if (day < 1 || day > daysInMonth) {
                            return const SizedBox(height: cell);
                          }
                          final date = DateTime(month.year, month.month, day);
                          return _Day(
                            date: date,
                            attended: attended.contains(date),
                            registered: registered.contains(date),
                            today: date == todayOnly,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          const ExcludeSemantics(
            child: Row(
              children: [
                _Legend(kind: _DayKind.attended, label: 'Hadir'),
                SizedBox(width: 14),
                _Legend(kind: _DayKind.registered, label: 'Terdaftar'),
                SizedBox(width: 14),
                _Legend(kind: _DayKind.today, label: 'Hari ini'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _DayKind { plain, attended, registered, today }

class _Day extends StatelessWidget {
  const _Day({
    required this.date,
    required this.attended,
    required this.registered,
    required this.today,
  });

  final DateTime date;
  final bool attended;
  final bool registered;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final kind = attended
        ? _DayKind.attended
        : registered
        ? _DayKind.registered
        : today
        ? _DayKind.today
        : _DayKind.plain;
    final status = [
      if (attended) 'hadir',
      if (registered) 'terdaftar',
      if (today) 'hari ini',
    ].join(', ');
    return Semantics(
      label: KlimaDateText.spoken(date) + (status.isEmpty ? '' : ', $status'),
      excludeSemantics: true,
      child: Center(
        child: _Dot(
          kind: kind,
          size: KlimaCalendar.cell,
          child: Text(
            '${date.day}',
            style: KlimaTypography.meta.copyWith(
              fontSize: 14,
              color: kind == _DayKind.attended
                  ? KlimaColors.surface
                  : KlimaColors.forest,
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.kind, required this.size, this.child});

  final _DayKind kind;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final box = SizedBox.square(
      dimension: size,
      child: Center(child: child),
    );
    return switch (kind) {
      _DayKind.plain => box,
      _DayKind.attended => DecoratedBox(
        decoration: const BoxDecoration(
          color: KlimaColors.forest,
          shape: BoxShape.circle,
        ),
        child: box,
      ),
      _DayKind.today => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: KlimaColors.forest,
            width: KlimaStroke.outline,
          ),
        ),
        child: box,
      ),
      _DayKind.registered => CustomPaint(
        painter: const _DashedCirclePainter(),
        child: box,
      ),
    };
  }
}

/// Lingkaran lime dengan garis forest putus-putus (hari terdaftar).
class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = KlimaColors.lime);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = KlimaColors.forest;
    final rect = Rect.fromCircle(center: c, radius: r - 0.75);
    const dashes = 12;
    const sweep = 2 * 3.141592653589793 / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, stroke);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) => false;
}

class _Legend extends StatelessWidget {
  const _Legend({required this.kind, required this.label});

  final _DayKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(kind: kind, size: 14),
        const SizedBox(width: 6),
        Text(
          label,
          style: KlimaTypography.meta.copyWith(
            fontSize: 12,
            color: KlimaColors.forest,
          ),
        ),
      ],
    );
  }
}
