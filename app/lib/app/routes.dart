// Alamat semua layar Klima (13 layar Figma, Screens page 0:1). Pakai konstanta ini,
// jangan tulis string path di widget.
//
// Bahasa Indonesia di URL supaya mudah dibaca saat tes di web.

abstract final class KlimaRoutes {
  // ---- Onboarding (29:2) ----
  /// 01 Selamat datang (29:6).
  static const String welcome = '/';

  /// 02 Pilih peran (29:36).
  static const String role = '/onboarding/peran';

  /// 03 Pilih spirit (29:160).
  static const String spirit = '/onboarding/spirit';

  // ---- 4 tab utama, dengan navbar dial ----
  /// 04 Beranda (31:36).
  static const String beranda = '/beranda';

  /// 09 Event (33:91).
  static const String event = '/event';

  /// 06 Circle (31:254).
  static const String circle = '/circle';

  /// 07 Profil (32:65).
  static const String profil = '/profil';

  // ---- Sub-layar tanpa dial (menutupi tab) ----
  /// 05 Agenda (31:159), dari tombol kalender di Event.
  static const String agenda = '/agenda';

  /// 02 Pilih peran dibuka lagi dari Profil ("Ganti peran").
  static const String changeRole = '/profil/peran';

  /// 08 Kartu bulanan (32:152), dari menu Profil.
  static const String monthlyCard = '/profil/kartu-bulanan';

  /// 10/11 Detail event (33:223, 33:328): `/event/<id>`.
  static String eventDetail(String id) => '$event/$id';

  /// 12 Check-in (34:132): `/check-in/<id>`.
  static String checkIn(String id) => '/check-in/$id';

  /// 13 Kartu check-in (34:190): `/check-in/<id>/kartu`.
  static String checkInCard(String id) => '${checkIn(id)}/kartu';

  // ---- Khusus pengembangan (hanya ada di mode debug) ----
  /// Galeri semua komponen berdampingan dengan acuan Figma.
  static const String gallery = '/gallery';

  /// 4 pemeriksaan koneksi Firebase (dulu isi main.dart).
  static const String firebaseCheck = '/dev/firebase-check';
}
