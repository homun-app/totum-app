// Modalità della shell (Full, Cover, Flex) e il suo override di sviluppo.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dev_tools.dart';

enum MobileMode { full, cover, flex }

/// Modalità della shell per una finestra di [window] logici.
///
/// Quando la finestra è sul display esterno di un foldable la Cover è la vista
/// corretta anche se la finestra è quasi quadrata e supera la soglia compatta.
/// Un monitor collegato al telefono è un altro display, ma non è piccolo.
MobileMode resolveMobileMode({
  required Size window,
  required bool flexPosture,
  required bool externalDisplay,
}) {
  if (externalDisplay && window.shortestSide <= 560) return MobileMode.cover;
  if (flexPosture) return MobileMode.flex;
  if (isCoverWindow(window)) return MobileMode.cover;
  return MobileMode.full;
}

/// Se la finestra è piccola su entrambi i lati è l'area del display esterno:
/// la continuità del foldable può presentarla senza un display id proprio,
/// mentre una finestra interna è sempre alta.
bool isCoverWindow(Size window) =>
    window.width <= 560 && window.height <= 560;

/// Modalità forzata dagli strumenti di sviluppo; `null` segue postura e
/// dimensioni. Ha effetto soltanto nelle build di debug.
final manualModeProvider =
    NotifierProvider<ManualModeNotifier, MobileMode?>(ManualModeNotifier.new);

class ManualModeNotifier extends Notifier<MobileMode?> {
  @override
  MobileMode? build() => null;

  void set(MobileMode? mode) {
    if (!ref.read(devToolsProvider)) return;
    if (state != mode) state = mode;
  }
}
