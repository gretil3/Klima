// Data contoh Phase 2: event Jabodetabek dan akun demo "Raka". Semua nama orang
// FIKTIF. Isi teks mengikuti Figma; TANGGAL dihitung relatif ke hari ini
// (keputusan Phase 2) supaya "Mulai 2 hari lagi" dan kalender selalu masuk akal,
// kapan pun app dibuka.

import '../core/theme/klima_colors.dart';
import '../core/theme/klima_icons.dart';
import 'models.dart';

/// Id event demo yang dipakai tes dan tautan bawaan.
abstract final class DemoIds {
  static const String banjir = 'relawan-tanggap-banjir';
  static const String mangrove = 'tanam-100-mangrove';
  static const String cfd = 'pilah-sampah-cfd';
  static const String ancol = 'bersih-pantai-ancol';
  static const String bankSampah = 'bank-sampah-rw-05';
  static const String kebun = 'kebun-kota-setiabudi';

  /// Event lalu yang sudah dihadiri akun demo (terverifikasi QR).
  static const List<String> attended = [
    'pilah-sampah-tebet',
    'tanam-pohon-ragunan',
    'bersih-pantai-pik',
    'bank-sampah-cikini',
  ];
}

// Orang-orang fiktif di sekitar "Anak Sudirman".
const _bima = Person('Bima', SpiritPalette.penyu);
const _sari = Person('Sari', SpiritPalette.berang);
const _dinda = Person('Dinda', SpiritPalette.lebah);
const _tegar = Person('Tegar', SpiritPalette.penyu);
const _nara = Person('Nara', SpiritPalette.mangrove);
const _yogi = Person('Yogi', SpiritPalette.bambu);
const _laras = Person('Laras', SpiritPalette.anggrek);
const _ayu = Person('Ayu', SpiritPalette.kepik);

/// [count] orang: [first] dulu, sisanya diulang dari daftar pengisi.
List<Person> _crowd(List<Person> first, int count) {
  const fill = [_nara, _yogi, _laras, _ayu, _tegar, _sari, _dinda, _bima];
  return [
    ...first,
    for (var i = 0; i < count - first.length; i++) fill[i % fill.length],
  ];
}

DateTime _at(DateTime day, int offsetDays, int hour, [int minute = 0]) =>
    DateTime(day.year, day.month, day.day + offsetDays, hour, minute);

