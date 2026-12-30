// La rete di sicurezza delle lingue: nel codice che parla alla persona non
// resta nessuna stringa letterale.
//
// Ogni frase, etichetta, etichetta per il lettore di schermo e messaggio
// d'errore passa dagli ARB in `lib/l10n/`. Qui si legge il sorgente di viste,
// widget, logica, stato, notifiche, voce e tema: un letterale che sembra
// testo — una frase, o un testo passato a un `Text` o a un `label:` — fa
// fallire la prova, salvo un'eccezione esplicita col suo motivo. Un'eccezione
// il cui letterale non c'è più fa fallire la prova: la lista non fa polvere.
//
// Fuori restano protocollo, trasporto e identità: i loro testi sono
// diagnostica per chi sviluppa, mai mostrati (l'interfaccia traduce i
// codici), e i file generati.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Il codice che parla alla persona.
const List<String> _scope = <String>[
  'lib/main.dart',
  'lib/data',
  'lib/l10n',
  'lib/logic',
  'lib/models',
  'lib/notifications',
  'lib/state',
  'lib/theme',
  'lib/views',
  'lib/voice',
  'lib/widgets',
  'lib/pairing/pairing_messages.dart',
  'lib/storage/language_preference_store.dart',
];

/// Ciò che si ascolta, non ciò che si dice: le parole dei comandi a voce sono
/// una lista per lingua, e non finiscono mai sullo schermo.
const Set<String> _heard = <String>{
  'lib/voice/voice_command.dart',
  // Le lettere accentate di ciò che la persona cerca.
  'lib/logic/work_search.dart',
};

/// Un disegno, intero o a pezzi (`lib/data/agent_sign.dart`).
final RegExp _drawing = RegExp(
  '^<(svg|path|rect|circle|ellipse|line|polyline) ',
);

/// Le eccezioni, col motivo: nomi propri, famiglie di font e diagnostica.
const Map<String, Map<String, String>> _allowed = <String, Map<String, String>>{
  'lib/logic/user_messages.dart': <String, String>{
    'claude auth login': 'il comando da scrivere nel Terminale, uguale ovunque',
  },
  'lib/widgets/brand.dart': <String, String>{
    'totum': 'il wordmark: il nome dell’app, uguale in ogni lingua',
  },
  'lib/widgets/settings_page.dart': <String, String>{
    'Flip · Cover': 'il nome proprio della modalità forzata (sviluppo)',
    'Flip · Flex': 'il nome proprio della modalità forzata (sviluppo)',
    'Flip': 'il nome proprio del telefono, nei dettagli tecnici',
  },
  'lib/data/licenses.dart': <String, String>{
    'Totum': 'il nome dell’app',
    'Geist': 'il nome proprio di un carattere',
    'Geist Mono': 'il nome proprio di un carattere',
    'Nunito': 'il nome proprio di un carattere',
    'Lucide': 'il nome proprio delle icone',
    'Rust libraries': 'i testi delle licenze sono in inglese ovunque',
    'Android libraries': 'i testi delle licenze sono in inglese ovunque',
    'iOS libraries': 'i testi delle licenze sono in inglese ovunque',
  },
  'lib/data/agent_catalog.dart': <String, String>{
    'Claude Code': 'nome proprio di un prodotto',
    'Codex': 'nome proprio di un prodotto',
    'Gemini CLI': 'nome proprio di un prodotto',
    'OpenCode': 'nome proprio di un prodotto',
    'Cursor': 'nome proprio di un prodotto',
    'GitHub Copilot': 'nome proprio di un prodotto',
    'Grok': 'nome proprio di un prodotto',
    'Factory Droid': 'nome proprio di un prodotto',
    'Qoder CLI': 'nome proprio di un prodotto',
    'Hermes Agent': 'nome proprio di un prodotto',
    'Totum Reference': 'nome proprio di un prodotto',
    'Anthropic': 'nome proprio di un’azienda',
    'OpenAI': 'nome proprio di un’azienda',
    'Google': 'nome proprio di un’azienda',
    'SST': 'nome proprio di un’azienda',
    'Nous Research': 'nome proprio di un’azienda',
    'Anysphere': 'nome proprio di un’azienda',
    'GitHub': 'nome proprio di un’azienda',
    'xAI': 'nome proprio di un’azienda',
    'Homun': 'nome proprio di un’azienda',
  },
  'lib/theme/totum_theme.dart': <String, String>{
    'Hiragino Sans': 'il nome di una famiglia di font del telefono',
    'Noto Sans CJK JP': 'il nome di una famiglia di font del telefono',
    'Noto Sans JP': 'il nome di una famiglia di font del telefono',
    'Arial Unicode MS': 'il nome di una famiglia di font del telefono',
    'PingFang SC': 'il nome di una famiglia di font del telefono',
    'Noto Sans CJK SC': 'il nome di una famiglia di font del telefono',
    'Noto Sans SC': 'il nome di una famiglia di font del telefono',
    'Hiragino Sans GB': 'il nome di una famiglia di font del telefono',
    'STHeiti': 'il nome di una famiglia di font del telefono',
    'Apple SD Gothic Neo': 'il nome di una famiglia di font del telefono',
    'Noto Sans CJK KR': 'il nome di una famiglia di font del telefono',
    'Noto Sans KR': 'il nome di una famiglia di font del telefono',
  },
  'lib/voice/dictation.dart': <String, String>{
    'un motore non disponibile dice perché':
        'messaggio di un assert, per chi sviluppa',
  },
  'lib/voice/dictation_controller.dart': <String, String>{
    'on device': 'un frammento del codice di errore del plugin, non una parola',
  },
  'lib/voice/voice_platform.dart': <String, String>{
    'il telefono non ha risposto su speechSupport':
        'diagnostica di uno StateError, mai mostrata',
  },
};

