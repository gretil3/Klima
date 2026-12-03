// Kartu check-in dan berbagi. Sumber: Figma Components section 39:336
// "Check-in & share" (QR card 39:339 358 x 544, Kartu check-in 39:369 300 x 533,
// Kartu bulanan 39:418 300 x 533) dan gambar acuan 03-event / 02-inti.
// Ukuran bagian dalam diukur dari gambar acuan (kuota Figma habis, lihat
// klima_cards.dart).
//
// QR digambar sendiri dari pola paket `qr` (hanya menghitung modul hitam/putih)
// supaya warnanya forest seperti Figma, tanpa paket gambar QR tambahan.

import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../../theme/theme.dart';
import '../cards/klima_cards.dart';
import '../elements/klima_hex_emblem.dart';
import '../elements/klima_sparkle.dart';
import '../tags/klima_tags.dart';

/// Kode QR forest di atas putih. [data] = isi QR.
class KlimaQrCode extends StatelessWidget {
  const KlimaQrCode({
    super.key,
    required this.data,
    required this.size,
    this.semanticLabel,
  });

  final String data;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = QrImage(
      QrCode(
        payload: QrPayload.fromString(data),
        errorCorrectLevel: QrErrorCorrectLevel.medium,
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel ?? 'Kode QR',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _QrPainter(image)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.image);

  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final n = image.moduleCount;
    final cell = size.width / n;
    final paint = Paint()
      ..color = KlimaColors.forest
      ..isAntiAlias = false;
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (image.isDark(r, c)) {
          // +0.5 menutup celah tipis antar modul saat skala pecahan.
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.5, cell + 0.5),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.image != image;
}

/// Logo kecil "Klima ✦" untuk kartu (17/900 + sparkle lime 10).
class KlimaWordmark extends StatelessWidget {
  const KlimaWordmark({super.key, this.color = KlimaColors.surface});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Klima',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Klima', style: KlimaTypography.section.copyWith(color: color)),
          const SizedBox(width: 2),
          const KlimaSparkle(size: 9, color: KlimaColors.lime),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// QR card (39:339): pita event gelap di atas, QR besar di bawah.
// ---------------------------------------------------------------------------

class KlimaQrCard extends StatelessWidget {
  const KlimaQrCard({
    super.key,
    required this.data,
    required this.title,
    required this.tags,
    required this.time,
    required this.place,
    this.caption = 'Tunjukkan QR ini ke panitia untuk check-in',
  });

  final String data;
  final String title;
  final List<Widget> tags;

