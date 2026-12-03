// Model data Klima (Phase 2). Semua kelas di sini murni data: tanpa Flutter
// widget, tanpa Firebase. Di Phase 4 bentuk yang sama dibaca dari Firestore.
//
// Sesuai proposal: TANPA gamifikasi. Tidak ada poin, level, atau peringkat; yang
// dihitung hanya kehadiran yang terverifikasi QR.

import 'package:flutter/widgets.dart' show IconData;

import '../core/theme/klima_colors.dart';
import '../core/theme/klima_icons.dart';

/// Tugas kecil yang ditampilkan di kartu peran dan kartu "Hari ini".
typedef RoleTask = ({String label, IconData icon});

/// Tiga peran Klima (Figma 02 Pilih peran 29:36, kartu 52:454 / 52:486 / 52:505).
enum KlimaRole {
  commuter(
    label: 'Commuter',
    icon: KlimaIcons.train,
    hex: KlimaHexPalette.lime,
    previewIcons: [KlimaIcons.train, KlimaIcons.pintGlass, KlimaIcons.tote],
    eventTasks: [
      (label: 'Pilah sampah CFD', icon: KlimaIcons.recycle),
      (label: 'Bersih kota', icon: KlimaIcons.broom),
    ],
    dailyTasks: [
      (label: 'Naik KRL', icon: KlimaIcons.train),
      (label: 'Bawa tumbler', icon: KlimaIcons.pintGlass),
    ],
  ),
  recycler(
    label: 'Recycler',
    icon: KlimaIcons.recycle,
    hex: KlimaHexPalette.mint,
    previewIcons: [
      KlimaIcons.package,
      KlimaIcons.waves,
      KlimaIcons.recycle,
      KlimaIcons.tote,
    ],
    eventTasks: [
      (label: 'Bank sampah', icon: KlimaIcons.package),
      (label: 'Bersih pantai', icon: KlimaIcons.waves),
    ],
    dailyTasks: [
      (label: 'Pilah sampah rumah', icon: KlimaIcons.recycle),
      (label: 'Bawa tas belanja', icon: KlimaIcons.tote),
    ],
  ),
  gardener(
    label: 'Gardener',
    icon: KlimaIcons.plant,
    hex: KlimaHexPalette.deep,
    previewIcons: [
      KlimaIcons.tree,
      KlimaIcons.plant,
      KlimaIcons.leaf,
      KlimaIcons.drop,
    ],
    eventTasks: [
      (label: 'Tanam pohon', icon: KlimaIcons.tree),
      (label: 'Kebun kota', icon: KlimaIcons.plant),
    ],
    dailyTasks: [
      (label: 'Siram tanaman', icon: KlimaIcons.drop),
      (label: 'Kompos sisa dapur', icon: KlimaIcons.leaf),
    ],
  );

  const KlimaRole({
    required this.label,
    required this.icon,
    required this.hex,
    required this.previewIcons,
    required this.eventTasks,
    required this.dailyTasks,
  });

  final String label;

  /// Ikon peran (tag peran, emblem kartu peran). Keputusan Phase 2: Recycler =
  /// recycle, Gardener = plant (Figma hanya menetapkan Commuter = train).
  final IconData icon;

  /// Warna emblem heksagon di kartu peran.
  final KlimaHexPalette hex;

  /// Ikon kecil di kartu peran yang tertutup (Figma 52:488..52:514).
  final List<IconData> previewIcons;

  /// Jenis event yang cocok (kartu peran terbuka, bagian "EVENT").
  final List<RoleTask> eventTasks;

  /// Kebiasaan harian (kartu peran "HARIAN" dan kartu "Hari ini" di Beranda).
  final List<RoleTask> dailyTasks;

  static KlimaRole? byName(String name) {
    for (final r in values) {
      if (r.name == name) return r;
    }
    return null;
  }
}

/// Kategori event (filter chip di 09 Event dan tag kategori).
enum EventCategory {
  tanamPohon('Tanam pohon', KlimaIcons.plant),
  relawanBencana('Relawan bencana', KlimaIcons.handHeart),
  pilahSampah('Pilah sampah', KlimaIcons.recycle),
  bersihPantai('Bersih pantai', KlimaIcons.waves),
  bankSampah('Bank sampah', KlimaIcons.package),
  kebunKota('Kebun kota', KlimaIcons.leaf);

  const EventCategory(this.label, this.icon);

  final String label;

  /// Ikon di emblem baris event.
  final IconData icon;
}

/// Seseorang yang ikut event (ditampilkan lewat spirit-nya, tanpa foto).
/// Data minimal sesuai catatan privasi Circle: nama panggilan + spirit saja.
final class Person {
  const Person(this.name, this.spirit);

  final String name;
  final SpiritPalette spirit;
}

/// Satu tile "Bawa", "Tugas", atau "Syarat" di detail event.
typedef EventItem = ({String label, IconData icon});

/// Satu event lingkungan.
final class KlimaEvent {
  const KlimaEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.start,
    required this.end,
    required this.place,
    required this.area,
    required this.description,
    required this.slotsTotal,
    required this.slotsTaken,
    required this.roles,
    this.volunteer = false,
    this.bring = const [],
    this.tasks = const [],
    this.requirements = const [],
    this.note,
    this.attendees = const [],
  });

  /// Kunci stabil untuk alamat (`/event/<id>`).
  final String id;
  final String title;
  final EventCategory category;
  final DateTime start;
  final DateTime end;

  /// Lokasi lengkap, mis. "Hutan Mangrove PIK".
  final String place;

  /// Wilayah singkat untuk baris daftar, mis. "PIK".
  final String area;
  final String description;
  final int slotsTotal;

  /// Slot terisi oleh orang lain (belum termasuk pengguna).
  final int slotsTaken;

  /// Peran yang paling cocok ("Untuk kamu" / "Cocok untuk kamu").
  final Set<KlimaRole> roles;

  /// true = event relawan (layar 11: Tugas + Syarat, tombol "Daftar jadi
  /// relawan"); false = event biasa (layar 10: Bawa, tombol "Gabung event").
  final bool volunteer;
  final List<EventItem> bring;
  final List<EventItem> tasks;
  final List<EventItem> requirements;

  /// Catatan kecil di bawah syarat, mis. "Lokasi bisa berubah. Kami kabari."
  final String? note;

  /// Orang lain yang sudah ikut (urutan tampil).
  final List<Person> attendees;

  /// Lama event (untuk "jam di lapangan").
  Duration get duration => end.difference(start);

  /// Label tombol utama di layar detail.
  String get joinLabel => volunteer ? 'Daftar jadi relawan' : 'Gabung event';
}
