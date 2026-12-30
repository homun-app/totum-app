import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Canale con cui il telefono dice che la sua rete è cambiata (AD-101).
const MethodChannel networkChannel = MethodChannel(
  'app.totum.totum_flutter/network',
);

/// La rete del telefono, ogni volta che cambia: un segno che vale soltanto per
/// il confronto con il precedente, vuoto quando non ce n'è una. Il primo è
/// quello di adesso.
///
/// Dove il telefono non lo sa dire non arriva nulla, e restano i tentativi a
/// intervalli.
final networkChangesProvider = Provider<Stream<String>>((ref) {
  final changes = StreamController<String>();
  Future<void> watch() async {
    try {
      networkChannel.setMethodCallHandler((call) async {
        final network = call.arguments;
        if (call.method == 'changed' &&
            network is String &&
            !changes.isClosed) {
          changes.add(network);
        }
      });
      await networkChannel.invokeMethod<void>('watch');
    } on Object {
      // Senza il canale nativo si riprova come prima.
    }
  }

  changes.onListen = watch;
  ref.onDispose(() {
    unawaited(changes.close());
    try {
      networkChannel.setMethodCallHandler(null);
    } on Object {
      // Mai aperto.
    }
  });
  return changes.stream;
});
