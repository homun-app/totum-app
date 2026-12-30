// Il pallino di stato: uno solo per tutta l'app, e parla col colore. Respira
// chi lavora; chi aspetta la persona è giallo, chi forse l'aspetta è un anello
// giallo, un problema è arancione, chi ha finito non ha pallino. Nessuna parola accanto: la dice il lettore di schermo.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/connection_status.dart' show knowsNow;
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';

/// Che cosa dice un pallino.
enum DotState {
  /// L'unico che si muove.
  working,
  waiting,

  /// Forse aspetta la persona: vuoto, perché non è certo.
  maybe,
  trouble,

  /// Nulla da dire: il posto resta, vuoto.
  none,

  /// Non si sa: senza pallino sembrerebbe finito.
  unknown;

  Color? color(TotumColors colors) => switch (this) {
    working => colors.stWorking,
    waiting || maybe => colors.dotWaiting,
    trouble => colors.dotTrouble,
    unknown => colors.dotUnknown,
    none => null,
  };
}

/// Il pallino di una sessione. Con [live] falso ciò che si vede può essere
/// vecchio: chi sembrava al lavoro, o in attesa, può non esserlo più.
DotState dotOf(Session s, {required bool live}) => switch (s.shownStatus) {
  Status.approval || Status.input => live ? DotState.waiting : DotState.unknown,
  Status.error => DotState.trouble,
  _ when live && s.mayNeedYou => DotState.maybe,
  Status.working => live ? DotState.working : DotState.unknown,
  Status.offline => DotState.unknown,
  Status.completed || Status.paused => DotState.none,
};

/// Il respiro comune: tutti i pallini vanno insieme, e batte soltanto finché
/// qualcuno lo guarda e l'app è sullo schermo.
///
/// Batte venti volte al secondo e non a ogni fotogramma: per un pallino che
/// cambia di due punti in un secondo è già continuo, e il telefono lavora meno.
@visibleForTesting
class Breath extends ChangeNotifier {
  Breath._();

  static final Breath instance = Breath._();

  static const Duration period = Duration(milliseconds: 2200);
  static const Duration _beat = Duration(milliseconds: 50);
  static final int _beats = period.inMilliseconds ~/ _beat.inMilliseconds;

  Timer? _timer;
  AppLifecycleListener? _life;
  int _at = 0;

  bool get beating => _timer != null;

  /// Da 1 (pieno) a 0 (il punto più tenue) e ritorno, senza scatti.
  double get value => (1 + math.cos(2 * math.pi * _at / _beats)) / 2;

  void _start() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (_timer != null ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      return;
    }
    _timer = Timer.periodic(_beat, (_) {
      _at = (_at + 1) % _beats;
      notifyListeners();
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _life ??= AppLifecycleListener(onHide: _stop, onShow: _start);
    _start();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _stop();
    _life?.dispose();
    _life = null;
    _at = 0;
  }
}

/// Dice ai pallini qui sotto se una pagina intera li copre. Non è un
/// `TickerMode` perché quello fermerebbe anche gli aggiornamenti dell'elenco.
class Covered extends InheritedWidget {
  const Covered({super.key, required this.covered, required super.child});

  final bool covered;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Covered>()?.covered ?? false;

  @override
  bool updateShouldNotify(Covered oldWidget) => oldWidget.covered != covered;
}

class StatusDot extends StatefulWidget {
  const StatusDot(this.state, {super.key, this.size = 10, this.label});

  final DotState state;
  final double size;

  /// Lo stato a parole, per il lettore di schermo.
  final String? label;

  @override
  State<StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<StatusDot> {
  final ValueNotifier<double> _breath = ValueNotifier<double>(1);
  bool _listening = false;
  bool _allowed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _allowed =
        !Covered.of(context) &&
        TickerMode.of(context) &&
        !MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(covariant StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final listen = _allowed && widget.state == DotState.working;
    if (listen == _listening) return;
    _listening = listen;
    if (listen) {
      Breath.instance.addListener(_beat);
    } else {
      Breath.instance.removeListener(_beat);
      _breath.value = 1;
    }
  }

  /// Fuori dalla parte che si vede non si ridisegna nulla.
  void _beat() {
    if (_inSight) _breath.value = Breath.instance.value;
  }

  bool get _inSight {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport is! RenderBox) return true;
    final frame = viewport as RenderBox;
    return MatrixUtils.transformRect(
      box.getTransformTo(frame),
      Offset.zero & box.size,
    ).overlaps(Offset.zero & frame.size);
  }

  @override
  void dispose() {
    if (_listening) Breath.instance.removeListener(_beat);
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final color = widget.state.color(colors);
    return Semantics(
      label: widget.label,
      child: SizedBox.square(
        dimension: widget.size,
        child: color == null
            ? null
            : RepaintBoundary(
                child: CustomPaint(
                  painter: _DotPainter(
                    color: color,
                    edge: switch (widget.state) {
                      DotState.waiting ||
                      DotState.maybe => colors.dotWaitingEdge,
                      _ => null,
                    },
                    hollow: widget.state == DotState.maybe,
                    breath: _breath,
                  ),
                ),
              ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.color,
    required this.edge,
    required this.hollow,
    required this.breath,
  }) : super(repaint: breath);

  final Color color;

  /// Un bordo sottile, dove il colore da solo si perderebbe nel fondo.
  final Color? edge;

  /// Un anello invece di un cerchio pieno.
  final bool hollow;
  final ValueNotifier<double> breath;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final full = breath.value;
    if (hollow) {
      final width = size.width * 0.21;
      canvas.drawCircle(
        center,
        radius - width / 2,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
    } else {
      canvas.drawCircle(
        center,
        radius * (0.72 + 0.28 * full),
        Paint()..color = color.withValues(alpha: 0.45 + 0.55 * full),
      );
    }
    if (edge case final edge?) {
      final width = size.width * 0.11;
      canvas.drawCircle(
        center,
        radius - width / 2,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DotPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.edge != edge ||
      oldDelegate.hollow != hollow ||
      oldDelegate.breath != breath;
}

/// Il pallino di una sessione, al centro della prima riga di un testo e grande
/// quanto serve accanto a quel testo.
class SessionDot extends ConsumerWidget {
  const SessionDot({
    super.key,
    required this.session,
    required this.fontSize,
    required this.lineHeight,
  });

  final Session session;

  /// Quelli del testo accanto.
  final double fontSize;
  final double lineHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dot = dotOf(session, live: ref.watch(totumProvider.select(knowsNow)));
    final letter = MediaQuery.textScalerOf(context).scale(fontSize);
    return SizedBox(
      height: letter * lineHeight,
      child: Center(
        widthFactor: 1,
        child: StatusDot(
          dot,
          size: letter * 0.6,
          label: dot == DotState.maybe
              ? context.l10n.mayNeedYou
              : session.displayStatusLabel(context.l10n),
        ),
      ),
    );
  }
}
