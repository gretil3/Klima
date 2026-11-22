// Tes navbar dial (Phase 1 langkah 7): posisi sesuai Figma di layar 390 x 844,
// buka/tutup (x, scrim, Esc, tombol kembali), pilih tab, fokus keyboard,
// pembaca layar, dan kurangi-gerakan.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

const Size _screen = Size(390, 844);

/// Layar 390 x 844 (seperti frame Figma) berisi dial.
Future<List<KlimaTab>> _pump(
  WidgetTester tester, {
  KlimaTab current = KlimaTab.beranda,
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final selected = <KlimaTab>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: KlimaTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: Scaffold(
        body: KlimaDialScaffold(
          current: current,
          onSelected: selected.add,
          body: const Center(child: Text('Isi layar')),
        ),
      ),
    ),
  );
  return selected;
}

Finder _tabButton(String label) => find.byWidgetPredicate(
  (w) => w is KlimaPressable && w.semanticLabel == label,
);

/// Scrim dial (bukan ModalBarrier bawaan rute halaman).
Finder get _barrier => find.byWidgetPredicate(
  (w) => w is ModalBarrier && w.color == KlimaColors.scrim,
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byType(KlimaDialHandle));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('label dial tanpa garis bawah walau dipasang di luar Scaffold', (
    tester,
  ) async {
    // Seperti di router: dial di atas layar, tidak di dalam Scaffold/Material.
    await tester.pumpWidget(
      MaterialApp(
        theme: KlimaTheme.light(),
        home: KlimaDialScaffold(
          current: KlimaTab.profil,
          onSelected: (_) {},
          body: const SizedBox.expand(),
        ),
      ),
    );
    final label = tester.widget<RichText>(
      find
          .descendant(
            of: find.byType(KlimaDialHandle),
            matching: find.byType(RichText),
          )
          .last,
    );
    expect(label.text.style?.decoration, isNot(TextDecoration.underline));
    expect(label.text.style?.fontFamily, 'Nunito');
  });

  testWidgets('tertutup: 112 x 60 di tengah bawah, tanpa scrim', (
    tester,
  ) async {
    await _pump(tester);
    final r = tester.getRect(find.byType(KlimaDialHandle));
    expect(r.size, const Size(112, 60));
    expect(r.center.dx, _screen.width / 2);
    expect(r.bottom, _screen.height);
    expect(find.text('Beranda'), findsOneWidget);
    expect(_barrier, findsNothing);
  });

  testWidgets('terbuka: posisi tombol sesuai Figma (+-1.5 px)', (tester) async {
    await _pump(tester);
    await _open(tester);
    expect(_barrier, findsOneWidget);
    expect(find.byType(KlimaDialHandle), findsNothing);

    // Kubah 360 x 210 menempel bawah: kiri 15, atas 844 - 210 = 634 (Figma 632 + 2).
    const arc = Offset(15, 634);
    const figma = {
      'Beranda': Offset(75, 142),
      'Event': Offset(136, 77),
      'Circle': Offset(224, 77),
      'Profil': Offset(285, 142),
      'Tutup navigasi': Offset(180, 178),
    };
    for (final MapEntry(key: label, value: c) in figma.entries) {
      final actual = tester.getCenter(_tabButton(label));
      final expected = arc + c;
      expect((actual - expected).distance, lessThan(1.5), reason: label);
    }
  });

  testWidgets('tab aktif forest + bayangan lime, lainnya mint', (tester) async {
    await _pump(tester, current: KlimaTab.circle);
    await _open(tester);
    final active = tester.widget<KlimaPressable>(_tabButton('Circle'));
    expect(active.color, KlimaColors.forest);
    expect(active.shadow, KlimaShadows.dialActive);
    final other = tester.widget<KlimaPressable>(_tabButton('Event'));
    expect(other.color, KlimaColors.mintGround);
    expect(other.shadow, isEmpty);
  });

  testWidgets('memilih tab lain: onSelected terpanggil lalu dial tertutup', (
    tester,
  ) async {
    final selected = await _pump(tester);
    await _open(tester);
    await tester.tap(_tabButton('Event'));
    await tester.pumpAndSettle();
    expect(selected, [KlimaTab.event]);
    expect(_barrier, findsNothing);
  });

  testWidgets('memilih tab yang sedang aktif hanya menutup', (tester) async {
    final selected = await _pump(tester);
    await _open(tester);
    await tester.tap(_tabButton('Beranda'));
    await tester.pumpAndSettle();
    expect(selected, isEmpty);
    expect(_barrier, findsNothing);
  });

  group('menutup', () {
    testWidgets('lewat tombol x', (tester) async {
      await _pump(tester);
      await _open(tester);
      await tester.tap(_tabButton('Tutup navigasi'));
      await tester.pumpAndSettle();
      expect(_barrier, findsNothing);
      expect(find.byType(KlimaDialHandle), findsOneWidget);
    });

    testWidgets('lewat ketuk scrim', (tester) async {
      await _pump(tester);
      await _open(tester);
      await tester.tapAt(const Offset(195, 100));
      await tester.pumpAndSettle();
      expect(_barrier, findsNothing);
    });

    testWidgets('lewat tombol Esc', (tester) async {
      await _pump(tester);
      await _open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_barrier, findsNothing);
    });

    testWidgets('lewat tombol kembali Android (tidak keluar layar)', (
      tester,
    ) async {
      await _pump(tester);
      await _open(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_barrier, findsNothing);
      expect(find.text('Isi layar'), findsOneWidget);
    });
  });

  testWidgets(
    'fokus: ke tab aktif saat dibuka, kembali ke handle saat ditutup',
    (tester) async {
      await _pump(tester, current: KlimaTab.profil);
      await _open(tester);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'dial active tab');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'dial handle');
    },
  );

  testWidgets('pembaca layar: handle dan tab terpilih', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, current: KlimaTab.event);
    expect(
      find.bySemanticsLabel('Buka navigasi, sekarang di Event'),
      findsOneWidget,
    );
    await _open(tester);
    expect(
      tester.getSemantics(_tabButton('Event')),
      isSemantics(label: 'Event', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(_tabButton('Circle')),
      isSemantics(label: 'Circle', isSelected: false),
    );
    semantics.dispose();
  });

  testWidgets('kurangi gerakan: langsung terbuka tanpa animasi', (
    tester,
  ) async {
    await _pump(tester, reduceMotion: true);
    await tester.tap(find.byType(KlimaDialHandle));
    await tester.pump();
    final state = tester.state<KlimaDialNavState>(find.byType(KlimaDialNav));
    expect(state.isOpen, isTrue);
    // Satu frame saja sudah terbuka penuh (tanpa animasi bertahap).
    expect(state.progress, 1);
    expect(_tabButton('Tutup navigasi'), findsOneWidget);
  });
}
