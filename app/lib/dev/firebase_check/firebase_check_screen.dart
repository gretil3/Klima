// Layar pengembang /dev/firebase-check (hanya mode debug): menjalankan 4
// pemeriksaan Firebase dan menampilkan hasilnya dengan komponen Klima.
// Pengganti tes asap yang dulu ada di main.dart.

import 'package:material_ui/material_ui.dart';

import '../../app/placeholder_screen.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import 'firebase_checks.dart';

class FirebaseCheckScreen extends StatefulWidget {
  const FirebaseCheckScreen({super.key, this.runChecks = runFirebaseChecks});

  /// Bawaan: pemeriksaan sungguhan. Tes memberi versi palsu.
  final FirebaseCheckRunner runChecks;

  @override
  State<FirebaseCheckScreen> createState() => _FirebaseCheckScreenState();
}

class _FirebaseCheckScreenState extends State<FirebaseCheckScreen> {
  List<FirebaseCheckResult> _results = const [];
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _results = const [];
    });
    final results = await widget.runChecks();
    if (!mounted) return;
    setState(() {
      _results = results;
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final passed = _results.where((r) => r.ok).length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            KlimaLayout.sideMargin,
            KlimaSpacing.sm,
            KlimaLayout.sideMargin,
            48,
          ),
          children: [
            KlimaSubHeader(
              title: 'Cek Firebase',
              onBack: () => goBackOr(context),
            ),
            const SizedBox(height: KlimaSpacing.md),
            Text(
              _running
                  ? 'Memeriksa koneksi ke klima-dev…'
                  : '$passed dari ${_results.length} pemeriksaan lulus',
              style: KlimaTypography.section.copyWith(
                color: KlimaColors.forest,
              ),
            ),
            const SizedBox(height: KlimaSpacing.md),
            for (final r in _results) ...[
              _ResultCard(result: r),
              const SizedBox(height: KlimaSpacing.sm),
            ],
            const SizedBox(height: KlimaSpacing.sm),
            KlimaSecondaryButton(
              label: 'Ulangi tes',
              loading: _running,
              onPressed: _run,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final FirebaseCheckResult result;

  @override
  Widget build(BuildContext context) {
    final ok = result.ok;
    return Semantics(
      label: '${result.label}: ${ok ? 'lulus' : 'gagal'}. ${result.detail}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(KlimaSpacing.md),
        decoration: BoxDecoration(
          color: KlimaColors.surface,
          borderRadius: KlimaRadii.cardAll,
          // Gagal = garis oranye supaya langsung terlihat.
          border: ok
              ? null
              : Border.all(
                  color: KlimaColors.orange,
                  width: KlimaStroke.outline,
                ),
          boxShadow: KlimaShadows.card,
        ),
        child: Row(
          children: [
            KlimaHexEmblem(
              icon: ok ? KlimaIcons.check : KlimaIcons.warning,
              size: 40,
              palette: ok ? KlimaHexPalette.lime : KlimaHexPalette.mint,
            ),
            const SizedBox(width: KlimaSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.label,
                    style: KlimaTypography.section.copyWith(
                      color: KlimaColors.forest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    result.detail,
                    style: KlimaTypography.meta.copyWith(
                      color: KlimaColors.greenSoft,
                    ),
                  ),
                ],
              ),
            ),
            if (ok)
              const KlimaStatusTag(label: 'Lulus', icon: KlimaIcons.check)
            else
              const KlimaStatusTag(
                label: 'Gagal',
                tone: KlimaStatusTone.urgent,
              ),
          ],
        ),
      ),
    );
  }
}
