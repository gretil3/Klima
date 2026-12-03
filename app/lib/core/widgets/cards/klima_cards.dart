// Kartu Klima. Sumber: Figma Components section 38:208 "Cards" (nama dan ukuran
// spesimen) dan gambar acuan layar di design/reference/screens/ (posisi isi).
//
// CATATAN Phase 2: kuota Figma MCP habis setelah layar onboarding, jadi ukuran
// bagian dalam kartu di file ini diukur dari gambar acuan 1x (selisih +-2 px
// mungkin). Ukuran luar mengikuti spesimen 38:208. Cek ulang dengan Figma saat
// kuota pulih (lihat docs/PHASE2-ringkasan.md).
//
// Semua kartu hanya menerima teks, tanggal, dan warna; mereka tidak tahu soal
// KlimaSession. Layar yang memetakan data ke kartu.

import 'package:material_ui/material_ui.dart';

import '../../assets/klima_assets.dart';
import '../../theme/theme.dart';
import '../buttons/klima_buttons.dart';
import '../buttons/klima_pressable.dart';
import '../elements/klima_date.dart';
import '../elements/klima_hex_emblem.dart';
import '../elements/klima_spirit_decoration.dart';
import '../elements/klima_spirit_stack.dart';
import '../tags/klima_tags.dart';

const Color _transparent = Color(0x00000000);

/// Kartu putih dasar: r18, bayangan forest 3, bisa ditekan bila [onPressed] ada.
class KlimaCard extends StatelessWidget {
  const KlimaCard({
    super.key,
    required this.child,
    this.onPressed,
    this.padding = const EdgeInsets.all(KlimaSpacing.md),
    this.color = KlimaColors.surface,
    this.radius = KlimaRadii.cardAll,
    this.shadow = KlimaShadows.card,
    this.semanticLabel,
    this.height,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry padding;
  final Color color;
  final BorderRadius radius;
  final List<BoxShadow> shadow;
  final String? semanticLabel;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (onPressed == null) {
      Widget box = Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius,
          boxShadow: shadow,
        ),
        child: child,
      );
      if (semanticLabel != null) {
        box = Semantics(
          container: true,
          label: semanticLabel,
          excludeSemantics: true,
          child: box,
        );
      }
      return box;
    }
    return KlimaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      expand: true,
      height: height,
      padding: padding,
      color: color,
      borderRadius: radius,
      shadow: shadow,
      child: SizedBox(width: double.infinity, child: child),
    );
  }
}

TextStyle _forest(TextStyle s) => s.copyWith(color: KlimaColors.forest);
TextStyle _soft(TextStyle s) => s.copyWith(color: KlimaColors.greenSoft);

/// Ikon kecil + teks (mis. pin lokasi "PIK · Sab").
class KlimaIconText extends StatelessWidget {
  const KlimaIconText({
    super.key,
    required this.icon,
    required this.text,
    this.color = KlimaColors.greenSoft,
    this.style,
    this.iconSize = 14,
    this.gap = 4,
  });

  final IconData icon;
  final String text;
  final Color color;
  final TextStyle? style;
  final double iconSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: color),
        SizedBox(width: gap),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (style ?? KlimaTypography.meta).copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Spirit hero (38:211): 358 x 180, r26, warna spirit, bayangan tinta 4.
// Dipakai Beranda ("Halo, Raka · 4 event") dan Profil ("Raka Pratama").
// ---------------------------------------------------------------------------

class KlimaSpiritHeroCard extends StatelessWidget {
  const KlimaSpiritHeroCard({
    super.key,
    required this.spirit,
    required this.roleLabel,
    required this.roleIcon,
    required this.title,
    this.count,
    this.countLabel,
    this.footer,
    this.footerIcon,
    this.height = 180,
    this.mascotSize = 150,
  });

  final SpiritPalette spirit;
  final String roleLabel;
  final IconData roleIcon;

  /// "Halo,\nRaka" atau "Raka\nPratama".
  final String title;

  /// Angka besar ("4") + label ("event"); null = tidak ditampilkan.
  final String? count;
  final String? countLabel;

