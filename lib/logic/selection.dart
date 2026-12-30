// Su quale sessione agisce la barra dei comandi.
//
// La selezione resta dove la persona l'ha messa, anche quando l'elenco si
// riordina: un tasto premuto non deve mai trovarsi sotto un'altra sessione.
// Di chi chiama si avvisa soltanto. Prima di una scelta segue chi aspetta. Tutto qui è puro, senza orologi.

import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Ciò che la selezione ricorda fra un cambiamento e l'altro.
@immutable
class SelectionMemory {
  const SelectionMemory({this.known = const <String>{}, this.chosen});

  /// Le novità già viste, per identificativo: mai un testo.
  final Set<String> known;

  /// La sessione scelta dalla persona: se sparisce per un attimo e torna, si
  /// torna lì.
  final String? chosen;
}

@immutable
class SelectionStep {
  const SelectionStep(this.memory, this.selectedId, {this.notice});

  final SelectionMemory memory;
  final String? selectedId;

  /// La sessione di cui avvisare.
  final Session? notice;
}

/// Le ragioni per cui [session] chiama la persona, come identificativi.
Set<String> attentionKeys(Session session) => <String>{
      for (final request in session.awaiting) request.requestId,
      if (session.status == Status.error && !session.oldFailure) 'error.${session.id}',
      if (session.unseenReply) 'replied.${session.id}.${session.repliedAtMs}',
    };

/// Vero se la sessione aspetta una decisione che si può dare da qui.
bool waitsHere(Session session) =>
    session.needsPerson &&
    session.status != Status.error &&
    (session.canApprove || session.canReply);

/// La selezione dopo un cambiamento. [sessions] è l'elenco come si vede, già
/// in ordine. Si avvisa soltanto di ciò che è successo da [since] in poi:
/// aprire l'app non annuncia il passato.
SelectionStep decideSelection(
  SelectionMemory memory, {
  required List<Session> sessions,
  required String? selectedId,
  int since = 0,
}) {
  // Un elenco che si ricarica perde per un attimo sessioni e testi: ciò che
  // si era già visto non torna a essere una novità. Un errore passato sì.
  final known = <String>{
    ...memory.known,
    for (final s in sessions) ...attentionKeys(s),
  }..removeAll(<String>[
      for (final s in sessions)
        if (s.status != Status.error) 'error.${s.id}',
    ]);
  final next = SelectionMemory(known: known, chosen: memory.chosen);
  Session? byId(String? id) => sessions.where((s) => s.id == id).firstOrNull;

  // Finché la persona non ha scelto vale chi la aspetta, e all'apertura
  // l'elenco arriva un pezzo per volta.
  final shown = byId(selectedId);
  final candidates = <Session>[?shown, ...sessions];
  final current = byId(memory.chosen) ??
      candidates.where(waitsHere).firstOrNull ??
      candidates.where((s) => s.awaiting.isNotEmpty).firstOrNull ??
      candidates.where((s) => s.needsPerson).firstOrNull ??
      candidates.firstOrNull;
  if (current == null) return SelectionStep(next, null);
  // Il primo elenco non è fatto di novità.
  if (shown == null) return SelectionStep(next, current.id);
  final fresh = sessions
      .where((s) =>
          s.id != current.id &&
          (s.movedAtMs ?? 0) >= since &&
          attentionKeys(s).any((key) => !memory.known.contains(key)))
      .firstOrNull;
  return SelectionStep(next, current.id, notice: fresh);
}