/// Semua event demo, relatif ke [now].
List<KlimaEvent> buildDemoEvents(DateTime now) {
  final d = DateTime(now.year, now.month, now.day);
  return [
    // ---- Mendatang ----
    KlimaEvent(
      id: DemoIds.banjir,
      title: 'Relawan Tanggap Banjir',
      category: EventCategory.relawanBencana,
      start: _at(d, 2, 8),
      end: _at(d, 2, 14),
      place: 'Posko RW 04, Kampung Melayu',
      area: 'Kampung Melayu',
      description:
          'Bantu warga Kampung Melayu menyiapkan tanggul karung pasir, '
          'mengatur logistik, dan memasak di dapur umum.',
      slotsTotal: 30,
      slotsTaken: 21,
      roles: KlimaRole.values.toSet(),
      volunteer: true,
      tasks: const [
        (label: 'Karung pasir', icon: KlimaIcons.cube),
        (label: 'Logistik', icon: KlimaIcons.truck),
        (label: 'Dapur umum', icon: KlimaIcons.cookingPot),
      ],
      requirements: const [
        (label: 'Usia 17+', icon: KlimaIcons.identificationCard),
        (label: 'Sehat', icon: KlimaIcons.heartbeat),
        (label: 'Briefing 07.00', icon: KlimaIcons.megaphone),
        (label: 'Sepatu tertutup', icon: KlimaIcons.boot),
      ],
      note: 'Lokasi bisa berubah. Kami kabari.',
      attendees: _crowd(const [_bima, _sari], 21),
    ),
    KlimaEvent(
      id: DemoIds.mangrove,
      title: 'Tanam 100 Mangrove',
      category: EventCategory.tanamPohon,
      start: _at(d, 9, 7, 30),
      end: _at(d, 9, 10, 30),
      place: 'Hutan Mangrove PIK',
      area: 'PIK',
      description:
          'Tanam bibit mangrove bareng komunitas untuk menahan abrasi pesisir '
          'PIK. Bibit, sarung tangan, dan air minum disediakan panitia. Kita '
          'mulai dengan pengenalan singkat soal akar mangrove, lalu menanam '
          'berkelompok di lumpur dangkal. Pakai baju yang boleh kotor.',
      slotsTotal: 48,
      slotsTaken: 36,
      roles: const {KlimaRole.commuter, KlimaRole.gardener},
      bring: const [
        (label: 'Tumbler', icon: KlimaIcons.pintGlass),
        (label: 'Sepatu basah', icon: KlimaIcons.sneaker),
        (label: 'Topi', icon: KlimaIcons.baseballCap),
      ],
      attendees: _crowd(const [_dinda, _bima, _nara], 36),
    ),
    KlimaEvent(
      id: DemoIds.cfd,
      title: 'Pilah Sampah di CFD',
      category: EventCategory.pilahSampah,
      start: _at(d, 10, 6),
      end: _at(d, 10, 9),
      place: 'Bundaran HI, Jl. Sudirman',
      area: 'Sudirman',
      description:
          'Jaga stand pilah sampah saat Car Free Day dan ajak pengunjung '
          'memisahkan sampah organik, plastik, dan kertas.',
      slotsTotal: 20,
      slotsTaken: 5,
      roles: const {KlimaRole.commuter, KlimaRole.recycler},
      bring: const [
        (label: 'Tumbler', icon: KlimaIcons.pintGlass),
        (label: 'Tas belanja', icon: KlimaIcons.tote),
        (label: 'Topi', icon: KlimaIcons.baseballCap),
      ],
      attendees: _crowd(const [_dinda, _bima, _yogi], 5),
    ),
    KlimaEvent(
      id: DemoIds.ancol,
      title: 'Bersih Pantai Ancol',
      category: EventCategory.bersihPantai,
      start: _at(d, 12, 7),
      end: _at(d, 12, 10),
      place: 'Pantai Festival Ancol',
      area: 'Ancol',
      description:
          'Pungut dan pilah sampah plastik di garis pantai Ancol. Sarung '
          'tangan dan karung disediakan.',
      slotsTotal: 60,
      slotsTaken: 28,
      roles: const {KlimaRole.commuter, KlimaRole.recycler},
      bring: const [
        (label: 'Tumbler', icon: KlimaIcons.pintGlass),
        (label: 'Sepatu basah', icon: KlimaIcons.sneaker),
        (label: 'Topi', icon: KlimaIcons.baseballCap),
      ],
      attendees: _crowd(const [_laras, _tegar], 28),
    ),
    KlimaEvent(
      id: DemoIds.bankSampah,
      title: 'Bank Sampah RW 05',
      category: EventCategory.bankSampah,
      start: _at(d, 11, 9),
      end: _at(d, 11, 12),
      place: 'Balai Warga RW 05, Tebet',
      area: 'Tebet',
      description:
          'Bantu menimbang dan mencatat setoran sampah warga di bank sampah '
          'RW 05.',
      slotsTotal: 12,
      slotsTaken: 4,
      roles: const {KlimaRole.recycler},
      bring: const [
        (label: 'Tas belanja', icon: KlimaIcons.tote),
        (label: 'Tumbler', icon: KlimaIcons.pintGlass),
      ],
      attendees: _crowd(const [_ayu, _sari], 4),
    ),
    KlimaEvent(
      id: DemoIds.kebun,
      title: 'Kebun Kota Setiabudi',
      category: EventCategory.kebunKota,
      start: _at(d, 16, 8),
      end: _at(d, 16, 11),
      place: 'Taman Setiabudi Satu',
      area: 'Setiabudi',
      description:
          'Rawat bedeng sayur di kebun kota: siram, pindah semai, dan buat '
          'kompos dari sisa dapur.',
      slotsTotal: 15,
      slotsTaken: 3,
      roles: const {KlimaRole.gardener},
      bring: const [
        (label: 'Tumbler', icon: KlimaIcons.pintGlass),
        (label: 'Topi', icon: KlimaIcons.baseballCap),
      ],
      attendees: _crowd(const [_sari, _tegar], 3),
    ),

    // ---- Lalu (sudah dihadiri akun demo) ----
    // Lama total 2 + 3 + 3 + 3 = 11 jam, seperti Profil di Figma ("11 jam").
    KlimaEvent(
      id: DemoIds.attended[0],
      title: 'Pilah Sampah Pasar Tebet',
      category: EventCategory.pilahSampah,
      start: _at(d, -1, 8),
      end: _at(d, -1, 10),
      place: 'Pasar Tebet Barat',
      area: 'Tebet',
      description: 'Pilah sampah pasar bersama pedagang.',
      slotsTotal: 15,
      slotsTaken: 14,
      roles: const {KlimaRole.recycler, KlimaRole.commuter},
      attendees: _crowd(const [_tegar], 14),
    ),
    KlimaEvent(
      id: DemoIds.attended[1],
      title: 'Tanam Pohon Ragunan',
      category: EventCategory.tanamPohon,
      start: _at(d, -6, 7),
      end: _at(d, -6, 10),
      place: 'Taman Margasatwa Ragunan',
      area: 'Ragunan',
      description: 'Tanam pohon peneduh di area parkir Ragunan.',
      slotsTotal: 40,
      slotsTaken: 39,
      roles: const {KlimaRole.gardener, KlimaRole.commuter},
      attendees: _crowd(const [_nara], 39),
    ),
    KlimaEvent(
      id: DemoIds.attended[2],
      title: 'Bersih Pantai PIK',
      category: EventCategory.bersihPantai,
      start: _at(d, -35, 7),
      end: _at(d, -35, 10),
      place: 'Pantai Indah Kapuk',
      area: 'PIK',
      description: 'Bersih pantai pagi hari.',
      slotsTotal: 50,
      slotsTaken: 47,
      roles: const {KlimaRole.recycler, KlimaRole.commuter},
      attendees: _crowd(const [_laras], 47),
    ),
    KlimaEvent(
      id: DemoIds.attended[3],
      title: 'Bank Sampah Cikini',
      category: EventCategory.bankSampah,
      start: _at(d, -64, 9),
      end: _at(d, -64, 12),
      place: 'Balai Warga Cikini',
      area: 'Cikini',
      description: 'Catat setoran bank sampah warga.',
      slotsTotal: 10,
      slotsTaken: 9,
      roles: const {KlimaRole.recycler},
      attendees: _crowd(const [_ayu], 9),
    ),
  ];
}
