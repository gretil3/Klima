// Lapisan data event. Layar HANYA membaca event lewat [EventRepository], tidak
// langsung dari daftar data palsu. Di Phase 4 kelas ini diganti versi Firestore
// tanpa mengubah layar.

import 'models.dart';

abstract interface class EventRepository {
  /// Semua event (lalu dan mendatang), urut waktu mulai.
  List<KlimaEvent> get all;

  /// Event dengan [id]; null bila tidak ada.
  KlimaEvent? byId(String id);
}

/// Event disimpan di memori (Phase 2). Hilang saat app dimuat ulang.
final class InMemoryEventRepository implements EventRepository {
  InMemoryEventRepository(Iterable<KlimaEvent> events)
    : _events = List.unmodifiable(
        [...events]..sort((a, b) => a.start.compareTo(b.start)),
      );

  final List<KlimaEvent> _events;

  @override
  List<KlimaEvent> get all => _events;

  @override
  KlimaEvent? byId(String id) {
    for (final e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }
}
