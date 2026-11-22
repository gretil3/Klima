// Avatar spirit dan tumpukannya ("siapa yang ikut"). Sumber: Figma 36:379
// ("32 · overlap 8") dan avatar di Circle 31:292.
//
// Tanpa peringkat: hanya menunjukkan siapa yang hadir (tidak ada gamifikasi).
// Bingkai putih r14 di specimen Figma adalah konteks (kartu), bukan bagian widget;
// di layar Circle tumpukan ini langsung berada di kartu event.

import 'package:material_ui/material_ui.dart';

import '../../assets/klima_assets.dart';
import '../../theme/theme.dart';

/// Lingkaran 32 berlatar mint dengan mascot 26 di dalamnya, cincin putih 2px
/// supaya avatar yang bertumpuk tetap terpisah.
class KlimaSpiritAvatar extends StatelessWidget {
  const KlimaSpiritAvatar({super.key, required this.spirit});

  final SpiritPalette spirit;

  static const double size = 32;
  static const double imageSize = 26;
  static const double ring = 2;

  @override
  Widget build(BuildContext context) {
    return _Circle(
      color: KlimaColors.mintGround,
      child: Image.asset(
        spirit.mascot,
        width: imageSize,
        height: imageSize,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: KlimaSpiritAvatar.size,
      height: KlimaSpiritAvatar.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: KlimaColors.surface,
            spreadRadius: KlimaSpiritAvatar.ring,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Avatar bertumpuk (geser 24, tumpang tindih 8), lalu "+N" bila ada orang lain,
/// lalu nama-nama (13/800). Figma 36:379 ("lebah, penyu, mangrove, +34, Dinda, Bima").
class KlimaSpiritStack extends StatelessWidget {
  const KlimaSpiritStack({
    super.key,
    required this.spirits,
    this.extraCount = 0,
    this.names,
  });

  /// Spirit yang ditampilkan (biasanya 2-3 orang pertama).
  final List<SpiritPalette> spirits;

  /// Jumlah orang lain yang tidak ditampilkan; 0 = tanpa "+N".
  final int extraCount;

  /// Nama singkat, mis. "Dinda, Bima".
  final String? names;

  static const double overlap = 8;
  static const double step = KlimaSpiritAvatar.size - overlap;

  @override
  Widget build(BuildContext context) {
    final circles = <Widget>[
      for (final s in spirits) KlimaSpiritAvatar(spirit: s),
      if (extraCount > 0)
        _Circle(
          color: KlimaColors.limeTint,
          child: Text(
            '+$extraCount',
            style: KlimaTypography.caption.copyWith(color: KlimaColors.forest),
          ),
        ),
    ];
    final spoken = [
      ?names,
      if (extraCount > 0) 'dan $extraCount orang lain',
    ].join(' ');

    return Semantics(
      label: spoken.isEmpty ? null : 'Ikut: $spoken',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (circles.isNotEmpty)
            SizedBox(
              width: KlimaSpiritAvatar.size + step * (circles.length - 1),
              height: KlimaSpiritAvatar.size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < circles.length; i++)
                    Positioned(left: step * i, top: 0, child: circles[i]),
                ],
              ),
            ),
          if (names != null) ...[
            const SizedBox(width: 10),
            Text(
              names!,
              maxLines: 1,
              style: KlimaTypography.meta.copyWith(color: KlimaColors.forest),
            ),
          ],
        ],
      ),
    );
  }
}
