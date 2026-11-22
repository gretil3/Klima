// Header layar Klima, semuanya tinggi 44 (= tombol ikon). Sumber: Figma Components
// 4:2, section 36:389 "Navigation": main 36:396, sub 36:406, onboarding 36:415/36:421.
//
// Header hanya baris atasnya; jarak dari atas layar (contentTop 57) dan margin
// samping 16 diatur oleh layar yang memakainya.

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../buttons/buttons.dart';
import '../elements/klima_sparkle.dart';

/// Tinggi semua header.
const double _headerHeight = KlimaLayout.minTouchTarget;

/// Header tab utama: judul 24/900 + sparkle 16, aksi opsional di kanan.
/// Figma 36:396 ("Event ✦" + tombol kalender berbayangan spirit). Di layar:
/// Beranda (Share), Profil (Settings), Circle (pill area).
class KlimaMainHeader extends StatelessWidget {
  const KlimaMainHeader({super.key, required this.title, this.action});

  final String title;

  /// Biasanya [KlimaIconButton] dengan `spirit: true` atau [KlimaPillButton].
  final Widget? action;

  /// Jarak judul ke sparkle (diukur dari layar Circle, Profil, Pilih peran).
  static const double sparkleGap = 7;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _headerHeight,
      child: Row(
        children: [
          // Judul + sparkle mengambil sisa lebar (aksi tetap rapat kanan); judul
          // panjang terpotong "…" sebelum sparkle.
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KlimaTypography.header.copyWith(
                        color: KlimaColors.forest,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: sparkleGap),
                const KlimaSparkle(),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Header sub-layar: tombol kembali (atau tutup) + judul 17/900, jarak 12.
/// Figma 36:406 ("< Agenda"). Kartu bulanan memakai ikon tutup (x).
class KlimaSubHeader extends StatelessWidget {
  const KlimaSubHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.icon = KlimaIcons.caretLeft,
    this.backLabel = 'Kembali',
  });

  final String title;
  final VoidCallback? onBack;

  /// [KlimaIcons.caretLeft] (kembali) atau [KlimaIcons.x] (tutup).
  final IconData icon;

  /// Label pembaca layar untuk tombol kiri ("Kembali" / "Tutup").
  final String backLabel;

  static const double titleGap = KlimaSpacing.sm;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _headerHeight,
      child: Row(
        children: [
          KlimaIconButton(
            icon: icon,
            semanticLabel: backLabel,
            onPressed: onBack,
          ),
          const SizedBox(width: titleGap),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KlimaTypography.section.copyWith(
                  color: KlimaColors.forest,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header onboarding: tombol kembali + batang progres per langkah.
/// Langkah yang sudah/ sedang dijalani = forest, sisanya putih. Tiap batang 6h,
/// radius 3, jarak antar batang 8, jarak dari tombol 16.
/// Figma 36:415 (langkah 1 dari 2), 36:421 (langkah 2 dari 2).
class KlimaOnboardingHeader extends StatelessWidget {
  const KlimaOnboardingHeader({
    super.key,
    required this.step,
    required this.onBack,
    this.totalSteps = 2,
  }) : assert(step >= 1 && step <= totalSteps, 'step harus 1..totalSteps');

  /// Langkah aktif, mulai dari 1.
  final int step;
  final int totalSteps;
  final VoidCallback? onBack;

  static const double barHeight = 6;
  static const double barGap = KlimaSpacing.xs;
  static const double barsLeft = KlimaSpacing.md;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _headerHeight,
      child: Row(
        children: [
          KlimaIconButton(
            icon: KlimaIcons.caretLeft,
            semanticLabel: 'Kembali',
            onPressed: onBack,
          ),
          const SizedBox(width: barsLeft),
          Expanded(
            child: Semantics(
              label: 'Langkah $step dari $totalSteps',
              excludeSemantics: true,
              child: Row(
                children: [
                  for (var i = 1; i <= totalSteps; i++) ...[
                    if (i > 1) const SizedBox(width: barGap),
                    Expanded(
                      child: Container(
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: i <= step
                              ? KlimaColors.forest
                              : KlimaColors.surface,
                          borderRadius: KlimaRadii.pillAll,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
