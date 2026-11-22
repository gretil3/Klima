// Tes header Klima (Phase 1 langkah 6): tinggi 44, posisi sesuai Figma 36:389
// (lebar konten 358), tombol berfungsi, progres onboarding, label pembaca layar.

import 'package:flutter_test/flutter_test.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Lebar konten layar Figma: 390 - 2 x 16.
const double _contentWidth = 358;

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: KlimaTheme.light(),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: _contentWidth, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('semua header tinggi 44', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KlimaMainHeader(title: 'Event'),
            KlimaSubHeader(title: 'Agenda', onBack: () {}),
            KlimaOnboardingHeader(step: 1, onBack: () {}),
          ],
        ),
      ),
    );
    for (final type in [
      KlimaMainHeader,
      KlimaSubHeader,
      KlimaOnboardingHeader,
    ]) {
      expect(tester.getSize(find.byType(type)).height, 44, reason: '$type');
    }
  });

  group('main', () {
    testWidgets('judul 24/900 + sparkle 16, aksi rapat di kanan', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          KlimaMainHeader(
            title: 'Event',
            action: KlimaIconButton(
              icon: KlimaIcons.calendarBlank,
              semanticLabel: 'Agenda',
              spirit: true,
              onPressed: () {},
            ),
          ),
        ),
      );
      final title = tester.widget<Text>(find.text('Event'));
      expect(title.style?.fontSize, 24);
      expect(title.style?.fontWeight, FontWeight.w900);
      expect(title.style?.color, KlimaColors.forest);

      expect(tester.getSize(find.byType(KlimaSparkle)), const Size(16, 16));
      final titleRight = tester.getTopRight(find.text('Event')).dx;
      final sparkleLeft = tester.getTopLeft(find.byType(KlimaSparkle)).dx;
      expect(sparkleLeft - titleRight, KlimaMainHeader.sparkleGap);

      final headerRight = tester.getTopRight(find.byType(KlimaMainHeader)).dx;
      final actionRight = tester.getTopRight(find.byType(KlimaIconButton)).dx;
      expect(actionRight, headerRight);
    });

    testWidgets('tanpa aksi tetap tampil, judul dibaca sebagai heading', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(const KlimaMainHeader(title: 'Profil')));
      expect(
        tester.getSemantics(find.text('Profil')),
        isSemantics(label: 'Profil', isHeader: true),
      );
      // Sparkle hiasan: tidak dibaca.
      expect(find.byType(ExcludeSemantics), findsWidgets);
      semantics.dispose();
    });
  });

  group('sub', () {
    testWidgets('kembali memanggil onBack, judul mulai di x = 44 + 12', (
      tester,
    ) async {
      var backs = 0;
      await tester.pumpWidget(
        _wrap(KlimaSubHeader(title: 'Agenda', onBack: () => backs++)),
      );
      await tester.tap(find.byType(KlimaIconButton));
      expect(backs, 1);

      final left = tester.getTopLeft(find.byType(KlimaSubHeader)).dx;
      final titleLeft = tester.getTopLeft(find.text('Agenda')).dx;
      expect(titleLeft - left, 56);
      final title = tester.widget<Text>(find.text('Agenda'));
      expect(title.style?.fontSize, 17);
    });

    testWidgets('varian tutup memakai ikon x dan label "Tutup"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          KlimaSubHeader(
            title: 'Kartu bulanan',
            icon: KlimaIcons.x,
            backLabel: 'Tutup',
            onBack: () {},
          ),
        ),
      );
      expect(find.byIcon(KlimaIcons.x), findsOneWidget);
      expect(find.bySemanticsLabel('Tutup'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('onboarding', () {
    // Hanya batang progres (tinggi 6), bukan Container di dalam tombol kembali.
    Finder barsOf() => find.descendant(
      of: find.byType(KlimaOnboardingHeader),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints?.maxHeight == KlimaOnboardingHeader.barHeight,
      ),
    );

    List<Color?> barColors(WidgetTester tester) => tester
        .widgetList<Container>(barsOf())
        .map((c) => (c.decoration as BoxDecoration?)?.color)
        .toList();

    testWidgets('langkah 1: forest + putih; langkah 2: forest + forest', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(KlimaOnboardingHeader(step: 1, onBack: () {})),
      );
      expect(barColors(tester), [KlimaColors.forest, KlimaColors.surface]);

      await tester.pumpWidget(
        _wrap(KlimaOnboardingHeader(step: 2, onBack: () {})),
      );
      expect(barColors(tester), [KlimaColors.forest, KlimaColors.forest]);
    });

    testWidgets('batang mulai di x = 44 + 16, jarak 8, lebar sama (145)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(KlimaOnboardingHeader(step: 1, onBack: () {})),
      );
      final bars = barsOf();
      expect(bars, findsNWidgets(2));
      final left = tester.getTopLeft(find.byType(KlimaOnboardingHeader)).dx;
      final a = tester.getRect(bars.at(0));
      final b = tester.getRect(bars.at(1));
      expect(a.left - left, 60);
      expect(b.left - a.right, 8);
      expect(a.width, b.width);
      expect(a.width, 145); // sama dengan Figma Progress 1 / 2
      expect(a.height, 6);
    });

    testWidgets('pembaca layar: "Langkah 1 dari 2"', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(KlimaOnboardingHeader(step: 1, onBack: () {})),
      );
      expect(find.bySemanticsLabel('Langkah 1 dari 2'), findsOneWidget);
      semantics.dispose();
    });

    test('langkah di luar rentang ditolak', () {
      expect(
        () => KlimaOnboardingHeader(step: 3, onBack: () {}),
        throwsAssertionError,
      );
    });
  });
}
