import 'package:flutter/material.dart';
import '../theme/totum_theme.dart';

enum TotumKeyVariant { lime, solid, ghost, outline, danger }

enum TotumKeySize { sm, md, lg, icon, iconSm }

Duration totumMotionDuration(BuildContext context, Duration duration) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

/// Physical-feeling key: compresses on press (scale 0.94, translateY +1).
class TotumKey extends StatefulWidget {
  const TotumKey({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = TotumKeyVariant.ghost,
    this.size = TotumKeySize.md,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.padding,
    this.minWidth,
    this.minHeight,
    this.width,
    this.height,
    this.semanticLabel,
    this.tooltip,
    this.pressed,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final TotumKeyVariant variant;
  final TotumKeySize size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? minWidth;
  final double? minHeight;
  final double? width;
  final double? height;
  final String? semanticLabel;
  final String? tooltip;
  final bool? pressed;

  @override
  State<TotumKey> createState() => _TotumKeyState();
}

class _TotumKeyState extends State<TotumKey> {
  bool _down = false;
  bool _hovered = false;

  /// Il contenuto del tasto. Un testo non va mai a capo dentro un tasto, che
  /// ha un'altezza fissa: uscirebbe dal tasto. Se non ci sta — sulla Cover a
  /// testo ingrandito, «Ablehnen» accanto a «Erlauben» — si stringe del poco
  /// che serve, restando su una riga. Quando ci sta, nulla cambia.
  ///
  /// Vale per un testo e per una riga senza parti flessibili (un'icona e una
  /// parola). Una riga con `Flexible` o `Expanded` si occupa da sé di stare
  /// nel tasto (con i puntini di sospensione, di solito) e ha bisogno dei
  /// vincoli veri: la si lascia com'è.
  Widget get _fittedContent {
    final child = widget.child;
    final shrinks = child is Text ||
        (child is Row && !child.children.any((part) => part is Flexible));
    return shrinks ? FittedBox(fit: BoxFit.scaleDown, child: child) : child;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final enabled = widget.onPressed != null;

    Color bg;
    Color fg;
    BorderSide? border;

    switch (widget.variant) {
      case TotumKeyVariant.lime:
        bg = colors.primary;
        fg = colors.primaryForeground;
      case TotumKeyVariant.solid:
        bg = colors.foreground;
        fg = colors.background;
      case TotumKeyVariant.ghost:
        bg = _hovered ? colors.accent : colors.secondary;
        fg = colors.secondaryForeground;
      case TotumKeyVariant.outline:
        bg = _hovered ? colors.secondary : Colors.transparent;
        fg = colors.foreground;
        border = BorderSide(color: colors.border);
      case TotumKeyVariant.danger:
        bg = colors.destructive.withValues(alpha: _hovered ? 0.25 : 0.15);
        fg = colors.destructive;
    }

    bg = widget.backgroundColor ?? bg;
    fg = widget.foregroundColor ?? fg;

    double defaultHeight;
    double? defaultWidth;
    double defaultRadius;
    EdgeInsetsGeometry defaultPadding;
    double fontSize;

    switch (widget.size) {
      case TotumKeySize.sm:
        defaultHeight = 32;
        defaultRadius = 10;
        defaultPadding = const EdgeInsets.symmetric(horizontal: 12);
        fontSize = 13;
      case TotumKeySize.md:
        defaultHeight = 40;
        defaultRadius = 12;
        defaultPadding = const EdgeInsets.symmetric(horizontal: 16);
        fontSize = 14;
      case TotumKeySize.lg:
        defaultHeight = 48;
        defaultRadius = 16;
        defaultPadding = const EdgeInsets.symmetric(horizontal: 20);
        fontSize = 15;
      case TotumKeySize.icon:
        defaultHeight = 40;
        defaultWidth = 40;
        defaultRadius = 999;
        defaultPadding = EdgeInsets.zero;
        fontSize = 14;
      case TotumKeySize.iconSm:
        defaultHeight = 32;
        defaultWidth = 32;
        defaultRadius = 999;
        defaultPadding = EdgeInsets.zero;
        fontSize = 13;
    }

    final effectiveHeight = widget.height ?? defaultHeight;
    final effectiveWidth = widget.width ?? defaultWidth;
    final radius = widget.borderRadius ?? BorderRadius.circular(defaultRadius);

    Widget button = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.94 : 1.0,
          duration: totumMotionDuration(
            context,
            const Duration(milliseconds: 90),
          ),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: totumMotionDuration(
              context,
              const Duration(milliseconds: 120),
            ),
            width: effectiveWidth,
            height: effectiveHeight,
            constraints: BoxConstraints(
              minWidth: widget.minWidth ?? 0,
              minHeight: widget.minHeight ?? 0,
            ),
            padding: widget.padding ?? defaultPadding,
            transform: Matrix4.translationValues(0, _down ? 1 : 0, 0),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: radius,
              border: border != null ? Border.fromBorderSide(border) : null,
            ),
            child: DefaultTextStyle(
              style: context.withTextLanguage(
                TotumFonts.sans(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: fg,
                ),
              ),
              child: IconTheme(
                data: IconThemeData(color: fg, size: 16),
                child: Center(
                  widthFactor: effectiveWidth == null ? 1.0 : null,
                  child: _fittedContent,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (!enabled) {
      button = Opacity(opacity: 0.4, child: button);
    }
    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }
    if (widget.semanticLabel != null) {
      button = Semantics(
        button: true,
        enabled: enabled,
        excludeSemantics: true,
        label: widget.semanticLabel,
        toggled: widget.pressed,
        onTap: enabled ? widget.onPressed : null,
        child: button,
      );
    } else {
      // Un tasto con un testo dentro resta un pulsante per il lettore di
      // schermo, e dice anche quando è spento.
      button = Semantics(button: true, enabled: enabled, child: button);
    }
    return button;
  }
}

class TotumChip extends StatefulWidget {
  const TotumChip({
    super.key,
    required this.child,
    this.active = false,
    this.onPressed,
  });

  final Widget child;
  final bool active;
  final VoidCallback? onPressed;

  @override
  State<TotumChip> createState() => _TotumChipState();
}

/// Interruttore dell'app: una pillola con il pomello che scorre, lime quando
/// è acceso. È un tasto per il lettore di schermo e dice se è acceso.
class TotumSwitch extends StatelessWidget {
  const TotumSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    const motion = Duration(milliseconds: 160);
    final duration = totumMotionDuration(context, motion);
    return Semantics(
      button: true,
      enabled: true,
      toggled: value,
      label: semanticLabel,
      onTap: () => onChanged(!value),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        // L'area del tocco è alta come quella degli altri tasti.
        child: SizedBox(
          width: 48,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              width: 46,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? colors.primary : colors.secondary,
                borderRadius: BorderRadius.circular(999),
                border: value ? null : Border.all(color: colors.border),
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: duration,
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value
                        ? colors.primaryForeground
                        : colors.mutedForeground,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TotumChipState extends State<TotumChip> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final bg = widget.active ? colors.foreground : Colors.transparent;
    final fg = widget.active ? colors.background : colors.foreground;
    final borderColor = widget.active ? colors.foreground : colors.border;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.95 : 1.0,
          duration: totumMotionDuration(
            context,
            const Duration(milliseconds: 90),
          ),
          child: AnimatedContainer(
            duration: totumMotionDuration(
              context,
              const Duration(milliseconds: 140),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: borderColor),
            ),
            child: DefaultTextStyle(
              style: context.withTextLanguage(
                TotumFonts.sans(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: fg,
                ),
              ),
              child: IconTheme(
                data: IconThemeData(color: fg, size: 14),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ciò che scorre svanisce prima della barra in basso, invece di finire
/// tagliato.
class FadedEnd extends StatelessWidget {
  const FadedEnd({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final under = context.totum.background;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Align(
          alignment: Alignment.bottomCenter,
          child: IgnorePointer(
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [under.withValues(alpha: 0), under],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
