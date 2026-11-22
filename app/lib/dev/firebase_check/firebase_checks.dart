// Pemeriksaan koneksi Firebase (dulu isi main.dart, Phase 0). Dipisah dari
// tampilan supaya layar bisa dites dengan pemeriksaan palsu.
//
// 4 pemeriksaan, tidak berubah dari tes asap Phase 0:
// 1. Core: app terinisialisasi ke proyek yang benar.
// 2. Auth: bisa diakses (belum ada login di Phase 1).
// 3. Firestore: rules TERKUNCI, jadi "permission-denied" justru bukti server
//    tercapai dan rules berlaku. Kalau data terbaca, itu tanda bahaya.
// 4. Remote Config: fetch berhasil walau belum ada template.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Hasil satu pemeriksaan.
typedef FirebaseCheckResult = ({String label, bool ok, String detail});

/// Fungsi yang menjalankan semua pemeriksaan (bisa diganti di tes).
typedef FirebaseCheckRunner = Future<List<FirebaseCheckResult>> Function();

/// Pemeriksaan sungguhan ke proyek Firebase klima-dev.
Future<List<FirebaseCheckResult>> runFirebaseChecks() async {
  final results = <FirebaseCheckResult>[];

  // 1. Core.
  if (Firebase.apps.isEmpty) {
    // Mis. app dijalankan tanpa main.dart (entrypoint lain).
    return [
      (
        label: 'Firebase core',
        ok: false,
        detail: 'belum diinisialisasi (jalankan lewat lib/main.dart)',
      ),
    ];
  }
  results.add((
    label: 'Firebase core',
    ok: true,
    detail: 'project: ${Firebase.app().options.projectId}',
  ));

  // 2. Auth.
  try {
    final user = FirebaseAuth.instance.currentUser;
    results.add((
      label: 'Authentication',
      ok: true,
      detail: user == null
          ? 'siap, belum ada user login'
          : 'login: ${user.uid}',
    ));
  } catch (e) {
    results.add((label: 'Authentication', ok: false, detail: '$e'));
  }

  // 3. Firestore.
  try {
    await FirebaseFirestore.instance.collection('events').limit(1).get();
    results.add((
      label: 'Firestore',
      ok: false,
      detail: 'terbaca - rules seharusnya terkunci (cek rules!)',
    ));
  } on FirebaseException catch (e) {
    final locked = e.code == 'permission-denied';
    results.add((
      label: 'Firestore',
      ok: locked,
      detail: locked ? 'terhubung, rules terkunci (permission-denied)' : e.code,
    ));
  } catch (e) {
    results.add((label: 'Firestore', ok: false, detail: '$e'));
  }

  // 4. Remote Config.
  try {
    final rc = FirebaseRemoteConfig.instance;
    await rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 15),
        minimumFetchInterval: Duration.zero,
      ),
    );
    await rc.fetchAndActivate();
    results.add((
      label: 'Remote Config',
      ok: true,
      detail: 'fetch berhasil (status: ${rc.lastFetchStatus.name})',
    ));
  } catch (e) {
    results.add((label: 'Remote Config', ok: false, detail: '$e'));
  }

  return results;
}
