// Chi aspetta la persona: chi sta in cima all'elenco, in che ordine, e a quali
// domande si può rispondere da lì.

import '../models/models.dart';
import '../protocol/protocol_models.dart';

/// Quante risposte pronte mostra una scheda: le altre si vedono nella chat.
const int cardOptions = 3;

/// Fin qui una domanda, con le sue risposte, sta intera in una scheda.
const int cardQuestionChars = 420;

/// Vero se la sessione fa una domanda sola con una risposta sola: toccare
/// un'opzione è già rispondere, e ciò che si scrive sotto è l'alternativa.
bool answersAtOnce(Session s) =>
    s.canReply &&
    s.textUse == TextUse.answer &&
    s.questions.length == 1 &&
    !(s.questions.single.multiSelect ?? false);

/// Vero se a quella domanda si risponde anche dall'elenco: ha risposte pronte e
/// si legge per intero. Le altre si aprono nella chat.
bool answersInList(Session s) {
  if (s.status != Status.input ||
      s.left ||
      s.questionRequestId == null ||
      !answersAtOnce(s)) {
    return false;
  }
  final question = s.questions.single;
  if (question.options.isEmpty) return false;
  final parts = <String>[
    question.text,
    for (final option in question.options) ...[
      option.label,
      ?option.description,
    ],
  ];
  // Un testo accorciato dal computer finisce così.
  return !parts.any((part) => part.trimRight().endsWith('…')) &&
      parts.fold(0, (sum, part) => sum + part.length) <= cardQuestionChars;
}

/// Vero se [now] è ancora la domanda [seen], con le stesse risposte nello
/// stesso ordine.
bool sameQuestion(SessionQuestion seen, SessionQuestion now) {
  if (seen.text != now.text ||
      seen.multiSelect != now.multiSelect ||
      seen.options.length != now.options.length) {
    return false;
  }
  for (final (at, option) in seen.options.indexed) {
    if (option.label != now.options[at].label ||
        option.description != now.options[at].description) {
      return false;
    }
  }
  return true;
}

/// L'elenco diviso: chi aspetta la persona, chi forse l'aspetta, e gli altri.
typedef WaitingSplit = ({
  List<Session> sure,
  List<Session> maybe,
  List<Session> others,
});

/// Per quanto l'elenco si sta ancora riempiendo, quando compare.
const Duration waitingSettles = Duration(seconds: 2);

/// Tiene fermo chi aspetta: chi arriva mentre si guarda va in fondo al suo
/// gruppo, così ciò che si sta per toccare non si sposta.
class WaitingOrder {
  int? _sinceMs;
  List<String> _order = const <String>[];

  /// L'elenco non si vede più, o non è più quello di adesso.
  void forget() {
    _sinceMs = null;
    _order = const <String>[];
  }

  WaitingSplit split(List<Session> sessions, {required int nowMs}) {
    final since = _sinceMs ??= nowMs;
    final filling = nowMs - since < waitingSettles.inMilliseconds;
    final before = filling ? const <String>[] : _order;
    List<Session> held(bool Function(Session) belongs) {
      final group = sessions.where(belongs).toList();
      return <Session>[
        for (final id in before) ...group.where((s) => s.id == id),
        ...group.where((s) => !before.contains(s.id)),
      ];
    }

    final sure = held((s) => s.needsPerson);
    final maybe = held((s) => !s.needsPerson && s.mayNeedYou);
    _order = <String>[for (final s in sure) s.id, for (final s in maybe) s.id];
    return (
      sure: sure,
      maybe: maybe,
      others: sessions
          .where((s) => !s.needsPerson && !s.mayNeedYou)
          .toList(growable: false),
    );
  }
}
