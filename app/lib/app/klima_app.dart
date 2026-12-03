// Akar aplikasi Klima: state (KlimaSession) + tema + router. Dijalankan oleh
// lib/main.dart setelah Firebase diinisialisasi.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';
import '../state/klima_session.dart';
import 'router.dart';
import 'routes.dart';

class KlimaApp extends StatefulWidget {
  const KlimaApp({
    super.key,
    this.initialLocation = KlimaRoutes.welcome,
    this.session,
  });

  /// Layar pertama (untuk tes dan pratinjau). Di web, URL di browser menang.
  final String initialLocation;

  /// State app. Bawaan: akun demo baru ([KlimaSession.demo]). Tes bisa memberi
  /// session dengan jam tetap.
  final KlimaSession? session;

  @override
  State<KlimaApp> createState() => _KlimaAppState();
}

class _KlimaAppState extends State<KlimaApp> {
  late final KlimaSession _session = widget.session ?? KlimaSession.demo();
  late final GoRouter _router = buildKlimaRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    if (widget.session == null) _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KlimaScope(
      session: _session,
      // Tema dibangun ulang saat spirit berganti, jadi warna 10% (spirit) di
      // seluruh app ikut berubah dengan animasi.
      child: ListenableBuilder(
        listenable: _session,
        builder: (context, _) => MaterialApp.router(
          title: 'Klima',
          debugShowCheckedModeBanner: false,
          theme: KlimaTheme.light(spirit: _session.spirit),
          routerConfig: _router,
        ),
      ),
    );
  }
}
