// Le frasi che chiedono di vedere dei lavori, e quelle che restano il testo di
// un lavoro.

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/voice/voice_command.dart';

Session _job(String id, AgentId agent, String name, Status status) => Session(
  id: id,
  agent: agent,
  agentName: name,
  device: 'Mac',
  project: 'app',
  task: '',
  status: status,
  timeline: const <TimelineItem>[],
);

final List<Session> _jobs = <Session>[
  _job('a', AgentId.claude, 'Claude', Status.approval),
  _job('b', AgentId.codex, 'Codex', Status.input),
  _job('c', AgentId.codex, 'Codex', Status.completed),
  _job('d', AgentId.homun, 'Mio Agente', Status.working),
];

WorkFilter? _said(String text, [String locale = 'it-IT']) =>
    spokenFilter(text, localeId: locale, sessions: _jobs);

const WorkFilter _codex = WorkFilter(agents: <String>{'Codex'});
const WorkFilter _claude = WorkFilter(agents: <String>{'Claude'});
const WorkFilter _done = WorkFilter(phases: <WorkPhase>{WorkPhase.done});
const WorkFilter _working = WorkFilter(phases: <WorkPhase>{WorkPhase.working});
const WorkFilter _waiting = WorkFilter(phases: <WorkPhase>{WorkPhase.waiting});
const WorkFilter _stopped = WorkFilter(phases: <WorkPhase>{WorkPhase.stopped});
const WorkFilter _approve = WorkFilter(
  phases: <WorkPhase>{WorkPhase.waiting},
  asks: Status.approval,
);
const WorkFilter _answer = WorkFilter(
  phases: <WorkPhase>{WorkPhase.waiting},
  asks: Status.input,
);
const WorkFilter _all = WorkFilter();

void main() {
  const spoken = <String, Map<String, WorkFilter>>{
    'it-IT': <String, WorkFilter>{
      'Mostrami cosa sta facendo Codex.': _codex,
      'Ehi Totum, mi mostri tutto quello che sta facendo Codex?': _codex,
      'Cosa fa Codex?': _codex,
      'Fammi vedere Codex': _codex,
      'Puoi mostrarmi i lavori di Codex per favore': _codex,
      'A che punto è Codex?': _codex,
      'Come sta andando Claude': _claude,
      'chi ha finito': _done,
      'Che cosa c\'è da approvare?': _approve,
      'chi mi aspetta': _waiting,
      'chi sta lavorando adesso': _working,
      'Togli i filtri': _all,
      "Cos'è che fa Claude Code": _claude,
      'quello che sta facendo cloud': _claude,
      'Quelli finiti': _done,
      'Quelli in attesa.': _waiting,
      'Quali devo approvare?': _approve,
      'quali li devo approvare o meno': _approve,
      'A quali domande devo rispondere': _answer,
      'cosa è in corso': _working,
      'lavori bloccati': _stopped,
      'Mostrami tutti i lavori': _all,
      'tutti': _all,
    },
    'en-US': <String, WorkFilter>{
      'Show me what Codex is doing': _codex,
      "What's Claude doing?": _claude,
      'Show Codex jobs': _codex,
      'What needs my approval?': _approve,
      'anything waiting?': _waiting,
      'who is working right now': _working,
      'clear filters': _all,
      'Finished ones': _done,
      'Which ones do I need to approve?': _approve,
      "What's waiting for me": _waiting,
      'show everything': _all,
    },
    'fr-FR': <String, WorkFilter>{
      "Qu'est-ce que fait Codex ?": _codex,
      'Où en est Codex ?': _codex,
      "Qu'est-ce que je dois approuver": _approve,
      'qui a fini': _done,
      'Enlève les filtres': _all,
      'Montre-moi ce que Claude est en train de faire': _claude,
      'Ceux qui sont terminés': _done,
      'Lesquels sont en attente': _waiting,
      'Que dois-je approuver ?': _approve,
      'les travaux en cours': _working,
      'montre tout': _all,
    },
  };
  for (final MapEntry(key: locale, value: phrases) in spoken.entries) {
    for (final MapEntry(key: phrase, value: filter) in phrases.entries) {
      test('$locale «$phrase»', () => expect(_said(phrase, locale), filter));
    }
  }

  test('agente e stato si sommano', () {
    expect(
      _said('mostrami i lavori finiti di Codex'),
      const WorkFilter(
        agents: <String>{'Codex'},
        phases: <WorkPhase>{WorkPhase.done},
      ),
    );
    expect(_said('quelli da approvare e le domande'), _waiting);
  });

  test('un agente con un nome suo, e uno senza lavori', () {
    expect(
      _said('cosa fa mio agente'),
      const WorkFilter(agents: <String>{'Mio Agente'}),
    );
    expect(
      _said('cosa sta facendo Gemini'),
      const WorkFilter(agents: <String>{'Gemini CLI'}),
    );
  });

  for (final task in const <String>[
    '',
    'fammi un lavoro',
    'Spiegami cosa fa Codex nel progetto',
    'Fammi vedere una pagina con gli ordini finiti',
    'Mostrami tutti i file del progetto',
    'Completa i lavori in attesa',
    'Correggi gli errori',
    'Aggiungi la lista dei permessi',
    "un'app per prenotare i tavoli del mio ristorante",
    'non finiti',
  ]) {
    test('«$task» resta un testo', () => expect(_said(task), isNull));
  }

  test('nelle altre lingue ogni frase è un testo', () {
    expect(_said('Codex', 'de-DE'), isNull);
    expect(_said('Codex', 'en-US'), _codex);
    expect(speaksCommands(null), isFalse);
    expect(speaksCommands('fr_CA'), isTrue);
  });

  test('«da approvare» lascia fuori chi ha fatto una domanda', () {
    Iterable<String> ids(WorkFilter f) => f.apply(_jobs).map((s) => s.id);
    expect(ids(_approve), <String>['a']);
    expect(ids(_answer), <String>['b']);
    expect(_approve.togglePhase(WorkPhase.done).asks, isNull);
  });
}
