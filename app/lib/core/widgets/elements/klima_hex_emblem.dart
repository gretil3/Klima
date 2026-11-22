// Emblem heksagon low-poly dengan ikon di tengah. Sumber: Figma 36:325..36:365
// ("low-poly · 32 / 40 / 48 / 52").
//
// Digambar dengan CustomPainter dari geometri SVG Figma, bukan file gambar:
// heksagon beraturan berujung atas, jari-jari = setengah ukuran - 1, dibagi 6
// segitiga dari pusat; warna tiap segitiga dari [KlimaHexPalette]. Ukuran ikon
// = 40% ukuran emblem (32 -> 13, 40 -> 16, 48 -> 19, 52 -> 21, sama dengan Figma).

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

class KlimaHexEmblem extends StatelessWidget {
  const KlimaHexEmblem({
    super.key,
    required this.icon,
    this.size = 48,
    this.palette = KlimaHexPalette.lime,
    this.semanticLabel,
  });

  final IconData icon;

  /// Ukuran di Figma: 32, 40, 48, 52.
  final double size;
  final KlimaHexPalette palette;

  /// Arti emblem untuk pembaca layar (mis. "Kategori: daur ulang").
  /// null = hiasan, dilewati pembaca layar.
  final String? semanticLabel;

  /// Rasio ukuran ikon terhadap emblem.
  static const double iconRatio = 0.4;

  @override
  Widget build(BuildContext context) {
    final emblem = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _HexPainter(palette.facets),
        child: Center(
          child: Icon(
            icon,
            size: (size * iconRatio).roundToDouble(),
            color: palette.icon,
          ),
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: emblem);
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: emblem,
    );
  }
}

class _HexPainter extends CustomPainter {
  const _HexPainter(this.facets);

  final List<Color> facets;

  @override
  void paint(Canvas canvas, Size size) {
    assert(facets.length == 6, 'KlimaHexPalette harus punya tepat 6 faset');
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    // Titik sudut mulai dari atas, searah jarum jam (-90°, -30°, 30°, ...).
    final v = [
      for (var i = 0; i < 6; i++)
        c +
            Offset(
              r * math.cos((-90 + 60 * i) * math.pi / 180),
              r * math.sin((-90 + 60 * i) * math.pi / 180),
            ),
    ];
    final paint = Paint()..isAntiAlias = true;

    // Isi heksagon penuh dulu supaya tidak ada garis tipis di antara segitiga.
    paint.color = facets[3];
    canvas.drawPath(Path()..addPolygon(v, true), paint);

    for (var i = 0; i < 6; i++) {
      paint.color = facets[i];
      canvas.drawPath(
        Path()..addPolygon([c, v[i], v[(i + 1) % 6]], true),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HexPainter oldDelegate) =>
      !identical(oldDelegate.facets, facets);
}
