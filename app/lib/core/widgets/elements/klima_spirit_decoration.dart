// Hiasan low-poly di dalam kartu spirit: segitiga putih transparan + alas
// heksagon tempat mascot berdiri (warna platform dan side dari palet spirit).
// Sumber: "Low-poly decoration" 53:385 di kartu "Spirit kamu" (03 Pilih spirit).
//
// Koordinat ditulis relatif ke TEPI KANAN kartu (x = lebar kartu Figma - x),
// supaya hiasan tetap di belakang mascot walau kartu lebih lebar.

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Tata letak hiasan per jenis kartu.
enum KlimaSpiritDecorationLayout {
  /// Kartu "Spirit kamu" 358 x 150 (53:384).
  preview(
    frame: Size(358, 150),
    shards: [
      ([Offset(200, 0), Offset(358, 0), Offset(290, 42)], 0.22),
      ([Offset(358, 0), Offset(358, 75), Offset(290, 42)], 0.12),
      ([Offset(200, 0), Offset(290, 42), Offset(230, 58)], 0.35),
      ([Offset(290, 42), Offset(358, 75), Offset(300, 100)], 0.05),
      ([Offset(230, 58), Offset(290, 42), Offset(300, 100)], 0.22),
      ([Offset(300, 100), Offset(358, 150), Offset(250, 150)], 0.05),
      ([Offset(190, 108), Offset(230, 58), Offset(300, 100)], 0.35),
      ([Offset(190, 108), Offset(300, 100), Offset(250, 150)], 0.12),
    ],
    platform: Rect.fromLTWH(207, 112, 130, 16),
    platformDepth: 10,
  ),

  /// Spirit hero 358 x 180 (38:211, Beranda dan Profil). Segitiga = versi
  /// preview yang ditinggikan 1,2x; alas di bawah mascot 150 (diukur dari
  /// gambar acuan 02-inti, kuota Figma habis).
  hero(
    frame: Size(358, 180),
    shards: [
      ([Offset(200, 0), Offset(358, 0), Offset(290, 50)], 0.22),
      ([Offset(358, 0), Offset(358, 90), Offset(290, 50)], 0.12),
      ([Offset(200, 0), Offset(290, 50), Offset(230, 70)], 0.35),
      ([Offset(290, 50), Offset(358, 90), Offset(300, 120)], 0.05),
      ([Offset(230, 70), Offset(290, 50), Offset(300, 120)], 0.22),
      ([Offset(300, 120), Offset(358, 180), Offset(250, 180)], 0.05),
      ([Offset(190, 130), Offset(230, 70), Offset(300, 120)], 0.35),
      ([Offset(190, 130), Offset(300, 120), Offset(250, 180)], 0.12),
    ],
    platform: Rect.fromLTWH(196, 146, 148, 18),
    platformDepth: 11,
  );

  const KlimaSpiritDecorationLayout({
    required this.frame,
    required this.shards,
    required this.platform,
    required this.platformDepth,
  });

  /// Ukuran kartu di Figma.
  final Size frame;

  /// Segitiga putih: titik + opasitas.
  final List<(List<Offset>, double)> shards;

  /// Kotak permukaan atas alas heksagon (lebar x tinggi permukaan).
  final Rect platform;

  /// Tebal sisi alas.
  final double platformDepth;
}

class KlimaSpiritDecoration extends StatelessWidget {
  const KlimaSpiritDecoration({
    super.key,
    required this.spirit,
    required this.layout,
  });

  final SpiritPalette spirit;
  final KlimaSpiritDecorationLayout layout;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _SpiritDecorationPainter(spirit: spirit, layout: layout),
      ),
    );
  }
}

class _SpiritDecorationPainter extends CustomPainter {
  const _SpiritDecorationPainter({required this.spirit, required this.layout});

  final SpiritPalette spirit;
  final KlimaSpiritDecorationLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final dx = size.width - layout.frame.width;
    final dy = size.height - layout.frame.height;
    // Bagian bawah (alas) menempel ke bawah kartu bila kartu lebih tinggi.
    Offset at(Offset p) => Offset(p.dx + dx, p.dy + (p.dy > 90 ? dy : 0));

    final paint = Paint()..isAntiAlias = true;
    for (final (points, opacity) in layout.shards) {
      final path = Path()..addPolygon([for (final p in points) at(p)], true);
      canvas.drawPath(
        path,
        paint..color = const Color(0xFFFFFFFF).withValues(alpha: opacity),
      );
    }

    // Alas heksagon pipih: permukaan (platform) + sisi bawah (side).
    final r = layout.platform;
    final inset = r.height * 23 / 16; // Figma: ujung miring 23 untuk tinggi 16
    final midY = r.center.dy;
    final d = layout.platformDepth;
    final top = [
      Offset(r.left, midY),
      Offset(r.left + inset, r.top),
      Offset(r.right - inset, r.top),
      Offset(r.right, midY),
      Offset(r.right - inset, r.bottom),
      Offset(r.left + inset, r.bottom),
    ];
    final side = [
      Offset(r.left, midY),
      Offset(r.left + inset, r.bottom),
      Offset(r.right - inset, r.bottom),
      Offset(r.right, midY),
      Offset(r.right, midY + d),
      Offset(r.right - inset, r.bottom + d),
      Offset(r.left + inset, r.bottom + d),
      Offset(r.left, midY + d),
    ];
    canvas
      ..drawPath(
        Path()..addPolygon([for (final p in side) at(p)], true),
        paint..color = spirit.side,
      )
      ..drawPath(
        Path()..addPolygon([for (final p in top) at(p)], true),
        paint..color = spirit.platform,
      );
  }

  @override
  bool shouldRepaint(_SpiritDecorationPainter old) =>
      old.spirit.id != spirit.id ||
      old.spirit.ground != spirit.ground ||
      old.layout != layout;
}
