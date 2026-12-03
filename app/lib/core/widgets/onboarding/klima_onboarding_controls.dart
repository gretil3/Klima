// Kontrol onboarding. Sumber: Figma section 39:241 "Onboarding controls" dan
// layar 02 Pilih peran (29:36, kartu 52:454 / 52:486 / 52:505) serta 03 Pilih
// spirit (29:160, picker 53:422, input 29:210).

import 'package:material_ui/material_ui.dart';

import '../../assets/klima_assets.dart';
import '../../theme/theme.dart';
import '../buttons/klima_pressable.dart';
import '../elements/klima_hex_emblem.dart';
import '../elements/klima_spirit_decoration.dart';

/// Satu tugas di kartu peran terbuka.
typedef KlimaRoleCardTask = ({String label, IconData icon});

/// Kartu peran. Terpilih = forest, terbuka, berisi jenis event dan kebiasaan
/// harian (52:454, 358 x 264, bayangan lime 4). Belum terpilih = putih, tertutup,
/// ikon contoh + radio (52:486, 358 x 81, bayangan forest 3). Jarak antar kartu 12.
class KlimaRoleCard extends StatelessWidget {
  const KlimaRoleCard({
    super.key,
    required this.title,
    required this.icon,
    required this.hex,
    required this.selected,
    required this.onPressed,
    this.previewIcons = const [],
    this.eventTasks = const [],
    this.dailyTasks = const [],
  });

  final String title;
  final IconData icon;
  final KlimaHexPalette hex;
  final bool selected;
  final VoidCallback? onPressed;
  final List<IconData> previewIcons;
  final List<KlimaRoleCardTask> eventTasks;
  final List<KlimaRoleCardTask> dailyTasks;

  static const double _pad = 16;

  @override
  Widget build(BuildContext context) {
    final titleStyle = KlimaTypography.section.copyWith(
      color: selected ? KlimaColors.surface : KlimaColors.forest,
    );
    final head = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Figma: tertutup = judul 2 px lebih tinggi dari emblem (14 vs 16.5).
        Padding(
          padding: EdgeInsets.only(top: selected ? 0 : 2.5),
          child: KlimaHexEmblem(icon: icon, palette: hex),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: selected ? 12.5 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: titleStyle),
                if (!selected) ...[
                  const SizedBox(height: 9.5),
                  Row(
                    children: [
                      for (final i in previewIcons) ...[
                        _PreviewIcon(icon: i),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: selected ? 10 : 12.5),
          child: selected ? const _CheckBadge() : const _Radio(),
        ),
      ],
    );

    return KlimaPressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: 'Peran $title',
      expand: true,
      color: selected ? KlimaColors.forest : KlimaColors.surface,
      borderRadius: KlimaRadii.cardAll,
      shadow: selected
          ? const [BoxShadow(color: KlimaColors.lime, offset: Offset(4, 4))]
          : KlimaShadows.card,
      padding: EdgeInsets.fromLTRB(
        _pad,
        selected ? _pad : 14,
        _pad,
        selected ? _pad : 14,
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              head,
              if (selected) ...[
                const SizedBox(height: 16),
                _TaskGroup(
                  label: 'EVENT',
                  icon: KlimaIcons.flag,
                  tasks: eventTasks,
                ),
                const SizedBox(height: 16),
                _TaskGroup(
                  label: 'HARIAN',
                  icon: KlimaIcons.sun,
                  tasks: dailyTasks,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewIcon extends StatelessWidget {
  const _PreviewIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: KlimaColors.limeTint,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Icon(icon, size: 14, color: KlimaColors.forest),
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        color: KlimaColors.lime,
        shape: BoxShape.circle,
      ),
      child: const Icon(KlimaIcons.check, size: 16, color: KlimaColors.forest),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: KlimaColors.mintShard5,
          width: KlimaStroke.outline,
        ),
      ),
    );
  }
}

/// "EVENT" / "HARIAN" + dua tile tugas (159 x 52, #13633F, r12).
class _TaskGroup extends StatelessWidget {
  const _TaskGroup({
    required this.label,
    required this.icon,
    required this.tasks,
  });