  /// "08.00–14.00".
  final String time;
  final String place;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final info = KlimaTypography.body.copyWith(color: KlimaColors.textOnDark);
    return Container(
      decoration: const BoxDecoration(
        color: KlimaColors.surface,
        borderRadius: KlimaRadii.heroAll,
        boxShadow: KlimaShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: KlimaColors.forest,
            child: Stack(
              children: [
                const Positioned.fill(child: KlimaDeepCorner()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(spacing: 6, runSpacing: 6, children: tags),
                      const SizedBox(height: 10),
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: KlimaTypography.header.copyWith(
                            fontSize: 26,
                            color: KlimaColors.surface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      KlimaIconText(
                        icon: KlimaIcons.clock,
                        text: time,
                        color: KlimaColors.textOnDark,
                        style: info,
                        iconSize: 16,
                        gap: 8,
                      ),
                      const SizedBox(height: 6),
                      KlimaIconText(
                        icon: KlimaIcons.mapPin,
                        text: place,
                        color: KlimaColors.textOnDark,
                        style: info,
                        iconSize: 16,
                        gap: 8,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, box) => KlimaQrCode(
                    data: data,
                    size: box.maxWidth.clamp(0, 320).toDouble(),
                    semanticLabel: 'Kode QR check-in untuk $title',
                  ),
                ),
                const SizedBox(height: 14),
                KlimaIconText(
                  icon: KlimaIcons.scan,
                  text: caption,
                  color: KlimaColors.forest,
                  style: KlimaTypography.label15.copyWith(fontSize: 14),
                  iconSize: 18,
                  gap: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Garis putus-putus horizontal (sobekan tiket).
class _DashedLine extends StatelessWidget {
  const _DashedLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 2,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(color)),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 5).clamp(0, size.width), size.height / 2),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Kartu berbagi 300 x 533 (rasio story 9:16). Ukuran tetap supaya gambar
/// yang dibagikan nanti (Phase 4) sama persis dengan yang terlihat.
class _ShareCardFrame extends StatelessWidget {
  const _ShareCardFrame({
    required this.color,
    required this.shadow,
    required this.child,
    required this.semanticLabel,
  });

  final Color color;
  final List<BoxShadow> shadow;
  final Widget child;
  final String semanticLabel;

  static const Size size = Size(300, 533);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        container: true,
        label: semanticLabel,
        child: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: KlimaRadii.heroAll,
            boxShadow: shadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Kartu check-in (39:369): tiket lime, mascot di panel spirit, bukti hadir.
// ---------------------------------------------------------------------------

class KlimaCheckInTicket extends StatelessWidget {
  const KlimaCheckInTicket({
    super.key,
    required this.spirit,
    required this.verifiedLabel,
    required this.title,
    required this.meta,
    this.link = 'klima.id',
  });

  final SpiritPalette spirit;

  /// "Raka & Kiki check-in".
  final String verifiedLabel;
  final String title;

  /// "7 Nov · Hutan Mangrove PIK".
  final String meta;
  final String link;

  @override
  Widget build(BuildContext context) {
    return _ShareCardFrame(
      color: KlimaColors.lime,
      shadow: KlimaShadows.button,
      semanticLabel: 'Kartu check-in: $title, $meta, terverifikasi QR',
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              // Bukan Spacer + Flexible: keduanya membagi ruang sisa 50:50
              // dan label terpotong walau masih ada tempat.
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const KlimaWordmark(color: KlimaColors.forest),
                const SizedBox(width: 12),
                Flexible(child: KlimaVerifiedTag(label: verifiedLabel)),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: spirit.ground,
                  borderRadius: KlimaRadii.cardAll,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: KlimaSpiritDecorationPanel(spirit: spirit),
                    ),
                    const Positioned(
                      left: 14,
                      top: 14,
                      child: KlimaHexEmblem(
                        icon: KlimaIcons.check,
                        size: 44,
                        palette: KlimaHexPalette.deep,
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, 0.35),
                      child: KlimaMascot(spirit: spirit, size: 190),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _DashedLine(color: KlimaColors.forest.withValues(alpha: 0.35)),
            const SizedBox(height: 14),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: KlimaTypography.header.copyWith(color: KlimaColors.forest),
            ),
            const SizedBox(height: 6),
            KlimaIconText(
              icon: KlimaIcons.mapPin,
              text: meta,
              color: KlimaColors.forest,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: KlimaIconText(
                    icon: KlimaIcons.sealCheck,
                    text: 'Terverifikasi QR',
                    color: KlimaColors.forest,
                  ),
                ),
                Text(
                  link,
                  style: KlimaTypography.meta.copyWith(
                    fontSize: 12,
                    color: KlimaColors.forest,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Alas heksagon di tengah bawah panel spirit kartu check-in.
class KlimaSpiritDecorationPanel extends StatelessWidget {
  const KlimaSpiritDecorationPanel({super.key, required this.spirit});

  final SpiritPalette spirit;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(painter: _PanelPainter(spirit)));
}

class _PanelPainter extends CustomPainter {
  const _PanelPainter(this.spirit);

  final SpiritPalette spirit;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;
    final w = size.width;
    final h = size.height;
    // Segitiga putih transparan.
    for (final (pts, a) in [
      ([Offset(w * 0.45, 0), Offset(w, 0), Offset(w * 0.75, h * 0.25)], 0.3),
      ([Offset(w, 0), Offset(w, h * 0.45), Offset(w * 0.75, h * 0.25)], 0.15),
      ([Offset(0, h * 0.55), Offset(w * 0.3, h * 0.75), Offset(0, h)], 0.2),
    ]) {
      canvas.drawPath(
        Path()..addPolygon(pts, true),
        p..color = const Color(0xFFFFFFFF).withValues(alpha: a),
      );
    }
    // Alas heksagon.
    final cx = w / 2;
    final top = h * 0.82;
    const half = 80.0;
    const inset = 22.0;
    const t = 16.0;
    const d = 10.0;
    final face = [
      Offset(cx - half, top + t / 2),
      Offset(cx - half + inset, top),
      Offset(cx + half - inset, top),
      Offset(cx + half, top + t / 2),
      Offset(cx + half - inset, top + t),
      Offset(cx - half + inset, top + t),
    ];
    final side = [
      Offset(cx - half, top + t / 2),
      Offset(cx - half + inset, top + t),
      Offset(cx + half - inset, top + t),
      Offset(cx + half, top + t / 2),
      Offset(cx + half, top + t / 2 + d),
      Offset(cx + half - inset, top + t + d),
      Offset(cx - half + inset, top + t + d),
      Offset(cx - half, top + t / 2 + d),
    ];
    canvas
      ..drawPath(Path()..addPolygon(side, true), p..color = spirit.side)
      ..drawPath(Path()..addPolygon(face, true), p..color = spirit.platform);
  }

  @override
  bool shouldRepaint(_PanelPainter old) => old.spirit.id != spirit.id;
}

// ---------------------------------------------------------------------------
// Kartu bulanan (39:418): rekap bulan + ajakan dengan QR profil.
// ---------------------------------------------------------------------------

class KlimaMonthlyCard extends StatelessWidget {
  const KlimaMonthlyCard({
    super.key,
    required this.spirit,
    required this.month,
    required this.name,
    required this.roleLabel,
    required this.roleIcon,
    required this.summary,
    required this.link,
  });

  final SpiritPalette spirit;

  /// "OKT 2026".
  final String month;

  /// "Raka\nPratama".
  final String name;
  final String roleLabel;
  final IconData roleIcon;

  /// "4 event bulan ini".
  final String summary;

  /// "klima.id/raka".
  final String link;

  @override
  Widget build(BuildContext context) {
    return _ShareCardFrame(
      color: KlimaColors.forest,
      shadow: const [BoxShadow(color: KlimaColors.lime, offset: Offset(6, 6))],
      semanticLabel:
          'Kartu bulanan $month: ${name.replaceAll('\n', ' ')}, '
          '$roleLabel, $summary',
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const KlimaWordmark(),
                const Spacer(),
                Text(
                  month,
                  style: KlimaTypography.captionCaps.copyWith(
                    color: KlimaColors.lime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KlimaTypography.title.copyWith(
                          fontSize: 26,
                          height: 1.1,
                          color: KlimaColors.surface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _LimeRoleTag(label: roleLabel, icon: roleIcon),
                      const SizedBox(height: 8),
                      KlimaIconText(
                        icon: KlimaIcons.checkCircle,
                        text: summary,
                        color: KlimaColors.textOnDark,
                        iconSize: 13,
                        style: KlimaTypography.meta.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                KlimaMascot(spirit: spirit, size: 96),
              ],
            ),
            const SizedBox(height: 14),
            const Expanded(child: _PhotoPlaceholder()),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              decoration: const BoxDecoration(
                color: KlimaColors.lime,
                borderRadius: KlimaRadii.cardAll,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ikut aksi bareng aku!',
                          style: KlimaTypography.section.copyWith(
                            color: KlimaColors.forest,
                          ),
                        ),
                        const SizedBox(height: 6),
                        KlimaIconText(
                          icon: KlimaIcons.link,
                          text: link,
                          color: KlimaColors.forest,
                          iconSize: 12,
                          style: KlimaTypography.meta.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    color: KlimaColors.surface,
                    child: KlimaQrCode(
                      data: 'https://$link',
                      size: 64,
                      semanticLabel: 'Kode QR ke $link',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tag peran di kartu gelap: lime + teks forest (beda dengan tag peran spirit).
class _LimeRoleTag extends StatelessWidget {
  const _LimeRoleTag({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: KlimaColors.lime,
        borderRadius: KlimaRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: KlimaColors.forest),
          const SizedBox(width: 5),
          Text(
            label,
            style: KlimaTypography.label12ExtraBold.copyWith(
              color: KlimaColors.forest,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tempat foto profil (belum bisa unggah: Phase 4). Garis putus-putus.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Foto profil, belum tersedia',
      excludeSemantics: true,
      child: CustomPaint(
        painter: const _DashedRectPainter(),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFFE9F1EA),
            borderRadius: KlimaRadii.cardAll,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                KlimaIcons.image,
                size: 22,
                color: KlimaColors.greenSoft,
              ),
              const SizedBox(height: 6),
              Text(
                'Foto profil',
                style: KlimaTypography.meta.copyWith(
                  color: KlimaColors.greenSoft,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'segera hadir',
                style: KlimaTypography.meta.copyWith(
                  fontSize: 11,
                  color: KlimaColors.greenSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  const _DashedRectPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      const Radius.circular(KlimaRadii.card),
    );
    final path = Path()..addRRect(rrect);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = KlimaColors.mintShard5;
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRectPainter oldDelegate) => false;
}
