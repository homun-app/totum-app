// I due servizi del telefono che il plugin non dà: sapere prima di ascoltare
// se il riconoscimento vocale c'è e se lavora sul dispositivo, e aprire le
// impostazioni dell'app quando manca un permesso.
//
// Passano da un canale nativo dell'app (`app.totum.totum_flutter/voice`):
// `ios/Runner/AppDelegate.swift` e `android/.../MainActivity.kt`. In prova si
// sostituisce [voicePlatformProvider] con un finto.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Canale nativo dei servizi vocali dell'app.
const MethodChannel voicePlatformChannel = MethodChannel(
  'app.totum.totum_flutter/voice',
);

/// Che cosa sa fare il telefono prima che l'app chieda alcunché.
@immutable
class SpeechServiceSupport {
  const SpeechServiceSupport({required this.available, required this.onDevice});

  /// Vero se sul telefono c'è un servizio di riconoscimento vocale.
  final bool available;

  /// Vero se quel servizio riconosce la voce sul posto, senza rete.
  final bool onDevice;
}

/// I servizi del telefono attorno al motore di dettatura.
abstract interface class VoicePlatform {
  /// Dice se il telefono può riconoscere la voce e se, per [localeId] (`null`
  /// per la lingua predefinita), lo fa sul dispositivo. Non chiede permessi.
  ///
  /// Lancia se il telefono non risponde: chi chiama decide cosa farne.
  Future<SpeechServiceSupport> speechSupport({String? localeId});

  /// Apre la pagina dell'app nelle impostazioni del telefono. Vero se le ha
  /// aperte.
  Future<bool> openAppSettings();
}

/// Servizi del telefono; in produzione il canale nativo, in prova un finto.
final voicePlatformProvider = Provider<VoicePlatform>(
  (ref) => const MethodChannelVoicePlatform(),
);

/// I servizi veri, sul canale nativo dell'app.
final class MethodChannelVoicePlatform implements VoicePlatform {
  const MethodChannelVoicePlatform({this.channel = voicePlatformChannel});

  final MethodChannel channel;

  @override
  Future<SpeechServiceSupport> speechSupport({String? localeId}) async {
    final answer = await channel.invokeMethod<Map<Object?, Object?>>(
      'speechSupport',
      <String, Object?>{'localeId': localeId},
    );
    if (answer == null) {
      throw StateError('il telefono non ha risposto su speechSupport');
    }
    return SpeechServiceSupport(
      available: answer['available'] == true,
      onDevice: answer['onDevice'] == true,
    );
  }

  @override
  Future<bool> openAppSettings() async =>
      await channel.invokeMethod<bool>('openAppSettings') ?? false;
}
