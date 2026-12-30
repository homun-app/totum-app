// Le lingue dell'app stanno tutte insieme: un file ARB per lingua, con le
// stesse chiavi del modello inglese, gli stessi parametri negli stessi
// messaggi e nessun valore vuoto. La prova legge i file come fa
// `flutter gen-l10n`, così una traduzione incompleta non passa inosservata.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Il modello: da lui si contano le chiavi e si leggono le descrizioni.
const String _template = 'app_en.arb';

/// Le lingue regionali e la loro base, che è una copia della variante con il
/// solo `@@locale` cambiato (`tool/l10n_base.dart`).
const Map<String, String> _bases = <String, String>{
  'app_pt.arb': 'app_pt_BR.arb',
  'app_zh.arb': 'app_zh_Hans.arb',
};

/// Le nove lingue dell'app: il suffisso di ogni file.
const List<String> _languages = <String>[
  'en',
  'it',
  'es',
  'fr',
  'de',
  'pt_BR',
  'ja',
  'zh_Hans',
  'ko',
];

/// Ciò che resta uguale all'inglese in ogni lingua per natura: nomi propri,
/// slogan e il nome di ogni lingua scritto in se stesso.
const Set<String> _sameInEveryLanguage = <String>{
  'appName',
  'appTitle',
  'languageNameEn',
  'languageNameIt',
  'languageNameEs',
  'languageNameFr',
  'languageNameDe',
  'languageNamePtBr',
  'languageNameJa',
  'languageNameZhHans',
  'languageNameKo',
};

/// I nomi dei parametri di un messaggio ICU, con l'analisi delle parentesi:
/// `{name}`, `{name, plural, one {…} other {…}}` e `{name, select, …}`,
/// anche annidati. Lancia [FormatException] se il messaggio è mal formato.
Set<String> icuPlaceholders(String message) => _IcuScanner(message).scan();

final class _IcuScanner {
  _IcuScanner(this.message);

  final String message;
  final Set<String> names = <String>{};
  var position = 0;

  bool get _eof => position >= message.length;

  Never _invalid(String why) =>
      throw FormatException('$why (posizione $position): $message');

  Set<String> scan() {
    _text(inBrace: false);
    return names;
  }

  void _text({required bool inBrace}) {
    while (!_eof) {
      final char = message[position];
      if (char == "'") {
        // Un apostrofo davanti a una parentesi graffa, a «#», a «|» o a un
        // altro apostrofo lo rende letterale.
        if (position + 1 < message.length &&
            '{}#|\''.contains(message[position + 1])) {
          position += 2;
          continue;
        }
        position += 1;
        continue;
      }
      if (char == '{') {
        position += 1;
        _argument();
        continue;
      }
      if (char == '}') {
        if (inBrace) {
          position += 1;
          return;
        }
        _invalid('}] inatteso');
      }
      position += 1;
    }
    if (inBrace) _invalid('}] mancante');
  }

  void _argument() {
    final start = position;
    while (!_eof && !',}'.contains(message[position])) {
      position += 1;
    }
    if (_eof) _invalid('}] mancante');
    final name = message.substring(start, position).trim();
    if (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(name)) {
      _invalid('nome di parametro non valido «$name»');
    }
    names.add(name);
    if (message[position] == '}') {
      position += 1;
      return;
    }
    // `{name, plural, …}` o `{name, select, …}`: il tipo fino alla virgola.
    final kindEnd = message.indexOf(',', position + 1);
    if (kindEnd < 0) _invalid('virgola dopo il tipo mancante');
    position = kindEnd + 1;
    _style();
  }

  void _style() {
    while (true) {
      while (!_eof && message[position].trim().isEmpty) {
        position += 1;
      }
      if (_eof) _invalid('}] mancante');
      if (message[position] == '}') {
        position += 1;
        return;
      }
      // La parola chiave del ramo («one», «other», «=0»…), poi il ramo.
      final open = message.indexOf('{', position);
      if (open < 0) _invalid('{ del ramo mancante');
      position = open + 1;
      _text(inBrace: true);
    }
  }
}

/// Il testo di un messaggio senza parametri né sintassi ICU: serve a capire
/// se una stringa è fatta solo di parametri e segni.
String _plainText(String message) => message
    .replaceAll(RegExp(r'\{[^{}]*\}'), '')
    .replaceAll(RegExp(r"'"), '');

Map<String, Object?> _read(String file) {
  final decoded = jsonDecode(File('lib/l10n/$file').readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw StateError('$file: atteso un oggetto JSON');
  }
  return decoded;
}

Iterable<String> _messages(Map<String, Object?> arb) => arb.keys
    .where((key) => !key.startsWith('@'))
    .where((key) => key != '@@locale');

