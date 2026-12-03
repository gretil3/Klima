// 01 Selamat datang, 02 Pilih peran, 03 Pilih spirit (Figma section 29:2).
// Login/daftar tidak ada di Figma dan tidak dibangun dulu (tanpa autentikasi
// sampai Phase 4): "Aku sudah punya akun" langsung masuk dengan akun demo.
// Pilihan peran dan spirit langsung disimpan ke KlimaSession, jadi warna app
// berubah saat spirit dipilih.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/routes.dart';
import '../../core/assets/klima_assets.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/klima_session.dart';

/// Judul halaman onboarding 28/900 + sparkle 16 (29:59 + 29:60), subjudul opsional.
class _PageTitle extends StatelessWidget {
  const _PageTitle(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: KlimaTypography.title.copyWith(
                    color: KlimaColors.forest,
                  ),
                ),
              ),
            ),
            const SizedBox(width: KlimaMainHeader.sparkleGap),
            const KlimaSparkle(),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Text(
            subtitle!,
            style: KlimaTypography.body.copyWith(color: KlimaColors.greenSoft),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 01 Selamat datang (29:6)
// ---------------------------------------------------------------------------

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  /// Tinggi gambar hero dan pinggiran sobek lime di bawahnya (29:20, 29:19).
  static const double heroHeight = 466;
  static const double tornHeight = 478;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Hero mengikuti lebar layar dengan proporsi Figma.
    final scale = width / KlimaLayout.frameWidth;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: KlimaBackground(top: KlimaBackgroundTop.none),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: tornHeight * scale,
            child: const _TornHero(),
          ),
          SafeArea(
            // Layar pendek: isi bisa digulir; layar tinggi: tombol tetap di bawah.
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(child: _content(context, scale)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, double scale) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        KlimaLayout.sideMargin,
        0,
        KlimaLayout.sideMargin,
        KlimaLayout.buttonsFromBottom,
      ),
      child: Column(
        children: [
          // Figma: logo 42 di bawah ujung pita sobek (478 -> 520).
          SizedBox(
            height: tornHeight * scale - MediaQuery.paddingOf(context).top + 42,
          ),
          const _Logo(),
          const SizedBox(height: 12),
          const KlimaPlaceholderTag(label: 'Work It, Protect It, Repeat'),
          const Spacer(),
          KlimaPrimaryButton(
            label: 'Mulai',
            onPressed: () => context.push(KlimaRoutes.role),
          ),
          const SizedBox(height: 10),
          KlimaTextButton(
            label: 'Aku sudah punya akun',
            // Belum ada login (Phase 4): masuk dengan akun demo.
            onPressed: () => context.go(KlimaRoutes.beranda),
          ),
        ],
      ),
    );
  }
}

/// "Klima" 48/900 + sparkle lime 18 di kanan atas (29:23, 29:24).
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: 'Klima',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Klima',
            style: KlimaTypography.display.copyWith(
              color: KlimaColors.forest,
              height: 1,
            ),
          ),
          const SizedBox(width: 4),
          const KlimaSparkle(size: 18, color: KlimaColors.lime),
        ],
      ),
    );
  }
}

