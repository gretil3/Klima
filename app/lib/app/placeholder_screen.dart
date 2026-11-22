// Kerangka layar placeholder Phase 1 langkah 8: header asli Klima + kartu info
// (nomor layar, node Figma) + tombol navigasi ke layar tujuan. Isi sungguhan
// dibangun di Phase 2; router dan alamat tidak perlu diubah lagi.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';
import '../core/widgets/widgets.dart';
import 'routes.dart';

/// Jenis header di bagian atas layar (sesuai Figma tiap layar).
sealed class PlaceholderHeader {
  const PlaceholderHeader();
}

/// Tanpa header (Selamat datang).
final class NoHeader extends PlaceholderHeader {
  const NoHeader();
}

/// Header tab utama (judul + sparkle + aksi).
final class MainHeader extends PlaceholderHeader {
  const MainHeader({this.action});
  final Widget? action;
}

/// Header sub-layar: kembali (atau tutup bila [close]).
final class SubHeader extends PlaceholderHeader {
  const SubHeader({this.close = false});
  final bool close;
}

/// Header onboarding dengan progres.
final class OnboardingHeader extends PlaceholderHeader {
  const OnboardingHeader(this.step);
  final int step;
}

/// Tautan ke layar lain. onTap null = tombol nonaktif (fitur menyusul).
typedef PlaceholderLink = ({String label, VoidCallback? onTap});

/// Kembali ke layar sebelumnya; bila tidak ada (mis. dibuka lewat URL langsung),
/// pergi ke [fallback].
void goBackOr(BuildContext context, [String fallback = KlimaRoutes.beranda]) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

class KlimaPlaceholderScreen extends StatelessWidget {
  const KlimaPlaceholderScreen({
    super.key,
    required this.number,
    required this.title,
    required this.figmaNode,
    required this.header,
    this.headerTitle,
    this.description,
    this.links = const [],
    this.primary,
    this.secondary,
    this.hasDial = false,
  });

  /// Nomor layar di Figma ("04").
  final String number;
  final String title;
  final String figmaNode;
  final PlaceholderHeader header;

  /// Judul di header bila berbeda dari [title] (Beranda: header "Klima").
  final String? headerTitle;
  final String? description;
  final List<PlaceholderLink> links;

  /// Tombol utama di bawah (Figma: 30 dari bawah), mis. "Mulai".
  final PlaceholderLink? primary;

  /// Tombol teks di bawah tombol utama, mis. "Aku sudah punya akun".
  final PlaceholderLink? secondary;

  /// true untuk 4 tab utama: beri ruang bawah supaya isi tidak tertutup dial.
  final bool hasDial;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    // Figma: header mulai di y = 57 dari atas frame (termasuk status bar).
    final top = (KlimaLayout.contentTop - topInset).clamp(
      KlimaSpacing.sm,
      KlimaLayout.contentTop,
    );
    final bottom = hasDial
        ? KlimaDialHandle.size.height + KlimaSpacing.xl
        : KlimaSpacing.xl;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  KlimaLayout.sideMargin,
                  top.toDouble(),
                  KlimaLayout.sideMargin,
                  bottom,
                ),
                children: [
                  _header(context),
                  const SizedBox(height: KlimaSpacing.md),
                  _InfoCard(
                    number: number,
                    title: title,
                    figmaNode: figmaNode,
                    description: description,
                  ),
                  for (final link in links) ...[
                    const SizedBox(height: KlimaSpacing.sm),
                    KlimaSecondaryButton(
                      label: link.label,
                      onPressed: link.onTap,
                    ),
                  ],
                ],
              ),
            ),
            if (primary != null || secondary != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    KlimaLayout.sideMargin,
                    KlimaSpacing.sm,
                    KlimaLayout.sideMargin,
                    KlimaLayout.buttonsFromBottom,
                  ),
                  child: Column(
                    children: [
                      if (primary != null)
                        KlimaPrimaryButton(
                          label: primary!.label,
                          onPressed: primary!.onTap,
                        ),
                      if (secondary != null) ...[
                        const SizedBox(height: KlimaSpacing.sm),
                        KlimaTextButton(
                          label: secondary!.label,
                          onPressed: secondary!.onTap,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => switch (header) {
    NoHeader() => const SizedBox.shrink(),
    MainHeader(:final action) => KlimaMainHeader(
      title: headerTitle ?? title,
      action: action,
    ),
    SubHeader(close: true) => KlimaSubHeader(
      title: headerTitle ?? title,
      icon: KlimaIcons.x,
      backLabel: 'Tutup',
      onBack: () => goBackOr(context),
    ),
    SubHeader() => KlimaSubHeader(
      title: headerTitle ?? title,
      onBack: () => goBackOr(context),
    ),
    OnboardingHeader(:final step) => KlimaOnboardingHeader(
      step: step,
      onBack: () => goBackOr(context, KlimaRoutes.welcome),
    ),
  };
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.number,
    required this.title,
    required this.figmaNode,
    this.description,
  });

  final String number;
  final String title;
  final String figmaNode;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final ink = KlimaTypography.meta.copyWith(color: KlimaColors.greenSoft);
    return Container(
      padding: const EdgeInsets.all(KlimaSpacing.md),
      decoration: const BoxDecoration(
        color: KlimaColors.surface,
        borderRadius: KlimaRadii.cardAll,
        boxShadow: KlimaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Layar $number · Figma $figmaNode', style: ink),
          const SizedBox(height: 4),
          Text(
            title,
            style: KlimaTypography.title.copyWith(color: KlimaColors.forest),
          ),
          const SizedBox(height: KlimaSpacing.sm),
          const KlimaPlaceholderTag(label: 'isi menyusul di Phase 2'),
          if (description != null) ...[
            const SizedBox(height: KlimaSpacing.sm),
            Text(description!, style: ink),
          ],
        ],
      ),
    );
  }
}
