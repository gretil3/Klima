// 07 Profil (Figma 32:65) dan 08 Kartu bulanan (32:152).
// Angka di Profil = ringkasan kehadiran terverifikasi, bukan skor.

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/routes.dart';
import '../../core/format/klima_format.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../state/klima_session.dart';
import '../checkin/check_in_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    return KlimaScreen(
      hasDial: true,
      headerGap: KlimaSpacing.md,
      header: const KlimaMainHeader(
        title: 'Profil',
        action: KlimaIconButton(
          icon: KlimaIcons.gearSix,
          semanticLabel: 'Pengaturan',
          spirit: true,
          onPressed: null, // pengaturan belum ada di Figma
        ),
      ),
      children: [
        KlimaSpiritHeroCard(
          spirit: session.spirit,
          roleLabel: session.role.label,
          roleIcon: session.role.icon,
          title: session.displayName.replaceFirst(' ', '\n'),
          footer: session.spiritTitle,
          footerIcon: KlimaIcons.sparkle,
          height: 200,
          mascotSize: 168,
        ),
        const SizedBox(height: KlimaSpacing.lg),
        Row(
          children: [
            Expanded(
              child: KlimaStatCard(
                value: '${session.attendedCount}',
                label: 'event',
              ),
            ),
            const SizedBox(width: KlimaSpacing.sm),
            Expanded(
              child: KlimaStatCard(
                value: '${session.activeMonths}',
                label: 'bulan',
              ),
            ),
            const SizedBox(width: KlimaSpacing.sm),
            Expanded(
              child: KlimaStatCard(
                value: '${session.fieldHours} jam',
                label: 'di lapangan',
              ),
            ),
          ],
        ),
        const SizedBox(height: KlimaSpacing.lg),
        KlimaListCard(
          items: [
            (
              label: 'Kartu bulanan',
              icon: KlimaIcons.cards,
              onPressed: () => context.push(KlimaRoutes.monthlyCard),
            ),
            (
              label: 'Ganti peran',
              icon: KlimaIcons.arrowsClockwise,
              onPressed: () => context.push(KlimaRoutes.changeRole),
            ),
            (
              label: 'Area · ${session.area}',
              icon: KlimaIcons.mapPin,
              onPressed: null, // pemilih area belum ada di Figma
            ),
          ],
        ),
        // Khusus pengembangan: tidak muncul di build rilis.
        if (kDebugMode) ...[
          const SizedBox(height: KlimaSpacing.lg),
          KlimaListCard(
            items: [
              (
                label: 'Galeri komponen (dev)',
                icon: KlimaIcons.sparkle,
                onPressed: () => context.push(KlimaRoutes.gallery),
              ),
              (
                label: 'Cek Firebase (dev)',
                icon: KlimaIcons.checkCircle,
                onPressed: () => context.push(KlimaRoutes.firebaseCheck),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class MonthlyCardScreen extends StatelessWidget {
  const MonthlyCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final count = session.attendedIn(session.today).length;
    return KlimaScreen(
      header: KlimaSubHeader(
        title: 'Kartu bulanan',
        icon: KlimaIcons.x,
        backLabel: 'Tutup',
        onBack: () => goBackOr(context, KlimaRoutes.profil),
      ),
      headerGap: KlimaSpacing.xl,
      bottom: const ShareActions(),
      children: [
        KlimaMonthlyCard(
          spirit: session.spirit,
          month: KlimaFormat.monthYearCaps(session.today),
          name: session.displayName.replaceFirst(' ', '\n'),
          roleLabel: session.role.label,
          roleIcon: session.role.icon,
          summary: '$count event bulan ini',
          link: 'klima.id/${session.handle}',
        ),
      ],
    );
  }
}
