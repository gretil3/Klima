// Data palsu sementara untuk placeholder (Phase 1). Diganti data sungguhan di
// Phase 2 (masih palsu, di memori) dan Phase 3+ (Firestore).

typedef DemoEvent = ({
  String id,
  String title,

  /// Label tombol utama di layar detail (Figma berbeda per event).
  String cta,
  String number,
  String figmaNode,
});

const List<DemoEvent> demoEvents = [
  (
    id: 'tanam-100-mangrove',
    title: 'Tanam 100 Mangrove',
    cta: 'Gabung event',
    number: '10',
    figmaNode: '33:223',
  ),
  (
    id: 'relawan-tanggap-banjir',
    title: 'Relawan Tanggap Banjir',
    cta: 'Daftar jadi relawan',
    number: '11',
    figmaNode: '33:328',
  ),
];

/// Event terdekat (kartu "Event berikutnya" di Beranda).
final DemoEvent nextDemoEvent = demoEvents[1];

DemoEvent? demoEventById(String id) {
  for (final e in demoEvents) {
    if (e.id == id) return e;
  }
  return null;
}
