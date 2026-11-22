// 8 tombol Klima. Sumber: Figma Components 4:2, section 36:151 "Buttons".
// Semua nilai dari token (lib/core/theme/); perilaku tekan/nonaktif/loading/haptic/
// fokus/aksesibilitas dari [KlimaPressable].
//
// Jarak ikon-label: 8 untuk tombol 56h, 6 untuk tombol kecil. Figma memakai
// posisi absolut; nilai ini dihitung dari posisi ikon dan teks (selisih +-1px).

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import 'klima_pressable.dart';

const double _gapLarge = 8;
const double _gapSmall = 6;

/// Primary: oranye, 56h, r18, bayangan keras 4px forest, label 17/900 inkOnOrange.
/// Figma 36:158 ("Gabung event"), 36:161 dengan ikon ("Bagikan ke Story").
class KlimaPrimaryButton extends StatelessWidget {
  const KlimaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: onPressed,
      loading: loading,
      expand: expand,
      height: KlimaLayout.buttonHeight,
      padding: const EdgeInsets.symmetric(horizontal: KlimaSpacing.lg),
      color: KlimaColors.orange,
      borderRadius: KlimaRadii.cardAll,
      shadow: KlimaShadows.button,
      foreground: KlimaColors.inkOnOrange,
      child: KlimaButtonLabel(
        label: label,
        leading: icon,
        style: KlimaTypography.section,
        color: KlimaColors.inkOnOrange,
        iconSize: 20,
        gap: _gapLarge,
        flexible: expand,
      ),
    );
  }
}

/// Secondary: putih, 56h, r18, garis 2px forest, tanpa bayangan, label 16/900.
/// Figma 36:170 ("Kembali ke Beranda"), 36:173 dengan ikon 18 ("Kamu ikut").
class KlimaSecondaryButton extends StatelessWidget {
  const KlimaSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: onPressed,
      loading: loading,
      expand: expand,
      height: KlimaLayout.buttonHeight,
      padding: const EdgeInsets.symmetric(horizontal: KlimaSpacing.lg),
      color: KlimaColors.surface,
      border: Border.all(color: KlimaColors.forest, width: KlimaStroke.outline),
      borderRadius: KlimaRadii.cardAll,
      child: KlimaButtonLabel(
        label: label,
        leading: icon,
        style: KlimaTypography.label16,
        color: KlimaColors.forest,
        iconSize: 18,
        gap: _gapLarge,
        flexible: expand,
      ),
    );
  }
}

/// Share action: putih, 50h, r18 (Figma 16, keputusan tim -> 18), bayangan 3px
/// forest, ikon 17 + label 15/900. Figma 36:182 ("Simpan"), 36:186 ("Salin tautan").
class KlimaShareButton extends StatelessWidget {
  const KlimaShareButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.loading = false,
    this.expand = true,
  });

  static const double height = 50;

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: onPressed,
      loading: loading,
      expand: expand,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: KlimaSpacing.sm),
      color: KlimaColors.surface,
      borderRadius: KlimaRadii.cardAll,
      shadow: KlimaShadows.card,
      child: KlimaButtonLabel(
        label: label,
        leading: icon,
        style: KlimaTypography.label15,
        color: KlimaColors.forest,
        iconSize: 17,
        gap: _gapSmall,
        flexible: expand,
      ),
    );
  }
}

/// Icon button: lingkaran putih 44, ikon 20 forest, bayangan 3px.
/// [spirit] false = bayangan forest (36:194..36:200: kembali, tutup, lanjut);
/// true = bayangan tinta spirit aktif dari tema (36:203..36:209: share, kalender,
/// pengaturan). [semanticLabel] wajib karena tombol tidak punya teks.
class KlimaIconButton extends StatelessWidget {
  const KlimaIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.spirit = false,
  });

  static const double size = KlimaLayout.minTouchTarget;

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool spirit;

  @override
  Widget build(BuildContext context) {
    final ink = KlimaSpiritTheme.of(context).palette.ink;
    return KlimaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      height: size,
      color: KlimaColors.surface,
      borderRadius: KlimaRadii.pillAll,
      shadow: spirit ? KlimaShadows.spirit(ink) : KlimaShadows.card,
      child: SizedBox.square(
        dimension: size,
        child: Icon(icon, size: 20, color: KlimaColors.forest),
      ),
    );
  }
}

