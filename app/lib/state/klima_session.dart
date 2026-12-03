// State app Klima selama app terbuka (Phase 2, di memori, tanpa Firebase).
//
// Satu objek [KlimaSession] menyimpan pilihan pengguna (peran, spirit, nama
// spirit), event yang diikuti, check-in, dan kebiasaan harian. Layar membacanya
// lewat [KlimaScope.of] dan otomatis digambar ulang saat ada perubahan
// (ChangeNotifier bawaan Flutter, tanpa paket tambahan).
//
// Akun demo "Raka" SUDAH punya riwayat (4 check-in lalu, terdaftar di Relawan
// Tanggap Banjir) supaya semua layar terisi seperti Figma. Onboarding hanya
// mengganti peran, spirit, dan nama spirit.

import 'package:flutter/widgets.dart';

import '../core/theme/klima_colors.dart';
import '../data/demo_data.dart';
import '../data/event_repository.dart';
import '../data/models.dart';

class KlimaSession extends ChangeNotifier {
  KlimaSession({
    required this.events,
    DateTime Function()? clock,
    this.displayName = 'Raka Pratama',
    this.area = 'Anak Sudirman',
    this.handle = 'raka',
    this._role = KlimaRole.commuter,
    this._spirit = SpiritPalette.kepik,
    this._spiritName = 'Kiki',
    Iterable<String> joined = const [],
    Map<String, DateTime> checkIns = const {},
  }) : _clock = clock ?? DateTime.now,
       _joined = {...joined},
       _checkIns = {...checkIns};

  /// Akun demo dengan data contoh relatif ke [now] (bawaan: sekarang).
  factory KlimaSession.demo({DateTime Function()? clock}) {
    final now = (clock ?? DateTime.now)();
    final repo = InMemoryEventRepository(buildDemoEvents(now));
    return KlimaSession(
      events: repo,
      clock: clock,
      joined: const [DemoIds.banjir],
      checkIns: {
        for (final id in DemoIds.attended)
          id: repo.byId(id)!.start.add(const Duration(minutes: 10)),
      },
    );
  }

  final EventRepository events;
  final DateTime Function() _clock;

  /// Nama lengkap akun demo (belum ada login sampai Phase 4).
  final String displayName;

  /// Wilayah Circle (pemilih area belum ada di Figma).
  final String area;

  /// Nama tautan profil, `klima.id/<handle>` di Kartu bulanan.
  final String handle;

  KlimaRole _role;
  SpiritPalette _spirit;
  String _spiritName;
  final Set<String> _joined;
  final Map<String, DateTime> _checkIns;

  /// Kebiasaan harian yang sudah dicentang, kunci "yyyy-mm-dd|label".
  final Set<String> _habits = {};

  DateTime get now => _clock();
  DateTime get today {
    final n = now;
    return DateTime(n.year, n.month, n.day);
  }

  /// Nama depan untuk sapaan ("Halo, Raka").
  String get firstName => displayName.split(' ').first;

  // ---- Profil ----

  KlimaRole get role => _role;
  set role(KlimaRole value) {
    if (value == _role) return;
    _role = value;
    notifyListeners();
  }

  SpiritPalette get spirit => _spirit;
  set spirit(SpiritPalette value) {
    if (value.id == _spirit.id) return;
    _spirit = value;
    notifyListeners();
  }

  /// Nama yang diberikan pengguna untuk spirit-nya ("Kiki").
  String get spiritName => _spiritName;
  set spiritName(String value) {
    final v = value.trim();
    if (v == _spiritName) return;
    _spiritName = v;
    notifyListeners();
  }

  /// "Kiki si Kepik"; tanpa nama: "Si Kepik".
  String get spiritTitle => _spiritName.isEmpty
      ? 'Si ${_spirit.displayName}'
      : '$_spiritName si ${_spirit.displayName}';

  // ---- Event ----

  /// Event yang belum selesai, urut waktu mulai.
  List<KlimaEvent> get upcoming {
    final n = now;
    return [
      for (final e in events.all)
        if (e.end.isAfter(n)) e,
    ];
  }

  /// Event mendatang yang cocok dengan peran pengguna.
  List<KlimaEvent> get forYou => [
    for (final e in upcoming)
      if (e.roles.contains(_role)) e,
  ];

  /// Event mendatang untuk peran lain.
  List<KlimaEvent> get otherRoles => [
    for (final e in upcoming)
      if (!e.roles.contains(_role)) e,
  ];