  final String label;
  final IconData icon;
  final List<KlimaRoleCardTask> tasks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: KlimaColors.lime),
            const SizedBox(width: 6),
            Text(
              label,
              style: KlimaTypography.captionCaps.copyWith(
                color: KlimaColors.lime,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            for (var i = 0; i < tasks.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _TaskTile(task: tasks[i])),
            ],
          ],
        ),
      ],
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});

  final KlimaRoleCardTask task;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: KlimaColors.deepGreen2,
        borderRadius: KlimaRadii.tileAll,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: KlimaColors.lime,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Icon(task.icon, size: 17, color: KlimaColors.forest),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              task.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: KlimaTypography.caption.copyWith(
                fontSize: 13,
                height: 1.2,
                color: KlimaColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tile spirit 82 x 88, r16, putih. Terpilih: garis forest 2 + bayangan 3 +
/// lencana centang 20 di kanan atas (53:399). Mascot 54, nama 12/900.
class KlimaSpiritTile extends StatelessWidget {
  const KlimaSpiritTile({
    super.key,
    required this.spirit,
    required this.selected,
    required this.onPressed,
  });

  final SpiritPalette spirit;
  final bool selected;
  final VoidCallback? onPressed;

  static const Size size = Size(82, 88);

  @override
  Widget build(BuildContext context) {
    return KlimaPressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: 'Spirit ${spirit.displayName}',
      color: KlimaColors.surface,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      border: Border.all(
        color: selected ? KlimaColors.forest : const Color(0x00000000),
        width: KlimaStroke.outline,
      ),
      shadow: selected ? KlimaShadows.card : const [],
      child: SizedBox(
        width: size.width - 2 * KlimaStroke.outline,
        height: size.height - 2 * KlimaStroke.outline,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 12,
              top: 6,
              child: Image.asset(
                spirit.mascot,
                width: 54,
                height: 54,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 62,
              child: Text(
                spirit.displayName,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: KlimaTypography.caption.copyWith(
                  color: KlimaColors.forest,
                ),
              ),
            ),
            if (selected)
              Positioned(
                left: 51,
                top: 3,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: KlimaColors.forest,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    KlimaIcons.check,
                    size: 12,
                    color: KlimaColors.surface,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kartu pratinjau "Spirit kamu" (53:384): 358 x 150, r26, warna spirit, mascot
/// 120 berdiri di alas heksagon.
class KlimaSpiritPreviewCard extends StatelessWidget {
  const KlimaSpiritPreviewCard({
    super.key,
    required this.spirit,
    required this.title,
  });

  final SpiritPalette spirit;

  /// "Kiki si Kepik".
  final String title;

  static const double height = 150;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Spirit kamu: $title',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: height,
        decoration: BoxDecoration(
          color: spirit.ground,
          borderRadius: KlimaRadii.heroAll,
          boxShadow: KlimaShadows.spiritHero(spirit.ink),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: KlimaSpiritDecoration(
                spirit: spirit,
                layout: KlimaSpiritDecorationLayout.preview,
              ),
            ),
            Positioned(
              right: 26,
              top: 6,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Image.asset(
                  spirit.mascot,
                  key: ValueKey(spirit.id),
                  width: 120,
                  height: 120,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 150,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spirit kamu',
                    style: KlimaTypography.meta.copyWith(color: spirit.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KlimaTypography.header.copyWith(
                      fontSize: 22,
                      color: spirit.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kolom teks Klima (39:328): 52h, garis forest 2, r14, putih, teks 16/800.
/// Label 13/800 greenSoft di atasnya (29:209).
class KlimaTextField extends StatelessWidget {
  const KlimaTextField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.hint,
    this.maxLength = 20,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(14));
    OutlineInputBorder border(double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: KlimaColors.forest, width: width),
    );
    final text = KlimaTypography.label16.copyWith(
      fontWeight: FontWeight.w800,
      color: KlimaColors.forest,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: KlimaTypography.meta.copyWith(color: KlimaColors.greenSoft),
        ),
        const SizedBox(height: 11),
        SizedBox(
          height: 52,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            maxLength: maxLength,
            style: text,
            cursorColor: KlimaColors.forest,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              semanticCounterText: '',
              counterText: '',
              hintText: hint,
              hintStyle: text.copyWith(color: KlimaColors.mintShard5),
              filled: true,
              fillColor: KlimaColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 15,
              ),
              border: border(KlimaStroke.outline),
              enabledBorder: border(KlimaStroke.outline),
              // Fokus: garis lebih tebal supaya terlihat tanpa warna baru.
              focusedBorder: border(3),
            ),
          ),
        ),
      ],
    );
  }
}
