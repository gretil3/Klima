// Navbar bulat ("dial") Klima. Sumber: Figma Components 36:389 (Dial · closed
// 36:427, Dial · open 36:455) dan layar 45:151 (dial terbuka di 4 tab).
//
// Tertutup: tab 112 x 60 di tengah bawah, sudut atas radius 30, forest; panah ke
//   atas 12 + ikon tab 20 (lime) + label 12/800 putih.
// Terbuka: scrim forest 35% di seluruh layar + kubah putih 360 x 210 (setengah
//   lingkaran r180 di atas sisi tegak, garis 2px forest) berisi 4 tombol 52 di
//   sepanjang busur dan tombol tutup 44 di tengah bawah.
//   Tab aktif = forest + ikon lime + bayangan lime 3px; lainnya mint + ikon forest.
//
// Posisi tombol dihitung dari Figma (pusat Beranda 75,142; Event 136,77; Circle
// 224,77; Profil 285,142 di dalam kubah): semuanya di lingkaran r112 berpusat
// (180, 179), berjarak 47 derajat, simetris terhadap garis tengah.
//
// Aksesibilitas: handle dibaca "Buka navigasi, sekarang di <tab>"; tiap tab
// tombol dengan status terpilih; tutup lewat tombol x, ketuk scrim, Esc, atau
// tombol kembali Android. Fokus pindah ke tab aktif saat dibuka dan kembali ke
// handle saat ditutup. Animasi mati bila pengguna memilih kurangi gerakan.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../buttons/buttons.dart';

/// 4 tab utama, urut kiri ke kanan di dial.
enum KlimaTab {
  beranda('Beranda', KlimaIcons.house),
  event('Event', KlimaIcons.flag),
  circle('Circle', KlimaIcons.usersThree),
  profil('Profil', KlimaIcons.user);

  const KlimaTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Label 12/800 dengan tinggi baris 16 (Figma 36:436).
final TextStyle _tabLabel = KlimaTypography.label12ExtraBold.copyWith(
  height: 16 / 12,
);

/// Dial tertutup 112 x 60. Figma 36:431 (Beranda) .. 36:449 (Profil).
class KlimaDialHandle extends StatelessWidget {
  const KlimaDialHandle({
    super.key,
    required this.tab,
    required this.onPressed,
    this.bottomInset = 0,
    this.focusNode,
  });

  final KlimaTab tab;
  final VoidCallback? onPressed;

  /// Tambahan tinggi di bawah untuk area aman HP (garis gestur), warna sama.
  final double bottomInset;
  final FocusNode? focusNode;

  static const Size size = Size(112, 60);
  static const double radius = 30;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.width,
      child: KlimaPressable(
        onPressed: onPressed,
        focusNode: focusNode,
        semanticLabel: 'Buka navigasi, sekarang di ${tab.label}',
        expand: true,
        height: size.height + bottomInset,
        padding: EdgeInsets.only(bottom: bottomInset),
        color: KlimaColors.forest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(radius)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(KlimaIcons.caretUp, size: 12, color: KlimaColors.lime),
            Icon(tab.icon, size: 20, color: KlimaColors.lime),
            Text(
              tab.label,
              maxLines: 1,
              style: _tabLabel.copyWith(color: KlimaColors.surface),
            ),
          ],
        ),
      ),
    );
  }
}

/// Navbar dial lengkap (tertutup + terbuka + scrim). Mengisi seluruh layar tetapi
/// hanya menangkap sentuhan di dial (dan di scrim saat terbuka). Taruh di atas
/// layar, mis. lewat [KlimaDialScaffold] atau `Positioned.fill` di dalam Stack.
class KlimaDialNav extends StatefulWidget {
  const KlimaDialNav({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final KlimaTab current;

  /// Dipanggil saat pengguna memilih tab lain. Memilih tab yang sedang aktif
  /// hanya menutup dial.
  final ValueChanged<KlimaTab> onSelected;

  static const Duration openDuration = Duration(milliseconds: 260);
  static const Duration closeDuration = Duration(milliseconds: 180);

  @override
  State<KlimaDialNav> createState() => KlimaDialNavState();
}

/// State publik supaya layar bisa membuka/menutup dial dari luar (dan untuk tes).
class KlimaDialNavState extends State<KlimaDialNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: KlimaDialNav.openDuration,
    reverseDuration: KlimaDialNav.closeDuration,
  );
  final FocusNode _handleFocus = FocusNode(debugLabel: 'dial handle');
  final FocusNode _activeFocus = FocusNode(debugLabel: 'dial active tab');

