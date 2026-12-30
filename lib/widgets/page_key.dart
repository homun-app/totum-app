import 'package:flutter/material.dart';

import '../theme/totum_theme.dart';
import 'stable_tap.dart';
import 'ui.dart' show totumMotionDuration;

/// Un tasto del disegno: pieno, alto quanto un dito, con una parola o
/// un'icona. Cresce con il testo e non risponde se si è appena spostato o ha
/// cambiato bersaglio.
class PageKey extends StatefulWidget {
  const PageKey({
    super.key,
    this.label,
    this.icon,
    this.semanticLabel,
    this.target = '',
    required this.onTap,
    this.onLongPress,
    this.longPressHint,
    this.accent = false,
    this.color,
    this.ink,
    this.border,
    this.minHeight = 48,
    this.inset = 14,
    this.width,
    this.radius = 14,
    this.iconSize = 24,
    this.weight = FontWeight.w600,
    this.oneLine = false,
    this.asksFirst = false,
    this.face,
  }) : assert(label != null || semanticLabel != null);

  final String? label;
  final IconData? icon;
  final String? semanticLabel;

  /// Su che cosa agisce, per [StableTap].
  final Object target;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Che cosa fa la pressione lunga, per il lettore di schermo.
  final String? longPressHint;

  /// Il tasto da premere: porta il colore scelto dalla persona.
  final bool accent;
  final Color? color;
  final Color? ink;
  final Color? border;
  final double minHeight;

  /// Quanto spazio c'è ai lati di una parola.
  final double inset;
  final double? width;
  final double radius;
  final double iconSize;
  final FontWeight weight;

  /// Una parola che non sta nel tasto rimpicciolisce, invece di spezzarsi.
  final bool oneLine;

  /// Apre soltanto una conferma, per [StableTap].
  final bool asksFirst;

  /// Quanto è grande il tondo che si vede, se è più piccolo di dove si tocca.
  final double? face;

  @override
  State<PageKey> createState() => _PageKeyState();
}

class _PageKeyState extends State<PageKey> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final label = widget.label;
    final icon = widget.icon;
    final ink =
        widget.ink ??
        (widget.accent ? colors.primaryForeground : colors.foreground);
    final text = Text(
      label ?? '',
      textAlign: TextAlign.center,
      style: TotumFonts.sans(
        fontSize: context.type.body,
        fontWeight: widget.weight,
        height: 1.2,
        color: ink,
      ),
    );
    final fill =
        widget.color ?? (widget.accent ? colors.primary : colors.secondary);
    final face = widget.face;
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.semanticLabel ?? label,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onLongPressHint: widget.longPressHint,
      excludeSemantics: true,
      child: StableTap(
        target: widget.target,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        asksFirst: widget.asksFirst,
        onPressedChanged: (down) => setState(() => _down = down),
        child: AnimatedOpacity(
          duration: totumMotionDuration(
            context,
            const Duration(milliseconds: 90),
          ),
          opacity: _down ? 0.7 : 1,
          child: Container(
            width: widget.width,
            constraints: BoxConstraints(minHeight: widget.minHeight),
            padding: EdgeInsets.symmetric(
              horizontal: label == null ? 0 : widget.inset,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: face == null ? fill : null,
              borderRadius: BorderRadius.circular(widget.radius),
              border: widget.border == null
                  ? null
                  : Border.all(color: widget.border!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null && face != null)
                  Container(
                    width: face,
                    height: face,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: widget.iconSize, color: ink),
                  )
                else if (icon != null)
                  Icon(icon, size: widget.iconSize, color: ink),
                if (icon != null && label != null) const SizedBox(width: 8),
                if (label != null)
                  Flexible(
                    child: widget.oneLine
                        ? FittedBox(fit: BoxFit.scaleDown, child: text)
                        : text,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
