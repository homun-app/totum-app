// La pagina sulla privacy: gli store chiedono che si apra anche da dentro l'app.

import 'package:flutter/services.dart';

import '../pairing/controller_name.dart' show deviceNameChannel;

/// Senza `https://`, com'è scritta nelle impostazioni.
const String privacyPage = 'homun.app/totum/privacy';

/// La apre nel browser del telefono. L'indirizzo resta scritto nella riga: se
/// non c'è un browser, si legge da lì.
Future<void> openPrivacyPage() async {
  try {
    await deviceNameChannel.invokeMethod<bool>(
      'openPage',
      // Con la barra finale il sito risponde subito, senza un rimando.
      'https://$privacyPage/',
    );
  } on MissingPluginException {
    return;
  } on PlatformException {
    return;
  }
}
