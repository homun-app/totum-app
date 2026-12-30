// Il nome con cui questo telefono si presenta all'hub al pairing.
//
// È quello che il sistema dà al dispositivo: su Android il nome scelto dalla
// persona nelle impostazioni (`Settings.Global.DEVICE_NAME`), altrimenti
// marchio e modello (`Build.MANUFACTURER` e `Build.MODEL`); su iOS
// `UIDevice.current.name`, che è il nome scelto dalla persona solo se l'app ha
// il diritto corrispondente e altrimenti è il modello («iPhone»). Arriva da un
// canale nativo minimo come quello dei servizi vocali
// (`app.totum.totum_flutter/device`: `ios/Runner/AppDelegate.swift` e
// `android/.../MainActivity.kt`), senza dipendenze nuove.
//
// Il contratto del pairing chiede un nome di testo stampabile, di al più 64
// caratteri e senza caratteri di controllo, e lo verifica anche l'hub
// (`ControllerDescription::from_document` in totum-daemon). Prima di partire il
// nome passa da [controllerDisplayName], che lo ripulisce; se non resta nulla
// vale «Telefono Totum». Nulla si conserva (TB-15): il nome si legge quando
// serve e non entra nella custodia. Il nome resta quello fissato al pairing
// finché l'amministrazione locale non lo cambia: un telefono associato con una
// versione precedente dell'app, che si annunciava «Totum Controller», continua
// a chiamarsi così sul computer.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/validation.dart';

/// Canale nativo del nome del dispositivo.
const MethodChannel deviceNameChannel = MethodChannel(
  'app.totum.totum_flutter/device',
);

/// Il nome quando il telefono non ne dà uno utilizzabile.
const String fallbackControllerName = 'Telefono Totum';

/// I formati di Unicode: spazi di larghezza zero, segni direzionali e override
/// bidirezionali. Si tolgono e non si sostituiscono: stanno dentro una parola.
final RegExp _notVisible = RegExp(r'\p{Cf}', unicode: true);

/// Ciò che resta di ciò che non è testo: i controlli, l'uso privato e i punti
/// non assegnati — le altre categorie «altre» di Unicode. Diventano uno spazio.
final RegExp _notText = RegExp(r'\p{C}', unicode: true);

/// Il nome da annunciare all'hub: [raw] ripulito, oppure «Telefono Totum».
///
/// Toglie i formati invisibili, riduce i controlli (a capo, tabulazioni) e gli
/// spazi a uno solo, toglie quelli ai bordi e taglia a 64 caratteri, sul
/// confine di un carattere e non in mezzo a un'emoji. Il risultato soddisfa
/// sempre [isValidDisplayName], che è la regola del contratto.
String controllerDisplayName(String? raw) {
  final cleaned = (raw ?? '')
      .replaceAll(_notVisible, '')
      .replaceAll(_notText, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (cleaned.isEmpty) return fallbackControllerName;
  final runes = cleaned.runes;
  if (runes.length <= maxDisplayNameChars) return cleaned;
  return String.fromCharCodes(runes.take(maxDisplayNameChars)).trimRight();
}

/// Come l'app chiede al telefono come si chiama.
abstract interface class DeviceNameSource {
  /// Il nome del dispositivo com'è sul telefono, oppure `null` se non ne ha
  /// uno. Lancia se il telefono non risponde: chi chiama decide cosa farne.
  Future<String?> deviceName();
}

/// Il nome del telefono sul canale nativo.
final class MethodChannelDeviceName implements DeviceNameSource {
  const MethodChannelDeviceName({this.channel = deviceNameChannel});

  final MethodChannel channel;

  @override
  Future<String?> deviceName() async {
    final name = await channel.invokeMethod<String>('deviceName');
    return name == null || name.isEmpty ? null : name;
  }
}

/// Da dove viene il nome; in produzione il canale nativo, in prova un finto.
final deviceNameSourceProvider = Provider<DeviceNameSource>(
  (ref) => const MethodChannelDeviceName(),
);

/// Il nome del telefono, già ripulito con [controllerDisplayName]; `null` se il
/// telefono non risponde o non ne ha uno. Lo legge la schermata di pairing
/// (`PairingScreen`) per annunciare il telefono alla cerimonia.
final deviceNameProvider = FutureProvider<String?>((ref) async {
  try {
    final raw = await ref.watch(deviceNameSourceProvider).deviceName();
    if (raw == null) return null;
    return controllerDisplayName(raw);
  } on Object {
    // Il telefono non ha risposto (in prova il canale non c'è): non si sa.
    return null;
  }
});
