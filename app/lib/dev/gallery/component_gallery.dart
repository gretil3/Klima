// Galeri komponen Klima (Phase 1 langkah 9), rute /gallery (hanya mode debug).
//
// Disusun persis seperti halaman Components Figma (4:2): Buttons 36:151,
// Tags 36:251, Date/emblem/people 36:298, Navigation 36:389. Tiap komponen
// menampilkan: nama, spesifikasi dari deskripsi komponen Figma, node Figma,
// gambar acuan Figma (bila diaktifkan), lalu widget Flutter yang hidup di bawahnya.
//
// Acuan Figma = assets/dev/figma/ (salinan design/reference/components/, ~156 KB).
// KHUSUS PENGEMBANGAN: hapus assets/dev/ dari pubspec sebelum rilis.

import 'package:material_ui/material_ui.dart';

import '../../app/placeholder_screen.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';

/// Folder acuan Figma di dalam app.
const String _ref = 'assets/dev/figma';

class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  SpiritPalette _spirit = SpiritPalette.kepik;
  bool _showReference = true;
  String _last = '-';
  bool _loading = false;
  final Set<String> _filters = {'Semua'};
  KlimaTab _tab = KlimaTab.beranda;
  int _step = 1;

  void _tap(String name) => setState(() => _last = name);

  Future<void> _fakeLoad() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    // Spirit pilihan galeri berlaku untuk semua komponen di bawahnya.
    return Theme(
      data: KlimaTheme.light(spirit: _spirit),
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              KlimaLayout.sideMargin,
              KlimaSpacing.sm,
              KlimaLayout.sideMargin,
              48,
            ),
            children: [
              KlimaSubHeader(
                title: 'Galeri komponen',
                onBack: () => goBackOr(context),
              ),
              const SizedBox(height: KlimaSpacing.md),
              _controls(),
              ..._buttons(),
              ..._tags(),
              ..._elements(),
              ..._navigation(),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ kontrol

  Widget _controls() {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spirit aktif', style: _meta),
          const SizedBox(height: KlimaSpacing.xs),
          Wrap(
            spacing: KlimaSpacing.xs,
            runSpacing: KlimaSpacing.xs,
            children: [
              for (final s in SpiritPalette.all)
                KlimaFilterChip(
                  label: s.displayName,
                  selected: s == _spirit,
                  onSelected: (_) => setState(() => _spirit = s),
                ),
            ],
          ),
          const SizedBox(height: KlimaSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Terakhir ditekan: $_last',
                  style: KlimaTypography.meta.copyWith(
                    color: KlimaColors.forest,
                  ),
                ),
              ),
              KlimaFilterChip(
                label: 'Acuan Figma',
                selected: _showReference,
                onSelected: (v) => setState(() => _showReference = v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Satu komponen: judul, spesifikasi Figma, acuan, widget hidup.
  Widget _spec({
    required String name,
    required String spec,
    required String node,
    String? reference,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: KlimaSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: KlimaTypography.section.copyWith(color: KlimaColors.forest),
          ),
          Text('$spec · Figma $node', style: _meta),
          if (_showReference && reference != null) ...[
            const SizedBox(height: KlimaSpacing.xs),
            _Reference(asset: '$_ref/$reference'),
          ],
          const SizedBox(height: KlimaSpacing.sm),
          child,
        ],
      ),
    );
  }

  List<Widget> _section(
    String title,
    String node, {
    String? reference,
    required List<Widget> specs,
  }) {
    return [
      Padding(
        padding: const EdgeInsets.only(top: 40),
        child: KlimaMainHeader(title: title),
      ),
      Text('Figma Components $node', style: _meta),
      if (_showReference && reference != null) ...[
        const SizedBox(height: KlimaSpacing.xs),
        _Reference(asset: '$_ref/$reference'),
      ],
      ...specs,
    ];
  }

  Widget _wrap(List<Widget> children) => Wrap(
    spacing: KlimaSpacing.md,
    runSpacing: KlimaSpacing.md,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );

  Widget _onDark(Widget child) => Container(
    padding: const EdgeInsets.all(6),
    decoration: const BoxDecoration(
      color: KlimaColors.forest,
      borderRadius: KlimaRadii.pillAll,
    ),
    child: child,
  );

  // ------------------------------------------------------------ tombol

  List<Widget> _buttons() => _section(
    'Tombol',
    '36:151',
    reference: '01-buttons.png',
    specs: [
      _spec(
        name: 'Primary',
        spec: '56h · r18 · orange · 4px shadow',
        node: '36:158, 36:161',
        child: Column(
          children: [
            KlimaPrimaryButton(
              label: 'Gabung event',
              onPressed: () => _tap('Gabung event'),
            ),
            const SizedBox(height: KlimaSpacing.md),
            KlimaPrimaryButton(
              label: 'Bagikan ke Story',
              icon: KlimaIcons.instagramLogo,
              onPressed: () => _tap('Bagikan ke Story'),
            ),
            const SizedBox(height: KlimaSpacing.md),
            KlimaPrimaryButton(
              label: 'Coba loading 2 detik',
              loading: _loading,
              onPressed: _fakeLoad,
            ),
            const SizedBox(height: KlimaSpacing.md),
            const KlimaPrimaryButton(label: 'Nonaktif', onPressed: null),
          ],
        ),
      ),
      _spec(
        name: 'Secondary',
        spec: '56h · 2px outline',
        node: '36:170, 36:173',
        child: Column(
          children: [
            KlimaSecondaryButton(
              label: 'Kembali ke Beranda',
              onPressed: () => _tap('Kembali ke Beranda'),
            ),
            const SizedBox(height: KlimaSpacing.md),
            KlimaSecondaryButton(
              label: 'Kamu ikut · tiket di Beranda',
              icon: KlimaIcons.checkCircle,
              onPressed: () => _tap('Kamu ikut'),
            ),
          ],
        ),
      ),
      _spec(
        name: 'Share action',
        spec: '50h · 3px shadow',
        node: '36:182, 36:186',
        child: Row(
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
      ),
      _spec(
        name: 'Icon button',
        spec: '44 · ink or spirit shadow',
        node: '36:194..36:209',
        child: _wrap([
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
        ]),
      ),
      _spec(
        name: 'Pill action',
        spec: '44h · ink',
        node: '36:216, 36:220',
        child: _wrap([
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
        ]),
      ),
      _spec(
        name: 'Filter chip',
        spec: '44h · on / off',
        node: '36:228..36:232',
        child: _wrap([
          for (final name in const ['Semua', 'Tanam pohon', 'Relawan bencana'])
            KlimaFilterChip(
              label: name,
              selected: _filters.contains(name),
              onSelected: (on) => setState(() {
                on ? _filters.add(name) : _filters.remove(name);
                _last = '$name: ${on ? 'on' : 'off'}';
              }),
            ),
        ]),
      ),
      _spec(
        name: 'Round action',
        spec: '52 / 44 · lime',
        node: '36:238',
        // Wadah forest = peraga konteks seperti specimen Figma.
        child: Container(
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
      ),
      _spec(
        name: 'Text button',
        spec: '44h',
        node: '36:249',
        child: Align(
          alignment: Alignment.centerLeft,
          child: KlimaTextButton(
            label: 'Aku sudah punya akun',
            onPressed: () => _tap('Aku sudah punya akun'),
          ),
        ),
      ),
    ],
  );

  // ------------------------------------------------------------ tag

  List<Widget> _tags() => _section(
    'Tag',
    '36:251',
    specs: [
      _spec(
        name: 'Status',
        spec: '12 · 900 · pill',
        node: '36:258..36:266',
        reference: '02-tags-status.png',
        child: _wrap([
          const KlimaStatusTag(label: 'Segera', tone: KlimaStatusTone.urgent),
          const KlimaStatusTag(label: 'Mulai 2 hari lagi'),
          _onDark(
            const KlimaStatusTag(
              label: 'Mulai 9 hari lagi',
              tone: KlimaStatusTone.onDark,
            ),
          ),
        ]),
      ),
      _spec(
        name: 'Category',
        spec: '12 · 900 · pill',
        node: '36:275..36:279',
        reference: '02-tags-category.png',
        child: _wrap([
          const KlimaCategoryTag(label: 'Tanam pohon'),
          const KlimaCategoryTag(label: 'Relawan bencana'),
          _onDark(const KlimaCategoryTag.highlight(label: 'Cocok untuk kamu')),
        ]),
      ),
      _spec(
        name: 'Identity',
        spec: 'role · verified · placeholder',
        node: '36:288..36:296',
        reference: '02-tags-identity.png',
        child: _wrap(const [
          KlimaRoleTag(label: 'Commuter', icon: KlimaIcons.train),
          KlimaVerifiedTag(label: 'Raka & Kiki check-in'),
          KlimaPlaceholderTag(label: 'tagline menyusul'),
        ]),
      ),
    ],
  );

  // ------------------------------------------------------------ elemen

  List<Widget> _elements() => _section(
    'Tanggal, emblem, orang',
    '36:298',
    specs: [
      _spec(
        name: 'Date tile',
        spec: '46×50 · r12',
        node: '36:305, 36:308',
        reference: '03-date-tile.png',
        child: _wrap([
          KlimaDateTile(date: DateTime(2026, 10, 31)),
          KlimaDateTile(date: DateTime(2026, 11, 7)),
        ]),
      ),
      _spec(
        name: 'Ticket date strip',
        spec: '64w · lime / mint',
        node: '36:315, 36:318',
        reference: '03-ticket-date-strip.png',
        child: _wrap([
          KlimaTicketDateStrip(date: DateTime(2026, 11, 7)),
          KlimaTicketDateStrip(
            date: DateTime(2026, 11, 14),
            highlighted: false,
          ),
        ]),
      ),
      _spec(
        name: 'Hex emblem',
        spec: 'low-poly · 32 / 40 / 48 / 52',
        node: '36:325..36:365',
        reference: '03-hex-emblem.png',
        child: _wrap(const [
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
      ),
      _spec(
        name: 'Spirit stack',
        spec: '32 · overlap 8',
        node: '36:379',
        reference: '03-spirit-stack.png',
        // Bingkai putih r14 + padding 10 = konteks specimen Figma.
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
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
        ),
      ),
    ],
  );

  // ------------------------------------------------------------ navigasi

  List<Widget> _navigation() => _section(
    'Navigasi',
    '36:389',
    specs: [
      _spec(
        name: 'Header · main',
        spec: '44h · title + star + action',
        node: '36:396',
        reference: '04-header-main.png',
        child: KlimaMainHeader(
          title: 'Event',
          action: KlimaIconButton(
            icon: KlimaIcons.calendarBlank,
            semanticLabel: 'Agenda',
            spirit: true,
            onPressed: () => _tap('Agenda'),
          ),
        ),
      ),
      _spec(
        name: 'Header · sub',
        spec: '44h · back + title',
        node: '36:406',
        reference: '04-header-sub.png',
        child: KlimaSubHeader(title: 'Agenda', onBack: () => _tap('Kembali')),
      ),
      _spec(
        name: 'Header · onboarding',
        spec: '44h · back + 2-step progress',
        node: '36:415, 36:421',
        reference: '04-header-onboarding.png',
        child: KlimaOnboardingHeader(
          step: _step,
          onBack: () => setState(() {
            _step = _step == 1 ? 2 : 1;
            _last = 'Kembali (onboarding)';
          }),
        ),
      ),
      _spec(
        name: 'Dial · closed',
        spec: '112×60 · bottom centre',
        node: '36:431..36:449',
        reference: '04-dial-closed.png',
        child: _wrap([
          for (final t in KlimaTab.values)
            KlimaDialHandle(tab: t, onPressed: () => _tap('Dial ${t.label}')),
        ]),
      ),
      _spec(
        name: 'Dial · open',
        spec: '360 arc · active = ink + lime',
        node: '36:459..36:528',
        reference: '04-dial-open.png',
        // "HP mini": ketuk dial untuk membuka, pilih tab untuk berganti.
        child: ClipRRect(
          borderRadius: KlimaRadii.heroAll,
          child: Container(
            height: 420,
            decoration: BoxDecoration(
              color: KlimaColors.mintGround,
              border: Border.all(color: KlimaColors.mintShard4),
              borderRadius: KlimaRadii.heroAll,
            ),
            child: KlimaDialScaffold(
              current: _tab,
              onSelected: (t) => setState(() {
                _tab = t;
                _last = 'Tab ${t.label}';
              }),
              body: Padding(
                padding: const EdgeInsets.all(KlimaLayout.sideMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KlimaMainHeader(title: _tab.label),
                    const SizedBox(height: KlimaSpacing.sm),
                    Text('Ketuk dial di bawah untuk membuka.', style: _meta),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

final TextStyle _meta = KlimaTypography.meta.copyWith(
  color: KlimaColors.greenSoft,
);

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KlimaSpacing.md),
      decoration: const BoxDecoration(
        color: KlimaColors.surface,
        borderRadius: KlimaRadii.cardAll,
        boxShadow: KlimaShadows.card,
      ),
      child: child,
    );
  }
}

/// Gambar acuan Figma dengan label kecil. Lebar mengikuti gambar (maks lebar
/// konten), supaya skala 1:1 dengan widget di bawahnya bila muat.
class _Reference extends StatelessWidget {
  const _Reference({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Figma',
          style: KlimaTypography.captionCaps.copyWith(
            color: KlimaColors.greenSoft,
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: KlimaRadii.tileAll,
          child: Image.asset(
            asset,
            // Acuan specimen diekspor 1x; Buttons 1490 px untuk 1410 px kanvas.
            scale: asset.endsWith('01-buttons.png') ? 1490 / 1410 : 1,
            semanticLabel: 'Acuan Figma',
            errorBuilder: (context, error, stack) =>
                Text('Acuan tidak ditemukan: $asset', style: _meta),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Flutter',
          style: KlimaTypography.captionCaps.copyWith(
            color: KlimaColors.greenSoft,
          ),
        ),
      ],
    );
  }
}
