// Tes perilaku tombol Klima (Phase 1 langkah 4): area sentuh, onPressed, nonaktif,
// loading, efek tekan, keyboard, haptic, aksesibilitas, warna spirit dari tema.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/buttons/buttons.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {SpiritPalette spirit = SpiritPalette.kepik}) {
  return MaterialApp(
    theme: KlimaTheme.light(spirit: spirit),
    home: Scaffold(
      body: Center(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

BoxDecoration _decorationOf(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.byType(AnimatedContainer),
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  group('area sentuh minimal 44 x 44', () {
    final cases = <String, Widget>{
      'primary': KlimaPrimaryButton(label: 'Gabung event', onPressed: () {}),
      'secondary': KlimaSecondaryButton(label: 'Kembali', onPressed: () {}),
      'share': KlimaShareButton(
        label: 'Simpan',
        icon: KlimaIcons.downloadSimple,
        onPressed: () {},
      ),
      'icon': KlimaIconButton(
        icon: KlimaIcons.x,
        semanticLabel: 'Tutup',
        onPressed: () {},
      ),
      'pill ink': KlimaPillButton.ink(label: 'Detail', onPressed: () {}),
      'pill spirit': KlimaPillButton.spirit(label: 'Area', onPressed: () {}),
      'filter chip': KlimaFilterChip(
        label: 'Semua',
        selected: true,
        onSelected: (_) {},
      ),
      'round small': KlimaRoundButton(
        icon: KlimaIcons.arrowRight,
        semanticLabel: 'Lanjut',
        size: KlimaRoundButtonSize.small,
        onPressed: () {},
      ),
      'text': KlimaTextButton(label: 'Ok', onPressed: () {}),
    };
    for (final MapEntry(key: name, value: button) in cases.entries) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_wrap(button));
        final size = tester.getSize(find.byType(KlimaPressable));
        expect(size.width, greaterThanOrEqualTo(44), reason: name);
        expect(size.height, greaterThanOrEqualTo(44), reason: name);
      });
    }
  });

  testWidgets('ukuran sesuai Figma', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KlimaPrimaryButton(label: 'A', onPressed: () {}),
            KlimaShareButton(
              label: 'B',
              icon: KlimaIcons.link,
              onPressed: () {},
            ),
            KlimaRoundButton(
              icon: KlimaIcons.qrCode,
              semanticLabel: 'QR',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    final heights = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((c) => c.constraints?.maxHeight)
        .toList();
    expect(heights, [56, 50, 52]);
  });

  testWidgets('menekan memanggil onPressed + haptic ringan', (tester) async {
    final haptics = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        haptics.add(call);
        return null;
      },
    );
    var taps = 0;
    await tester.pumpWidget(
      _wrap(KlimaPrimaryButton(label: 'Gabung', onPressed: () => taps++)),
    );
    await tester.tap(find.text('Gabung'));
    expect(taps, 1);
    expect(
      haptics
          .where((c) => c.method == 'HapticFeedback.vibrate')
          .single
          .arguments,
      'HapticFeedbackType.lightImpact',
    );
  });

  testWidgets('nonaktif: tidak bisa ditekan, pudar, tanpa bayangan', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const KlimaPrimaryButton(label: 'Gabung', onPressed: null)),
    );
    await tester.tap(find.text('Gabung'), warnIfMissed: false);
    final opacity = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(KlimaPressable),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacity.opacity, KlimaPressable.disabledOpacity);
    expect(_decorationOf(tester).boxShadow, isEmpty);
  });

  testWidgets('loading: indikator tampil, tidak bisa ditekan', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        KlimaPrimaryButton(
          label: 'Gabung',
          loading: true,
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(KlimaPressable));
    expect(taps, 0);
  });

  testWidgets('ditekan: bergeser ke arah bayangan, bayangan jadi 0', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(KlimaPrimaryButton(label: 'Gabung', onPressed: () {})),
    );
    // Ukur TEKS di dalam tombol: pergeseran diterapkan ke isi AnimatedContainer.
    final before = tester.getTopLeft(find.text('Gabung'));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Gabung')),
    );
    await tester.pumpAndSettle();
    final during = tester.getTopLeft(find.text('Gabung'));
    expect(during - before, KlimaShadows.button.first.offset);
    expect(_decorationOf(tester).boxShadow!.first.offset, Offset.zero);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Gabung')), before);
  });

  testWidgets('keyboard: Tab lalu Enter mengaktifkan tombol', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(KlimaSecondaryButton(label: 'Kembali', onPressed: () => taps++)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    // Cincin fokus dua lapis muncul (lapisan putih di dalam, forest di luar).
    bool ring(Widget w, Color c) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).border ==
            Border.all(color: c, width: KlimaStroke.outline);
    expect(
      find.byWidgetPredicate((w) => ring(w, KlimaColors.surface)),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('icon button: label pembaca layar + bayangan spirit dari tema', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        KlimaIconButton(
          icon: KlimaIcons.export,
          semanticLabel: 'Bagikan',
          spirit: true,
          onPressed: () {},
        ),
        spirit: SpiritPalette.penyu,
      ),
    );
    expect(find.bySemanticsLabel('Bagikan'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(KlimaPressable)),
      isSemantics(
        label: 'Bagikan',
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    expect(
      _decorationOf(tester).boxShadow!.first.color,
      SpiritPalette.penyu.ink,
    );
    semantics.dispose();
  });

  testWidgets('filter chip: membalik pilihan dan menandai "selected"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    bool? received;
    await tester.pumpWidget(
      _wrap(
        KlimaFilterChip(
          label: 'Tanam pohon',
          selected: false,
          onSelected: (v) => received = v,
        ),
      ),
    );
    await tester.tap(find.text('Tanam pohon'));
    expect(received, isTrue);
    expect(
      tester.getSemantics(find.byType(KlimaPressable)),
      isSemantics(hasSelectedState: true, isSelected: false),
    );
    semantics.dispose();
  });
}
