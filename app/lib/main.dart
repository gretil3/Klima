// Titik masuk aplikasi Klima.
//
// Firebase diinisialisasi dulu (proyek klima-dev), lalu app Klima dijalankan.
// Tes asap Firebase dari Phase 0 pindah ke rute pengembang /dev/firebase-check
// (hanya mode debug; buka lewat Profil -> "Cek Firebase (dev)").

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app/klima_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KlimaApp());
}
