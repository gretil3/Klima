// 12 Check-in (Figma 34:132) dan 13 Kartu check-in (34:190).
//
// Phase 2: QR berisi alamat demo TANPA tanda tangan; panitia belum punya
// pemindai. Tombol "Simulasi" menggantikan pindaian panitia supaya alur bisa
// dicoba sampai kartu. QR bertanda tangan + check-in sekali pakai lewat Cloud
// Functions dibangun di Phase 4.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/routes.dart';
import '../../core/format/klima_format.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../state/klima_session.dart';
import '../common/message_screen.dart';
import '../events/event_ui.dart';

class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final e = session.events.byId(eventId);
    if (e == null) {
      return KlimaMessageScreen(
        title: 'Check-in',
        message: 'Event "$eventId" tidak ditemukan.',
        actionLabel: 'Kembali ke Beranda',
        onAction: () => context.go(KlimaRoutes.beranda),
      );
    }
    if (!session.isJoined(e.id)) {
      return KlimaMessageScreen(
        title: 'Check-in',
        message:
            'QR check-in muncul setelah kamu ikut "${e.title}". '
            'Hanya kehadiran terverifikasi QR yang dihitung.',
        actionLabel: 'Lihat event',
        onAction: () => context.push(KlimaRoutes.eventDetail(e.id)),
      );
    }
    final checkedIn = session.isCheckedIn(e.id);

    return KlimaScreen(
      header: KlimaSubHeader(
        title: 'Check-in',
        onBack: () => goBackOr(context),
      ),
      headerGap: KlimaSpacing.md,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (checkedIn)
            KlimaPrimaryButton(
              label: 'Lihat kartu check-in',
              icon: KlimaIcons.sealCheck,
              onPressed: () => context.push(KlimaRoutes.checkInCard(e.id)),
            )
          else
            KlimaTextButton(
              label: 'Simulasi: panitia memindai QR',
              onPressed: () {
                KlimaScope.read(context).checkIn(e.id);
                // Ganti layar: menutup kartu kembali ke layar sebelum check-in.
                context.pushReplacement(KlimaRoutes.checkInCard(e.id));
              },
            ),
          const SizedBox(height: KlimaSpacing.xs),
          KlimaSecondaryButton(
            label: 'Kembali ke Beranda',
            onPressed: () => context.go(KlimaRoutes.beranda),
          ),
        ],
      ),
      children: [
        KlimaQrCard(
          // Alamat demo, bukan token asli (Phase 4: ditandatangani server).
          data: 'klima://check-in/${e.id}?u=${session.handle}&demo=1',
          title: e.title,
          tags: [
            if (e.isSoon(session.now))
              const KlimaStatusTag(
                label: 'Segera',
                tone: KlimaStatusTone.urgent,
              ),
            KlimaCategoryTag(label: e.bannerDate),
          ],
          time: e.timeRange,
          place: e.place,
          caption: checkedIn
              ? 'Sudah check-in, terverifikasi'
              : 'Tunjukkan QR ini ke panitia',
        ),
      ],
    );
  }
}

class CheckInCardScreen extends StatelessWidget {
  const CheckInCardScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final session = KlimaScope.of(context);
    final e = session.events.byId(eventId);
    if (e == null || !session.isCheckedIn(e.id)) {
      return KlimaMessageScreen(
        title: 'Kartu check-in',
        message: 'Kartu muncul setelah check-in terverifikasi.',
        actionLabel: 'Kembali ke Beranda',
        onAction: () => context.go(KlimaRoutes.beranda),
      );
    }
    final who = session.spiritName.isEmpty
        ? session.firstName
        : '${session.firstName} & ${session.spiritName}';

    return KlimaScreen(
      header: KlimaSubHeader(
        title: 'Kartu check-in',
        icon: KlimaIcons.x,
        backLabel: 'Tutup',
        onBack: () => goBackOr(context),
      ),
      headerGap: KlimaSpacing.xl,
      bottom: const ShareActions(),
      children: [
        KlimaCheckInTicket(
          spirit: session.spirit,
          verifiedLabel: '$who check-in',
          title: e.title,
          meta: '${KlimaFormat.dayMonth(e.start)} · ${e.place}',
        ),
      ],
    );
  }
}

/// "Bagikan ke Story" + "Simpan" + "Salin tautan" (Figma 34:190, 32:152).
/// Semua NONAKTIF sampai fitur berbagi dibangun (Phase 4).
class ShareActions extends StatelessWidget {
  const ShareActions({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KlimaPrimaryButton(
          label: 'Bagikan ke Story',
          icon: KlimaIcons.instagramLogo,
          onPressed: null,
        ),
        SizedBox(height: KlimaSpacing.sm),
        Row(
          children: [
            Expanded(
              child: KlimaShareButton(
                label: 'Simpan',
                icon: KlimaIcons.downloadSimple,
                onPressed: null,
              ),
            ),
            SizedBox(width: KlimaSpacing.sm),
            Expanded(
              child: KlimaShareButton(
                label: 'Salin tautan',
                icon: KlimaIcons.link,
                onPressed: null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
