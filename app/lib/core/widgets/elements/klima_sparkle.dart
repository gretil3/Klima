// Bintang 4 sudut ("Sparkle") yang menemani judul di banyak layar Klima
// ("Klima ✦", "Pilih peran ✦", header main 36:398). Bukan ikon Phosphor, melainkan
// vektor sendiri di Figma; digambar ulang dari path SVG-nya:
//   M8 0 L9.76 6.24 L16 8 L9.76 9.76 L8 16 L6.24 9.76 L0 8 L6.24 6.24 Z (16 x 16)
// Ukuran di layar Figma: 12, 14, 16, 18.

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

class KlimaSparkle extends StatelessWidget {
  const KlimaSparkle({
    super.key,
    this.size = 16,
    this.color = KlimaColors.forest,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Hiasan: dilewati pembaca layar.
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _SparklePainter(color)),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  /// Titik "pinggang" bintang: 6.24 / 16 dan 9.76 / 16 dari path Figma.
  static const double _in = 0.39;
  static const double _out = 0.61;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w * _out, h * _in)
      ..lineTo(w, h * 0.5)
      ..lineTo(w * _out, h * _out)
      ..lineTo(w * 0.5, h)
      ..lineTo(w * _in, h * _out)
      ..lineTo(0, h * 0.5)
      ..lineTo(w * _in, h * _in)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.color != color;
}
