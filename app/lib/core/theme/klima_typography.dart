// Skala tipografi Klima. Sumber: Figma section 42:282 "Type · Nunito" (frame 42:285).
// Font: Nunito statis yang dibundel di assets/fonts/ (berat 700, 800, 900; lihat pubspec.yaml).
// Warna SENGAJA tidak diisi supaya gaya bisa dipakai di latar terang dan gelap.
//
// Tinggi baris: semua sampel di Figma = 115% ukuran huruf
// (48 -> 55.2, 28 -> 32.2, 24 -> 27.6, 17 -> 19.6, 15 -> 17.3, 13 -> 15, 12 -> 13.8;
// Figma membulatkan ke 1 desimal), jadi height = 1.15.
// Letter spacing: tidak ada di sampel tipografi (default 0), kecuali [captionCaps].

import 'package:flutter/painting.dart';

abstract final class KlimaTypography {
  /// Nama family font. HARUS sama dengan `family:` di pubspec.yaml.
  /// Hanya berat 700, 800, 900 yang dibundel; berat lain dipetakan Flutter ke berat
  /// terdekat yang ada (mis. w400 tampil sebagai 700).
  static const String fontFamily = 'Nunito';

  /// Rasio tinggi baris yang dipakai semua gaya (115%).
  static const double lineHeight = 1.15;

  /// Display 48/900. Sampel "Klima", node 42:288.
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// Title 28/900. Sampel "Pilih peran", node 42:291.
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// Header 24/900. Sampel "Halo, Raka", node 42:294.
  static const TextStyle header = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// Section 17/900. Sampel "Untuk kamu", node 42:297.
  static const TextStyle section = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// Body 15/700. Sampel "Hutan Mangrove PIK", node 42:300.
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: lineHeight,
  );

  /// Meta 13/800. Sampel "Mulai 9 hari lagi", node 42:303.
  static const TextStyle meta = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w800,
    height: lineHeight,
  );

  /// Caption 12/900. Sampel "SAB, 31 OKT", node 42:306.
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// Caption untuk label HURUF KAPITAL (tanggal "SAB, 31 OKT", kategori).
  /// Sama dengan [caption] + jarak huruf 1px. Sumber: tanggal di Event banner 38:252
  /// (tracking 1px). Huruf kapital kecil tanpa jarak terlihat terlalu rapat, jadi
  /// gaya ini dipakai untuk semua label kapital; [caption] untuk teks biasa.
  static const TextStyle captionCaps = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w900,
    height: lineHeight,
    letterSpacing: 1,
  );

  // ---- Label komponen ----
  // Label tombol di Figma (section 36:151) memakai ukuran di luar skala 42:282,
  // semuanya 900. Keputusan tim 2026-11-22: ikuti Figma persis lewat token ini,
  // 8 gaya di atas tidak diubah. Label 17/900 (Primary 36:160) = [section].

  /// 16/900. Secondary 36:172, 36:177.
  static const TextStyle label16 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// 15/900. Share action 36:185, 36:189; Text button 36:250.
  static const TextStyle label15 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// 14/900. Filter chip 36:229..36:233; Pill action terang 36:223.
  static const TextStyle label14 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// 13/900. Pill action gelap 36:217.
  static const TextStyle label13 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w900,
    height: lineHeight,
  );

  /// 12/800. Tag peran (Identity) 36:291 "Commuter". Satu-satunya label 12 yang
  /// tidak 900; tag lain memakai [caption] 12/900.
  static const TextStyle label12ExtraBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w800,
    height: lineHeight,
  );

  // ---- Angka tanggal ----
  // Tinggi baris rapat 105% (Figma: 20 -> 21, 24 -> 25.2). Bulan memakai [caption].

  /// Tinggi baris angka tanggal.
  static const double dateLineHeight = 1.05;

  /// 20/900. Date tile 36:307 ("31").
  static const TextStyle dateDay = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w900,
    height: dateLineHeight,
  );

  /// 24/900. Ticket date strip 36:317 ("07").
  static const TextStyle dateDayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w900,
    height: dateLineHeight,
  );
}
