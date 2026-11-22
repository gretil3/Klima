// Tes tag dan elemen kecil (Phase 1 langkah 5): ukuran dan warna sesuai Figma
// 36:251 / 36:298, warna spirit dari tema, tanggal Indonesia, label pembaca layar.

import 'package:flutter_test/flutter_test.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {SpiritPalette spirit = SpiritPalette.kepik}) {
  return MaterialApp(
    theme: KlimaTheme.light(spirit: spirit),
    home: Scaffold(body: Center(child: child)),
  );
}

/// Dekorasi Container terdekat di dalam [of].
BoxDecoration _box(WidgetTester tester, Finder of) {
  final c = tester.widget<Container>(
    find.descendant(of: of, matching: find.byType(Container)).first,
  );
  return c.decoration! as BoxDecoration;
}

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  group('tag', () {
    testWidgets('tinggi sesuai Figma: 22 / 26 / 30', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KlimaStatusTag(label: 'A'),
              KlimaCategoryTag(label: 'B'),
              KlimaRoleTag(label: 'C', icon: KlimaIcons.train),
              KlimaVerifiedTag(label: 'D'),
              KlimaPlaceholderTag(label: 'E'),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byType(KlimaStatusTag)).height, 22);
      expect(tester.getSize(find.byType(KlimaCategoryTag)).height, 22);
      expect(tester.getSize(find.byType(KlimaRoleTag)).height, 22);
      expect(tester.getSize(find.byType(KlimaVerifiedTag)).height, 26);
      expect(tester.getSize(find.byType(KlimaPlaceholderTag)).height, 30);
    });

    testWidgets('tag selebar isinya, tidak melebar ke seluruh layar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KlimaStatusTag(label: 'Segera', tone: KlimaStatusTone.urgent),
              KlimaPlaceholderTag(label: 'tagline menyusul'),
            ],
          ),
        ),
      );
      // Lebar = isi + padding (bukan lebar layar tes 800). Font tes Flutter berbeda
      // dari Nunito, jadi yang dicek rumusnya, bukan angka piksel Figma.
      double textWidth(String t) => tester.getSize(find.text(t)).width;
      expect(
        tester.getSize(find.byType(KlimaStatusTag)).width,
        10 + 12 + 4 + textWidth('Segera') + 10,
      );
      expect(
        tester.getSize(find.byType(KlimaPlaceholderTag)).width,
        2 * (14 + KlimaStroke.outline) + textWidth('tagline menyusul'),
      );
    });

    testWidgets('status: tiga warna sesuai tone', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KlimaStatusTag(label: 'Segera', tone: KlimaStatusTone.urgent),
              KlimaStatusTag(label: 'Dua hari'),
              KlimaStatusTag(label: 'Sembilan', tone: KlimaStatusTone.onDark),
            ],
          ),
        ),
      );
      Finder tag(String t) => find.ancestor(
        of: find.text(t),
        matching: find.byType(KlimaStatusTag),
      );
      expect(_box(tester, tag('Segera')).color, KlimaColors.orange);
      expect(_textColor(tester, 'Segera'), KlimaColors.inkOnOrange);
      expect(_box(tester, tag('Dua hari')).color, KlimaColors.limeTint);
      expect(_box(tester, tag('Sembilan')).color, KlimaColors.deepGreen2);
      expect(_textColor(tester, 'Sembilan'), KlimaColors.lime);
      expect(find.byIcon(KlimaIcons.warning), findsOneWidget);
      expect(find.byIcon(KlimaIcons.clock), findsNWidgets(2));
    });

    testWidgets('peran: warna mengikuti spirit aktif dari tema', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const KlimaRoleTag(label: 'Commuter', icon: KlimaIcons.train),
          spirit: SpiritPalette.penyu,
        ),
      );
      expect(
        _box(tester, find.byType(KlimaRoleTag)).color,
        SpiritPalette.penyu.ink,
      );
      expect(_textColor(tester, 'Commuter'), SpiritPalette.penyu.ground);
    });
  });

  group('tanggal', () {
    test('bulan singkat dan panjang bahasa Indonesia', () {
      expect(KlimaDateText.monthsShort, hasLength(12));
      expect(KlimaDateText.monthShort(DateTime(2026, 10, 31)), 'OKT');
      expect(KlimaDateText.monthShort(DateTime(2026, 8, 1)), 'AGU');
      expect(KlimaDateText.day2(DateTime(2026, 11, 7)), '07');
      expect(KlimaDateText.spoken(DateTime(2026, 5, 2)), '2 Mei 2026');
    });

    testWidgets('date tile 46 x 50, dibaca sebagai tanggal lengkap', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(KlimaDateTile(date: DateTime(2026, 10, 31))),
      );
      expect(tester.getSize(find.byType(KlimaDateTile)), const Size(46, 50));
      expect(find.text('OKT'), findsOneWidget);
      expect(find.text('31'), findsOneWidget);
      expect(find.bySemanticsLabel('31 Oktober 2026'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('ticket strip 64 x 84, lime atau mint, sudut kiri 18', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KlimaTicketDateStrip(date: DateTime(2026, 11, 7)),
              KlimaTicketDateStrip(
                date: DateTime(2026, 11, 14),
                highlighted: false,
              ),
            ],
          ),
        ),
      );
      final strips = find.byType(KlimaTicketDateStrip);
      expect(tester.getSize(strips.first), const Size(64, 84));
      final lime = _box(tester, strips.first);
      expect(lime.color, KlimaColors.lime);
      expect(
        lime.borderRadius,
        const BorderRadius.horizontal(left: Radius.circular(KlimaRadii.card)),
      );
      expect(_box(tester, strips.last).color, KlimaColors.mintShard1);
    });
  });

  group('emblem heksagon', () {
    test('setiap palet punya 6 faset; 5 faset dari token gradasi', () {
      for (final p in [
        KlimaHexPalette.lime,
        KlimaHexPalette.mint,
        KlimaHexPalette.deep,
      ]) {
        expect(p.facets, hasLength(6));
      }
      expect(KlimaHexPalette.lime.facets.take(5), KlimaColors.limeFacets);
      expect(KlimaHexPalette.deep.facets.take(4), KlimaColors.deepGreens);
    });

    testWidgets('ukuran ikon 40% emblem: 32/40/48/52 -> 13/16/19/21', (
      tester,
    ) async {
      final sizes = {32.0: 13.0, 40.0: 16.0, 48.0: 19.0, 52.0: 21.0};
      await tester.pumpWidget(
        _wrap(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in sizes.keys)
                KlimaHexEmblem(icon: KlimaIcons.recycle, size: s),
            ],
          ),
        ),
      );
      final emblems = tester.widgetList<KlimaHexEmblem>(
        find.byType(KlimaHexEmblem),
      );
      final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
      var i = 0;
      for (final e in emblems) {
        expect(tester.getSize(find.byWidget(e)), Size(e.size, e.size));
        expect(icons[i++].size, sizes[e.size]);
      }
    });

    testWidgets('label pembaca layar hanya bila diberi', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KlimaHexEmblem(
                icon: KlimaIcons.recycle,
                semanticLabel: 'Kategori: daur ulang',
              ),
              KlimaHexEmblem(icon: KlimaIcons.plant),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Kategori: daur ulang'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('spirit stack', () {
    testWidgets('geser 24 (tumpang tindih 8), +N, nama, label pembaca layar', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          const KlimaSpiritStack(
            spirits: [
              SpiritPalette.lebah,
              SpiritPalette.penyu,
              SpiritPalette.mangrove,
            ],
            extraCount: 34,
            names: 'Dinda, Bima',
          ),
        ),
      );
      final avatars = find.byType(KlimaSpiritAvatar);
      expect(avatars, findsNWidgets(3));
      final x0 = tester.getTopLeft(avatars.at(0)).dx;
      final x1 = tester.getTopLeft(avatars.at(1)).dx;
      expect(x1 - x0, KlimaSpiritStack.step);
      expect(KlimaSpiritStack.step, 24);
      expect(find.text('+34'), findsOneWidget);
      expect(find.text('Dinda, Bima'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Ikut: Dinda, Bima dan 34 orang lain'),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });
}
