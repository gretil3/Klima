// Kerangka bersama semua layar Klima (Phase 2 langkah 2):
//
//   latar mint + dekorasi low-poly (KlimaBackground)
//   header di y = 57 dari atas frame (Figma "Content top 57", termasuk status bar)
//   isi yang bisa digulir, margin samping 16
//   tombol bawah opsional, 30 dari bawah (Figma "Buttons 30 from bottom")
//   ruang untuk navbar dial di 4 tab utama
//
// Isi yang perlu selebar layar (daftar geser horizontal) dibungkus
// [KlimaFullBleed] supaya tidak diberi margin samping.

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../navigation/klima_dial_nav.dart';
import 'klima_background.dart';

/// Penanda: anak [KlimaScreen] ini tidak diberi margin samping.
class KlimaFullBleed extends StatelessWidget {
  const KlimaFullBleed({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

class KlimaScreen extends StatelessWidget {
  const KlimaScreen({
    super.key,
    this.header,
    this.children = const [],
    this.bottom,
    this.hasDial = false,
    this.background = KlimaBackgroundTop.spirit,
    this.headerGap = KlimaSpacing.lg,
  });

  /// Header Klima (main, sub, onboarding). null = tanpa header.
  final Widget? header;

  /// Isi layar, dari atas ke bawah.
  final List<Widget> children;

  /// Tombol di bawah layar (mis. Primary "Lanjut"), tidak ikut digulir.
  final Widget? bottom;

  /// true untuk 4 tab utama: isi diberi ruang supaya tidak tertutup dial.
  final bool hasDial;

  final KlimaBackgroundTop background;

  /// Jarak header ke isi pertama.
  final double headerGap;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final top = (KlimaLayout.contentTop - topInset)
        .clamp(KlimaSpacing.sm, KlimaLayout.contentTop)
        .toDouble();
    final listBottom = hasDial
        ? KlimaDialHandle.size.height + KlimaSpacing.xl
        : KlimaSpacing.xl;

    Widget pad(Widget w) => w is KlimaFullBleed
        ? w
        : Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KlimaLayout.sideMargin,
            ),
            child: w,
          );

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: KlimaBackground(top: background)),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(top: top, bottom: listBottom),
                    children: [
                      if (header != null) ...[
                        pad(header!),
                        SizedBox(height: headerGap),
                      ],
                      for (final c in children) pad(c),
                    ],
                  ),
                ),
                if (bottom != null)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        KlimaLayout.sideMargin,
                        KlimaSpacing.sm,
                        KlimaLayout.sideMargin,
                        KlimaLayout.buttonsFromBottom,
                      ),
                      child: bottom,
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

/// Judul seksi ("Untuk kamu", "Bawa", "Tugas") dengan aksi teks opsional di kanan
/// ("Lihat semua"). Section 17/900 forest.
class KlimaSectionTitle extends StatelessWidget {
  const KlimaSectionTitle(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: KlimaTypography.section.copyWith(
                color: KlimaColors.forest,
              ),
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}
