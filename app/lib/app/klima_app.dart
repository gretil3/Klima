// Akar aplikasi Klima: tema + router. Belum dipakai main.dart (main.dart masih
// tes Firebase; dipindah ke rute dev di Phase 1 langkah 10). Untuk sekarang
// dijalankan lewat lib/dev/shell_preview.dart.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';
import 'router.dart';
import 'routes.dart';

class KlimaApp extends StatefulWidget {
  const KlimaApp({super.key, this.initialLocation = KlimaRoutes.welcome});

  /// Layar pertama (untuk tes dan pratinjau). Di web, URL di browser menang.
  final String initialLocation;

  @override
  State<KlimaApp> createState() => _KlimaAppState();
}

class _KlimaAppState extends State<KlimaApp> {
  late final GoRouter _router = buildKlimaRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Klima',
      debugShowCheckedModeBanner: false,
      theme: KlimaTheme.light(),
      routerConfig: _router,
    );
  }
}
