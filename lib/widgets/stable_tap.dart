// Un tocco vale soltanto per ciò che si aveva davanti: se sotto il dito è
// appena cambiato qualcosa — una scheda si è spostata, la richiesta è
// un'altra — il tocco non fa nulla.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Per quanto un tocco non vale, dopo che il tasto si è mosso o ha cambiato
/// bersaglio.
const Duration tapSettle = Duration(milliseconds: 300);

/// Lo stesso, nell'elenco: lì un tocco può rispondere, e chi sta mirando
/// impiega di più a fermarsi.
const Duration listTapSettle = Duration(milliseconds: 600);

/// Finché un dito è sull'elenco, resta com'era quando si è posato: se si
/// spostasse, il tocco cadrebbe su un altro lavoro.
class TouchHold {
  final Set<int> _fingers = <int>{};

  bool get held => _fingers.isNotEmpty;

  void down(PointerDownEvent event) => _fingers.add(event.pointer);

  /// Vero se si è alzato l'ultimo dito: adesso l'elenco si può aggiornare.
  bool up(PointerEvent event) => _fingers.remove(event.pointer) && !held;
}

/// Il contenuto dentro cui si misura se un tasto si è spostato: scorrere non
/// conta, perché è la persona a farlo. Se è l'app a scorrere, [disturb].
class StableTapArea extends StatefulWidget {
  const StableTapArea({
    super.key,
    this.settle = tapSettle,
    required this.child,
  });

  /// Per quanto qui un tocco non vale, dopo uno spostamento.
  final Duration settle;
  final Widget child;

  @override
  State<StableTapArea> createState() => StableTapAreaState();
}

class StableTapAreaState extends State<StableTapArea> {
  final ValueNotifier<int> _disturbed = ValueNotifier<int>(0);

  /// Vero finché ciò che contiene compare insieme a lei.
  bool _appearing = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _appearing = false);
  }

  void disturb() => _disturbed.value += 1;

  @override
  void dispose() {
    _disturbed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AreaScope(
    state: this,
    child: _AreaBox(child: widget.child),
  );
}

class _AreaScope extends InheritedWidget {
  const _AreaScope({required this.state, required super.child});

  final StableTapAreaState state;

  @override
  bool updateShouldNotify(_AreaScope oldWidget) => state != oldWidget.state;
}

class _AreaBox extends SingleChildRenderObjectWidget {
  const _AreaBox({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderArea();
}

class _RenderArea extends RenderProxyBox {}

class StableTap extends StatefulWidget {
  const StableTap({
    super.key,
    required this.target,
    required this.onTap,
    this.onLongPress,
    this.onPressedChanged,
    this.asksFirst = false,
    this.inkKey,
    required this.child,
  });

  /// Su che cosa agisce: quando cambia, il tocco già partito non vale più.
  final Object target;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final ValueChanged<bool>? onPressedChanged;

  /// Vero se il tocco apre soltanto una conferma: allora vale anche dopo uno
  /// spostamento, perché da solo non fa nulla.
  final bool asksFirst;

  /// Se c'è, il tocco si vede: è la chiave dell'[InkWell].
  final Key? inkKey;
  final Widget child;

  @override
  State<StableTap> createState() => _StableTapState();
}

class _StableTapState extends State<StableTap> {
  Timer? _settling;

  /// Ciò che il tasto faceva quando il dito è sceso.
  VoidCallback? _captured;
  VoidCallback? _capturedLong;
  ValueNotifier<int>? _disturbed;
  Duration _wait = tapSettle;

  @override
  void initState() {
    super.initState();
    _settle();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final area = context
        .dependOnInheritedWidgetOfExactType<_AreaScope>()
        ?.state;
    final wait = area?.widget.settle ?? tapSettle;
    if (wait != _wait) {
      _wait = wait;
      if (_settling != null) _forget();
    }
    final disturbed = area?._disturbed;
    if (disturbed == _disturbed) return;
    // Un elenco appena comparso non si è spostato: una sua scheda si apre
    // subito. I tasti, che rispondono, aspettano comunque.
    if (_disturbed == null && widget.inkKey != null && area!._appearing) {
      _settling?.cancel();
      _settling = null;
    }
    _disturbed?.removeListener(_settle);
    _disturbed = disturbed?..addListener(_settle);
  }

  @override
  void didUpdateWidget(covariant StableTap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) _forget();
  }

  @override
  void dispose() {
    _settling?.cancel();
    _disturbed?.removeListener(_settle);
    super.dispose();
  }

  /// Il tasto si è mosso, o è appena comparso.
  void _settle() {
    if (!widget.asksFirst) _forget();
  }

  void _forget() {
    _captured = null;
    _capturedLong = null;
    _settling?.cancel();
    _settling = Timer(_wait, () => _settling = null);
  }

  void _down(TapDownDetails _) {
    _captured = _settling == null ? widget.onTap : null;
    _capturedLong = _settling == null ? widget.onLongPress : null;
    widget.onPressedChanged?.call(true);
  }

  void _tap() {
    final run = _captured;
    _captured = null;
    run?.call();
  }

  @override
  Widget build(BuildContext context) => widget.inkKey != null
      ? _PlaceProbe(
          onMoved: _settle,
          child: InkWell(
            key: widget.inkKey,
            onTapDown: _down,
            onTap: _tap,
            child: widget.child,
          ),
        )
      : GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _down,
          onTapUp: (_) => widget.onPressedChanged?.call(false),
          onTapCancel: () => widget.onPressedChanged?.call(false),
          onTap: _tap,
          onLongPress: widget.onLongPress == null
              ? null
              : () {
                  final run = _capturedLong;
                  _capturedLong = null;
                  run?.call();
                },
          child: _PlaceProbe(onMoved: _settle, child: widget.child),
        );
}

/// Dice quando il figlio si disegna in un altro punto dell'area.
class _PlaceProbe extends SingleChildRenderObjectWidget {
  const _PlaceProbe({required this.onMoved, super.child});

  final VoidCallback onMoved;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlaceProbe(onMoved);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPlaceProbe renderObject,
  ) => renderObject.onMoved = onMoved;
}

class _RenderPlaceProbe extends RenderProxyBox {
  _RenderPlaceProbe(this.onMoved);

  VoidCallback onMoved;
  Offset? _place;

  RenderObject? get _area {
    var node = parent;
    while (node != null && node is! _RenderArea) {
      node = node.parent;
    }
    return node;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final place = localToGlobal(Offset.zero, ancestor: _area);
    final before = _place;
    _place = place;
    if (before != null && (place - before).distance > 1) onMoved();
    super.paint(context, offset);
  }
}
