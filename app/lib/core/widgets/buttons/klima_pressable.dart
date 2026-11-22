// Dasar bersama semua tombol Klima. Tombol-tombol di folder ini hanya mengatur
// TAMPILAN (warna, garis, bayangan, isi); perilaku diurus di sini supaya seragam:
//
// - Tekan: tombol berbayangan keras bergeser ke arah bayangannya (bayangan mengecil
//   ke 0), seolah benar-benar ditekan. Tombol tanpa bayangan mengecil sedikit (96%).
//   Keputusan tim 2026-11-17 (Figma tidak punya keadaan tekan).
// - Nonaktif (onPressed == null): pudar 45%, tanpa bayangan, tidak bisa ditekan.
// - Loading: isi diganti indikator kecil, ukuran tombol tetap, tidak bisa ditekan.
// - Haptic: getaran ringan saat ditekan (HP saja; di web tidak terasa).
// - Keyboard: fokus dengan Tab, aktifkan dengan Enter/Spasi, cincin fokus dua lapis
//   (putih + forest) supaya terlihat di latar terang dan gelap.
// - Aksesibilitas: dibaca sebagai "tombol", area sentuh minimal 44 x 44 (Figma 42:351).

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

class KlimaPressable extends StatefulWidget {
  const KlimaPressable({
    super.key,
    required this.onPressed,
    required this.child,
    required this.color,
    required this.borderRadius,
    this.border,
    this.shadow = const [],
    this.height,
    this.expand = false,
    this.padding = EdgeInsets.zero,
    this.loading = false,
    this.foreground = KlimaColors.forest,
    this.semanticLabel,
    this.selected,
    this.autofocus = false,
    this.focusNode,
  });

  /// null = nonaktif.
  final VoidCallback? onPressed;

  /// Isi tombol (biasanya [KlimaButtonLabel]).
  final Widget child;
  final Color color;
  final BorderRadius borderRadius;
  final BoxBorder? border;

  /// Bayangan keras dari [KlimaShadows]. Kosong = tombol tanpa bayangan.
  final List<BoxShadow> shadow;
  final double? height;

  /// true = selebar induknya (Primary, Secondary, Share). Di dalam Row, bungkus
  /// dengan Expanded.
  final bool expand;
  final EdgeInsetsGeometry padding;
  final bool loading;

  /// Warna indikator loading (samakan dengan warna label).
  final Color foreground;

  /// Label untuk pembaca layar. WAJIB untuk tombol yang hanya berisi ikon.
  final String? semanticLabel;

  /// Untuk tombol yang bisa dipilih (Filter chip); null = bukan tombol pilihan.
  final bool? selected;

  /// true = langsung menerima fokus keyboard saat muncul (mis. tab aktif ketika
  /// navbar dial dibuka).
  final bool autofocus;

  /// Untuk memindahkan fokus dari luar (mis. ke tab aktif saat dial dibuka).
  final FocusNode? focusNode;

  static const Duration pressDuration = Duration(milliseconds: 90);
  static const double disabledOpacity = 0.45;
  static const double pressedScale = 0.96;
  static const double loadingSize = 20;

  @override
  State<KlimaPressable> createState() => _KlimaPressableState();
}

class _KlimaPressableState extends State<KlimaPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _activate() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
    widget.onPressed!();
  }

  @override
  void didUpdateWidget(KlimaPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final pressed = _pressed && _enabled;
    final hasShadow = widget.shadow.isNotEmpty && !disabled;
    final shift = hasShadow ? widget.shadow.first.offset : Offset.zero;

    Widget content = widget.child;
    if (widget.loading) {
      content = Stack(
        alignment: Alignment.center,
        children: [
          Visibility.maintain(visible: false, child: content),
          SizedBox.square(
            dimension: KlimaPressable.loadingSize,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: widget.foreground,
            ),
          ),
        ],
      );
    }

    Widget visual = AnimatedContainer(
      duration: KlimaPressable.pressDuration,
      curve: Curves.easeOut,
      height: widget.height,
      width: widget.expand ? double.infinity : null,
      padding: widget.padding,
      transform: pressed && hasShadow
          ? Matrix4.translationValues(shift.dx, shift.dy, 0)
          : Matrix4.identity(),
      decoration: BoxDecoration(
        color: widget.color,
        border: widget.border,
        borderRadius: widget.borderRadius,
        boxShadow: [
          if (hasShadow)
            for (final s in widget.shadow)
              BoxShadow(
                color: s.color,
                offset: pressed ? Offset.zero : s.offset,
                blurRadius: s.blurRadius,
                spreadRadius: s.spreadRadius,
              ),
        ],
      ),
      // widthFactor 1 = selebar isi (pill, chip); null = selebar tombol.
      child: Align(widthFactor: widget.expand ? null : 1, child: content),
    );

    if (!hasShadow) {
      visual = AnimatedScale(
        scale: pressed ? KlimaPressable.pressedScale : 1,
        duration: KlimaPressable.pressDuration,
        curve: Curves.easeOut,
        child: visual,
      );
    }

    visual = Stack(
      clipBehavior: Clip.none,
      children: [
        visual,
        // Cincin fokus dua lapis (putih di dalam, forest di luar) supaya terlihat
        // di latar terang maupun gelap (mis. tombol lime di wadah forest).
        if (_focused)
          for (final (inset, color) in const [
            (-4.0, KlimaColors.forest),
            (-2.0, KlimaColors.surface),
          ])
            Positioned(
              left: inset,
              top: inset,
              right: inset,
              bottom: inset,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius:
                        widget.borderRadius +
                        BorderRadius.all(Radius.circular(-inset)),
                    border: Border.all(
                      color: color,
                      width: KlimaStroke.outline,
                    ),
                  ),
                ),
              ),
            ),
      ],
    );

    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: _enabled ? _activate : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        autofocus: widget.autofocus,
        focusNode: widget.focusNode,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: _enabled ? _activate : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: KlimaLayout.minTouchTarget,
              minHeight: KlimaLayout.minTouchTarget,
            ),
            child: Opacity(
              opacity: disabled ? KlimaPressable.disabledOpacity : 1,
              child: visual,
            ),
          ),
        ),
      ),
    );
  }
}

/// Isi standar tombol: [ikon] label [ikon], satu baris, warna seragam.
class KlimaButtonLabel extends StatelessWidget {
  const KlimaButtonLabel({
    super.key,
    required this.label,
    required this.style,
    required this.color,
    this.leading,
    this.trailing,
    this.iconSize = 20,
    this.gap = 8,
    this.flexible = false,
  });

  final String label;
  final TextStyle style;
  final Color color;
  final IconData? leading;
  final IconData? trailing;
  final double iconSize;
  final double gap;

  /// true bila lebar tombol terbatas (expand), supaya label panjang terpotong "…"
  /// alih-alih meluap. Harus false untuk tombol selebar isi.
  final bool flexible;

  @override
  Widget build(BuildContext context) {
    Widget text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: style.copyWith(color: color),
    );
    if (flexible) text = Flexible(child: text);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[
          Icon(leading, size: iconSize, color: color),
          SizedBox(width: gap),
        ],
        text,
        if (trailing != null) ...[
          SizedBox(width: gap),
          Icon(trailing, size: iconSize, color: color),
        ],
      ],
    );
  }
}
