import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../protocol/protocol_models.dart';
import 'channel_binding.dart';

/// Dove il sistema sospende l'app chiusa, è il computer a far suonare il
/// telefono, attraverso Apple (AD-155).

/// L'indirizzo che il telefono dà a quest'app per gli avvisi.
typedef AlertAddress = ({String token, AlertEnvironment environment});

/// Chiede l'indirizzo al telefono. Nullo dove non serve: su Android il
/// collegamento resta vivo da sé.
final alertAddressProvider = Provider<Future<AlertAddress?> Function()?>(
  (ref) => defaultTargetPlatform == TargetPlatform.iOS ? readAlertAddress : null,
);

const MethodChannel _device = MethodChannel('app.totum.totum_flutter/device');

/// Nullo se il telefono non lo sa dire adesso, per esempio senza rete. Non si
/// conserva: può cambiare, e il telefono lo ridà subito.
Future<AlertAddress?> readAlertAddress() async {
  try {
    final answer = await _device
        .invokeMapMethod<String, Object?>('alertAddress')
        .timeout(const Duration(seconds: 30));
    final token = answer?['token'];
    if (token is! String) return null;
    return (
      token: token,
      environment: answer?['development'] == true
          ? AlertEnvironment.development
          : AlertEnvironment.production,
    );
  } on Object {
    return null;
  }
}

/// Dove e per che cosa suonare. Nullo finché non si sa; un [AlertWish] senza
/// telefono vuol dire che la persona non vuole avvisi.
final alertWishProvider = NotifierProvider<AlertWishNotifier, AlertWish?>(
  AlertWishNotifier.new,
);

@immutable
final class AlertWish {
  const AlertWish(this.phone);

  final AlertPhone? phone;

  @override
  bool operator ==(Object other) => other is AlertWish && other.phone == phone;

  @override
  int get hashCode => phone.hashCode;
}

/// Lo scrivono le notifiche, che conoscono permesso e impostazioni; lo legge lo
/// store, che parla col computer.
final class AlertWishNotifier extends Notifier<AlertWish?> {
  @override
  AlertWish? build() => null;

  void note(AlertWish wish) => state = wish;
}

/// Vero se il computer associato ha detto che sa far suonare il telefono.
final computerRingsProvider = NotifierProvider<ComputerRings, bool>(
  ComputerRings.new,
);

final class ComputerRings extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(custodyProvider);
    return false;
  }

  void note() => state = true;
}
