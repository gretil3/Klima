// Tes layar /dev/firebase-check (Phase 1 langkah 10). Pemeriksaan Firebase
// sungguhan tidak bisa jalan di tes (butuh jaringan dan platform), jadi layar
// diberi pemeriksaan palsu; pemeriksaan asli diverifikasi di Chrome.

import 'package:flutter_test/flutter_test.dart';
import 'package:klima/app/klima_app.dart';
import 'package:klima/app/router.dart';
import 'package:klima/app/routes.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/core/widgets/widgets.dart';
import 'package:klima/dev/firebase_check/firebase_check_screen.dart';
import 'package:klima/dev/firebase_check/firebase_checks.dart';
import 'package:material_ui/material_ui.dart';

const _allOk = <FirebaseCheckResult>[
  (label: 'Firebase core', ok: true, detail: 'project: klima-dev-93a2d'),
  (label: 'Authentication', ok: true, detail: 'siap, belum ada user login'),
  (
    label: 'Firestore',
    ok: true,
    detail: 'terhubung, rules terkunci (permission-denied)',
  ),
  (label: 'Remote Config', ok: true, detail: 'fetch berhasil'),
];

Future<void> _pumpScreen(WidgetTester tester, FirebaseCheckRunner run) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: KlimaTheme.light(),
      home: FirebaseCheckScreen(runChecks: run),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('4 pemeriksaan lulus: "4 dari 4", empat tag Lulus', (
    tester,
  ) async {
    await _pumpScreen(tester, () async => _allOk);
    expect(find.text('4 dari 4 pemeriksaan lulus'), findsOneWidget);
    for (final r in _allOk) {
      expect(find.text(r.label), findsOneWidget);
    }
    expect(find.text('Lulus'), findsNWidgets(4));
    expect(find.text('Gagal'), findsNothing);
  });

  testWidgets('satu gagal: "3 dari 4" dan tag Gagal oranye', (tester) async {
    final results = [
      ..._allOk.take(2),
      (label: 'Firestore', ok: false, detail: 'terbaca - cek rules!'),
      _allOk.last,
    ];
    await _pumpScreen(tester, () async => results);
    expect(find.text('3 dari 4 pemeriksaan lulus'), findsOneWidget);
    expect(find.text('Gagal'), findsOneWidget);
    final tag = tester.widget<KlimaStatusTag>(
      find.ancestor(
        of: find.text('Gagal'),
        matching: find.byType(KlimaStatusTag),
      ),
    );
    expect(tag.tone, KlimaStatusTone.urgent);
  });

  testWidgets('"Ulangi tes" menjalankan pemeriksaan lagi', (tester) async {
    var runs = 0;
    await _pumpScreen(tester, () async {
      runs++;
      return _allOk;
    });
    expect(runs, 1);
    await tester.ensureVisible(find.text('Ulangi tes'));
    await tester.tap(find.text('Ulangi tes'));
    await tester.pumpAndSettle();
    expect(runs, 2);
  });

  testWidgets('pembaca layar membaca hasil tiap pemeriksaan', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpScreen(tester, () async => _allOk);
    expect(
      find.bySemanticsLabel(
        RegExp(r'^Firestore: lulus\. terhubung, rules terkunci'),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  group('rute /dev/firebase-check', () {
    bool hasRoute(bool includeDevRoutes) {
      final router = buildKlimaRouter(includeDevRoutes: includeDevRoutes);
      addTearDown(router.dispose);
      final match = router.configuration.findMatch(
        Uri.parse(KlimaRoutes.firebaseCheck),
      );
      return match.isNotEmpty && !match.isError;
    }

    test('ada di mode debug', () => expect(hasRoute(true), isTrue));
    test('tidak ada tanpa rute dev (rilis)', () {
      expect(hasRoute(false), isFalse);
    });

    testWidgets('tautan "Cek Firebase (dev)" ada di Profil', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const KlimaApp(initialLocation: KlimaRoutes.profil),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cek Firebase (dev)'), findsOneWidget);
    });
  });
}
