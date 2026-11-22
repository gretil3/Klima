// 4 tab utama dengan navbar dial: 04 Beranda, 09 Event, 06 Circle, 07 Profil.
// Placeholder Phase 1. Aksi yang belum ada di Figma atau baru dibangun di Phase 2
// sengaja nonaktif (onPressed null) supaya tidak terlihat "bisa" padahal belum.

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/placeholder_screen.dart';
import '../../app/routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../events/demo_events.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final next = nextDemoEvent;
    return KlimaPlaceholderScreen(
      number: '04',
      title: 'Beranda',
      headerTitle: 'Klima',
      figmaNode: '31:36',
      hasDial: true,
      header: const MainHeader(
        action: KlimaIconButton(
          icon: KlimaIcons.export,
          semanticLabel: 'Bagikan',
          spirit: true,
          onPressed: null, // berbagi: Phase 2
        ),
      ),
      description: 'Kartu profil, event berikutnya, "Untuk kamu", "Hari ini".',
      links: [
        (
          label: 'Event berikutnya: ${next.title}',
          onTap: () => context.push(KlimaRoutes.eventDetail(next.id)),
        ),
        (
          label: 'QR check-in: ${next.title}',
          onTap: () => context.push(KlimaRoutes.checkIn(next.id)),
        ),
      ],
    );
  }
}

class EventListScreen extends StatelessWidget {
  const EventListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KlimaPlaceholderScreen(
      number: '09',
      title: 'Event',
      figmaNode: '33:91',
      hasDial: true,
      header: MainHeader(
        action: KlimaIconButton(
          icon: KlimaIcons.calendarBlank,
          semanticLabel: 'Agenda',
          spirit: true,
          onPressed: () => context.push(KlimaRoutes.agenda),
        ),
      ),
      description: 'Filter chip, event berikutnya, daftar event.',
      links: [
        for (final e in demoEvents)
          (
            label: e.title,
            onTap: () => context.push(KlimaRoutes.eventDetail(e.id)),
          ),
      ],
    );
  }
}

class CircleScreen extends StatelessWidget {
  const CircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KlimaPlaceholderScreen(
      number: '06',
      title: 'Circle',
      figmaNode: '31:254',
      hasDial: true,
      header: const MainHeader(
        action: KlimaPillButton.spirit(
          label: 'Anak Sudirman',
          leadingIcon: KlimaIcons.mapPin,
          onPressed: null, // pemilih area belum ada di Figma
        ),
      ),
      description: 'Event di sekitar dan siapa yang ikut (tanpa peringkat).',
      links: [
        (
          label: demoEvents[1].title,
          onTap: () => context.push(KlimaRoutes.eventDetail(demoEvents[1].id)),
        ),
      ],
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KlimaPlaceholderScreen(
      number: '07',
      title: 'Profil',
      figmaNode: '32:65',
      hasDial: true,
      header: const MainHeader(
        action: KlimaIconButton(
          icon: KlimaIcons.gearSix,
          semanticLabel: 'Pengaturan',
          spirit: true,
          onPressed: null, // pengaturan belum ada di Figma
        ),
      ),
      description: 'Kartu profil, statistik kehadiran, menu.',
      links: [
        (
          label: 'Kartu bulanan',
          onTap: () => context.push(KlimaRoutes.monthlyCard),
        ),
        // Khusus pengembangan: tidak muncul di build rilis.
        if (kDebugMode) ...[
          (
            label: 'Galeri komponen (dev)',
            onTap: () => context.push(KlimaRoutes.gallery),
          ),
          (
            label: 'Cek Firebase (dev)',
            onTap: () => context.push(KlimaRoutes.firebaseCheck),
          ),
        ],
      ],
    );
  }
}