  /// Baris kecil terbawah ("terverifikasi QR", "Kiki si Kepik").
  final String? footer;
  final IconData? footerIcon;
  final double height;

  /// Mascot 150 di Beranda, lebih besar di Profil (maks. 160-170).
  final double mascotSize;

  @override
  Widget build(BuildContext context) {
    final ink = spirit.ink;
    return Semantics(
      container: true,
      label: [
        title.replaceAll('\n', ' '),
        roleLabel,
        if (count != null) '$count ${countLabel ?? ''}',
        ?footer,
      ].join(', '),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: height,
        decoration: BoxDecoration(
          color: spirit.ground,
          borderRadius: KlimaRadii.heroAll,
          boxShadow: KlimaShadows.spiritHero(ink),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: KlimaSpiritDecoration(
                spirit: spirit,
                layout: KlimaSpiritDecorationLayout.hero,
              ),
            ),
            Positioned(
              right: 14,
              // Kaki mascot di tengah alas (alas menempel ke bawah kartu).
              bottom: 22,
              child: Image.asset(
                spirit.mascot,
                width: mascotSize,
                height: mascotSize,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: 18,
              top: 18,
              right: 170,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KlimaRoleTag(label: roleLabel, icon: roleIcon),
                  const Spacer(),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KlimaTypography.header.copyWith(
                      color: ink,
                      height: 1.1,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          count!,
                          style: KlimaTypography.header.copyWith(color: ink),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          countLabel ?? '',
                          style: KlimaTypography.meta.copyWith(color: ink),
                        ),
                      ],
                    ),
                  ],
                  if (footer != null) ...[
                    const SizedBox(height: 6),
                    KlimaIconText(
                      icon: footerIcon ?? KlimaIcons.sealCheck,
                      text: footer!,
                      color: ink,
                      iconSize: 13,
                      style: footerIcon == null && count == null
                          ? KlimaTypography.meta
                          : KlimaTypography.caption.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Event banner (38:239): 358 x 80, forest, r18 (keputusan: 22 -> 18).
// "Segera · SAB, 31 OKT" + judul + tombol bulat lime (QR atau panah).
// ---------------------------------------------------------------------------

class KlimaEventBanner extends StatelessWidget {
  const KlimaEventBanner({
    super.key,
    required this.title,
    required this.dateLabel,
    required this.actionIcon,
    required this.actionLabel,
    required this.onAction,
    this.urgent = true,
    this.onPressed,
  });

  final String title;

  /// "SAB, 31 OKT".
  final String dateLabel;
  final IconData actionIcon;
  final String actionLabel;
  final VoidCallback? onAction;
  final bool urgent;

  /// Tekan kartu (selain tombol), mis. buka detail.
  final VoidCallback? onPressed;

  static const double height = 80;

  @override
  Widget build(BuildContext context) {
    final body = Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (urgent) ...[
                    const KlimaStatusTag(
                      label: 'Segera',
                      tone: KlimaStatusTone.urgent,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    dateLabel,
                    style: KlimaTypography.captionCaps.copyWith(
                      color: KlimaColors.lime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KlimaTypography.section.copyWith(
                  color: KlimaColors.surface,
                ),
              ),
            ],
          ),
        ),
        // Tempat tombol bulat; tombolnya sendiri ditumpuk di atas kartu.
        SizedBox(width: KlimaSpacing.sm + KlimaRoundButtonSize.small.diameter),
      ],
    );
    // Tombol aksi BUKAN anak kartu: kartu yang bisa ditekan menyembunyikan
    // isinya dari pembaca layar, jadi tombol di dalamnya tidak terjangkau.
    return Stack(
      children: [
        KlimaCard(
          onPressed: onPressed,
          semanticLabel: '$title, $dateLabel',
          height: height,
          color: KlimaColors.forest,
          shadow: const [],
          padding: const EdgeInsets.fromLTRB(18, 0, 14, 0),
          child: body,
        ),
        Positioned(
          right: 14,
          top: 0,
          bottom: 0,
          child: Center(
            child: KlimaRoundButton(
              icon: actionIcon,
              semanticLabel: actionLabel,
              onPressed: onAction,
              size: KlimaRoundButtonSize.small,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Event card compact (38:324): 200 x 74, tile tanggal + judul 2 baris.
// ---------------------------------------------------------------------------

class KlimaEventCompactCard extends StatelessWidget {
  const KlimaEventCompactCard({
    super.key,
    required this.date,
    required this.title,
    required this.onPressed,
  });

  final DateTime date;
  final String title;
  final VoidCallback? onPressed;

  static const Size size = Size(200, 74);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.width,
      child: KlimaCard(
        onPressed: onPressed,
        semanticLabel: '$title, ${KlimaDateText.spoken(date)}',
        height: size.height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            KlimaDateTile(date: date),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _forest(KlimaTypography.label15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Upcoming tile (38:333): 150 x 180, lime, sudut poligon, "Event mendatang!".
// ---------------------------------------------------------------------------

class KlimaUpcomingTile extends StatelessWidget {
  const KlimaUpcomingTile({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onPressed,
  });

  /// "Event\nmendatang!".
  final String title;

  /// "Cek detail".
  final String actionLabel;
  final VoidCallback? onPressed;

  static const Size size = Size(150, 180);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width,
      height: size.height,
      decoration: const BoxDecoration(
        color: KlimaColors.lime,
        borderRadius: KlimaRadii.cardAll,
        boxShadow: KlimaShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(painter: _LimeCornerPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: KlimaColors.surface,
                    borderRadius: KlimaRadii.tileAll,
                  ),
                  child: const Icon(
                    KlimaIcons.calendarCheck,
                    size: 20,
                    color: KlimaColors.forest,
                  ),
                ),
                const Spacer(),
                Text(
                  title,
                  style: KlimaTypography.header.copyWith(
                    fontSize: 20,
                    height: 1.1,
                    color: KlimaColors.forest,
                  ),
                ),
                const SizedBox(height: 10),
                KlimaPillButton.ink(
                  label: actionLabel,
                  trailingIcon: KlimaIcons.arrowRight,
                  onPressed: onPressed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Faset lime di kanan atas Upcoming tile.
class _LimeCornerPainter extends CustomPainter {
  const _LimeCornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final p = Paint()..isAntiAlias = true;
    void tri(List<Offset> pts, Color c) =>
        canvas.drawPath(Path()..addPolygon(pts, true), p..color = c);
    tri([
      Offset(w - 64, 0),
      Offset(w, 0),
      Offset(w - 22, 34),
    ], KlimaColors.limeFacet2);
    tri([
      Offset(w, 0),
      Offset(w, 52),
      Offset(w - 22, 34),
    ], KlimaColors.limeFacet3);
    tri([
      Offset(w - 64, 0),
      Offset(w - 22, 34),
      Offset(w - 46, 40),
    ], KlimaColors.limeFacet1);
  }

  @override
  bool shouldRepaint(_LimeCornerPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Daily habit (38:351): 104 x 124. Belum: forest + lingkaran kosong; sudah:
// lime + centang. Kebiasaan bukan poin: hanya pengingat untuk diri sendiri.
// ---------------------------------------------------------------------------

class KlimaHabitTile extends StatelessWidget {
  const KlimaHabitTile({
    super.key,
    required this.label,
    required this.icon,
    required this.done,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool done;
  final VoidCallback? onPressed;

  static const Size size = Size(104, 124);

  @override
  Widget build(BuildContext context) {
    final bg = done ? KlimaColors.lime : KlimaColors.forest;
    final fg = done ? KlimaColors.forest : KlimaColors.surface;
    return KlimaPressable(
      onPressed: onPressed,
      selected: done,
      semanticLabel: label,
      color: bg,
      borderRadius: KlimaRadii.cardAll,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: KlimaColors.surface,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Icon(icon, size: 17, color: KlimaColors.forest),
                  ),
                  const Spacer(),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? KlimaColors.forest : _transparent,
                      border: Border.all(
                        color: done
                            ? KlimaColors.forest
                            : KlimaColors.mintShard5,
                        width: KlimaStroke.outline,
                      ),
                    ),
                    child: done
                        ? const Icon(
                            KlimaIcons.check,
                            size: 12,
                            color: KlimaColors.lime,
                          )
                        : null,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: KlimaTypography.caption.copyWith(
                  fontSize: 13,
                  height: 1.2,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Event row (38:286): 358 x 84, strip tanggal tiket + judul + lokasi + emblem.
// ---------------------------------------------------------------------------

class KlimaEventRow extends StatelessWidget {
  const KlimaEventRow({
    super.key,
    required this.date,
    required this.title,
    required this.meta,
    required this.icon,
    required this.onPressed,
    this.highlighted = true,
    this.emblem = KlimaHexPalette.lime,
  });

  final DateTime date;
  final String title;

  /// "PIK · Sab".
  final String meta;
  final IconData icon;
  final VoidCallback? onPressed;

  /// Strip lime (Untuk kamu) atau mint (Peran lain).
  final bool highlighted;
  final KlimaHexPalette emblem;

  @override
  Widget build(BuildContext context) {
    return KlimaCard(
      onPressed: onPressed,
      semanticLabel: '$title, ${KlimaDateText.spoken(date)}, $meta',
      height: KlimaLayout.rowHeight,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: KlimaRadii.cardAll,
        child: Row(
          children: [
            KlimaTicketDateStrip(date: date, highlighted: highlighted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _forest(KlimaTypography.label15),
                  ),
                  const SizedBox(height: 6),
                  KlimaIconText(icon: KlimaIcons.mapPin, text: meta),
                ],
              ),
            ),
            const SizedBox(width: 8),
            KlimaHexEmblem(icon: icon, size: 32, palette: emblem),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Circle card (38:370): 358 x 122, event + tetangga yang ikut.
// ---------------------------------------------------------------------------

class KlimaCircleCard extends StatelessWidget {
  const KlimaCircleCard({
    super.key,
    required this.date,
    required this.title,
    required this.status,
    required this.people,
    required this.extraCount,
    required this.names,
    required this.onPressed,
    this.urgent = false,
  });

  final DateTime date;
  final String title;

  /// "Mulai 2 hari lagi".
  final String status;
  final List<SpiritPalette> people;
  final int extraCount;

  /// "Bima, Sari".
  final String names;
  final VoidCallback? onPressed;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    return KlimaCard(
      onPressed: onPressed,
      semanticLabel:
          '$title, ${KlimaDateText.spoken(date)}, $status, '
          'ikut: $names${extraCount > 0 ? ' dan $extraCount orang lain' : ''}',
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KlimaDateTile(date: date),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _forest(KlimaTypography.label15),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (urgent)
                          const KlimaStatusTag(
                            label: 'Segera',
                            tone: KlimaStatusTone.urgent,
                          ),
                        KlimaStatusTag(label: status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          KlimaSpiritStack(
            spirits: people,
            extraCount: extraCount,
            names: names,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Description (38:394): teks + pill "Read more detail".
// ---------------------------------------------------------------------------

class KlimaDescriptionCard extends StatefulWidget {
  const KlimaDescriptionCard({super.key, required this.text});

  final String text;

  @override
  State<KlimaDescriptionCard> createState() => _KlimaDescriptionCardState();
}

class _KlimaDescriptionCardState extends State<KlimaDescriptionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return KlimaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: Text(
              widget.text,
              maxLines: _expanded ? null : 2,
              overflow: _expanded ? null : TextOverflow.ellipsis,
              style: _soft(KlimaTypography.meta.copyWith(fontSize: 14)),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: KlimaPillButton.ink(
              label: _expanded ? 'Tutup detail' : 'Read more detail',
              trailingIcon: _expanded
                  ? KlimaIcons.caretUp
                  : KlimaIcons.arrowRight,
              onPressed: () => setState(() => _expanded = !_expanded),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bring tile (38:404): 110 x 100, emblem 32 + label. Dipakai untuk "Bawa" dan
// "Tugas".
// ---------------------------------------------------------------------------

class KlimaBringTile extends StatelessWidget {
  const KlimaBringTile({
    super.key,
    required this.label,
    required this.icon,
    this.emblem = KlimaHexPalette.lime,
  });

  final String label;
  final IconData icon;
  final KlimaHexPalette emblem;

  static const double height = 100;

  @override
  Widget build(BuildContext context) {
    return KlimaCard(
      semanticLabel: label,
      height: height,
      padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KlimaHexEmblem(icon: icon, size: 36, palette: emblem),
          const Spacer(),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _forest(KlimaTypography.caption.copyWith(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

/// Tiga tile sejajar dengan jarak 12, palet emblem bergiliran lime / mint / deep
/// seperti Figma.
class KlimaTileRow extends StatelessWidget {
  const KlimaTileRow({super.key, required this.items});

  final List<({String label, IconData icon})> items;

  static const List<KlimaHexPalette> palettes = [
    KlimaHexPalette.lime,
    KlimaHexPalette.mint,
    KlimaHexPalette.deep,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: KlimaSpacing.sm),
          Expanded(
            child: i < items.length
                ? KlimaBringTile(
                    label: items[i].label,
                    icon: items[i].icon,
                    emblem: palettes[i % palettes.length],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Requirement tile (38:441): 170 x 52, lime tint, ikon dalam kotak putih.
// ---------------------------------------------------------------------------

class KlimaRequirementTile extends StatelessWidget {
  const KlimaRequirementTile({
    super.key,
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: KlimaColors.limeTint,
        borderRadius: KlimaRadii.tileAll,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: KlimaColors.surface,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Icon(icon, size: 17, color: KlimaColors.forest),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _forest(KlimaTypography.caption.copyWith(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stat card (38:455): 104 x 66, angka + label. Hanya ringkasan kehadiran,
// bukan skor.
// ---------------------------------------------------------------------------

class KlimaStatCard extends StatelessWidget {
  const KlimaStatCard({super.key, required this.value, required this.label});

  /// "4", "11 jam".
  final String value;

  /// "event", "di lapangan".
  final String label;

  static const double height = 66;

  @override
  Widget build(BuildContext context) {
    return KlimaCard(
      semanticLabel: '$value $label',
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: _forest(KlimaTypography.header.copyWith(fontSize: 22)),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _soft(KlimaTypography.meta.copyWith(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// List (38:468): kartu berisi baris 56h (ikon + label + panah), dipisah garis.
// ---------------------------------------------------------------------------

typedef KlimaListItem = ({
  String label,
  IconData icon,
  VoidCallback? onPressed,
});

class KlimaListCard extends StatelessWidget {
  const KlimaListCard({super.key, required this.items});

  final List<KlimaListItem> items;

  static const double rowHeight = 56;

  @override
  Widget build(BuildContext context) {
    return KlimaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: KlimaColors.mintShard1,
              ),
            _ListRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.item});

  final KlimaListItem item;

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: item.onPressed,
      semanticLabel: item.label,
      expand: true,
      height: KlimaListCard.rowHeight,
      color: _transparent,
      borderRadius: KlimaRadii.tileAll,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: KlimaColors.limeTint,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Icon(item.icon, size: 17, color: KlimaColors.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _forest(KlimaTypography.label15),
            ),
          ),
          const Icon(
            KlimaIcons.caretRight,
            size: 16,
            color: KlimaColors.forest,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Baris "Berikutnya" di Agenda: tile tanggal + judul + keterangan + panah.
// ---------------------------------------------------------------------------

class KlimaNextEventRow extends StatelessWidget {
  const KlimaNextEventRow({
    super.key,
    required this.date,
    required this.title,
    required this.meta,
    required this.onPressed,
  });

  final DateTime date;
  final String title;

  /// "Sab · Kampung Melayu".
  final String meta;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return KlimaCard(
      onPressed: onPressed,
      semanticLabel: '$title, ${KlimaDateText.spoken(date)}, $meta',
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          KlimaDateTile(date: date),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _forest(KlimaTypography.label15),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _soft(KlimaTypography.meta),
                ),
              ],
            ),
          ),
          const Icon(
            KlimaIcons.caretRight,
            size: 16,
            color: KlimaColors.forest,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Event hero (38:257): 352 x 224, forest, r26, bayangan lime 6.
// ---------------------------------------------------------------------------

class KlimaEventHeroCard extends StatelessWidget {
  const KlimaEventHeroCard({
    super.key,
    required this.title,
    required this.tags,
    required this.when,
    required this.place,
    required this.status,
    required this.slotsTaken,
    required this.slotsTotal,
    this.whenIcon = KlimaIcons.calendarBlank,
  });

  final String title;

  /// Tag di atas judul (kategori, "Segera", "Cocok untuk kamu").
  final List<Widget> tags;

  /// "Sab, 7 Nov · 07.30–10.30".
  final String when;
  final IconData whenIcon;
  final String place;

  /// "Mulai 9 hari lagi".
  final String status;
  final int slotsTaken;
  final int slotsTotal;

  @override
  Widget build(BuildContext context) {
    final fraction = slotsTotal == 0 ? 0.0 : slotsTaken / slotsTotal;
    final info = KlimaTypography.body.copyWith(color: KlimaColors.textOnDark);
    return Container(
      // Ruang untuk bayangan 6 supaya total lebar = 358 seperti Figma.
      margin: const EdgeInsets.only(right: 6, bottom: 6),
      decoration: const BoxDecoration(
        color: KlimaColors.forest,
        borderRadius: KlimaRadii.heroAll,
        boxShadow: KlimaShadows.feature,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(painter: _DeepCornerPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: 6, runSpacing: 6, children: tags),
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: KlimaTypography.title.copyWith(
                      color: KlimaColors.surface,
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                KlimaIconText(
                  icon: whenIcon,
                  text: when,
                  color: KlimaColors.textOnDark,
                  style: info,
                  iconSize: 16,
                  gap: 8,
                ),
                const SizedBox(height: 8),
                KlimaIconText(
                  icon: KlimaIcons.mapPin,
                  text: place,
                  color: KlimaColors.textOnDark,
                  style: info,
                  iconSize: 16,
                  gap: 8,
                ),
                const SizedBox(height: 12),
                KlimaStatusTag(label: status, tone: KlimaStatusTone.onDark),
                const SizedBox(height: 18),
                Semantics(
                  label: '$slotsTaken dari $slotsTotal slot terisi',
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: KlimaRadii.pillAll,
                          child: SizedBox(
                            height: 8,
                            child: Stack(
                              children: [
                                const Positioned.fill(
                                  child: ColoredBox(
                                    color: KlimaColors.trackOnDark,
                                  ),
                                ),
                                FractionallySizedBox(
                                  widthFactor: fraction.clamp(0, 1),
                                  child: const ColoredBox(
                                    color: KlimaColors.lime,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$slotsTaken/$slotsTotal slot',
                        style: KlimaTypography.meta.copyWith(
                          color: KlimaColors.surface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Faset hijau tua di kanan atas kartu gelap (Event hero, kartu QR).
class _DeepCornerPainter extends CustomPainter {
  const _DeepCornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final p = Paint()..isAntiAlias = true;
    void tri(List<Offset> pts, Color c) =>
        canvas.drawPath(Path()..addPolygon(pts, true), p..color = c);
    tri([
      Offset(w - 80, 0),
      Offset(w, 0),
      Offset(w - 30, 30),
    ], KlimaColors.deepGreen3);
    tri([
      Offset(w, 0),
      Offset(w, 62),
      Offset(w - 30, 30),
    ], KlimaColors.deepGreen2);
    tri([
      Offset(w - 30, 30),
      Offset(w, 62),
      Offset(w - 22, 72),
    ], KlimaColors.deepGreen1);
  }

  @override
  bool shouldRepaint(_DeepCornerPainter oldDelegate) => false;
}

/// Hiasan sudut gelap untuk kartu lain di luar file ini (kartu QR).
class KlimaDeepCorner extends StatelessWidget {
  const KlimaDeepCorner({super.key});

  @override
  Widget build(BuildContext context) =>
      const ExcludeSemantics(child: CustomPaint(painter: _DeepCornerPainter()));
}

/// Mascot spirit kecil (dipakai kartu bulanan, kartu check-in).
class KlimaMascot extends StatelessWidget {
  const KlimaMascot({super.key, required this.spirit, required this.size});

  final SpiritPalette spirit;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    spirit.mascot,
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}