/// Gambar hero dengan tepi bawah bergerigi di atas pita lime (29:19 + 29:20).
class _TornHero extends StatelessWidget {
  const _TornHero();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = box.maxWidth / KlimaLayout.frameWidth;
          return Stack(
            children: [
              Positioned.fill(
                child: ClipPath(
                  clipper: const _TornClipper(lift: 0),
                  child: const ColoredBox(color: KlimaColors.lime),
                ),
              ),
              Positioned.fill(
                child: ClipPath(
                  // Gambar 12 lebih pendek dari pita (466 vs 478), jadi pita
                  // lime terlihat sebagai garis bergerigi di bawah gambar.
                  clipper: _TornClipper(
                    lift:
                        (WelcomeScreen.tornHeight - WelcomeScreen.heroHeight) *
                        scale,
                  ),
                  child: Image.asset(
                    KlimaAssets.hero,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Bentuk "Torn edge" 29:19 (390 x 478), diskalakan ke ukuran kotak.
/// [lift] menaikkan titik-titik gerigi bawah.
class _TornClipper extends CustomClipper<Path> {
  const _TornClipper({required this.lift});

  final double lift;

  static const List<Offset> _edge = [
    Offset(390, 430.2),
    Offset(335.4, 463.7),
    Offset(265.2, 435),
    Offset(195, 478),
    Offset(124.8, 444.5),
    Offset(58.5, 473.2),
    Offset(0, 439.8),
  ];

  @override
  Path getClip(Size size) {
    final sx = size.width / 390;
    final sy = size.height / 478;
    return Path()..addPolygon([
      const Offset(0, 0),
      Offset(size.width, 0),
      for (final p in _edge) Offset(p.dx * sx, p.dy * sy - lift),
    ], true);
  }

  @override
  bool shouldReclip(_TornClipper old) => old.lift != lift;
}

// ---------------------------------------------------------------------------
// 02 Pilih peran (29:36)
// ---------------------------------------------------------------------------

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key, this.changing = false});

  /// true = dibuka dari Profil ("Ganti peran"): tanpa progres onboarding,
  /// tombol bawah kembali ke Profil. Pilihan langsung tersimpan.
  final bool changing;

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    return KlimaScreen(
      background: KlimaBackgroundTop.mint,
      header: changing
          ? KlimaSubHeader(
              title: '',
              onBack: () => goBackOr(context, KlimaRoutes.profil),
            )
          : KlimaOnboardingHeader(
              step: 1,
              onBack: () => goBackOr(context, KlimaRoutes.welcome),
            ),
      headerGap: KlimaSpacing.xl,
      bottom: changing
          ? KlimaPrimaryButton(
              label: 'Selesai',
              onPressed: () => goBackOr(context, KlimaRoutes.profil),
            )
          : KlimaPrimaryButton(
              label: 'Lanjut',
              onPressed: () => context.push(KlimaRoutes.spirit),
            ),
      children: [
        _PageTitle(
          changing ? 'Ganti peran' : 'Pilih peran',
          subtitle: 'Bisa diganti kapan saja.',
        ),
        const SizedBox(height: 27),
        for (final role in KlimaRole.values) ...[
          KlimaRoleCard(
            title: role.label,
            icon: role.icon,
            hex: role.hex,
            selected: session.role == role,
            onPressed: () => KlimaScope.read(context).role = role,
            previewIcons: role.previewIcons,
            eventTasks: role.eventTasks,
            dailyTasks: role.dailyTasks,
          ),
          const SizedBox(height: KlimaSpacing.sm),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 03 Pilih spirit (29:160)
// ---------------------------------------------------------------------------

class SpiritScreen extends StatefulWidget {
  const SpiritScreen({super.key});

  @override
  State<SpiritScreen> createState() => _SpiritScreenState();
}

class _SpiritScreenState extends State<SpiritScreen> {
  late final TextEditingController _name = TextEditingController(
    text: KlimaScope.read(context).spiritName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    return KlimaScreen(
      background: KlimaBackgroundTop.spirit,
      header: KlimaOnboardingHeader(
        step: 2,
        onBack: () => goBackOr(context, KlimaRoutes.role),
      ),
      bottom: KlimaPrimaryButton(
        label: 'Masuk ke Beranda',
        // go (bukan push): onboarding selesai, tombol kembali tidak kembali ke sini.
        onPressed: () => context.go(KlimaRoutes.beranda),
      ),
      children: [
        const _PageTitle('Pilih spirit'),
        const SizedBox(height: 22),
        KlimaSpiritPreviewCard(
          spirit: session.spirit,
          title: session.spiritTitle,
        ),
        const SizedBox(height: KlimaSpacing.lg),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final s in SpiritPalette.all)
              KlimaSpiritTile(
                spirit: s,
                selected: session.spirit.id == s.id,
                onPressed: () => KlimaScope.read(context).spirit = s,
              ),
          ],
        ),
        const SizedBox(height: KlimaSpacing.lg),
        KlimaTextField(
          label: 'Nama spirit',
          controller: _name,
          hint: 'Beri nama',
          onChanged: (v) => KlimaScope.read(context).spiritName = v,
        ),
      ],
    );
  }
}