/// Pill action, 44h. Figma 36:216 dan 36:220 ("44h · ink").
class KlimaPillButton extends StatelessWidget {
  /// Pill gelap: isi forest, tanpa bayangan, label 13/900 putih, ikon 13 di kanan.
  /// Figma 36:216 ("Read more detail ->").
  const KlimaPillButton.ink({
    super.key,
    required this.label,
    required this.onPressed,
    IconData? trailingIcon,
  }) : _ink = true,
       _icon = trailingIcon;

  /// Pill terang: putih, bayangan 3px tinta spirit aktif, ikon 17 di kiri,
  /// label 14/900 forest. Figma 36:220 ("Anak Sudirman").
  const KlimaPillButton.spirit({
    super.key,
    required this.label,
    required this.onPressed,
    IconData? leadingIcon,
  }) : _ink = false,
       _icon = leadingIcon;

  static const double height = KlimaLayout.minTouchTarget;

  final String label;
  final VoidCallback? onPressed;
  final bool _ink;
  final IconData? _icon;

  @override
  Widget build(BuildContext context) {
    if (_ink) {
      return KlimaPressable(
        onPressed: onPressed,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: KlimaSpacing.md),
        color: KlimaColors.forest,
        borderRadius: KlimaRadii.pillAll,
        foreground: KlimaColors.surface,
        child: KlimaButtonLabel(
          label: label,
          trailing: _icon,
          style: KlimaTypography.label13,
          color: KlimaColors.surface,
          iconSize: 13,
          gap: _gapSmall,
        ),
      );
    }
    final ink = KlimaSpiritTheme.of(context).palette.ink;
    return KlimaPressable(
      onPressed: onPressed,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      color: KlimaColors.surface,
      borderRadius: KlimaRadii.pillAll,
      shadow: KlimaShadows.spirit(ink),
      child: KlimaButtonLabel(
        label: label,
        leading: _icon,
        style: KlimaTypography.label14,
        color: KlimaColors.forest,
        iconSize: 17,
        gap: _gapSmall,
      ),
    );
  }
}

/// Filter chip, 44h, garis 2px forest. Terpilih: isi forest + teks putih;
/// tidak: putih + teks forest. Label 14/900. Figma 36:228 (on), 36:230, 36:232 (off).
class KlimaFilterChip extends StatelessWidget {
  const KlimaFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;

  /// Dipanggil dengan nilai baru (kebalikan [selected]). null = nonaktif.
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? KlimaColors.surface : KlimaColors.forest;
    return KlimaPressable(
      onPressed: onSelected == null ? null : () => onSelected!(!selected),
      selected: selected,
      height: KlimaLayout.chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: KlimaSpacing.md),
      color: selected ? KlimaColors.forest : KlimaColors.surface,
      border: Border.all(color: KlimaColors.forest, width: KlimaStroke.outline),
      borderRadius: KlimaRadii.pillAll,
      child: KlimaButtonLabel(
        label: label,
        style: KlimaTypography.label14,
        color: fg,
      ),
    );
  }
}

enum KlimaRoundButtonSize {
  /// 52, ikon 24. Tombol QR (36:242, juga "Button · QR check-in" di Beranda 31:94).
  large(52, 24),

  /// 44, ikon 20. Tombol panah (36:239).
  small(44, 20);

  const KlimaRoundButtonSize(this.diameter, this.iconSize);
  final double diameter;
  final double iconSize;
}

/// Round action: lingkaran lime, ikon forest, tanpa bayangan. Figma 36:238
/// ("52 / 44 · lime"). Wadah gelap di Figma (forest, r18) dibangun bersama kartu
/// yang memakainya, bukan bagian tombol ini.
class KlimaRoundButton extends StatelessWidget {
  const KlimaRoundButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.size = KlimaRoundButtonSize.large,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final KlimaRoundButtonSize size;

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      height: size.diameter,
      color: KlimaColors.lime,
      borderRadius: KlimaRadii.pillAll,
      child: SizedBox.square(
        dimension: size.diameter,
        child: Icon(icon, size: size.iconSize, color: KlimaColors.forest),
      ),
    );
  }
}

/// Text button: tanpa latar, 44h, label 15/900 forest. Figma 36:249
/// ("Aku sudah punya akun").
class KlimaTextButton extends StatelessWidget {
  const KlimaTextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: onPressed,
      height: KlimaLayout.minTouchTarget,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      color: const Color(0x00000000),
      borderRadius: KlimaRadii.tileAll,
      child: KlimaButtonLabel(
        label: label,
        style: KlimaTypography.label15,
        color: KlimaColors.forest,
      ),
    );
  }
}