/// Una lettera in qualunque alfabeto.
final RegExp _letter = RegExp(r'\p{L}', unicode: true);

/// Una frase: due parole separate da uno spazio, o una lettera accentata, o
/// un carattere cinese, giapponese o coreano.
final RegExp _phrase = RegExp(
  r'\p{L}{2,} \p{L}{2,}|[\u00C0-\u024F\u0370-\u04FF一-鿿ぁ-んァ-ヶ가-힣]',
  unicode: true,
);

/// Un letterale che è un nome, non testo: identificativi, codici del
/// contratto, chiavi, etichette di lingua (`en-US`), un'impostazione da riga
/// di comando (` --max-class `). Una sola parola: due parole minuscole
/// separate da uno spazio sono già una frase.
final RegExp _identifier = RegExp(r'^\s*[-a-z0-9][A-Za-z0-9._:/@\-]*\s*$');

/// Le posizioni in cui una stringa è testo per la persona: un `Text`, o un
/// parametro che il telefono mostra o legge ad alta voce.
final RegExp _textPosition = RegExp(
  r'(Text|RichText)\(\s*(const\s*)?$'
  r'|\b(label|semanticLabel|hintText|tooltip|message|title|detail|actionLabel|'
  r'confirmLabel|compactDetail|action|text|reason|onGenerateTitle)'
  r'\s*:\s*(const\s*)?$',
);

final RegExp _singleQuoted = RegExp(r"'((?:\\.|[^'\\\n])*)'");
final RegExp _doubleQuoted = RegExp(r'"((?:\\.|[^"\\\n])*)"');

/// Le parti interpolate di un letterale: `$nome` e `${espressione}`.
final RegExp _interpolation = RegExp(r'\$\{[^}]*\}|\$\w+');

/// Toglie i commenti rispettando le stringhe, poi le direttive di import:
/// restano solo i letterali che il codice usa davvero. Gli a capo si
/// conservano, così i numeri di riga restano giusti.
String _codeOf(String source) {
  final out = StringBuffer();
  var i = 0;
  String newlines(String text) => '\n' * '\n'.allMatches(text).length;
  while (i < source.length) {
    final c = source[i];
    if (c == '/' && i + 1 < source.length && source[i + 1] == '/') {
      final end = source.indexOf('\n', i);
      i = end < 0 ? source.length : end;
      continue;
    }
    if (c == '/' && i + 1 < source.length && source[i + 1] == '*') {
      final end = source.indexOf('*/', i + 2);
      final next = end < 0 ? source.length : end + 2;
      out.write(newlines(source.substring(i, next)));
      i = next;
      continue;
    }
    if (c == "'" || c == '"') {
      final triple = source.startsWith(c * 3, i) ? c * 3 : c;
      final end = source.indexOf(triple, i + triple.length);
      final next = end < 0 ? source.length : end + triple.length;
      out.write(source.substring(i, next));
      i = next;
      continue;
    }
    out.write(c);
    i += 1;
  }
  return out
      .toString()
      .replaceAll(
        RegExp(r"^\s*(import|export|part) '[^']*';", multiLine: true),
        '',
      )
      .replaceAll(
        RegExp(r'^(import|export|part) "[^"]*";', multiLine: true),
        '',
      );
}

/// Un letterale del codice.
final class _Literal {
  const _Literal(this.text, this.line, this.before);

  /// Il testo fra gli apici, con le sequenze di escape ancora scritte.
  final String text;

  /// La riga, a partire da 1.
  final int line;

  /// Ciò che precede il letterale sulla riga: dal letterale precedente o
  /// dall'inizio della riga. Dice se è in una posizione di testo.
  final String before;
}

Iterable<_Literal> _literals(String code) sync* {
  var previousEnd = 0;
  final pattern = RegExp("${_singleQuoted.pattern}|${_doubleQuoted.pattern}");
  for (final match in pattern.allMatches(code)) {
    final lineStart = code.lastIndexOf('\n', match.start - 1) + 1;
    final start = previousEnd > lineStart ? previousEnd : lineStart;
    yield _Literal(
      match.group(1) ?? match.group(2)!,
      '\n'.allMatches(code.substring(0, match.start)).length + 1,
      code.substring(start, match.start),
    );
    previousEnd = match.end;
  }
}

