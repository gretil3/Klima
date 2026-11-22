// Halaman pratinjau token desain (khusus pengembangan, BUKAN bagian app).
// Jalankan terpisah dari main.dart:
//   flutter run -d chrome -t lib/dev/token_preview.dart
// Memakai KlimaTheme.light() (langkah 2): Nunito lokal + ThemeData dari token.

import 'package:material_ui/material_ui.dart';

import '../core/assets/klima_assets.dart';
import '../core/theme/theme.dart';
import '../core/widgets/widgets.dart';

void main() => runApp(const TokenPreviewApp());

class TokenPreviewApp extends StatelessWidget {
  const TokenPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Klima · Token',
      debugShowCheckedModeBanner: false,
      theme: KlimaTheme.light(),
      home: const TokenPreviewPage(),
    );
  }
}

class TokenPreviewPage extends StatelessWidget {
  const TokenPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Latar mintGround sekarang datang dari tema (scaffoldBackgroundColor).
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            KlimaLayout.sideMargin,
            KlimaSpacing.xl,
            KlimaLayout.sideMargin,
            48,
          ),
          children: const [
            _Intro(),
            _DialSection(),
            _HeaderSection(),
            _ElementSection(),
            _ButtonSection(),
            _ColourSection(),
            _RampSection(),
            _SpiritSection(),
            _TypeSection(),
            _WeightSection(),
            _AssetSection(),
            _SpacingSection(),
            _RadiusSection(),
            _ShadowSection(),
            _ComboSection(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- helpers

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

TextStyle _ink(TextStyle s, [Color color = KlimaColors.forest]) =>
    s.copyWith(color: color);

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.node,
    required this.child,
    this.fromFigma = true,
  });

  final String title;
  final String node;
  final Widget child;

  /// false untuk bagian yang bukan dari node Figma (mis. sketsa gabungan).
  final bool fromFigma;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _ink(KlimaTypography.header)),
          const SizedBox(height: 2),
          Text(
            fromFigma ? 'Figma $node' : node,
            style: _ink(KlimaTypography.meta, KlimaColors.greenSoft),
          ),
          const SizedBox(height: KlimaSpacing.md),
          child,
        ],
      ),
    );
  }
}

/// Grid dua kolom selebar layar.
class _TwoColumn extends StatelessWidget {
  const _TwoColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - KlimaSpacing.sm) / 2;
        return Wrap(
          spacing: KlimaSpacing.sm,
          runSpacing: KlimaSpacing.md,
          children: [for (final c in children) SizedBox(width: w, child: c)],
        );
      },
    );
  }
}

