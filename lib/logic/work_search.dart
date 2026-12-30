// Cercare fra i lavori che il telefono conosce: titolo, progetto, agente e
// ultimo messaggio. Non chiede nulla al computer.

import '../models/models.dart';
import 'markdown_text.dart';

const Map<String, String> _plain = <String, String>{
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'ñ': 'n', '’': "'",
};

/// Minuscolo e senza accenti, lungo quanto [text]: un punto trovato qui è lo
/// stesso punto là.
String searchable(String text) {
  final out = StringBuffer();
  for (var at = 0; at < text.length; at++) {
    final lower = text[at].toLowerCase();
    final char = lower.length == 1 ? lower : text[at];
    out.write(_plain[char] ?? char);
  }
  return out.toString();
}

/// Le parole di ciò che si è scritto.
List<String> searchWords(String text) =>
    searchable(text).split(RegExp(r'\s+')).where((it) => it.isNotEmpty).toList();

/// Un lavoro trovato.
class FoundWork {
  const FoundWork(this.session, {this.snippet});

  final Session session;

  /// Il pezzo dell'ultimo messaggio con ciò che si cerca, se il resto non
  /// basta a dire perché il lavoro è qui.
  final String? snippet;
}

const int _before = 24;
const int _snippet = 160;

String _around(String text, int at) {
  if (at <= _before) {
    return text.length <= _snippet ? text : text.substring(0, _snippet);
  }
  // Da una parola intera.
  final space = text.indexOf(' ', at - _before);
  final from = space < 0 || space >= at ? at : space + 1;
  final to = from + _snippet;
  return '…${text.substring(from, to < text.length ? to : text.length)}';
}

/// I lavori che hanno tutte le parole, in qualunque ordine: prima chi le ha nel
/// titolo, poi nel progetto o nell'agente, poi in ciò che ha detto. A pari
/// merito il più recente.
List<FoundWork> searchWorks(List<Session> sessions, String text) {
  final words = searchWords(text);
  if (words.isEmpty) return const <FoundWork>[];
  final found = <(int, FoundWork)>[];
  for (final s in <Session>[...sessions]..sort(compareSessions)) {
    final title = searchable(s.title ?? '');
    final place = searchable('${s.project} ${s.sessionName}');
    final said = plainText(s.lastMessage ?? '');
    final saidPlain = searchable(said);
    var rank = 0;
    String? inside;
    var missing = false;
    for (final word in words) {
      if (title.contains(word)) continue;
      if (place.contains(word)) {
        if (rank < 1) rank = 1;
      } else if (saidPlain.contains(word)) {
        rank = 2;
        inside ??= word;
      } else {
        missing = true;
        break;
      }
    }
    if (missing) continue;
    found.add((
      rank,
      FoundWork(
        s,
        snippet: inside == null
            ? null
            : _around(said, saidPlain.indexOf(inside)),
      ),
    ));
  }
  return <FoundWork>[
    for (var rank = 0; rank < 3; rank++)
      for (final (at, work) in found)
        if (at == rank) work,
  ];
}

/// Dove [words] stanno in [text], senza sovrapporsi, da sinistra.
List<(int, int)> marksIn(String text, List<String> words) {
  final plain = searchable(text);
  final all = <(int, int)>[
    for (final word in words)
      for (
        var at = plain.indexOf(word);
        at >= 0;
        at = plain.indexOf(word, at + word.length)
      )
        (at, at + word.length),
  ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : b.$2 - a.$2);
  final marks = <(int, int)>[];
  for (final mark in all) {
    if (marks.isEmpty || mark.$1 >= marks.last.$2) marks.add(mark);
  }
  return marks;
}