  bool isJoined(String eventId) => _joined.contains(eventId);

  /// Gabung / daftar ke event. Event yang sudah lewat atau penuh ditolak.
  void join(String eventId) {
    final e = events.byId(eventId);
    if (e == null || !e.end.isAfter(now) || isFull(e) || isJoined(eventId)) {
      return;
    }
    _joined.add(eventId);
    notifyListeners();
  }

  /// Batal ikut (selama belum check-in).
  void leave(String eventId) {
    if (isCheckedIn(eventId)) return;
    if (_joined.remove(eventId)) notifyListeners();
  }

  /// Slot terisi termasuk pengguna bila sudah ikut.
  int slotsTaken(KlimaEvent e) => e.slotsTaken + (isJoined(e.id) ? 1 : 0);

  bool isFull(KlimaEvent e) => slotsTaken(e) >= e.slotsTotal;

  /// Event mendatang yang diikuti, urut waktu.
  List<KlimaEvent> get joinedUpcoming => [
    for (final e in upcoming)
      if (_joined.contains(e.id) && !isCheckedIn(e.id)) e,
  ];

  /// Event berikutnya yang diikuti; null bila tidak ada.
  KlimaEvent? get nextJoined {
    final list = joinedUpcoming;
    return list.isEmpty ? null : list.first;
  }

  // ---- Check-in (Phase 2: disimulasikan; QR asli di Phase 4) ----

  bool isCheckedIn(String eventId) => _checkIns.containsKey(eventId);
  DateTime? checkInTime(String eventId) => _checkIns[eventId];

  /// Tandai hadir. Hanya untuk event yang diikuti (seperti aturan proposal:
  /// hanya kehadiran terverifikasi yang dihitung).
  void checkIn(String eventId) {
    if (!isJoined(eventId) || isCheckedIn(eventId)) return;
    _checkIns[eventId] = now;
    notifyListeners();
  }

  /// Event yang sudah dihadiri (terverifikasi), urut waktu.
  List<KlimaEvent> get attended => [
    for (final e in events.all)
      if (_checkIns.containsKey(e.id)) e,
  ];

  /// Hari (tanpa jam) saat pengguna hadir.
  Set<DateTime> get attendedDays => {
    for (final e in attended)
      DateTime(e.start.year, e.start.month, e.start.day),
  };

  /// Hari event yang diikuti tapi belum dihadiri.
  Set<DateTime> get joinedDays => {
    for (final e in events.all)
      if (_joined.contains(e.id) && !isCheckedIn(e.id))
        DateTime(e.start.year, e.start.month, e.start.day),
  };

  // ---- Ringkasan kehadiran (tanpa poin/level/peringkat) ----

  int get attendedCount => attended.length;

  /// Jumlah jam di lapangan, dibulatkan.
  int get fieldHours {
    final minutes = attended.fold<int>(0, (s, e) => s + e.duration.inMinutes);
    return (minutes / 60).round();
  }

  /// Banyak bulan berbeda dengan setidaknya satu kehadiran.
  int get activeMonths =>
      {for (final e in attended) e.start.year * 12 + e.start.month}.length;

  /// Kehadiran di bulan yang memuat [month].
  List<KlimaEvent> attendedIn(DateTime month) => [
    for (final e in attended)
      if (e.start.year == month.year && e.start.month == month.month) e,
  ];

  // ---- Kebiasaan harian ----

  String _habitKey(String label) {
    final t = today;
    return '${t.year}-${t.month}-${t.day}|$label';
  }

  bool habitDone(String label) => _habits.contains(_habitKey(label));

  void toggleHabit(String label) {
    final key = _habitKey(label);
    if (!_habits.remove(key)) _habits.add(key);
    notifyListeners();
  }
}

/// Memberi [KlimaSession] ke semua layar di bawahnya.
class KlimaScope extends InheritedNotifier<KlimaSession> {
  const KlimaScope({
    super.key,
    required KlimaSession session,
    required super.child,
  }) : super(notifier: session);

  /// Session terdekat; widget pemanggil digambar ulang saat session berubah.
  static KlimaSession of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<KlimaScope>();
    assert(scope != null, 'KlimaScope tidak ditemukan di atas widget ini');
    return scope!.notifier!;
  }

  /// Session tanpa berlangganan perubahan (untuk dipakai di onPressed).
  static KlimaSession read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<KlimaScope>();
    assert(scope != null, 'KlimaScope tidak ditemukan di atas widget ini');
    return scope!.notifier!;
  }
}
