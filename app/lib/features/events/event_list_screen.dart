// 09 Event (Figma 33:91): filter kategori, banner event yang diikuti,
// "Untuk kamu" (cocok dengan peran), "Peran lain".

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/klima_session.dart';
import 'event_ui.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  /// null = Semua.
  EventCategory? _filter;

  bool _matches(KlimaEvent e) => _filter == null || e.category == _filter;

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final next = session.nextJoined;
    final showBanner = next != null && _matches(next);
    // Event di banner tidak diulang di daftar (Figma 33:91).
    bool listed(KlimaEvent e) =>
        _matches(e) && !(showBanner && e.id == next.id);
    final forYou = session.forYou.where(listed).toList();
    final others = session.otherRoles.where(listed).toList();
    void open(KlimaEvent e) => context.push(KlimaRoutes.eventDetail(e.id));

    return KlimaScreen(
      hasDial: true,
      headerGap: KlimaSpacing.md,
      header: KlimaMainHeader(
        title: 'Event',
        action: KlimaIconButton(
          icon: KlimaIcons.calendarBlank,
          semanticLabel: 'Agenda',
          spirit: true,
          onPressed: () => context.push(KlimaRoutes.agenda),
        ),
      ),
      children: [
        KlimaFullBleed(
          child: SizedBox(
            // 44 chip + ruang bayangan/fokus.
            height: KlimaLayout.chipHeight + 6,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: KlimaLayout.sideMargin,
              ),
              children: [
                for (final c in <EventCategory?>[null, ...EventCategory.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: KlimaFilterChip(
                      label: c?.label ?? 'Semua',
                      selected: _filter == c,
                      onSelected: (_) => setState(() => _filter = c),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showBanner) ...[
          const SizedBox(height: KlimaSpacing.md),
          KlimaEventBanner(
            title: next.title,
            dateLabel: next.bannerDate,
            urgent: next.isSoon(session.now),
            actionIcon: KlimaIcons.arrowRight,
            actionLabel: 'Buka ${next.title}',
            onAction: () => open(next),
            onPressed: () => open(next),
          ),
        ],
        if (forYou.isNotEmpty) ...[
          const SizedBox(height: KlimaSpacing.xl),
          const KlimaSectionTitle('Untuk kamu'),
          for (final (i, e) in forYou.indexed) ...[
            const SizedBox(height: KlimaSpacing.sm),
            KlimaEventRow(
              date: e.start,
              title: e.title,
              meta: e.areaDay,
              icon: e.category.icon,
              emblem: rowEmblem(i),
              onPressed: () => open(e),
            ),
          ],
        ],
        if (others.isNotEmpty) ...[
          const SizedBox(height: KlimaSpacing.xl),
          const KlimaSectionTitle('Peran lain'),
          for (final (i, e) in others.indexed) ...[
            const SizedBox(height: KlimaSpacing.sm),
            KlimaEventRow(
              date: e.start,
              title: e.title,
              meta: e.areaDay,
              icon: e.category.icon,
              highlighted: false,
              emblem: rowEmblem(i + 1),
              onPressed: () => open(e),
            ),
          ],
        ],
        if (forYou.isEmpty && others.isEmpty) ...[
          const SizedBox(height: KlimaSpacing.xl),
          Text(
            'Belum ada event ${_filter?.label.toLowerCase() ?? ''} '
            'dalam waktu dekat.',
            style: KlimaTypography.body.copyWith(color: KlimaColors.greenSoft),
          ),
        ],
      ],
    );
  }
}
