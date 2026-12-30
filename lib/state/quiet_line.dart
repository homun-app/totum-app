import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dopo quanto, da quando nessuno guarda, il telefono chiede al computer di
/// disturbarlo soltanto per ciò che non può aspettare (AD-151).
const Duration quietAfter = Duration(seconds: 30);

/// Dopo quanto silenzio una linea silenziosa si considera morta: il computer
/// si fa sentire ogni 60 secondi.
const Duration quietSilenceLimit = Duration(seconds: 90);

/// Quanto si aspetta la risposta di chi c'è, prima di riaprire la linea.
const Duration lineAnswerWait = Duration(seconds: 3);

/// Quanto dura al più un tentativo di riaprire la linea a telefono
/// addormentato: Android non lascia alla sveglia molto più di così.
const Duration lineAttemptLimit = Duration(seconds: 9);

/// Fino a quando qualcuno guarda i lavori dal polso, in millisecondi
/// dall'epoca. Lo scrive `WatchLink`.
final wristUntilProvider = NotifierProvider<WristUntil, int>(WristUntil.new);

final class WristUntil extends Notifier<int> {
  @override
  int build() => 0;

  void note(int until) => state = until;
}

/// La sveglia che fa guardare la linea mentre il telefono dorme: i timer
/// dell'app dormono con lui (`LineAlarm.kt`).
final lineAlarmProvider = Provider<LineAlarm>((ref) {
  final alarm = LineAlarm();
  ref.onDispose(alarm.dispose);
  return alarm;
});

class LineAlarm {
  static const MethodChannel channel = MethodChannel(
    'app.totum.totum_flutter/line',
  );

  bool _on = false;

  /// Accende la sveglia, che chiama [check] e tiene sveglio il telefono finché
  /// non ha finito; oppure la spegne.
  void set({required bool on, Future<void> Function()? check}) {
    if (on == _on) return;
    _on = on;
    channel.setMethodCallHandler(
      on ? (call) async => call.method == 'check' ? await check?.call() : null : null,
    );
    unawaited(
      channel.invokeMethod<void>(on ? 'start' : 'stop').catchError((Object _) {
        // Dove la sveglia non c'è restano i timer dell'app.
      }),
    );
  }

  /// Non lascia addormentare il telefono per [time]: ciò che aspetta un timer
  /// dell'app aspetterebbe altrimenti il prossimo risveglio.
  void awake(Duration time) => unawaited(
    channel
        .invokeMethod<void>('awake', time.inMilliseconds)
        .catchError((Object _) {}),
  );

  void dispose() => set(on: false);
}
