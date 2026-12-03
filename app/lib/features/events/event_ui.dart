// Cara menampilkan KlimaEvent di komponen: tag, teks lokasi, warna emblem.
// Dipakai bersama oleh Beranda, Event, Detail, Circle, Agenda, dan Check-in.

import 'package:material_ui/material_ui.dart';

import '../../core/format/klima_format.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/klima_session.dart';

extension KlimaEventUi on KlimaEvent {
  /// "PIK · Sab".
  String get areaDay => '$area · ${KlimaFormat.weekdayShort(start)}';

  /// "Sab · Kampung Melayu".
  String get dayArea => '${KlimaFormat.weekdayShort(start)} · $area';

  /// "Sab, 7 Nov · 07.30–10.30".
  String get when => KlimaFormat.eventWhen(start, end);

  /// "SAB, 31 OKT".
  String get bannerDate => KlimaFormat.bannerDate(start);

  /// "08.00–14.00".
  String get timeRange => KlimaFormat.timeRange(start, end);

  bool isSoon(DateTime now) => KlimaFormat.isSoon(start, now);

  String startsIn(DateTime now) => KlimaFormat.startsIn(start, end, now);

  /// Tag di kartu hero detail. Figma 33:223: [Tanam pohon][Cocok untuk kamu];
  /// 33:328: [Segera][Relawan bencana].
  List<Widget> heroTags(KlimaSession session) => [
    if (isSoon(session.now))
      const KlimaStatusTag(label: 'Segera', tone: KlimaStatusTone.urgent),
    KlimaCategoryTag(label: category.label),
    if (!isSoon(session.now) && roles.contains(session.role))
      const KlimaCategoryTag.highlight(label: 'Cocok untuk kamu'),
  ];

  /// "Dinda, Bima" (dua nama pertama).
  String get firstNames => attendees.take(2).map((p) => p.name).join(', ');

  /// Orang selain dua nama pertama.
  int get othersCount => attendees.length > 2 ? attendees.length - 2 : 0;
}

/// Warna emblem baris event bergiliran lime / mint seperti Figma 33:91.
KlimaHexPalette rowEmblem(int index) =>
    index.isEven ? KlimaHexPalette.lime : KlimaHexPalette.mint;
