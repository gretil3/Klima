// Tes alur app Phase 2: 13 layar terbuka lewat alamatnya dengan isi aslinya,
// navbar dial hanya di 4 tab utama, alur onboarding mengubah peran dan spirit,
// gabung event, check-in sampai kartu, kembali, dan alamat salah.
//
// Jam dibuat tetap (Kamis 29 Okt 2026 09.41, seperti Figma) supaya tanggal
// dan hitung mundur di layar bisa dicek.

import 'package:flutter_test/flutter_test.dart';
import 'package:klima/app/klima_app.dart';
import 'package:klima/app/routes.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/widgets.dart';
import 'package:klima/data/demo_data.dart';
import 'package:klima/data/models.dart';
import 'package:klima/state/klima_session.dart';
import 'package:material_ui/material_ui.dart';

final _now = DateTime(2026, 10, 29, 9, 41);

Future<KlimaSession> _pumpApp(WidgetTester tester, [String? location]) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = KlimaSession.demo(clock: () => _now);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    KlimaApp(
      session: session,
      initialLocation: location ?? KlimaRoutes.welcome,
    ),
  );
  await tester.pumpAndSettle();
  return session;
}

Finder get _dial => find.byType(KlimaDialHandle);

Future<void> _tapText(WidgetTester tester, String text) async {
  final f = find.text(text).last;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _tapLabel(WidgetTester tester, String label) async {
  final f = find.bySemanticsLabel(label).last;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Buka dial lalu pilih tab.
Future<void> _switchTab(WidgetTester tester, KlimaTab tab) async {
  await tester.tap(_dial);
  await tester.pumpAndSettle();
  await tester.tap(
    find.byWidgetPredicate(
      (w) => w is KlimaPressable && w.semanticLabel == tab.label,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('13 layar terbuka lewat alamatnya', () {
    // Alamat -> teks khas layar itu, dan apakah ada dial.
    final screens = <String, (String text, bool dial)>{
      KlimaRoutes.welcome: ('Work It, Protect It, Repeat', false),
      KlimaRoutes.role: ('Pilih peran', false),
      KlimaRoutes.spirit: ('Pilih spirit', false),
      KlimaRoutes.beranda: ('Halo,\nRaka', true),
      KlimaRoutes.agenda: ('Oktober 2026', false),
      KlimaRoutes.circle: ('Di sekitarmu', true),
      KlimaRoutes.profil: ('di lapangan', true),
      KlimaRoutes.monthlyCard: ('Ikut aksi bareng aku!', false),
      KlimaRoutes.event: ('Peran lain', true),
      KlimaRoutes.eventDetail(DemoIds.mangrove): ('Bawa', false),
      KlimaRoutes.eventDetail(DemoIds.banjir): ('Syarat', false),
      KlimaRoutes.checkIn(DemoIds.banjir): (
        'Tunjukkan QR ini ke panitia',
        false,
      ),
      KlimaRoutes.changeRole: ('Ganti peran', false),
    };
    for (final MapEntry(key: path, value: (text, dial)) in screens.entries) {
      testWidgets('$path ${dial ? "(dengan dial)" : ""}', (tester) async {
        await _pumpApp(tester, path);
        expect(find.text(text), findsWidgets, reason: path);
        expect(_dial, dial ? findsOneWidget : findsNothing, reason: path);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('onboarding: pilih Gardener + Penyu + nama, lalu Beranda', (
    tester,
  ) async {
    final session = await _pumpApp(tester);
    await _tapText(tester, 'Mulai');
    expect(find.text('Pilih peran'), findsOneWidget);

    await _tapLabel(tester, 'Peran Gardener');
    expect(session.role, KlimaRole.gardener);
    expect(find.text('HARIAN'), findsOneWidget);

    await _tapText(tester, 'Lanjut');
    expect(find.bySemanticsLabel('Langkah 2 dari 2'), findsOneWidget);
    await _tapLabel(tester, 'Spirit Penyu');
    expect(session.spirit.id, 'penyu');
    await tester.enterText(find.byType(TextField), 'Pipi');
    await tester.pumpAndSettle();
    expect(find.text('Pipi si Penyu'), findsOneWidget);

    await _tapText(tester, 'Masuk ke Beranda');
    expect(_dial, findsOneWidget);
    // Tema ikut spirit: kartu hero memakai palet Penyu, tag peran Gardener.
    final hero = tester.widget<KlimaSpiritHeroCard>(
      find.byType(KlimaSpiritHeroCard),
    );
    expect(hero.spirit.id, 'penyu');
    expect(hero.roleLabel, 'Gardener');
  });

  testWidgets('kembali di onboarding: Pilih spirit -> Pilih peran', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _tapText(tester, 'Mulai');
    await _tapText(tester, 'Lanjut');
    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih peran'), findsOneWidget);
  });

  testWidgets('pindah tab lewat dial: Beranda -> Event -> Circle -> Profil', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.beranda);
    for (final (tab, text) in [
      (KlimaTab.event, 'Peran lain'),
      (KlimaTab.circle, 'Di sekitarmu'),
      (KlimaTab.profil, 'di lapangan'),
      (KlimaTab.beranda, 'Untuk kamu'),
    ]) {
      await _switchTab(tester, tab);
      expect(find.text(text), findsWidgets, reason: tab.label);
    }
  });

  testWidgets('Beranda: angka kehadiran dan banner event berikutnya', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.beranda);
    final hero = tester.widget<KlimaSpiritHeroCard>(
      find.byType(KlimaSpiritHeroCard),
    );
    expect(hero.count, '4');
    expect(find.text('SAB, 31 OKT'), findsOneWidget);
    expect(find.text('Relawan Tanggap Banjir'), findsOneWidget);
  });

  testWidgets('kebiasaan Hari ini bisa dicentang', (tester) async {
    final session = await _pumpApp(tester, KlimaRoutes.beranda);
    await _tapLabel(tester, 'Bawa tumbler');
    expect(session.habitDone('Bawa tumbler'), isTrue);
  });

  testWidgets('Event: filter kategori menyaring daftar', (tester) async {
    await _pumpApp(tester, KlimaRoutes.event);
    expect(find.text('Tanam 100 Mangrove'), findsOneWidget);
    // Event yang sudah di banner tidak diulang di daftar.
    expect(find.text('Relawan Tanggap Banjir'), findsOneWidget);
    // Chip dibangun malas di daftar horizontal: gulir dulu sampai terlihat.
    final chips = find
        .descendant(
          of: find.byWidgetPredicate(
            (w) => w is ListView && w.scrollDirection == Axis.horizontal,
          ),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Bank sampah'),
      120,
      scrollable: chips,
    );
    await _tapText(tester, 'Bank sampah');
    expect(find.text('Tanam 100 Mangrove'), findsNothing);
    expect(find.text('Bank Sampah RW 05'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Semua'),
      -120,
      scrollable: chips,
    );
    await _tapText(tester, 'Semua');
    expect(find.text('Tanam 100 Mangrove'), findsOneWidget);
  });

  testWidgets('gabung event: slot +1, tombol jadi "Kamu ikut", ada di Agenda', (
    tester,
  ) async {
    final session = await _pumpApp(tester, KlimaRoutes.event);
    await _tapText(tester, 'Tanam 100 Mangrove');
    expect(_dial, findsNothing);
    expect(find.text('36/48 slot'), findsOneWidget);
    expect(find.text('Mulai 9 hari lagi'), findsOneWidget);
    expect(find.text('Cocok untuk kamu'), findsOneWidget);

    await _tapText(tester, 'Gabung event');
    expect(session.isJoined(DemoIds.mangrove), isTrue);
    expect(find.text('37/48 slot'), findsOneWidget);
    expect(find.text('Kamu ikut · tiket di Beranda'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(_dial, findsOneWidget);
    await _switchTab(tester, KlimaTab.beranda);
    await _tapText(tester, 'Cek detail');
    expect(find.text('Oktober 2026'), findsOneWidget);
    expect(find.text('Tanam 100 Mangrove'), findsOneWidget);
  });

  testWidgets('event relawan yang sudah diikuti: "Kamu terdaftar"', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.eventDetail(DemoIds.banjir));
    expect(find.text('Segera'), findsOneWidget);
    expect(find.text('22/30 slot'), findsOneWidget);
    expect(find.text('Kamu terdaftar · lihat Agenda'), findsOneWidget);
    await _tapText(tester, 'Kamu terdaftar · lihat Agenda');
    expect(find.text('Oktober 2026'), findsOneWidget);
  });

  testWidgets('alur check-in: Beranda -> QR -> simulasi -> kartu', (
    tester,
  ) async {
    final session = await _pumpApp(tester, KlimaRoutes.beranda);
    await _tapLabel(tester, 'QR check-in Relawan Tanggap Banjir');
    expect(find.text('Tunjukkan QR ini ke panitia'), findsOneWidget);
    expect(find.byType(KlimaQrCode), findsOneWidget);

    await _tapText(tester, 'Simulasi: panitia memindai QR');
    expect(session.isCheckedIn(DemoIds.banjir), isTrue);
    expect(find.text('Raka & Kiki check-in'), findsOneWidget);
    // Fitur berbagi belum ada: tombol nonaktif, bukan tombol palsu.
    final share = tester.widget<KlimaPrimaryButton>(
      find.byType(KlimaPrimaryButton),
    );
    expect(share.onPressed, isNull);

    // Tutup kartu kembali ke Beranda (layar check-in sudah diganti kartu).
    await tester.tap(find.bySemanticsLabel('Tutup'));
    await tester.pumpAndSettle();
    expect(_dial, findsOneWidget);
    final hero = tester.widget<KlimaSpiritHeroCard>(
      find.byType(KlimaSpiritHeroCard),
    );
    expect(hero.count, '5');
  });

  testWidgets('check-in tanpa ikut event: diarahkan ke detail', (tester) async {
    await _pumpApp(tester, KlimaRoutes.checkIn(DemoIds.mangrove));
    expect(find.textContaining('setelah kamu ikut'), findsOneWidget);
    expect(find.byType(KlimaQrCode), findsNothing);
  });

  testWidgets('Agenda: ganti bulan', (tester) async {
    await _pumpApp(tester, KlimaRoutes.agenda);
    await tester.tap(find.bySemanticsLabel('Bulan berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('Oktober 2026'), findsOneWidget);
  });

  testWidgets('Profil: angka kehadiran dan Ganti peran', (tester) async {
    final session = await _pumpApp(tester, KlimaRoutes.profil);
    expect(find.text('11 jam'), findsOneWidget);
    expect(find.text('Kiki si Kepik'), findsOneWidget);
    await _tapText(tester, 'Ganti peran');
    await _tapLabel(tester, 'Peran Recycler');
    await _tapText(tester, 'Selesai');
    expect(session.role, KlimaRole.recycler);
    expect(find.text('di lapangan'), findsOneWidget);
  });

  testWidgets('URL bertingkat: tutup Kartu bulanan kembali ke Profil', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.monthlyCard);
    expect(find.text('OKT 2026'), findsOneWidget);
    expect(find.text('2 event bulan ini'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('di lapangan'), findsOneWidget);
    expect(_dial, findsOneWidget);
  });

  testWidgets('URL tanpa induk: kembali dari Agenda jatuh ke Beranda', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.agenda);
    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Untuk kamu'), findsOneWidget);
  });

  testWidgets('aksi yang belum ada (Bagikan, area) nonaktif', (tester) async {
    await _pumpApp(tester, KlimaRoutes.beranda);
    final share = tester.widget<KlimaIconButton>(
      find.byWidgetPredicate(
        (w) => w is KlimaIconButton && w.semanticLabel == 'Bagikan',
      ),
    );
    expect(share.onPressed, isNull);
  });

  testWidgets('alamat salah -> "Halaman tidak ditemukan"', (tester) async {
    await _pumpApp(tester, '/tidak-ada');
    expect(find.text('Halaman tidak ditemukan'), findsWidgets);
  });

  testWidgets('event tidak dikenal -> "Event tidak ditemukan"', (tester) async {
    await _pumpApp(tester, KlimaRoutes.eventDetail('xyz'));
    expect(find.text('Event tidak ditemukan'), findsWidgets);
  });

  testWidgets('spirit lain mengubah warna tema', (tester) async {
    final session = await _pumpApp(tester, KlimaRoutes.beranda);
    session.spirit = SpiritPalette.lebah;
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(KlimaSpiritHeroCard));
    expect(KlimaSpiritTheme.of(context).palette.id, 'lebah');
  });
}
