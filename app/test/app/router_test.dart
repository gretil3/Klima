// Tes rangka app (Phase 1 langkah 8): 13 layar terbuka lewat alamatnya, navbar
// dial hanya di 4 tab utama, alur onboarding, pindah tab, kembali, alamat salah.

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klima/app/klima_app.dart';
import 'package:klima/app/routes.dart';
import 'package:klima/core/widgets/widgets.dart';

Future<void> _pumpApp(WidgetTester tester, [String? location]) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    location == null ? const KlimaApp() : KlimaApp(initialLocation: location),
  );
  await tester.pumpAndSettle();
}

/// Judul kartu info placeholder ("Layar 04 · Figma 31:36").
Finder _screenNumber(String number) =>
    find.textContaining('Layar $number ·', findRichText: true);

Finder get _dial => find.byType(KlimaDialHandle);

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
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
  group('13 layar bisa dibuka lewat alamatnya', () {
    final screens = <String, (String number, bool dial)>{
      KlimaRoutes.welcome: ('01', false),
      KlimaRoutes.role: ('02', false),
      KlimaRoutes.spirit: ('03', false),
      KlimaRoutes.beranda: ('04', true),
      KlimaRoutes.agenda: ('05', false),
      KlimaRoutes.circle: ('06', true),
      KlimaRoutes.profil: ('07', true),
      KlimaRoutes.monthlyCard: ('08', false),
      KlimaRoutes.event: ('09', true),
      KlimaRoutes.eventDetail('tanam-100-mangrove'): ('10', false),
      KlimaRoutes.eventDetail('relawan-tanggap-banjir'): ('11', false),
      KlimaRoutes.checkIn('relawan-tanggap-banjir'): ('12', false),
      KlimaRoutes.checkInCard('relawan-tanggap-banjir'): ('13', false),
    };
    for (final MapEntry(key: path, value: (number, dial)) in screens.entries) {
      testWidgets('$number $path ${dial ? "(dengan dial)" : ""}', (
        tester,
      ) async {
        await _pumpApp(tester, path);
        expect(_screenNumber(number), findsOneWidget);
        expect(_dial, dial ? findsOneWidget : findsNothing);
      });
    }
  });

  testWidgets('alur onboarding: Mulai -> Lanjut -> Masuk ke Beranda', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(_screenNumber('01'), findsOneWidget);

    await _tapText(tester, 'Mulai');
    expect(_screenNumber('02'), findsOneWidget);

    await _tapText(tester, 'Lanjut');
    expect(_screenNumber('03'), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 2 dari 2'), findsOneWidget);

    await _tapText(tester, 'Masuk ke Beranda');
    expect(_screenNumber('04'), findsOneWidget);
    expect(_dial, findsOneWidget);
  });

  testWidgets('kembali di onboarding: Pilih spirit -> Pilih peran', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _tapText(tester, 'Mulai');
    await _tapText(tester, 'Lanjut');
    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(_screenNumber('02'), findsOneWidget);
  });

  testWidgets('pindah tab lewat dial: Beranda -> Event -> Circle -> Profil', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.beranda);
    for (final (tab, number) in [
      (KlimaTab.event, '09'),
      (KlimaTab.circle, '06'),
      (KlimaTab.profil, '07'),
      (KlimaTab.beranda, '04'),
    ]) {
      await _switchTab(tester, tab);
      expect(_screenNumber(number), findsOneWidget, reason: tab.label);
      expect(find.text(tab.label), findsWidgets);
    }
  });

  testWidgets('detail menutupi dial, kembali ke daftar Event', (tester) async {
    await _pumpApp(tester, KlimaRoutes.event);
    await _tapText(tester, 'Tanam 100 Mangrove');
    expect(_screenNumber('10'), findsOneWidget);
    expect(_dial, findsNothing);

    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(_screenNumber('09'), findsOneWidget);
    expect(_dial, findsOneWidget);
  });

  testWidgets('Event -> tombol kalender -> Agenda', (tester) async {
    await _pumpApp(tester, KlimaRoutes.event);
    await tester.tap(find.bySemanticsLabel('Agenda'));
    await tester.pumpAndSettle();
    expect(_screenNumber('05'), findsOneWidget);
  });

  testWidgets('alur check-in: Beranda -> QR -> kartu -> Kembali ke Beranda', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.beranda);
    await _tapText(tester, 'QR check-in: Relawan Tanggap Banjir');
    expect(_screenNumber('12'), findsOneWidget);
    await _tapText(tester, 'Simulasi: lihat kartu check-in');
    expect(_screenNumber('13'), findsOneWidget);
    await _tapText(tester, 'Kembali ke Beranda');
    expect(_screenNumber('04'), findsOneWidget);
    expect(_dial, findsOneWidget);
  });

  testWidgets('URL bertingkat: tutup Kartu bulanan kembali ke Profil', (
    tester,
  ) async {
    // /profil/kartu-bulanan dibuka langsung: go_router menyusun Profil di bawahnya.
    await _pumpApp(tester, KlimaRoutes.monthlyCard);
    await tester.tap(find.bySemanticsLabel('Tutup'));
    await tester.pumpAndSettle();
    expect(_screenNumber('07'), findsOneWidget);
    expect(_dial, findsOneWidget);
  });

  testWidgets('URL tanpa induk: kembali dari Agenda jatuh ke Beranda', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.agenda);
    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(_screenNumber('04'), findsOneWidget);
  });

  testWidgets('aksi yang belum ada (Bagikan) nonaktif, bukan tombol palsu', (
    tester,
  ) async {
    await _pumpApp(tester, KlimaRoutes.beranda);
    final share = tester.widget<KlimaIconButton>(find.byType(KlimaIconButton));
    expect(share.semanticLabel, 'Bagikan');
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
}
