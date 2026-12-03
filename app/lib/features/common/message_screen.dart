// Layar pesan sederhana: alamat salah, event tidak ditemukan, belum check-in.
// Figma belum punya state kosong/galat; layar ini sengaja polos dan memakai
// komponen yang ada.

import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';

class KlimaMessageScreen extends StatelessWidget {
  const KlimaMessageScreen({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return KlimaScreen(
      header: KlimaSubHeader(title: title, onBack: () => goBackOr(context)),
      bottom: actionLabel == null
          ? null
          : KlimaSecondaryButton(label: actionLabel!, onPressed: onAction),
      children: [
        KlimaCard(
          child: Text(
            message,
            style: KlimaTypography.body.copyWith(color: KlimaColors.greenSoft),
          ),
        ),
      ],
    );
  }
}
