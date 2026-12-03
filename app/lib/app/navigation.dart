// Bantuan navigasi bersama.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'routes.dart';

/// Kembali ke layar sebelumnya; bila tidak ada (mis. dibuka lewat URL langsung),
/// pergi ke [fallback].
void goBackOr(BuildContext context, [String fallback = KlimaRoutes.beranda]) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
