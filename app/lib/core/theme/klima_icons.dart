// Ikon Klima = Phosphor Bold (Figma 42:353 "Icons · Phosphor Bold").
// Font dibundel di assets/fonts/Phosphor-Bold.ttf (@phosphor-icons/web 2.1.2, MIT).
// Kode karakter diambil dari src/bold/style.css paket yang sama.
//
// Tidak memakai paket phosphor_flutter: versi 2.1.0 gagal dikompilasi di Flutter 3.50
// (IconData sekarang final class).
//
// SEMUA konstanta harus `const IconData(...)` supaya build rilis bisa memangkas font
// (icon tree shaking). Tambah ikon baru: cari `.ph-bold.ph-<nama>` di style.css.

import 'package:flutter/widgets.dart';

abstract final class KlimaIcons {
  /// Nama family font. HARUS sama dengan `family:` di pubspec.yaml.
  static const String fontFamily = 'PhosphorBold';

  // Navigasi
  static const IconData caretLeft = IconData(0xe138, fontFamily: fontFamily);
  static const IconData caretUp = IconData(0xe13c, fontFamily: fontFamily);
  static const IconData caretRight = IconData(0xe13a, fontFamily: fontFamily);
  static const IconData arrowRight = IconData(0xe06c, fontFamily: fontFamily);
  static const IconData x = IconData(0xe4f6, fontFamily: fontFamily);

  // Aksi
  static const IconData export = IconData(0xeaf0, fontFamily: fontFamily);
  static const IconData downloadSimple = IconData(
    0xe20c,
    fontFamily: fontFamily,
  );
  static const IconData link = IconData(0xe2e2, fontFamily: fontFamily);
  static const IconData instagramLogo = IconData(
    0xe2d0,
    fontFamily: fontFamily,
  );
  static const IconData qrCode = IconData(0xe3e6, fontFamily: fontFamily);
  static const IconData gearSix = IconData(0xe272, fontFamily: fontFamily);

  // Status dan info
  static const IconData check = IconData(0xe182, fontFamily: fontFamily);
  static const IconData checkCircle = IconData(0xe184, fontFamily: fontFamily);
  static const IconData sealCheck = IconData(0xe606, fontFamily: fontFamily);
  static const IconData clock = IconData(0xe19a, fontFamily: fontFamily);
  static const IconData warning = IconData(0xe4e0, fontFamily: fontFamily);
  static const IconData sparkle = IconData(0xe6a2, fontFamily: fontFamily);

  // Tab navbar dial (Figma 36:431..36:449)
  static const IconData house = IconData(0xe2c2, fontFamily: fontFamily);
  static const IconData flag = IconData(0xe244, fontFamily: fontFamily);
  static const IconData usersThree = IconData(0xe68e, fontFamily: fontFamily);
  static const IconData user = IconData(0xe4c2, fontFamily: fontFamily);

  // Peran dan kategori (Figma 36:288, emblem 36:325..36:365)
  static const IconData train = IconData(0xe496, fontFamily: fontFamily);
  static const IconData recycle = IconData(0xe75a, fontFamily: fontFamily);
  static const IconData plant = IconData(0xebae, fontFamily: fontFamily);
  static const IconData waves = IconData(0xe6de, fontFamily: fontFamily);
  static const IconData calendarBlank = IconData(
    0xe10a,
    fontFamily: fontFamily,
  );
  static const IconData mapPin = IconData(0xe316, fontFamily: fontFamily);
}