/// Il testo di un letterale senza le parti interpolate e con le sequenze di
/// escape risolte (un apostrofo scritto `\'` resta un apostrofo).
String _words(String literal) => literal
    .replaceAll(_interpolation, '')
    .replaceAll(r"\'", "'")
    .replaceAll(r'\n', ' ');

/// Le stringhe che sono marcatura, disegni o espressioni regolari.
bool _isMarkup(String literal) =>
    _drawing.hasMatch(literal) ||
    literal.startsWith('@drawable') ||
    literal.startsWith('-----BEGIN') ||
    RegExp(r'\\[sSwWdb]').hasMatch(literal);

/// Vero se il letterale è testo per la persona: lo dice da solo (una
/// frase) o lo dice la posizione in cui si trova (anche una parola sola
/// dentro un `Text` o un `label:` è testo).
bool _isUserText(_Literal literal) {
  if (_isMarkup(literal.text)) return false;
  final words = _words(literal.text);
  if (!_letter.hasMatch(words)) return false;
  final inTextPosition = _textPosition.hasMatch(literal.before.trimRight());
  if (!inTextPosition && _identifier.hasMatch(literal.text)) return false;
  if (_phrase.hasMatch(words)) return true;
  return inTextPosition;
}

void main() {
  test(
    'nel codice che parla alla persona non resta nessuna stringa letterale',
    () {
      final files = <File>[];
      for (final path in _scope) {
        if (File(path).existsSync()) {
          files.add(File(path));
          continue;
        }
        files.addAll(
          Directory(path)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))
              .where((file) => !file.path.contains('/generated/')),
        );
      }
      files.sort((a, b) => a.path.compareTo(b.path));
      expect(files.map((f) => f.path), containsAll(_heard));
      files.removeWhere((file) => _heard.contains(file.path));
      final paths = files.map((f) => f.path).toList();
      expect(
        paths,
        containsAll(<String>[
          'lib/views/home_view.dart',
          'lib/widgets/hand_off_page.dart',
          'lib/logic/user_messages.dart',
          'lib/notifications/notification_policy.dart',
          'lib/main.dart',
        ]),
        reason: 'la rete deve coprire viste, widget, messaggi e notifiche',
      );

      final offenders = <String>[];
      final usedExceptions = <String>{};
      for (final file in files) {
        final path = file.path.replaceAll(Platform.pathSeparator, '/');
        final allowed = _allowed[path] ?? const <String, String>{};
        for (final literal in _literals(_codeOf(file.readAsStringSync()))) {
          if (allowed.containsKey(literal.text)) {
            usedExceptions.add('$path: ${literal.text}');
            continue;
          }
          if (_isUserText(literal)) {
            offenders.add('$path:${literal.line}: «${literal.text}»');
          }
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));

      // Ogni eccezione corrisponde a un letterale che esiste ancora.
      final stale = <String>[];
      for (final entry in _allowed.entries) {
        for (final literal in entry.value.keys) {
          if (!usedExceptions.contains('${entry.key}: $literal')) {
            stale.add('${entry.key}: $literal');
          }
        }
      }
      expect(
        stale,
        isEmpty,
        reason: 'eccezioni senza il loro letterale:\n${stale.join('\n')}',
      );
    },
  );

  test(
    'la rete vede un testo aggiunto a mano e lascia stare ciò che non lo è',
    () {
      // La regola su un pezzo di codice finto.
      final fake = [
        "Text('Rifiuta');",
        "Text('dettagli');",
        r"Text(r'$count');",
        "Semantics(label: 'Impostazioni', child: x);",
        'Text(l10n.actionReject);',
        "final code = 'permissionDenied';",
        "final tag = 'en-US';",
        "final engine = failure.code?.contains('on device');", // eccezione esplicita
        'final svg = \'<svg viewBox="0 0 24 24"></svg>\';',
        r"final hint = 'Nessuna connessione a $computer: riprova.';",
        "// Text('nei commenti no')",
        "final name = 'Mac di casa';",
        "final sep = ' · ';",
        "import 'package:totum_flutter/l10n/l10n.dart';",
        r"final re = RegExp(r'^\s+(\w+)$');",
      ].join('\n');
      final seen = _literals(
        _codeOf(fake),
      ).where(_isUserText).map((literal) => literal.text).toList();
      expect(seen, <String>[
        'Rifiuta',
        'dettagli',
        'Impostazioni',
        // Due parole minuscole sono una frase: se fossero tecniche, starebbero
        // nell'elenco delle eccezioni.
        'on device',
        r'Nessuna connessione a $computer: riprova.',
        'Mac di casa',
      ]);
    },
  );
}
