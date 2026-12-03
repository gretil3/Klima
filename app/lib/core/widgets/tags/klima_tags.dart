// Tag Klima: label kecil berbentuk pill, hanya informasi (tidak bisa ditekan).
// Sumber: Figma Components 4:2, section 36:251 "Tags".
//
// Ukuran bersama (diukur dari specimen): tinggi 22, padding kiri-kanan 10,
// ikon 12, jarak ikon-teks 4 (tag peran dan terverifikasi: 5).
//
// Catatan: Status/3 dan Category/3 di Figma digambar di atas bingkai forest 34h.
// Bingkai itu hanya konteks "di atas kartu gelap", bukan bagian tag.

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Kerangka bersama semua tag.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.style,
    required this.background,
    required this.foreground,
    this.icon,
    this.gap = 4,
  });

  static const double height = 22;
  static const double horizontalPadding = 10;
  static const double iconSize = 12;

  final String label;
  final TextStyle style;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: background,
        borderRadius: KlimaRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: foreground),
            SizedBox(width: gap),
          ],
          Text(label, maxLines: 1, style: style.copyWith(color: foreground)),
        ],
      ),
    );
  }
}

enum KlimaStatusTone {
  /// Oranye, teks inkOnOrange, ikon peringatan. "Segera" 36:258.
  urgent,

  /// Lime tipis, teks forest, ikon jam. "Mulai 2 hari lagi" 36:262.
  upcoming,

  /// Untuk kartu gelap: deep green 2, teks lime, ikon jam. "Mulai 9 hari lagi" 36:266.
  onDark,
}

/// Status waktu event. Label 12/900 ([KlimaTypography.caption]).
class KlimaStatusTag extends StatelessWidget {
  const KlimaStatusTag({
    super.key,
    required this.label,
    this.tone = KlimaStatusTone.upcoming,
    this.icon,
  });

  final String label;
  final KlimaStatusTone tone;

  /// null = ikon bawaan tone (peringatan untuk urgent, jam untuk yang lain).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, defaultIcon) = switch (tone) {
      KlimaStatusTone.urgent => (
        KlimaColors.orange,
        KlimaColors.inkOnOrange,
        KlimaIcons.warning,
      ),
      KlimaStatusTone.upcoming => (
        KlimaColors.limeTint,
        KlimaColors.forest,
        KlimaIcons.clock,
      ),
      KlimaStatusTone.onDark => (
        KlimaColors.deepGreen2,
        KlimaColors.lime,
        KlimaIcons.clock,
      ),
    };
    return _Tag(
      label: label,
      icon: icon ?? defaultIcon,
      style: KlimaTypography.caption,
      background: bg,
      foreground: fg,
    );
  }
}

/// Kategori event. Label 12/900 forest.
class KlimaCategoryTag extends StatelessWidget {
  /// Lime, tanpa ikon. "Tanam pohon" 36:275, "Relawan bencana" 36:277.
  const KlimaCategoryTag({super.key, required this.label})
    : _highlight = false,
      _icon = null;

  /// Putih dengan ikon (bawaan sparkle), untuk sorotan di kartu gelap.
  /// "Cocok untuk kamu" 36:279.
  const KlimaCategoryTag.highlight({
    super.key,
    required this.label,
    IconData this._icon = KlimaIcons.sparkle,
  }) : _highlight = true;

  final String label;
  final bool _highlight;
  final IconData? _icon;

  @override
  Widget build(BuildContext context) {
    return _Tag(
      label: label,
      icon: _icon,
      style: KlimaTypography.caption,
      background: _highlight ? KlimaColors.surface : KlimaColors.lime,
      foreground: KlimaColors.forest,
    );
  }
}

/// Peran pengguna (Commuter, Recycler, Gardener) dalam warna spirit aktif:
/// latar tinta spirit, teks dan ikon warna ground spirit. Label 12/800.
/// Figma 36:288 ("Commuter", contoh Kepik).
class KlimaRoleTag extends StatelessWidget {
  const KlimaRoleTag({super.key, required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final spirit = KlimaSpiritTheme.of(context).palette;
    return _Tag(
      label: label,
      icon: icon,
      gap: 5,
      style: KlimaTypography.label12ExtraBold,
      background: spirit.ink,
      foreground: spirit.ground,
    );
  }
}

/// Kehadiran terverifikasi QR: forest, 26h, ikon seal-check 14 lime, teks putih
/// 12/900. Figma 36:292 ("Raka & Kiki check-in").
class KlimaVerifiedTag extends StatelessWidget {
  const KlimaVerifiedTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: KlimaColors.forest,
        borderRadius: KlimaRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(KlimaIcons.sealCheck, size: 14, color: KlimaColors.lime),
          const SizedBox(width: 5),
          // Nama panjang dipotong "..." kalau tag dibatasi lebarnya.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KlimaTypography.caption.copyWith(
                color: KlimaColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tempat isi yang belum ada (mis. tagline): garis putus-putus 2px mint, 30h,
/// teks 13/800 greenSoft. Figma 36:296 ("tagline menyusul").
class KlimaPlaceholderTag extends StatelessWidget {
  const KlimaPlaceholderTag({super.key, required this.label});

  final String label;

  static const double height = 30;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedPillPainter(color: KlimaColors.mintShard5),
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(
          horizontal: 14 + KlimaStroke.outline,
        ),
        // widthFactor 1: selebar teks (bukan selebar layar), tetap di tengah vertikal.
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            maxLines: 1,
            style: KlimaTypography.meta.copyWith(color: KlimaColors.greenSoft),
          ),
        ),
      ),
    );
  }
}

/// Garis tepi pill putus-putus (Flutter tidak punya border dashed bawaan).
class _DashedPillPainter extends CustomPainter {
  const _DashedPillPainter({required this.color});

  final Color color;

  static const double dash = 6;
  static const double gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    const w = KlimaStroke.outline;
    final rect = (Offset.zero & size).deflate(w / 2);
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter oldDelegate) =>
      oldDelegate.color != color;
}
