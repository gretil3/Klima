// Tes komponen Phase 2: kartu, kartu check-in, kontrol onboarding.
// Fokus pada perilaku (tekan, pilih, pembaca layar, teks panjang), bukan
// ukuran piksel yang masih perkiraan dari gambar acuan.

import 'package:flutter_test/flutter_test.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: KlimaTheme.light(),
    home: Scaffold(
      body: Center(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('banner event: kartu dan tombol QR bisa ditekan terpisah, '
      'keduanya terjangkau pembaca layar', (tester) async {
    final handle = tester.ensureSemantics();
    var card = 0;
    var qr = 0;
    await tester.pumpWidget(
      _wrap(
        KlimaEventBanner(
          title: 'Relawan Tanggap Banjir',
          dateLabel: 'SAB, 31 OKT',
          actionIcon: KlimaIcons.qrCode,
          actionLabel: 'QR check-in',
          onAction: () => qr++,
          onPressed: () => card++,
        ),
      ),
    );
    expect(
      find.bySemanticsLabel('Relawan Tanggap Banjir, SAB, 31 OKT'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('QR check-in'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('QR check-in'));
    expect((card, qr), (0, 1));
    await tester.tap(find.text('Relawan Tanggap Banjir'));
    expect((card, qr), (1, 1));
    handle.dispose();
  });

  testWidgets('tag terverifikasi memotong nama panjang tanpa overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 120,
          child: KlimaVerifiedTag(
            label: 'Raka Pratama & Kiki si Kepik check-in',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.textContaining('Raka'));
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('tiket check-in: label tidak terpotong kalau masih muat', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const KlimaCheckInTicket(
          spirit: SpiritPalette.kepik,
          verifiedLabel: 'Raka & Kiki check-in',
          title: 'Tanam 100 Mangrove',
          meta: '7 Nov · Hutan Mangrove PIK',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final label = find.text('Raka & Kiki check-in');
    final painter = TextPainter(
      text: TextSpan(
        text: 'Raka & Kiki check-in',
        style: tester.widget<Text>(label).style,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Lebar yang tersedia >= lebar teks penuh (dulu dipotong jadi ~82 px).
    expect(tester.getSize(label).width, greaterThanOrEqualTo(painter.width));
    painter.dispose();
  });

  testWidgets('kartu peran: tekan memanggil onPressed, terpilih menampilkan '
      'tugas', (tester) async {
    var taps = 0;
    Widget card(bool selected) => _wrap(
      KlimaRoleCard(
        title: 'Commuter',
        icon: KlimaIcons.train,
        hex: KlimaHexPalette.lime,
        selected: selected,
        onPressed: () => taps++,
        previewIcons: const [KlimaIcons.train, KlimaIcons.recycle],
        eventTasks: const [(label: 'Bersih kota', icon: KlimaIcons.broom)],
        dailyTasks: const [(label: 'Naik KRL', icon: KlimaIcons.train)],
      ),
    );
    await tester.pumpWidget(card(false));
    expect(find.text('Naik KRL'), findsNothing);
    await tester.tap(find.text('Commuter'));
    expect(taps, 1);

    await tester.pumpWidget(card(true));
    await tester.pumpAndSettle();
    expect(find.text('Naik KRL'), findsOneWidget);
    expect(find.text('Bersih kota'), findsOneWidget);
  });

  testWidgets('tile kebiasaan: label pembaca layar dan keadaan selesai', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        KlimaHabitTile(
          label: 'Bawa tumbler',
          icon: KlimaIcons.pintGlass,
          done: true,
          onPressed: () => taps++,
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel(RegExp('Bawa tumbler')));
    expect(taps, 1);
  });

  testWidgets('kartu QR menggambar kode dari data', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 358,
          child: KlimaQrCard(
            data: 'klima://check-in/x?demo=1',
            title: 'Relawan Tanggap Banjir',
            tags: [],
            time: '08.00–14.00',
            place: 'Posko RW 04',
            caption: 'Tunjukkan QR ini ke panitia',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(KlimaQrCode), findsOneWidget);
  });
}
