// 01 Selamat datang, 02 Pilih peran, 03 Pilih spirit (Figma section 29:2).
// Placeholder Phase 1: hanya alur navigasi. Login/daftar tidak ada di Figma dan
// tidak dibangun dulu (keputusan tim: tanpa autentikasi sampai Phase 4).

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/placeholder_screen.dart';
import '../../app/routes.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KlimaPlaceholderScreen(
      number: '01',
      title: 'Selamat datang',
      figmaNode: '29:6',
      header: const NoHeader(),
      description: 'Hero, logo Klima dan tagline menyusul.',
      primary: (label: 'Mulai', onTap: () => context.push(KlimaRoutes.role)),
      // Belum ada login: langsung ke Beranda.
      secondary: (
        label: 'Aku sudah punya akun',
        onTap: () => context.go(KlimaRoutes.beranda),
      ),
    );
  }
}

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KlimaPlaceholderScreen(
      number: '02',
      title: 'Pilih peran',
      figmaNode: '29:36',
      header: const OnboardingHeader(1),
      description: 'Kartu Commuter / Recycler / Gardener menyusul.',
      primary: (label: 'Lanjut', onTap: () => context.push(KlimaRoutes.spirit)),
    );
  }
}

class SpiritScreen extends StatelessWidget {
  const SpiritScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KlimaPlaceholderScreen(
      number: '03',
      title: 'Pilih spirit',
      figmaNode: '29:160',
      header: const OnboardingHeader(2),
      description: 'Pemilih 7 spirit dan nama spirit menyusul.',
      // go (bukan push): onboarding selesai, tombol kembali tidak kembali ke sini.
      primary: (
        label: 'Masuk ke Beranda',
        onTap: () => context.go(KlimaRoutes.beranda),
      ),
    );
  }
}
