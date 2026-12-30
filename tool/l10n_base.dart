// Le lingue regionali hanno bisogno di una base: `flutter gen-l10n` esce con
// errore se esiste `app_pt_BR.arb` senza `app_pt.arb`, e `app_zh_Hans.arb`
// senza `app_zh.arb`. Senza la base, lo strumento genererebbe la classe
// «base» con tutte le stringhe inglesi.
//
// La base qui è una copia della variante, con il solo `@@locale` cambiato:
// per l'app ogni portoghese è quello del Brasile e ogni cinese è quello
// semplificato, dunque anche chi chiedesse `pt` o `zh` lisci riceve la
// stessa lingua. La variante resta la fonte: la base si rigenera con
//
//     dart run tool/l10n_base.dart
//
// e la prova `test/l10n/arb_parity_test.dart` fallisce se le due divergono.

import 'dart:convert';
import 'dart:io';

/// La base di ogni lingua regionale, e la variante da cui la si copia.
const Map<String, String> _bases = <String, String>{
  'app_pt.arb': 'app_pt_BR.arb',
  'app_zh.arb': 'app_zh_Hans.arb',
};

void main(List<String> arguments) {
  final directory = arguments.isEmpty
      ? Directory('lib/l10n')
      : Directory(arguments.first);
  for (final entry in _bases.entries) {
    final variant = _read(File('${directory.path}/${entry.value}'));
    final base = <String, Object?>{
      '@@locale': _baseLocale(entry.key),
      ...variant..remove('@@locale'),
    };
    final target = File('${directory.path}/${entry.key}');
    target.writeAsStringSync('${_encode(base)}\n');
    stdout.writeln('${entry.key} ← ${entry.value}');
  }
}

Map<String, Object?> _read(File file) {
  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw StateError('${file.path}: atteso un oggetto JSON');
  }
  return decoded;
}

/// Il tag della base dal nome del file: `app_pt.arb` diventa `pt`.
String _baseLocale(String fileName) =>
    fileName.replaceFirst(RegExp(r'^app_'), '').replaceFirst(RegExp(r'\.arb$'), '');

/// Lo stesso formato degli altri ARB: due spazi di rientro e UTF-8.
String _encode(Map<String, Object?> value) =>
    const JsonEncoder.withIndent('  ').convert(value);
