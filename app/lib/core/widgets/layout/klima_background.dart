// Latar low-poly semua layar Klima. Sumber: "Low-poly decoration" di setiap
// layar Figma (mis. 29:7, 29:37, 29:161), SVG 390 x 844 berisi segitiga datar.
//
// - Bawah (selalu): pecahan mint di kiri bawah, mint + lime di kanan bawah, plus
//   dua sparkle (lime 16 di x 290, forest 12 di x 62).
// - Kanan atas (opsional): lima pecahan, warna mint (Pilih peran) atau warna
//   spirit pilihan (layar lain). Warna spirit = campuran ground -> platform
//   palet spirit; untuk Kepik hasilnya persis #EFDBE5, #EAD2DE, #E2C4D3, #DAB7C9
//   seperti Figma 29:161.
//
// Titik-titik ditulis dalam koordinat frame 390 x 844. Bagian kiri menempel ke
// tepi kiri, kanan ke tepi kanan, bawah ke tepi bawah, supaya latar tetap rapi di
// layar yang lebih lebar atau lebih tinggi dari Figma.

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../elements/klima_sparkle.dart';

/// Warna pecahan kanan atas.
enum KlimaBackgroundTop {
  /// Tanpa pecahan atas (Selamat datang: tertutup gambar hero).
  none,

  /// Mint (02 Pilih peran 29:37).
  mint,

  /// Warna spirit pengguna (03 Pilih spirit dan semua layar inti).
  spirit,
}

typedef KlimaShard = (List<Offset> points, Color color);

class KlimaBackground extends StatelessWidget {
  const KlimaBackground({
    super.key,
    this.top = KlimaBackgroundTop.spirit,
    this.sparkles = true,
  });

  final KlimaBackgroundTop top;

  /// Dua sparkle bawah. Layar dengan navbar dial tetap memakainya (Figma).
  final bool sparkles;

  static const double _w = KlimaLayout.frameWidth;
  static const double _h = KlimaLayout.frameHeight;

  /// Pecahan bawah (29:7). Sama di semua layar.
  static const List<KlimaShard> bottomShards = [
    (
      [Offset(0, 724), Offset(74, 768), Offset(34, 804)],
      KlimaColors.mintShard2,
    ),
    ([Offset(0, 724), Offset(34, 804), Offset(0, 844)], KlimaColors.mintShard4),
    (
      [Offset(34, 804), Offset(74, 768), Offset(132, 844)],
      KlimaColors.mintShard3,
    ),
    (
      [Offset(34, 804), Offset(132, 844), Offset(0, 844)],
      KlimaColors.mintShard5,
    ),
    (
      [Offset(74, 768), Offset(146, 806), Offset(132, 844)],
      KlimaColors.mintShard1,
    ),
    // Kanan bawah. #CFEAA0 hanya ada di dekorasi ini.
    ([Offset(390, 690), Offset(326, 762), Offset(390, 782)], Color(0xFFCFEAA0)),
    (
      [Offset(326, 762), Offset(296, 844), Offset(390, 782)],
      KlimaColors.mintShard4,
    ),
    (
      [Offset(390, 782), Offset(296, 844), Offset(390, 844)],
      KlimaColors.mintShard5,
    ),
    (
      [Offset(390, 690), Offset(352, 700), Offset(326, 762)],
      KlimaColors.mintShard1,
    ),
  ];

  /// Bentuk pecahan kanan atas (29:37 / 29:161), tanpa warna.
  static const List<List<Offset>> topShardShapes = [
    [Offset(240, 0), Offset(390, 0), Offset(320, 40)],
    [Offset(390, 0), Offset(390, 84), Offset(320, 40)],
    [Offset(240, 0), Offset(320, 40), Offset(280, 72)],
    [Offset(320, 40), Offset(390, 84), Offset(352, 126)],
    [Offset(280, 72), Offset(320, 40), Offset(352, 126)],
  ];

  /// Warna mint pecahan atas (29:37), urutan sama dengan [topShardShapes].
  static const List<Color> mintTop = [
    KlimaColors.mintShard2,
    KlimaColors.mintShard3,
    KlimaColors.mintShard1,
    KlimaColors.mintShard4,
    KlimaColors.mintShard2,
  ];

  /// Posisi campuran ground -> platform untuk tiap pecahan atas (diukur dari
  /// warna Kepik di 29:161).
  static const List<double> spiritMix = [0.27, 0.5, 0.13, 0.71, 0.27];

  /// Warna pecahan atas untuk [spirit].
  static List<Color> spiritTop(SpiritPalette spirit) => [
    for (final t in spiritMix) Color.lerp(spirit.ground, spirit.platform, t)!,
  ];

  @override
  Widget build(BuildContext context) {
    final spirit = KlimaSpiritTheme.of(context).palette;
    final topColors = switch (top) {
      KlimaBackgroundTop.none => const <Color>[],
      KlimaBackgroundTop.mint => mintTop,
      KlimaBackgroundTop.spirit => spiritTop(spirit),
    };
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight.isFinite ? box.maxHeight : _h;
          // Sparkle ikut menempel ke bawah layar.
          double bottomY(double figmaY) => h - (_h - figmaY);
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ShardPainter(
                    top: [
                      for (var i = 0; i < topColors.length; i++)
                        (topShardShapes[i], topColors[i]),
                    ],
                  ),
                ),
              ),
              if (sparkles) ...[
                Positioned(
                  left: 290,
                  top: bottomY(742),
                  child: const KlimaSparkle(color: KlimaColors.lime),
                ),
                Positioned(
                  left: 62,
                  top: bottomY(752),
                  child: const KlimaSparkle(size: 12),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ShardPainter extends CustomPainter {
  const _ShardPainter({required this.top});

  final List<KlimaShard> top;

  @override
  void paint(Canvas canvas, Size size) {
    const w = KlimaBackground._w;
    const h = KlimaBackground._h;
    final paint = Paint()..isAntiAlias = true;

    // Titik di separuh kanan frame menempel ke tepi kanan layar.
    double x(double fx) => fx > w / 2 ? size.width - (w - fx) : fx;

    void draw(KlimaShard shard, double Function(double) y) {
      final (points, color) = shard;
      final path = Path()..moveTo(x(points[0].dx), y(points[0].dy));
      for (final p in points.skip(1)) {
        path.lineTo(x(p.dx), y(p.dy));
      }
      canvas.drawPath(path..close(), paint..color = color);
    }

    for (final s in top) {
      draw(s, (fy) => fy);
    }
    for (final s in KlimaBackground.bottomShards) {
      draw(s, (fy) => size.height - (h - fy));
    }
  }

  @override
  bool shouldRepaint(_ShardPainter old) {
    if (old.top.length != top.length) return true;
    for (var i = 0; i < top.length; i++) {
      if (old.top[i].$2 != top[i].$2) return true;
    }
    return false;
  }
}
