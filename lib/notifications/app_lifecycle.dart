// L'app è in primo piano? Il ciclo di vita del telefono come stato dell'app.
//
// Le notifiche lo leggono per sapere se la persona sta guardando: una richiesta
// arrivata mentre l'app è in primo piano l'ha vista e non si notifica. Il
// resto del processo di una sessione (il foglio voce, la conferma a pressione
// prolungata) guarda il telefono da sé, come prima.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lo stato del ciclo di vita dell'app. Prima del primo evento dal telefono
/// vale come in primo piano: l'app si sta aprendo sotto gli occhi della
/// persona, e un avvio non deve produrre notifiche.
final appLifecycleProvider =
    NotifierProvider<AppLifecycleNotifier, AppLifecycleState>(
  AppLifecycleNotifier.new,
);

final class AppLifecycleNotifier extends Notifier<AppLifecycleState>
    with WidgetsBindingObserver {
  @override
  AppLifecycleState build() {
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return binding.lifecycleState ?? AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != this.state) this.state = state;
  }
}

/// L'app è in primo piano e la persona la sta guardando. `inactive` non basta:
/// è il primo istante in cui la persona lascia l'app (il telefono lo manda
/// prima di `paused`), e una richiesta arrivata in quell'istante va avvisata.
bool isForeground(AppLifecycleState state) =>
    state == AppLifecycleState.resumed;
