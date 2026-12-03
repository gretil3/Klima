// 05 Agenda (Figma 31:159): kalender bulanan (hadir, terdaftar, hari ini) dan
// event "Berikutnya" yang diikuti.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../state/klima_session.dart';
import '../events/event_ui.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  late DateTime _month = () {
    final t = KlimaScope.read(context).today;
    return DateTime(t.year, t.month);
  }();

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final next = session.joinedUpcoming;
    return KlimaScreen(
      header: KlimaSubHeader(title: 'Agenda', onBack: () => goBackOr(context)),
      headerGap: KlimaSpacing.md,
      children: [
        KlimaCalendar(
          month: _month,
          today: session.today,
          attended: session.attendedDays,
          registered: session.joinedDays,
          onPrevious: () => _shift(-1),
          onNext: () => _shift(1),
        ),
        const SizedBox(height: KlimaSpacing.xl),
        const KlimaSectionTitle('Berikutnya'),
        const SizedBox(height: KlimaSpacing.sm),
        if (next.isEmpty) ...[
          Text(
            'Belum ada event yang kamu ikuti.',
            style: KlimaTypography.body.copyWith(color: KlimaColors.greenSoft),
          ),
          const SizedBox(height: KlimaSpacing.sm),
          KlimaSecondaryButton(
            label: 'Cari event',
            onPressed: () => context.go(KlimaRoutes.event),
          ),
        ],
        for (final e in next) ...[
          KlimaNextEventRow(
            date: e.start,
            title: e.title,
            meta: e.dayArea,
            onPressed: () => context.push(KlimaRoutes.eventDetail(e.id)),
          ),
          const SizedBox(height: KlimaSpacing.sm),
        ],
      ],
    );
  }
}
