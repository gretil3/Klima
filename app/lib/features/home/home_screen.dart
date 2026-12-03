// 04 Beranda (Figma 31:36): kartu spirit ("Halo, Raka · 4 event terverifikasi
// QR"), banner event berikutnya dengan tombol QR, "Untuk kamu", "Event
// mendatang!", dan kebiasaan "Hari ini".

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../state/klima_session.dart';
import '../events/event_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final next = session.nextJoined;
    final forYou = session.forYou
        .where((e) => !session.isJoined(e.id))
        .toList();

    return KlimaScreen(
      hasDial: true,
      headerGap: KlimaSpacing.md,
      header: const KlimaMainHeader(
        title: 'Klima',
        action: KlimaIconButton(
          icon: KlimaIcons.export,
          semanticLabel: 'Bagikan',
          spirit: true,
          onPressed: null, // berbagi: Phase 4
        ),
      ),
      children: [
        KlimaSpiritHeroCard(
          spirit: session.spirit,
          roleLabel: session.role.label,
          roleIcon: session.role.icon,
          title: 'Halo,\n${session.firstName}',
          count: '${session.attendedCount}',
          countLabel: 'event',
          footer: 'terverifikasi QR',
        ),
        if (next != null) ...[
          const SizedBox(height: 18),
          KlimaEventBanner(
            title: next.title,
            dateLabel: next.bannerDate,
            urgent: next.isSoon(session.now),
            actionIcon: KlimaIcons.qrCode,
            actionLabel: 'QR check-in ${next.title}',
            onAction: () => context.push(KlimaRoutes.checkIn(next.id)),
            onPressed: () => context.push(KlimaRoutes.eventDetail(next.id)),
          ),
        ],
        const SizedBox(height: KlimaSpacing.xl),
        KlimaSectionTitle(
          'Untuk kamu',
          action: _SeeAll(onPressed: () => context.go(KlimaRoutes.event)),
        ),
        const SizedBox(height: KlimaSpacing.sm),
        KlimaFullBleed(
          child: SizedBox(
            height: KlimaEventCompactCard.size.height + 4,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: KlimaLayout.sideMargin,
              ),
              itemCount: forYou.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: KlimaSpacing.sm),
              itemBuilder: (context, i) => Align(
                alignment: Alignment.topCenter,
                child: KlimaEventCompactCard(
                  date: forYou[i].start,
                  title: forYou[i].title,
                  onPressed: () =>
                      context.push(KlimaRoutes.eventDetail(forYou[i].id)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: KlimaSpacing.xl),
        SizedBox(
          height: KlimaUpcomingTile.size.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KlimaUpcomingTile(
                title: 'Event\nmendatang!',
                actionLabel: 'Cek detail',
                onPressed: () => context.push(KlimaRoutes.agenda),
              ),
              const SizedBox(width: KlimaSpacing.sm),
              const Expanded(child: _TodayPanel()),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Lihat semua" 13/800 forest di kanan judul seksi.
class _SeeAll extends StatelessWidget {
  const _SeeAll({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: onPressed,
      semanticLabel: 'Lihat semua event',
      height: KlimaLayout.minTouchTarget,
      color: const Color(0x00000000),
      borderRadius: KlimaRadii.tileAll,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        'Lihat semua',
        style: KlimaTypography.meta.copyWith(color: KlimaColors.forest),
      ),
    );
  }
}

/// Kartu "Hari ini": kebiasaan harian peran, bisa dicentang (bukan poin).
class _TodayPanel extends StatelessWidget {
  const _TodayPanel();

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    return KlimaCard(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Semantics(
              header: true,
              child: Text(
                'Hari ini',
                style: KlimaTypography.label15.copyWith(
                  color: KlimaColors.forest,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: session.role.dailyTasks.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final task = session.role.dailyTasks[i];
                return KlimaHabitTile(
                  label: task.label,
                  icon: task.icon,
                  done: session.habitDone(task.label),
                  onPressed: () =>
                      KlimaScope.read(context).toggleHabit(task.label),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
