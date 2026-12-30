// Le parole che il telefono mostra prima di Flutter, o fuori da Flutter.
//
// Su iOS le domande dei permessi sono nel bundle, non nell'interfaccia: il
// sistema le legge da `InfoPlist.strings` nella lingua dell'app, e con
// «Sistema» è quella del telefono. La fonte resta una sola, gli ARB in
// `lib/l10n`: questo strumento copia le cinque domande nelle nove cartelle
// `.lproj` di `ios/Runner`, da rigenerare con
//
//     dart run tool/l10n_platform.dart
//
// `Info.plist` tiene le domande in inglese, la lingua di sviluppo: valgono
// per un telefono che non parla nessuna delle nove. La prova
// `test/platform/l10n_platform_test.dart` confronta i file con le parole
// davvero generate da gen-l10n, e fallisce se gli ARB cambiano senza
// rigenerare.

import 'dart:convert';
import 'dart:io';

/// Le domande dei permessi di iOS: la chiave del bundle e, negli ARB, la
/// parola che la dice.
const Map<String, String> permissionKeys = <String, String>{
  'NSCameraUsageDescription': 'permissionCamera',
  'NSFaceIDUsageDescription': 'permissionFaceId',
  'NSLocalNetworkUsageDescription': 'permissionLocalNetwork',
  'NSMicrophoneUsageDescription': 'permissionMicrophone',
  'NSSpeechRecognitionUsageDescription': 'permissionSpeechRecognition',
};

/// Le nove lingue: il tag (quello di `locales_config.xml` su Android e delle
/// cartelle `.lproj` su iOS) e l'ARB che le parla. Ogni portoghese è quello
/// del Brasile e ogni cinese è quello semplificato: le basi `app_pt.arb` e
/// `app_zh.arb` sono copie e non diventano lingue di piattaforma.
const Map<String, String> arbsByTag = <String, String>{
  'en': 'app_en.arb',
  'it': 'app_it.arb',
  'es': 'app_es.arb',
  'fr': 'app_fr.arb',
  'de': 'app_de.arb',
  'pt-BR': 'app_pt_BR.arb',
  'ja': 'app_ja.arb',
  'zh-Hans': 'app_zh_Hans.arb',
  'ko': 'app_ko.arb',
};

void main(List<String> arguments) {
  // La radice del progetto, come per `tool/l10n_base.dart`.
  final root = arguments.isEmpty ? '.' : arguments.first;
  for (final entry in arbsByTag.entries) {
    final arb = _readArb(File('$root/lib/l10n/${entry.value}'));
    final lines = <String>[
      '/* Le domande dei permessi, nella lingua di questa cartella. Generate',
      '   dagli ARB con `dart run tool/l10n_platform.dart`: non modificare. */',
      '',
      for (final permission in permissionKeys.entries)
        '"${permission.key}" = "${_quote(_text(arb, permission.value))}";',
    ];
    final file = File(
      '$root/ios/Runner/${entry.key}.lproj/InfoPlist.strings',
    );
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('${lines.join('\n')}\n');
    stdout.writeln(
      'ios/Runner/${entry.key}.lproj/InfoPlist.strings ← ${entry.value}',
    );
  }
}

Map<String, Object?> _readArb(File file) {
  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw StateError('${file.path}: atteso un oggetto JSON');
  }
  return decoded;
}

/// La parola nell'ARB, che qui vale anche come testo: le domande dei permessi
/// non hanno parametri. Un apostrofo semplice è letterale anche per gen-l10n;
/// se un giorno una domanda avesse parametri o apostrofi citati (`''`), il
/// sorgente ICU andrebbe reso invece di essere copiato.
String _text(Map<String, Object?> arb, String key) {
  final value = arb[key];
  if (value is! String || value.trim().isEmpty) {
    throw StateError('manca la parola $key in ${arb['@@locale']}');
  }
  if (value.contains(RegExp(r"[{}]|''"))) {
    throw StateError(
      '$key in ${arb['@@locale']} contiene parametri o apostrofi citati: '
      'non si può copiare il sorgente ICU in InfoPlist.strings',
    );
  }
  return value;
}

/// Il testo come lo legge il parser dei `.strings`.
String _quote(String text) => text
    .replaceAll(r'\', r'\\')
    .replaceAll('"', r'\"')
    .replaceAll('\n', r'\n');
