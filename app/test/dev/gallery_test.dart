// Tes galeri komponen (Phase 1 langkah 9): semua komponen tampil, acuan Figma
// termuat, pemilih spirit bekerja, dan /gallery tidak ada tanpa rute dev (rilis).

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:klima/app/klima_app.dart';
import 'package:klima/app/router.dart';
import 'package:klima/app/routes.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/widgets.dart';
import 'package:klima/dev/gallery/component_gallery.dart';
import 'package:material_ui/material_ui.dart';

/// Layar sangat tinggi supaya seluruh isi ListView galeri dibangun sekaligus.
Future<void> _pumpGallery(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 12000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: KlimaTheme.light(),
      home: const ComponentGalleryScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

const _references = [
  '01-buttons.png',
  '02-tags-status.png',
  '02-tags-category.png',
  '02-tags-identity.png',
  '03-date-tile.png',
  '03-ticket-date-strip.png',
  '03-hex-emblem.png',
  '03-spirit-stack.png',
  '04-header-main.png',
  '04-header-sub.png',
  '04-header-onboarding.png',
  '04-dial-closed.png',
  '04-dial-open.png',
];

void main() {
  testWidgets('semua jenis komponen tampil di galeri', (tester) async {
    await _pumpGallery(tester);
    for (final title in [
      'Tombol',
      'Tag',
      'Tanggal, emblem, orang',
      'Navigasi',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    for (final type in [
      KlimaPrimaryButton,
      KlimaSecondaryButton,
      KlimaShareButton,
      KlimaIconButton,
      KlimaPillButton,
      KlimaFilterChip,
      KlimaRoundButton,
      KlimaTextButton,
      KlimaStatusTag,
      KlimaCategoryTag,
      KlimaRoleTag,
      KlimaVerifiedTag,
      KlimaPlaceholderTag,
      KlimaDateTile,
      KlimaTicketDateStrip,
      KlimaHexEmblem,
      KlimaSpiritStack,
      KlimaMainHeader,
      KlimaSubHeader,
      KlimaOnboardingHeader,
      KlimaDialHandle,
      KlimaDialNav,
    ]) {
      expect(find.byType(type), findsWidgets, reason: '$type');
    }
  });

  testWidgets('13 acuan Figma ditampilkan dan bisa disembunyikan', (
    tester,
  ) async {
    await _pumpGallery(tester);
    // Hitung GAMBAR acuan (tombol "Acuan Figma" juga punya label yang sama).
    Finder refs() => find.byWidgetPredicate(
      (w) => w is Image && w.semanticLabel == 'Acuan Figma',
    );
    final semantics = tester.ensureSemantics();
    expect(refs(), findsNWidgets(_references.length));
    await tester.tap(find.text('Acuan Figma'));
    await tester.pumpAndSettle();
    expect(refs(), findsNothing);
    semantics.dispose();
  });

  test('file acuan ada di aset dev dan sama dengan design/reference', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final name in _references) {
      final data = await rootBundle.load('assets/dev/figma/$name');
      expect(data.lengthInBytes, greaterThan(0), reason: name);
      // Salinan identik dengan acuan untuk manusia di design/reference/components.
      final original = File('../design/reference/components/$name');
      expect(original.lengthSync(), data.lengthInBytes, reason: name);
    }
  });

  testWidgets('pemilih spirit mengubah warna komponen spirit', (tester) async {
    await _pumpGallery(tester);
    BoxDecoration roleBox() =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(KlimaRoleTag),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    expect(roleBox().color, SpiritPalette.kepik.ink);
    await tester.tap(find.text('Penyu'));
    await tester.pumpAndSettle();
    expect(roleBox().color, SpiritPalette.penyu.ink);
  });

  testWidgets('/gallery terbuka di mode debug, tautan ada di Profil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const KlimaApp(initialLocation: KlimaRoutes.profil),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galeri komponen (dev)'));
    await tester.pumpAndSettle();
    expect(find.byType(ComponentGalleryScreen), findsOneWidget);
  });

  testWidgets('tanpa rute dev (seperti rilis) /gallery tidak ada', (
    tester,
  ) async {
    final router = buildKlimaRouter(
      initialLocation: KlimaRoutes.gallery,
      includeDevRoutes: false,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: KlimaTheme.light(), routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ComponentGalleryScreen), findsNothing);
    expect(find.text('Halaman tidak ditemukan'), findsWidgets);
    expect(router, isA<GoRouter>());
  });
}
