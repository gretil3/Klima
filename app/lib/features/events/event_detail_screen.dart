// 10/11 Detail event (Figma 33:223 event biasa, 33:328 event relawan) dan
// keadaan "sudah gabung" (56:517): slot bertambah satu, tombol bawah jadi
// Secondary dengan centang yang mengarah ke tiket (Beranda) atau Agenda.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/klima_session.dart';
import '../common/message_screen.dart';
import 'event_ui.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final e = session.events.byId(eventId);
    if (e == null) {
      return KlimaMessageScreen(
        title: 'Event tidak ditemukan',
        message: 'Tidak ada event dengan alamat "$eventId".',
        actionLabel: 'Lihat semua event',
        onAction: () => context.go(KlimaRoutes.event),
      );
    }

    return KlimaScreen(
      header: KlimaSubHeader(title: '', onBack: () => goBackOr(context)),
      headerGap: KlimaSpacing.md,
      bottom: _BottomAction(event: e),
      children: [
        KlimaEventHeroCard(
          title: e.title,
          tags: e.heroTags(session),
          when: e.when,
          place: e.place,
          status: e.startsIn(session.now),
          slotsTaken: session.slotsTaken(e),
          slotsTotal: e.slotsTotal,
        ),
        if (e.volunteer) ..._volunteer(e) else ..._regular(e),
      ],
    );
  }

  List<Widget> _regular(KlimaEvent e) => [
    const SizedBox(height: KlimaSpacing.md),
    KlimaDescriptionCard(text: e.description),
    if (e.bring.isNotEmpty) ...[
      const SizedBox(height: KlimaSpacing.xl),
      const KlimaSectionTitle('Bawa'),
      const SizedBox(height: KlimaSpacing.sm),
      KlimaTileRow(items: e.bring),
    ],
    if (e.attendees.isNotEmpty) ...[
      const SizedBox(height: KlimaSpacing.xl),
      const KlimaSectionTitle('Ikut'),
      const SizedBox(height: KlimaSpacing.sm),
      KlimaSpiritStack(
        spirits: [for (final p in e.attendees.take(3)) p.spirit],
        names: e.firstNames + (e.othersCount > 0 ? ' +${e.othersCount}' : ''),
      ),
    ],
  ];

  List<Widget> _volunteer(KlimaEvent e) => [
    if (e.tasks.isNotEmpty) ...[
      const SizedBox(height: KlimaSpacing.lg),
      const KlimaSectionTitle('Tugas'),
      const SizedBox(height: KlimaSpacing.sm),
      KlimaTileRow(items: e.tasks),
    ],
    if (e.requirements.isNotEmpty) ...[
      const SizedBox(height: KlimaSpacing.xl),
      const KlimaSectionTitle('Syarat'),
      const SizedBox(height: KlimaSpacing.sm),
      for (var i = 0; i < e.requirements.length; i += 2) ...[
        if (i > 0) const SizedBox(height: KlimaSpacing.sm),
        Row(
          children: [
            Expanded(
              child: KlimaRequirementTile(
                label: e.requirements[i].label,
                icon: e.requirements[i].icon,
              ),
            ),
            const SizedBox(width: KlimaSpacing.sm),
            Expanded(
              child: i + 1 < e.requirements.length
                  ? KlimaRequirementTile(
                      label: e.requirements[i + 1].label,
                      icon: e.requirements[i + 1].icon,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    ],
    if (e.note != null) ...[
      const SizedBox(height: KlimaSpacing.md),
      KlimaIconText(
        icon: KlimaIcons.info,
        text: e.note!,
        color: KlimaColors.greenSoft,
        iconSize: 16,
        gap: 8,
      ),
    ],
  ];
}

/// Tombol bawah sesuai keadaan: gabung, sudah gabung, sudah hadir, penuh,
/// selesai.
class _BottomAction extends StatelessWidget {
  const _BottomAction({required this.event});

  final KlimaEvent event;

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final e = event;
    if (session.isCheckedIn(e.id)) {
      return KlimaSecondaryButton(
        label: 'Kamu hadir · lihat kartu',
        icon: KlimaIcons.sealCheck,
        onPressed: () => context.push(KlimaRoutes.checkInCard(e.id)),
      );
    }
    if (session.isJoined(e.id)) {
      // Figma 56:517.
      return e.volunteer
          ? KlimaSecondaryButton(
              label: 'Kamu terdaftar · lihat Agenda',
              icon: KlimaIcons.check,
              onPressed: () => context.push(KlimaRoutes.agenda),
            )
          : KlimaSecondaryButton(
              label: 'Kamu ikut · tiket di Beranda',
              icon: KlimaIcons.check,
              onPressed: () => context.go(KlimaRoutes.beranda),
            );
    }
    if (!e.end.isAfter(session.now)) {
      return const KlimaSecondaryButton(
        label: 'Event sudah selesai',
        onPressed: null,
      );
    }
    if (session.isFull(e)) {
      return const KlimaSecondaryButton(label: 'Slot penuh', onPressed: null);
    }
    return KlimaPrimaryButton(
      label: e.joinLabel,
      onPressed: () => KlimaScope.read(context).join(e.id),
    );
  }
}
