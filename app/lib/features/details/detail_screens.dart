// Sub-layar tanpa navbar dial: 05 Agenda, 08 Kartu bulanan, 10/11 Detail event,
// 12 Check-in, 13 Kartu check-in. Placeholder Phase 1.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/placeholder_screen.dart';
import '../../app/routes.dart';
import '../events/demo_events.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final next = nextDemoEvent;
    return KlimaPlaceholderScreen(
      number: '05',
      title: 'Agenda',
      figmaNode: '31:159',
      header: const SubHeader(),
      description: 'Kalender bulanan (hadir / terdaftar / hari ini).',
      links: [
        (
          label: 'Berikutnya: ${next.title}',
          onTap: () => context.push(KlimaRoutes.eventDetail(next.id)),
        ),
      ],
    );
  }
}

class MonthlyCardScreen extends StatelessWidget {
  const MonthlyCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const KlimaPlaceholderScreen(
      number: '08',
      title: 'Kartu bulanan',
      figmaNode: '32:152',
      header: SubHeader(close: true),
      description: 'Kartu ringkasan bulan untuk dibagikan.',
      primary: (label: 'Bagikan ke Story', onTap: null), // Phase 2
    );
  }
}

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final event = demoEventById(eventId);
    if (event == null) {
      return KlimaPlaceholderScreen(
        number: '-',
        title: 'Event tidak ditemukan',
        figmaNode: '-',
        header: const SubHeader(),
        description: 'Tidak ada event dengan id "$eventId".',
        links: [
          (
            label: 'Lihat semua event',
            onTap: () => context.go(KlimaRoutes.event),
          ),
        ],
      );
    }
    return KlimaPlaceholderScreen(
      number: event.number,
      title: event.title,
      headerTitle: '',
      figmaNode: event.figmaNode,
      header: const SubHeader(),
      description: 'Kartu hero event, yang perlu dibawa, siapa yang ikut.',
      // Gabung/daftar (dan keadaan "sudah gabung" 56:517) dibangun di Phase 2.
      primary: (label: event.cta, onTap: null),
    );
  }
}

class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final title = demoEventById(eventId)?.title ?? eventId;
    return KlimaPlaceholderScreen(
      number: '12',
      title: 'Check-in',
      figmaNode: '34:132',
      header: const SubHeader(),
      description: 'Kartu QR untuk "$title". Verifikasi QR asli di Phase 4.',
      links: [
        (
          label: 'Simulasi: lihat kartu check-in',
          onTap: () => context.push(KlimaRoutes.checkInCard(eventId)),
        ),
        (
          label: 'Kembali ke Beranda',
          onTap: () => context.go(KlimaRoutes.beranda),
        ),
      ],
    );
  }
}

class CheckInCardScreen extends StatelessWidget {
  const CheckInCardScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    return KlimaPlaceholderScreen(
      number: '13',
      title: 'Kartu check-in',
      figmaNode: '34:190',
      header: const SubHeader(close: true),
      description: 'Kartu bukti hadir terverifikasi untuk dibagikan.',
      primary: (label: 'Bagikan ke Story', onTap: null), // Phase 2
      links: [
        (
          label: 'Kembali ke Beranda',
          onTap: () => context.go(KlimaRoutes.beranda),
        ),
      ],
    );
  }
}
