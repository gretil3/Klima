// 06 Circle (Figma 31:254): event di sekitar dan siapa yang ikut. TANPA
// peringkat: urutan hanya berdasarkan tanggal event, bukan jumlah orang.
// Data orang minimal (nama panggilan + spirit) sesuai catatan privasi.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../state/klima_session.dart';
import '../events/event_ui.dart';

class CircleScreen extends StatelessWidget {
  const CircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    return KlimaScreen(
      hasDial: true,
      header: KlimaMainHeader(
        title: 'Circle',
        action: KlimaPillButton.spirit(
          label: session.area,
          leadingIcon: KlimaIcons.mapPin,
          onPressed: null, // pemilih area belum ada di Figma
        ),
      ),
      children: [
        const KlimaSectionTitle('Di sekitarmu'),
        for (final e in session.upcoming) ...[
          const SizedBox(height: KlimaSpacing.sm),
          KlimaCircleCard(
            date: e.start,
            title: e.title,
            status: e.startsIn(session.now),
            urgent: e.isSoon(session.now),
            people: [for (final p in e.attendees.take(2)) p.spirit],
            extraCount: e.othersCount,
            names: e.firstNames,
            onPressed: () => context.push(KlimaRoutes.eventDetail(e.id)),
          ),
        ],
      ],
    );
  }
}