void main() {
  late Map<String, Object?> template;
  late List<String> templateKeys;

  setUpAll(() {
    template = _read(_template);
    templateKeys = _messages(template).toList();
  });

  test('il modello ha una descrizione per ogni stringa', () {
    expect(templateKeys, isNotEmpty);
    for (final key in templateKeys) {
      final meta = template['@$key'];
      expect(
        meta,
        isA<Map<String, Object?>>(),
        reason: 'manca «@$key» nel modello',
      );
      final description = (meta as Map<String, Object?>)['description'];
      expect(
        description,
        isA<String>().having((s) => s.trim(), 'non vuota', isNotEmpty),
        reason: 'la descrizione di «$key» è vuota',
      );
    }
    // Ogni descrizione descrive una stringa che c'è.
    for (final key in template.keys.where(
      (k) => k.startsWith('@') && !k.startsWith('@@'),
    )) {
      expect(templateKeys, contains(key.substring(1)), reason: key);
    }
  });

  test('ci sono nove lingue, una per file, e nessuna in più', () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((name) => name.endsWith('.arb'))
        .toList()
      ..sort();
    expect(files, <String>[
      ..._bases.keys,
      for (final language in _languages) 'app_$language.arb',
    ]..sort());
    // Ogni lingua dichiara il suo tag, uguale al nome del file.
    for (final language in _languages) {
      expect(
        _read('app_$language.arb')['@@locale'],
        language,
        reason: 'app_$language.arb',
      );
    }
  });

  for (final language in _languages.where((l) => l != 'en')) {
    final file = 'app_$language.arb';
    group(file, () {
      late Map<String, Object?> arb;

      setUpAll(() => arb = _read(file));

      test('ha le stesse chiavi del modello', () {
        final keys = _messages(arb).toList();
        expect(
          keys.toSet().difference(templateKeys.toSet()),
          isEmpty,
          reason: 'chiavi che il modello non ha',
        );
        expect(
          templateKeys.toSet().difference(keys.toSet()),
          isEmpty,
          reason: 'chiavi del modello che mancano',
        );
        // Le chiavi seguono l'ordine del modello: così i file si leggono
        // uno accanto all'altro.
        final templateOrder = templateKeys.indexOf;
        final sorted = keys.toList()
          ..sort((a, b) => templateOrder(a).compareTo(templateOrder(b)));
        expect(keys, sorted, reason: 'le chiavi non sono nell’ordine del modello');
      });

      test('nessun valore è vuoto e ogni valore è una stringa', () {
        for (final key in templateKeys) {
          final value = arb[key];
          expect(value, isA<String>(), reason: key);
          expect(
            (value as String).trim(),
            isNotEmpty,
            reason: '«$key» è vuota in $file',
          );
        }
      });

      test('ogni messaggio ha gli stessi parametri del modello ed è ICU valido', () {
        for (final key in templateKeys) {
          final expected = icuPlaceholders(template[key]! as String);
          final actual = icuPlaceholders(arb[key]! as String);
          expect(actual, expected, reason: 'parametri di «$key»');
          // Un apostrofo subito prima di una parentesi graffa aprirebbe una
          // citazione letterale e nasconderebbe il parametro.
          expect(
            arb[key],
            isNot(contains("'{")),
            reason: 'apostrofo prima di un parametro in «$key»',
          );
        }
      });

      test('nessun messaggio è rimasto in inglese per distrazione', () {
        for (final key in templateKeys) {
          if (_sameInEveryLanguage.contains(key)) continue;
          final english = template[key]! as String;
          final translated = arb[key]! as String;
          if (translated != english) continue;
          // Una stringa fatta solo di parametri e segni, o una parola sola
          // (un cognato, un nome tecnico), può essere uguale per natura.
          final plain = _plainText(english).trim();
          final words = plain.isEmpty
              ? const <String>[]
              : plain.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
          final hasLetters = RegExp(
            r'[A-Za-zÀ-ÿ一-鿿ぁ-んァ-ヶ가-힣]',
          ).hasMatch(plain);
          expect(
            hasLetters && words.length > 1,
            isFalse,
            reason: '«$key» in $file è uguale all’inglese: «$english»',
          );
        }
      });
    });
  }

  test('le basi di pt e zh sono copie delle varianti', () {
    for (final entry in _bases.entries) {
      final base = _read(entry.key);
      final variant = _read(entry.value);
      final baseLocale = base.remove('@@locale') as String?;
      variant.remove('@@locale');
      expect(
        baseLocale,
        entry.key.replaceFirst('app_', '').replaceFirst('.arb', ''),
        reason: entry.key,
      );
      expect(base.keys.toList(), variant.keys.toList(), reason: entry.key);
      for (final key in variant.keys) {
        expect(base[key], variant[key], reason: '${entry.key}: $key');
      }
    }
  });

  test('l’analizzatore ICU legge i parametri come li legge gen-l10n', () {
    expect(icuPlaceholders('Senza parametri'), isEmpty);
    expect(icuPlaceholders('{count} min'), {'count'});
    expect(
      icuPlaceholders(
        '{count, plural, one {{count} session is waiting for you} '
        'other {{count} sessions are waiting for you}}',
      ),
      {'count'},
    );
    expect(
      icuPlaceholders('{label}: {count, plural, =1 {{count} session} other {{count} sessions}}'),
      {'label', 'count'},
    );
    expect(
      icuPlaceholders('{a, select, x {1} other {{b, plural, other {{c}}}}}'),
      {'a', 'b', 'c'},
    );
    expect(icuPlaceholders("l’{x} e '{non è un parametro'}"), {'x'});
    expect(
      icuPlaceholders("l'{x'}'"),
      isEmpty,
      reason: 'le graffe citate sono testo letterale, non un parametro',
    );
    expect(() => icuPlaceholders("l'{x}'"), throwsFormatException);
    expect(() => icuPlaceholders('{a, plural, other {b}'), throwsFormatException);
    expect(() => icuPlaceholders('uno }'), throwsFormatException);
  });
}