// ---------------------------------------------------------------- intro

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Klima', style: _ink(KlimaTypography.display)),
        Text('Token desain · langkah 7', style: _ink(KlimaTypography.title)),
        const SizedBox(height: KlimaSpacing.sm),
        Container(
          padding: const EdgeInsets.all(KlimaSpacing.sm),
          decoration: const BoxDecoration(
            color: KlimaColors.limeTint,
            borderRadius: KlimaRadii.tileAll,
          ),
          child: Text(
            'Semua nilai di halaman ini dibaca dari konstanta di '
            'lib/core/theme/. Font Nunito dibundel lokal (700/800/900), tema dari KlimaTheme.light().',
            style: _ink(KlimaTypography.meta),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- colours

class _ColourSection extends StatelessWidget {
  const _ColourSection();

  static const _swatches = <(String, Color, String)>[
    ('mintGround', KlimaColors.mintGround, '60 · latar halaman'),
    ('surface', KlimaColors.surface, '60 · kartu'),
    ('forest', KlimaColors.forest, '30 · tinta, kartu gelap'),
    ('greenSoft', KlimaColors.greenSoft, '30 · teks sekunder'),
    ('lime', KlimaColors.lime, '30 · sorotan, tile'),
    ('limeTint', KlimaColors.limeTint, '30 · isian tipis'),
    ('orange', KlimaColors.orange, 'CTA · Segera'),
    ('spiritSample', KlimaColors.spiritSample, '10 · contoh saja'),
    ('inkOnOrange', KlimaColors.inkOnOrange, 'teks di atas oranye'),
    ('textOnDark', KlimaColors.textOnDark, 'teks di kartu gelap'),
    ('trackOnDark', KlimaColors.trackOnDark, 'jalur slot di gelap'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Warna 60 / 30 / 10',
      node: '41:151',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _RatioBar(),
          const SizedBox(height: KlimaSpacing.lg),
          _TwoColumn(
            children: [
              for (final (name, color, role) in _swatches)
                _Swatch(name: name, color: color, role: role),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatioBar extends StatelessWidget {
  const _RatioBar();

  @override
  Widget build(BuildContext context) {
    Widget part(int flex, Gradient? g, Color? c, String label, Color text) =>
        Expanded(
          flex: flex,
          child: Container(
            height: 40,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: KlimaSpacing.xs),
            decoration: BoxDecoration(gradient: g, color: c),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: _ink(KlimaTypography.caption, text),
            ),
          ),
        );

    return ClipRRect(
      borderRadius: KlimaRadii.tileAll,
      child: Row(
        children: [
          part(
            KlimaColorRatio.main,
            const LinearGradient(
              colors: [
                KlimaColors.mintGround,
                KlimaColors.mintGround,
                KlimaColors.surface,
              ],
              stops: [0, 0.7, 0.7],
            ),
            null,
            '60 · Main',
            KlimaColors.forest,
          ),
          part(
            KlimaColorRatio.charm,
            const LinearGradient(
              colors: [
                KlimaColors.forest,
                KlimaColors.forest,
                KlimaColors.lime,
              ],
              stops: [0, 0.6, 0.6],
            ),
            null,
            '30 · Charm',
            KlimaColors.surface,
          ),
          part(
            KlimaColorRatio.spirit,
            null,
            KlimaColors.spiritSample,
            '10',
            SpiritPalette.kepik.ink,
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color, required this.role});

  final String name;
  final Color color;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: color,
            borderRadius: KlimaRadii.cardAll,
            border: Border.all(color: KlimaColors.mintShard4),
          ),
        ),
        const SizedBox(height: KlimaSpacing.xs),
        Text(
          name,
          style: _ink(
            KlimaTypography.body.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        Text(
          _hex(color),
          style: _ink(KlimaTypography.meta, KlimaColors.greenSoft),
        ),
        Text(role, style: _ink(KlimaTypography.caption, KlimaColors.greenSoft)),
      ],
    );
  }
}

class _RampSection extends StatelessWidget {
  const _RampSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Gradasi',
      node: '41:195 · 41:207 · 41:219',
      child: Column(
        children: [
          _Ramp('Mint shards', KlimaColors.mintShards, KlimaColors.forest),
          _Ramp('Lime facets', KlimaColors.limeFacets, KlimaColors.forest),
          _Ramp('Deep green', KlimaColors.deepGreens, KlimaColors.surface),
        ],
      ),
    );
  }
}

class _Ramp extends StatelessWidget {
  const _Ramp(this.label, this.colors, this.textColor);

  final String label;
  final List<Color> colors;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: KlimaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _ink(KlimaTypography.meta)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: KlimaRadii.tileAll,
            child: Row(
              children: [
                for (final c in colors)
                  Expanded(
                    child: Container(
                      height: 52,
                      color: c,
                      alignment: Alignment.bottomLeft,
                      padding: const EdgeInsets.all(5),
                      child: Text(
                        _hex(c).substring(1),
                        style: _ink(
                          KlimaTypography.caption.copyWith(fontSize: 10),
                          textColor,
                        ),
                      ),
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

// ---------------------------------------------------------------- spirits

class _SpiritSection extends StatelessWidget {
  const _SpiritSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Spirit',
      node: '41:228 · bayangan spiritHero 4px',
      child: Column(
        children: [for (final p in SpiritPalette.all) _SpiritCard(p)],
      ),
    );
  }
}

class _SpiritCard extends StatelessWidget {
  const _SpiritCard(this.p);

  final SpiritPalette p;

  @override
  Widget build(BuildContext context) {
    final roles = <(String, Color)>[
      ('ground', p.ground),
      ('platform', p.platform),
      ('side', p.side),
      ('ink', p.ink),
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: KlimaSpacing.lg),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.ground,
        borderRadius: KlimaRadii.heroAll,
        boxShadow: KlimaShadows.spiritHero(p.ink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.displayName,
                  style: _ink(KlimaTypography.header, p.ink),
                ),
              ),
              // Alas mascot sederhana: platform di atas, side di bawah.
              Column(
                children: [
                  Container(
                    width: 72,
                    height: 14,
                    decoration: BoxDecoration(
                      color: p.platform,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(7),
                      ),
                    ),
                  ),
                  Container(width: 72, height: 8, color: p.side),
                ],
              ),
            ],
          ),
          const SizedBox(height: KlimaSpacing.sm),
          Row(
            children: [
              for (final (name, c) in roles)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 28,
                          decoration: BoxDecoration(
                            color: c,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(8),
                            ),
                            border: Border.all(color: p.platform),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(name, style: _ink(KlimaTypography.caption, p.ink)),
                        Text(
                          _hex(c),
                          style: _ink(
                            KlimaTypography.caption.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                            p.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- type

class _TypeSection extends StatelessWidget {
  const _TypeSection();

  static const _rows = <(String, TextStyle, String, String)>[
    ('display', KlimaTypography.display, '48 / 900 · 42:288', 'Klima'),
    ('title', KlimaTypography.title, '28 / 900 · 42:291', 'Pilih peran'),
    ('header', KlimaTypography.header, '24 / 900 · 42:294', 'Halo, Raka'),
    ('section', KlimaTypography.section, '17 / 900 · 42:297', 'Untuk kamu'),
    ('body', KlimaTypography.body, '15 / 700 · 42:300', 'Hutan Mangrove PIK'),
    ('meta', KlimaTypography.meta, '13 / 800 · 42:303', 'Mulai 9 hari lagi'),
    ('caption', KlimaTypography.caption, '12 / 900 · 42:306', 'Sab, 31 Okt'),
    (
      'captionCaps',
      KlimaTypography.captionCaps,
      '12 / 900 · +1px · 38:252',
      'SAB, 31 OKT',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Tipografi',
      node: '42:282 · tinggi baris 115%',
      child: Container(
        decoration: const BoxDecoration(
          color: KlimaColors.surface,
          borderRadius: KlimaRadii.cardAll,
          boxShadow: KlimaShadows.card,
        ),
        child: Column(
          children: [
            for (var i = 0; i < _rows.length; i++)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: KlimaSpacing.md,
                  vertical: KlimaSpacing.sm,
                ),
                decoration: BoxDecoration(
                  border: i == _rows.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: KlimaColors.mintShard2),
                        ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_rows[i].$1} · ${_rows[i].$3}',
                      style: _ink(
                        KlimaTypography.caption,
                        KlimaColors.greenSoft,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(_rows[i].$4, style: _ink(_rows[i].$2)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bukti langkah 2: tiga berat Nunito harus terlihat berbeda, teks TANPA gaya
/// mengikuti tema (bodyMedium = body 15/700, warna onSurface = forest), dan warna
/// spirit dibaca dari ThemeExtension, bukan dari konstanta.
class _WeightSection extends StatelessWidget {
  const _WeightSection();

  @override
  Widget build(BuildContext context) {
    final spirit = KlimaSpiritTheme.of(context).palette;
    final base = KlimaTypography.header;
    return _Section(
      title: 'Berat Nunito',
      node: 'Font lokal · 700 / 800 / 900',
      fromFigma: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(KlimaSpacing.md),
        decoration: const BoxDecoration(
          color: KlimaColors.surface,
          borderRadius: KlimaRadii.cardAll,
          boxShadow: KlimaShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, w) in const [
              ('700 Bold', FontWeight.w700),
              ('800 ExtraBold', FontWeight.w800),
              ('900 Black', FontWeight.w900),
            ]) ...[
              Text(
                label,
                style: _ink(KlimaTypography.caption, KlimaColors.greenSoft),
              ),
              Text(
                'Hutan Mangrove PIK',
                style: _ink(base.copyWith(fontWeight: w)),
              ),
              const SizedBox(height: KlimaSpacing.xs),
            ],
            const Divider(height: KlimaSpacing.xl),
            Text(
              'Teks tanpa gaya (dari tema)',
              style: _ink(KlimaTypography.caption, KlimaColors.greenSoft),
            ),
            const Text('Mulai 9 hari lagi di Jakarta Utara'),
            const SizedBox(height: KlimaSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: KlimaSpacing.sm,
                vertical: KlimaSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: spirit.ground,
                borderRadius: KlimaRadii.pillAll,
                border: Border.all(color: spirit.platform),
              ),
              child: Text(
                'Spirit dari tema: ${spirit.displayName}',
                style: _ink(KlimaTypography.meta, spirit.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- assets

/// Bukti langkah 3: hero dipotong seperti Figma 29:20 (390 x 466, cover), dan tiap
/// mascot tampil di atas papan catur (latar transparan terlihat menembus) dan di atas
/// warna ground spiritnya, dalam ukuran Profil (160), Spirit hero (148) dan avatar (26).
class _AssetSection extends StatelessWidget {
  const _AssetSection();

  @override
  Widget build(BuildContext context) {
    final spirit = KlimaSpiritTheme.of(context).palette;
    return _Section(
      title: 'Aset gambar',
      node: '26:2..26:8 · 17:3',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'hero · 390 × 466 · cover (29:20)',
            style: _ink(KlimaTypography.meta),
          ),
          const SizedBox(height: KlimaSpacing.xs),
          ClipRRect(
            borderRadius: KlimaRadii.tileAll,
            child: AspectRatio(
              aspectRatio: 390 / 466,
              child: Image.asset(KlimaAssets.hero, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: KlimaSpacing.lg),
          Text(
            'mascot ${spirit.displayName} · 160 (Profil 32:101)',
            style: _ink(KlimaTypography.meta),
          ),
          const SizedBox(height: KlimaSpacing.xs),
          Row(
            children: [
              _Checker(child: Image.asset(spirit.mascot, width: 160)),
              const SizedBox(width: KlimaSpacing.sm),
              Expanded(
                child: Container(
                  height: 160,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: spirit.ground,
                    borderRadius: KlimaRadii.cardAll,
                  ),
                  child: Image.asset(spirit.mascot, width: 148),
                ),
              ),
            ],
          ),
          const SizedBox(height: KlimaSpacing.lg),
          for (final p in SpiritPalette.all) _MascotRow(p),
        ],
      ),
    );
  }
}

class _MascotRow extends StatelessWidget {
  const _MascotRow(this.p);

  final SpiritPalette p;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: KlimaSpacing.sm),
      child: Row(
        children: [
          _Checker(size: 72, child: Image.asset(p.mascot, width: 72)),
          const SizedBox(width: KlimaSpacing.xs),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: p.ground,
              borderRadius: KlimaRadii.tileAll,
              boxShadow: KlimaShadows.spirit(p.ink),
            ),
            child: Image.asset(p.mascot),
          ),
          const SizedBox(width: KlimaSpacing.sm),
          // Avatar Circle 31:292: lingkaran 32 dengan gambar 26.
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.ground,
              shape: BoxShape.circle,
              border: Border.all(color: p.platform),
            ),
            child: Image.asset(p.mascot, width: 26),
          ),
          const SizedBox(width: KlimaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.displayName, style: _ink(KlimaTypography.section)),
                Text(
                  p.mascot,
                  style: _ink(KlimaTypography.caption, KlimaColors.greenSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Papan catur abu-abu: bagian transparan gambar akan memperlihatkan pola ini.
class _Checker extends StatelessWidget {
  const _Checker({required this.child, this.size = 160});

  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: KlimaRadii.tileAll,
      child: CustomPaint(
        painter: const _CheckerPainter(),
        child: SizedBox.square(dimension: size, child: child),
      ),
    );
  }
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 8.0;
    final light = Paint()..color = const Color(0xFFFFFFFF);
    final dark = Paint()..color = const Color(0xFFD0D0D0);
    for (var y = 0.0; y < size.height; y += cell) {
      for (var x = 0.0; x < size.width; x += cell) {
        final odd = ((x / cell).floor() + (y / cell).floor()).isOdd;
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), odd ? dark : light);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter oldDelegate) => false;
}

// ---------------------------------------------------------------- layout

class _SpacingSection extends StatelessWidget {
  const _SpacingSection();

  static const _steps = <(String, double)>[
    ('xs', KlimaSpacing.xs),
    ('sm', KlimaSpacing.sm),
    ('md', KlimaSpacing.md),
    ('lg', KlimaSpacing.lg),
    ('xl', KlimaSpacing.xl),
  ];

  static const _layout = <(String, double)>[
    ('sideMargin', KlimaLayout.sideMargin),
    ('contentTop', KlimaLayout.contentTop),
    ('buttonsFromBottom', KlimaLayout.buttonsFromBottom),
    ('minTouchTarget', KlimaLayout.minTouchTarget),
    ('buttonHeight', KlimaLayout.buttonHeight),
    ('rowHeight', KlimaLayout.rowHeight),
    ('chipHeight', KlimaLayout.chipHeight),
  ];

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Spasi dan bingkai',
      node: '42:313 · 42:347',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (name, v) in _steps)
                Padding(
                  padding: const EdgeInsets.only(right: KlimaSpacing.lg),
                  child: Column(
                    children: [
                      Container(
                        width: v,
                        height: v,
                        decoration: const BoxDecoration(
                          color: KlimaColors.lime,
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(name, style: _ink(KlimaTypography.caption)),
                      Text(
                        v.toInt().toString(),
                        style: _ink(
                          KlimaTypography.caption,
                          KlimaColors.greenSoft,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: KlimaSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(KlimaSpacing.md),
            decoration: const BoxDecoration(
              color: KlimaColors.surface,
              borderRadius: KlimaRadii.cardAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Frame ${KlimaLayout.frameWidth.toInt()} × ${KlimaLayout.frameHeight.toInt()}',
                  style: _ink(KlimaTypography.section),
                ),
                const SizedBox(height: 6),
                for (final (name, v) in _layout)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(name, style: _ink(KlimaTypography.meta)),
                        ),
                        Text(
                          '${v.toInt()}',
                          style: _ink(
                            KlimaTypography.meta,
                            KlimaColors.greenSoft,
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

class _Specimen extends StatelessWidget {
  const _Specimen({
    required this.label,
    required this.sub,
    required this.decoration,
  });

  final String label;
  final String sub;
  final BoxDecoration decoration;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 72, decoration: decoration),
        const SizedBox(height: KlimaSpacing.xs),
        Text(label, style: _ink(KlimaTypography.meta)),
        Text(sub, style: _ink(KlimaTypography.caption, KlimaColors.greenSoft)),
      ],
    );
  }
}

class _RadiusSection extends StatelessWidget {
  const _RadiusSection();

  static const _items = <(String, double, String)>[
    ('tile', KlimaRadii.tile, '12 · 42:326'),
    ('card', KlimaRadii.card, '18 · 42:328 (juga 16 & 22)'),
    ('hero', KlimaRadii.hero, '26 · 42:330'),
    ('pill', KlimaRadii.pill, 'setengah tinggi · 42:332'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Radius dan garis',
      node: '42:325 · garis 2px',
      child: _TwoColumn(
        children: [
          for (final (name, r, sub) in _items)
            _Specimen(
              label: name,
              sub: sub,
              decoration: BoxDecoration(
                color: KlimaColors.surface,
                borderRadius: BorderRadius.all(Radius.circular(r)),
                border: Border.all(
                  color: KlimaColors.forest,
                  width: KlimaStroke.outline,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShadowSection extends StatelessWidget {
  const _ShadowSection();

  @override
  Widget build(BuildContext context) {
    BoxDecoration d(List<BoxShadow> s) => BoxDecoration(
      color: KlimaColors.surface,
      borderRadius: KlimaRadii.cardAll,
      boxShadow: s,
    );
    return _Section(
      title: 'Bayangan keras',
      node: '42:336 · tanpa blur',
      child: _TwoColumn(
        children: [
          _Specimen(
            label: 'card',
            sub: '3px forest · 42:337',
            decoration: d(KlimaShadows.card),
          ),
          _Specimen(
            label: 'button',
            sub: '4px forest · 42:339',
            decoration: d(KlimaShadows.button),
          ),
          _Specimen(
            label: 'feature',
            sub: '6px lime · 42:341',
            decoration: d(KlimaShadows.feature),
          ),
          _Specimen(
            label: 'spirit(ink)',
            sub: '3px tinta spirit · 42:343',
            decoration: d(KlimaShadows.spirit(SpiritPalette.kepik.ink)),
          ),
          _Specimen(
            label: 'spiritHero(ink)',
            sub: '4px tinta spirit · 38:215',
            decoration: d(KlimaShadows.spiritHero(SpiritPalette.penyu.ink)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- combo

/// Sketsa cepat yang menggabungkan token. BUKAN komponen final (itu langkah 4 dst).
class _ComboSection extends StatelessWidget {
  const _ComboSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Contoh gabungan',
      node: 'Sketsa, bukan komponen final',
      fromFigma: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Primary: oranye, r18, bayangan button 4px, teks inkOnOrange.
          Container(
            height: KlimaLayout.buttonHeight,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: KlimaColors.orange,
              borderRadius: KlimaRadii.cardAll,
              boxShadow: KlimaShadows.button,
            ),
            child: Text(
              'Gabung event',
              style: _ink(KlimaTypography.section, KlimaColors.inkOnOrange),
            ),
          ),
          const SizedBox(height: KlimaSpacing.md),
          // Secondary: surface, garis 2px forest.
          Container(
            height: KlimaLayout.buttonHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: KlimaColors.surface,
              borderRadius: KlimaRadii.cardAll,
              border: Border.all(
                color: KlimaColors.forest,
                width: KlimaStroke.outline,
              ),
            ),
            child: Text(
              'Kembali ke Beranda',
              style: _ink(KlimaTypography.section),
            ),
          ),
          const SizedBox(height: KlimaSpacing.xl),
          // Kartu gelap: forest, bayangan feature, teks textOnDark, jalur trackOnDark.
          Container(
            padding: const EdgeInsets.all(KlimaSpacing.lg),
            decoration: const BoxDecoration(
              color: KlimaColors.forest,
              borderRadius: KlimaRadii.heroAll,
              boxShadow: KlimaShadows.feature,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: const BoxDecoration(
                    color: KlimaColors.orange,
                    borderRadius: KlimaRadii.pillAll,
                  ),
                  child: Text(
                    'Segera',
                    style: _ink(
                      KlimaTypography.caption,
                      KlimaColors.inkOnOrange,
                    ),
                  ),
                ),
                const SizedBox(height: KlimaSpacing.sm),
                Text(
                  'SAB, 31 OKT',
                  style: _ink(KlimaTypography.captionCaps, KlimaColors.lime),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tanam 100 Mangrove',
                  style: _ink(KlimaTypography.title, KlimaColors.surface),
                ),
                const SizedBox(height: KlimaSpacing.xs),
                Text(
                  'Hutan Mangrove PIK',
                  style: _ink(KlimaTypography.body, KlimaColors.textOnDark),
                ),
                const SizedBox(height: KlimaSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(4),
                        ),
                        child: SizedBox(
                          height: 8,
                          child: Stack(
                            children: [
                              Container(color: KlimaColors.trackOnDark),
                              FractionallySizedBox(
                                widthFactor: 36 / 48,
                                child: Container(color: KlimaColors.lime),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: KlimaSpacing.sm),
                    Text(
                      '36/48 slot',
                      style: _ink(KlimaTypography.meta, KlimaColors.surface),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- buttons

/// Bukti langkah 4: 8 tombol dari Figma 36:151 dengan susunan seperti specimen,
/// plus keadaan nonaktif dan loading. Teks "Terakhir ditekan" membuktikan
/// onPressed benar-benar terpanggil.
class _ButtonSection extends StatefulWidget {
  const _ButtonSection();

  @override
  State<_ButtonSection> createState() => _ButtonSectionState();
}

class _ButtonSectionState extends State<_ButtonSection> {
  String _last = '-';
  bool _loading = false;
  final Set<String> _filters = {'Semua'};

  void _tap(String name) => setState(() => _last = name);

  Future<void> _fakeLoad() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _loading = false);
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(
      top: KlimaSpacing.lg,
      bottom: KlimaSpacing.xs,
    ),
    child: Text(text, style: _ink(KlimaTypography.meta, KlimaColors.greenSoft)),
  );

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: KlimaSpacing.md);
    return _Section(
      title: 'Tombol',
      node: '36:151',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(KlimaSpacing.sm),
            decoration: const BoxDecoration(
              color: KlimaColors.limeTint,
              borderRadius: KlimaRadii.tileAll,
            ),
            child: Text(
              'Terakhir ditekan: $_last',
              style: _ink(KlimaTypography.meta),
            ),
          ),
          _label('Primary · 56h · r18 · 4px (36:158, 36:161)'),
          KlimaPrimaryButton(
            label: 'Gabung event',
            onPressed: () => _tap('Gabung event'),
          ),
          gap,
          KlimaPrimaryButton(
            label: 'Bagikan ke Story',
            icon: KlimaIcons.instagramLogo,
            onPressed: () => _tap('Bagikan ke Story'),
          ),
          gap,
          KlimaPrimaryButton(
            label: 'Coba loading 2 detik',
            loading: _loading,
            onPressed: _fakeLoad,
          ),
          gap,
          const KlimaPrimaryButton(label: 'Nonaktif', onPressed: null),
          _label('Secondary · 56h · garis 2px (36:170, 36:173)'),
          KlimaSecondaryButton(
            label: 'Kembali ke Beranda',
            onPressed: () => _tap('Kembali ke Beranda'),
          ),
          gap,
          KlimaSecondaryButton(
            label: 'Kamu ikut · tiket di Beranda',
            icon: KlimaIcons.checkCircle,
            onPressed: () => _tap('Kamu ikut'),
          ),
          _label('Share action · 50h · 3px (36:182, 36:186)'),
          Row(
            children: [
              Expanded(
                child: KlimaShareButton(
                  label: 'Simpan',
                  icon: KlimaIcons.downloadSimple,
                  onPressed: () => _tap('Simpan'),
                ),
              ),
              const SizedBox(width: KlimaSpacing.md),
              Expanded(
                child: KlimaShareButton(
                  label: 'Salin tautan',
                  icon: KlimaIcons.link,
                  onPressed: () => _tap('Salin tautan'),
                ),
              ),
            ],
          ),
          _label('Icon button · 44 · forest / spirit (36:194..36:209)'),
          Wrap(
            spacing: KlimaSpacing.md,
            runSpacing: KlimaSpacing.md,
            children: [
              for (final (icon, name, spirit) in const [
                (KlimaIcons.caretLeft, 'Kembali', false),
                (KlimaIcons.x, 'Tutup', false),
                (KlimaIcons.caretRight, 'Lanjut', false),
                (KlimaIcons.export, 'Bagikan', true),
                (KlimaIcons.calendarBlank, 'Agenda', true),
                (KlimaIcons.gearSix, 'Pengaturan', true),
              ])
                KlimaIconButton(
                  icon: icon,
                  semanticLabel: name,
                  spirit: spirit,
                  onPressed: () => _tap(name),
                ),
            ],
          ),
          _label('Pill action · 44h (36:216, 36:220)'),
          Wrap(
            spacing: KlimaSpacing.md,
            runSpacing: KlimaSpacing.md,
            children: [
              KlimaPillButton.ink(
                label: 'Read more detail',
                trailingIcon: KlimaIcons.arrowRight,
                onPressed: () => _tap('Read more detail'),
              ),
              KlimaPillButton.spirit(
                label: 'Anak Sudirman',
                leadingIcon: KlimaIcons.mapPin,
                onPressed: () => _tap('Anak Sudirman'),
              ),
            ],
          ),
          _label('Filter chip · 44h · on / off (36:228..36:232)'),
          Wrap(
            spacing: KlimaSpacing.md,
            runSpacing: KlimaSpacing.md,
            children: [
              for (final name in const [
                'Semua',
                'Tanam pohon',
                'Relawan bencana',
              ])
                KlimaFilterChip(
                  label: name,
                  selected: _filters.contains(name),
                  onSelected: (on) => setState(() {
                    on ? _filters.add(name) : _filters.remove(name);
                    _last = '$name: ${on ? 'on' : 'off'}';
                  }),
                ),
            ],
          ),
          _label('Round action · 52 / 44 · lime (36:238)'),
          // Wadah ini hanya peraga (forest, r18, padding 12, jarak 16) seperti Figma.
          Container(
            padding: const EdgeInsets.all(KlimaSpacing.sm),
            decoration: const BoxDecoration(
              color: KlimaColors.forest,
              borderRadius: KlimaRadii.cardAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KlimaRoundButton(
                  icon: KlimaIcons.qrCode,
                  semanticLabel: 'Check-in QR',
                  onPressed: () => _tap('QR'),
                ),
                const SizedBox(width: KlimaSpacing.md),
                KlimaRoundButton(
                  icon: KlimaIcons.arrowRight,
                  semanticLabel: 'Lanjut',
                  size: KlimaRoundButtonSize.small,
                  onPressed: () => _tap('Panah'),
                ),
              ],
            ),
          ),
          _label('Text button · 44h (36:249)'),
          KlimaTextButton(
            label: 'Aku sudah punya akun',
            onPressed: () => _tap('Aku sudah punya akun'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- tags + elements

/// Bukti langkah 5: tag dan elemen kecil dari Figma 36:251 dan 36:298, disusun
/// seperti specimen. Bingkai forest = konteks "di atas kartu gelap".
class _ElementSection extends StatelessWidget {
  const _ElementSection();

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(
      top: KlimaSpacing.lg,
      bottom: KlimaSpacing.xs,
    ),
    child: Text(text, style: _ink(KlimaTypography.meta, KlimaColors.greenSoft)),
  );

  Widget _onDark(Widget child) => Container(
    padding: const EdgeInsets.all(6),
    decoration: const BoxDecoration(
      color: KlimaColors.forest,
      borderRadius: KlimaRadii.pillAll,
    ),
    child: child,
  );

  Widget _row(List<Widget> children) => Wrap(
    spacing: KlimaSpacing.md,
    runSpacing: KlimaSpacing.sm,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Tag dan elemen',
      node: '36:251 · 36:298',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Status · 12/900 · pill (36:258..36:266)'),
          _row([
            const KlimaStatusTag(label: 'Segera', tone: KlimaStatusTone.urgent),
            const KlimaStatusTag(label: 'Mulai 2 hari lagi'),
            _onDark(
              const KlimaStatusTag(
                label: 'Mulai 9 hari lagi',
                tone: KlimaStatusTone.onDark,
              ),
            ),
          ]),
          _label('Category · 12/900 · pill (36:275..36:279)'),
          _row([
            const KlimaCategoryTag(label: 'Tanam pohon'),
            const KlimaCategoryTag(label: 'Relawan bencana'),
            _onDark(
              const KlimaCategoryTag.highlight(label: 'Cocok untuk kamu'),
            ),
          ]),
          _label(
            'Identity · peran · terverifikasi · placeholder (36:288..36:296)',
          ),
          _row(const [
            KlimaRoleTag(label: 'Commuter', icon: KlimaIcons.train),
            KlimaVerifiedTag(label: 'Raka & Kiki check-in'),
            KlimaPlaceholderTag(label: 'tagline menyusul'),
          ]),
          _label('Date tile · 46×50 · r12 (36:305, 36:308)'),
          _row([
            KlimaDateTile(date: DateTime(2026, 10, 31)),
            KlimaDateTile(date: DateTime(2026, 11, 7)),
          ]),
          _label('Ticket date strip · 64w · lime / mint (36:315, 36:318)'),
          _row([
            KlimaTicketDateStrip(date: DateTime(2026, 11, 7)),
            KlimaTicketDateStrip(
              date: DateTime(2026, 11, 14),
              highlighted: false,
            ),
          ]),
          _label('Hex emblem · 32 / 40 / 48 / 52 (36:325..36:365)'),
          _row(const [
            KlimaHexEmblem(icon: KlimaIcons.recycle, size: 32),
            KlimaHexEmblem(
              icon: KlimaIcons.waves,
              size: 40,
              palette: KlimaHexPalette.mint,
            ),
            KlimaHexEmblem(
              icon: KlimaIcons.plant,
              size: 48,
              palette: KlimaHexPalette.deep,
            ),
            KlimaHexEmblem(
              icon: KlimaIcons.check,
              size: 52,
              palette: KlimaHexPalette.deep,
            ),
            KlimaHexEmblem(icon: KlimaIcons.train, size: 48),
          ]),
          _label('Spirit stack · 32 · overlap 8 (36:379)'),
          // Bingkai putih r14 + padding 10 = konteks specimen Figma.
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: KlimaColors.surface,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: const KlimaSpiritStack(
              spirits: [
                SpiritPalette.lebah,
                SpiritPalette.penyu,
                SpiritPalette.mangrove,
              ],
              extraCount: 34,
              names: 'Dinda, Bima',
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- headers

/// Bukti langkah 6: header main, sub dan onboarding (Figma 36:389), selebar
/// konten layar (390 - 2 x 16). Tombol di header memanggil onPressed sungguhan.
class _HeaderSection extends StatefulWidget {
  const _HeaderSection();

  @override
  State<_HeaderSection> createState() => _HeaderSectionState();
}

class _HeaderSectionState extends State<_HeaderSection> {
  String _last = '-';
  int _step = 1;

  void _tap(String name) => setState(() => _last = name);

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(
      top: KlimaSpacing.lg,
      bottom: KlimaSpacing.xs,
    ),
    child: Text(text, style: _ink(KlimaTypography.meta, KlimaColors.greenSoft)),
  );

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Header',
      node: '36:389',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(KlimaSpacing.sm),
            decoration: const BoxDecoration(
              color: KlimaColors.limeTint,
              borderRadius: KlimaRadii.tileAll,
            ),
            child: Text(
              'Terakhir ditekan: $_last',
              style: _ink(KlimaTypography.meta),
            ),
          ),
          _label('Main · 44h · judul + sparkle + aksi (36:396)'),
          KlimaMainHeader(
            title: 'Event',
            action: KlimaIconButton(
              icon: KlimaIcons.calendarBlank,
              semanticLabel: 'Agenda',
              spirit: true,
              onPressed: () => _tap('Agenda'),
            ),
          ),
          _label('Main · dengan pill (layar Circle 31:272)'),
          KlimaMainHeader(
            title: 'Circle',
            action: KlimaPillButton.spirit(
              label: 'Anak Sudirman',
              leadingIcon: KlimaIcons.mapPin,
              onPressed: () => _tap('Anak Sudirman'),
            ),
          ),
          _label('Sub · 44h · kembali + judul (36:406)'),
          KlimaSubHeader(title: 'Agenda', onBack: () => _tap('Kembali')),
          _label('Sub · tutup (layar Kartu bulanan 32:170)'),
          KlimaSubHeader(
            title: 'Kartu bulanan',
            icon: KlimaIcons.x,
            backLabel: 'Tutup',
            onBack: () => _tap('Tutup'),
          ),
          _label('Onboarding · langkah $_step dari 2 (36:415, 36:421)'),
          KlimaOnboardingHeader(
            step: _step,
            onBack: () => setState(() {
              _step = _step == 1 ? 2 : 1;
              _last = 'Kembali (onboarding)';
            }),
          ),
          const SizedBox(height: KlimaSpacing.xs),
          Text(
            'Tekan tombol kembali untuk berganti langkah 1 / 2.',
            style: _ink(KlimaTypography.caption, KlimaColors.greenSoft),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- dial

/// Bukti langkah 7: navbar dial di dalam "HP mini" setinggi 520 (layar asli 844),
/// dengan layar palsu yang berganti sesuai tab. Buka dial, pilih tab, tutup lewat
/// x / scrim / Esc. Di bawahnya 4 varian dial tertutup (Figma 36:431..36:449).
class _DialSection extends StatefulWidget {
  const _DialSection();

  @override
  State<_DialSection> createState() => _DialSectionState();
}

class _DialSectionState extends State<_DialSection> {
  KlimaTab _tab = KlimaTab.beranda;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Navbar dial',
      node: '36:427 · 36:455 · 45:151',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ketuk dial di bawah layar mini untuk membuka. Tab aktif: ${_tab.label}',
            style: _ink(KlimaTypography.meta, KlimaColors.greenSoft),
          ),
          const SizedBox(height: KlimaSpacing.xs),
          ClipRRect(
            borderRadius: KlimaRadii.heroAll,
            child: Container(
              height: 520,
              decoration: BoxDecoration(
                color: KlimaColors.mintGround,
                border: Border.all(color: KlimaColors.mintShard4),
                borderRadius: KlimaRadii.heroAll,
              ),
              child: KlimaDialScaffold(
                current: _tab,
                onSelected: (t) => setState(() => _tab = t),
                body: Padding(
                  padding: const EdgeInsets.all(KlimaLayout.sideMargin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KlimaMainHeader(title: _tab.label),
                      const SizedBox(height: KlimaSpacing.md),
                      for (var i = 0; i < 3; i++)
                        Container(
                          height: 72,
                          margin: const EdgeInsets.only(
                            bottom: KlimaSpacing.sm,
                          ),
                          decoration: const BoxDecoration(
                            color: KlimaColors.surface,
                            borderRadius: KlimaRadii.cardAll,
                            boxShadow: KlimaShadows.card,
                          ),
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.all(KlimaSpacing.md),
                          child: Text(
                            'Isi layar ${_tab.label} #${i + 1}',
                            style: _ink(KlimaTypography.body),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: KlimaSpacing.md),
          Text(
            'Dial tertutup · 112×60 (36:431..36:449)',
            style: _ink(KlimaTypography.meta, KlimaColors.greenSoft),
          ),
          const SizedBox(height: KlimaSpacing.xs),
          Wrap(
            spacing: KlimaSpacing.md,
            runSpacing: KlimaSpacing.md,
            children: [
              for (final t in KlimaTab.values)
                KlimaDialHandle(tab: t, onPressed: () {}),
            ],
          ),
        ],
      ),
    );
  }
}
