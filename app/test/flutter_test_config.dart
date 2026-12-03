// Dijalankan otomatis oleh `flutter test` sebelum tiap file tes.
//
// Memuat font asli (Nunito + ikon Phosphor). Tanpa ini tes memakai font uji
// bawaan Flutter yang setiap hurufnya selebar ukuran font, jadi teks jauh lebih
// lebar dari aslinya dan tes overflow tidak mencerminkan layar sebenarnya.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _load('Nunito', [
    'assets/fonts/Nunito-Bold.ttf',
    'assets/fonts/Nunito-ExtraBold.ttf',
    'assets/fonts/Nunito-Black.ttf',
  ]);
  await _load('PhosphorBold', ['assets/fonts/Phosphor-Bold.ttf']);
  await testMain();
}

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