  /// true sejak mulai dibuka sampai selesai ditutup.
  bool get isOpen => _controller.value > 0 || _controller.isAnimating;

  /// 0 = tertutup penuh, 1 = terbuka penuh.
  double get progress => _controller.value;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void open() {
    if (_controller.status == AnimationStatus.forward ||
        _controller.status == AnimationStatus.completed) {
      return;
    }
    if (_reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _activeFocus.requestFocus();
    });
  }

  void close() {
    if (_controller.value == 0) return;
    // Fokus dikembalikan ke handle SETELAH tertutup penuh: selama animasi
    // handle masih nonaktif (tidak bisa menerima fokus).
    void done() {
      if (!mounted) return;
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handleFocus.requestFocus();
      });
    }

    if (_reduceMotion) {
      _controller.value = 0;
      done();
    } else {
      _controller.reverse().whenComplete(done);
    }
  }

  void _select(KlimaTab tab) {
    close();
    if (tab != widget.current) widget.onSelected(tab);
  }

  @override
  void dispose() {
    _controller.dispose();
    _handleFocus.dispose();
    _activeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    // Dial dipasang DI ATAS layar, di luar Scaffold, jadi tidak mewarisi gaya
    // teks dari Material. Tanpa ini Flutter menampilkan garis bawah kuning
    // (tanda "teks tanpa Material") di label dial.
    return DefaultTextStyle(
      style: Theme.of(context).textTheme.bodyMedium!,
      child: _build(context, inset),
    );
  }

  Widget _build(BuildContext context, double inset) {
    return PopScope(
      canPop: !isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) close();
      },
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final eased = Curves.easeOutCubic.transform(t);
            return Stack(
              fit: StackFit.expand,
              children: [
                if (t > 0)
                  Positioned.fill(
                    child: Opacity(
                      opacity: t,
                      child: ModalBarrier(
                        color: KlimaColors.scrim,
                        onDismiss: close,
                        semanticsLabel: 'Tutup navigasi',
                      ),
                    ),
                  ),
                if (t < 1)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Opacity(
                      opacity: 1 - t,
                      child: Transform.translate(
                        offset: Offset(0, KlimaDialHandle.size.height * eased),
                        child: KlimaDialHandle(
                          tab: widget.current,
                          bottomInset: inset,
                          focusNode: _handleFocus,
                          onPressed: t == 0 ? open : null,
                        ),
                      ),
                    ),
                  ),
                if (t > 0)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Opacity(
                      opacity: math.min(1, t * 1.5),
                      child: Transform.scale(
                        scale: 0.6 + 0.4 * eased,
                        alignment: Alignment.bottomCenter,
                        child: _DialArc(
                          current: widget.current,
                          bottomInset: inset,
                          activeFocus: _activeFocus,
                          progress: t,
                          onSelected: _select,
                          onClose: close,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Kubah dial terbuka. Figma 36:459 (aktif Beranda) .. 36:528 (aktif Profil).
class _DialArc extends StatelessWidget {
  const _DialArc({
    required this.current,
    required this.bottomInset,
    required this.activeFocus,
    required this.progress,
    required this.onSelected,
    required this.onClose,
  });

  final KlimaTab current;
  final double bottomInset;
  final FocusNode activeFocus;

  /// 0..1, untuk memunculkan tombol bertahap.
  final double progress;
  final ValueChanged<KlimaTab> onSelected;
  final VoidCallback onClose;

  static const Size size = Size(360, 210);
  static const Offset hub = Offset(180, 179);
  static const double radius = 112;
  static const double spacingDegrees = 47;
  static const double item = 52;
  static const double labelWidth = 80;
  static const double close = 44;

  /// Pusat tombol ke-[i] dari [n], kiri ke kanan.
  static Offset centerOf(int i, int n) {
    final deg = 90 + spacingDegrees * ((n - 1) / 2 - i);
    final rad = deg * math.pi / 180;
    return hub + Offset(radius * math.cos(rad), -radius * math.sin(rad));
  }

  @override
  Widget build(BuildContext context) {
    const tabs = KlimaTab.values;
    return SizedBox(
      width: size.width,
      height: size.height + bottomInset,
      child: CustomPaint(
        painter: const _ArcPainter(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < tabs.length; i++)
              _positionedTab(tabs[i], centerOf(i, tabs.length), i),
            Positioned(
              left: hub.dx - close / 2,
              top: 156,
              child: KlimaPressable(
                onPressed: onClose,
                semanticLabel: 'Tutup navigasi',
                height: close,
                color: KlimaColors.surface,
                border: Border.all(
                  color: KlimaColors.forest,
                  width: KlimaStroke.outline,
                ),
                borderRadius: KlimaRadii.pillAll,
                child: const SizedBox.square(
                  dimension: close - 2 * KlimaStroke.outline,
                  child: Icon(
                    KlimaIcons.x,
                    size: 18,
                    color: KlimaColors.forest,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _positionedTab(KlimaTab tab, Offset c, int index) {
    final active = tab == current;
    // Muncul bertahap: tiap tombol mulai 0.1 lebih lambat.
    final start = 0.2 + 0.1 * index;
    final appear = ((progress - start) / (1 - start)).clamp(0.0, 1.0);
    return Positioned(
      left: c.dx - labelWidth / 2,
      top: c.dy - item / 2,
      width: labelWidth,
      child: Opacity(
        opacity: appear,
        child: Column(
          children: [
            KlimaPressable(
              onPressed: () => onSelected(tab),
              focusNode: active ? activeFocus : null,
              semanticLabel: tab.label,
              selected: active,
              height: item,
              color: active ? KlimaColors.forest : KlimaColors.mintGround,
              borderRadius: KlimaRadii.pillAll,
              shadow: active ? KlimaShadows.dialActive : const [],
              child: SizedBox.square(
                dimension: item,
                child: Icon(
                  tab.icon,
                  size: 22,
                  color: active ? KlimaColors.lime : KlimaColors.forest,
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Label ikut bisa diketuk; dibaca lewat tombol di atasnya.
            ExcludeSemantics(
              child: GestureDetector(
                onTap: () => onSelected(tab),
                child: Text(
                  tab.label,
                  maxLines: 1,
                  style: _tabLabel.copyWith(color: KlimaColors.forest),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kubah: setengah lingkaran (r = setengah lebar) di atas sisi tegak sampai
/// bawah. Isi putih, garis 2px forest di busur dan sisi (tanpa garis bawah).
/// Path Figma: M0 210 V180 C0 81 81 0 180 0 C279 0 360 81 360 180 V210 Z.
class _ArcPainter extends CustomPainter {
  const _ArcPainter();

  Path _dome(Size s, double inset) {
    final r = s.width / 2 - inset;
    return Path()
      ..moveTo(inset, s.height)
      ..lineTo(inset, s.width / 2)
      ..arcToPoint(
        Offset(s.width - inset, s.width / 2),
        radius: Radius.circular(r),
      )
      ..lineTo(s.width - inset, s.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _dome(size, 0)..close(),
      Paint()..color = KlimaColors.surface,
    );
    canvas.drawPath(
      _dome(size, KlimaStroke.outline / 2),
      Paint()
        ..color = KlimaColors.forest
        ..style = PaintingStyle.stroke
        ..strokeWidth = KlimaStroke.outline
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => false;
}

/// Layar + navbar dial di atasnya. Dipakai oleh 4 tab utama.
class KlimaDialScaffold extends StatelessWidget {
  const KlimaDialScaffold({
    super.key,
    required this.body,
    required this.current,
    required this.onSelected,
  });

  final Widget body;
  final KlimaTab current;
  final ValueChanged<KlimaTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: body),
        Positioned.fill(
          child: KlimaDialNav(current: current, onSelected: onSelected),
        ),
      ],
    );
  }
}
