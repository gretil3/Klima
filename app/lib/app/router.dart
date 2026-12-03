// Router Klima (go_router). Struktur:
//
//   /                      01 Selamat datang
//   /onboarding/peran      02 Pilih peran
//   /onboarding/spirit     03 Pilih spirit
//   [shell + navbar dial]  4 tab, masing-masing mengingat posisinya sendiri:
//     /beranda             04 Beranda
//     /event               09 Event
//     /circle              06 Circle
//     /profil              07 Profil
//   Sub-layar (navigator utama, MENUTUPI dial, seperti Figma):
//     /agenda              05 Agenda
//     /profil/peran        02 Pilih peran ("Ganti peran" dari Profil)
//     /profil/kartu-bulanan 08 Kartu bulanan
//     /event/:id           10/11 Detail event
//     /check-in/:id        12 Check-in
//     /check-in/:id/kartu  13 Kartu check-in
//
// Urutan cabang shell HARUS sama dengan KlimaTab (beranda, event, circle, profil).

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/widgets.dart';
import '../dev/firebase_check/firebase_check_screen.dart';
import '../dev/gallery/component_gallery.dart';
import '../features/agenda/agenda_screen.dart';
import '../features/checkin/check_in_screens.dart';
import '../features/circle/circle_screen.dart';
import '../features/common/message_screen.dart';
import '../features/events/event_detail_screen.dart';
import '../features/events/event_list_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screens.dart';
import '../features/profile/profile_screens.dart';
import 'routes.dart';

/// Membuat router baru. Satu router per [KlimaApp] (bukan global) supaya tiap
/// tes mulai dari keadaan bersih.
///
/// [includeDevRoutes] (bawaan: mode debug) menambah /gallery dan
/// /dev/firebase-check. Build rilis tidak memuatnya sama sekali.
GoRouter buildKlimaRouter({
  String initialLocation = KlimaRoutes.welcome,
  bool includeDevRoutes = kDebugMode,
}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    errorBuilder: (context, state) => KlimaMessageScreen(
      title: 'Halaman tidak ditemukan',
      message: 'Alamat "${state.uri}" tidak ada.',
      actionLabel: 'Ke Beranda',
      onAction: () => context.go(KlimaRoutes.beranda),
    ),
    routes: [
      GoRoute(
        path: KlimaRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: KlimaRoutes.role,
        builder: (context, state) => const RoleScreen(),
      ),
      GoRoute(
        path: KlimaRoutes.spirit,
        builder: (context, state) => const SpiritScreen(),
      ),
      GoRoute(
        path: KlimaRoutes.agenda,
        builder: (context, state) => const AgendaScreen(),
      ),
      if (includeDevRoutes) ...[
        GoRoute(
          path: KlimaRoutes.gallery,
          builder: (context, state) => const ComponentGalleryScreen(),
        ),
        GoRoute(
          path: KlimaRoutes.firebaseCheck,
          builder: (context, state) => const FirebaseCheckScreen(),
        ),
      ],
      GoRoute(
        path: '/check-in/:id',
        builder: (context, state) =>
            CheckInScreen(eventId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'kartu',
            builder: (context, state) =>
                CheckInCardScreen(eventId: state.pathParameters['id']!),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => KlimaDialScaffold(
          body: shell,
          current: KlimaTab.values[shell.currentIndex],
          // Memilih tab yang sedang aktif lagi = kembali ke awal tab itu.
          onSelected: (tab) => shell.goBranch(
            tab.index,
            initialLocation: tab.index == shell.currentIndex,
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KlimaRoutes.beranda,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KlimaRoutes.event,
                builder: (context, state) => const EventListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        EventDetailScreen(eventId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KlimaRoutes.circle,
                builder: (context, state) => const CircleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KlimaRoutes.profil,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'peran',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const RoleScreen(changing: true),
                  ),
                  GoRoute(
                    path: 'kartu-bulanan',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const MonthlyCardScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
