// I lavori raccolti sotto il loro progetto.

import '../models/models.dart';

/// Un progetto con i suoi lavori: quelli di adesso, e quelli fermi da ore.
typedef ProjectGroup = ({String name, List<Session> now, List<Session> resting});

/// Raccoglie i lavori per nome del progetto: l'identificativo cambia da agente
/// ad agente, e la stessa cartella sembrerebbe due progetti.
///
/// Prima i progetti in cui succede qualcosa, poi quelli fermi, ognuno
/// nell'ordine in cui arriva il suo primo lavoro; chi non ha progetto in fondo.
/// Con un progetto solo non c'è nulla da raccogliere: l'elenco è vuoto, salvo
/// [evenOne], quando il progetto dice dove si è trovato.
List<ProjectGroup> groupByProject({
  required List<Session> now,
  required List<Session> resting,
  bool evenOne = false,
}) {
  final groups = <String, ProjectGroup>{};
  ProjectGroup of(Session s) => groups.putIfAbsent(
    s.project,
    () => (name: s.project, now: <Session>[], resting: <Session>[]),
  );
  for (final s in now) {
    of(s).now.add(s);
  }
  for (final s in resting) {
    of(s).resting.add(s);
  }
  if (groups.length < 2 && !(evenOne && !groups.containsKey(''))) {
    return const <ProjectGroup>[];
  }
  final nameless = groups.remove('');
  return <ProjectGroup>[...groups.values, ?nameless];
}

/// Un lavoro per ogni agente del progetto, dal più recente: di lui servono il
/// segno e il nome.
List<Session> agentsOf(List<Session> sessions, String project) {
  final seen = <String>{};
  return <Session>[
    for (final s in <Session>[...sessions]..sort(compareSessions))
      if (s.project == project && seen.add(s.sessionName)) s,
  ];
}
