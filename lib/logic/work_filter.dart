import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// A che punto è un lavoro, come lo si cerca nei filtri.
enum WorkPhase { waiting, working, done, stopped }

/// `null` per un lavoro di cui non si sa lo stato: non sta in nessun riquadro.
WorkPhase? phaseOf(Session session) => switch (session.shownStatus) {
  Status.approval || Status.input => WorkPhase.waiting,
  Status.working => WorkPhase.working,
  Status.completed => WorkPhase.done,
  Status.error || Status.paused => WorkPhase.stopped,
  Status.offline => null,
};

enum WorkOrder { recent, waiting }

/// Quali lavori mostra l'elenco e in che ordine. Dentro un gruppo le scelte si
/// sommano; fra i gruppi si restringono. Vive solo in memoria.
@immutable
class WorkFilter {
  const WorkFilter({
    this.agents = const <String>{},
    this.phases = const <WorkPhase>{},
    this.projects = const <String>{},
    this.asks,
    this.order = WorkOrder.recent,
  });

  /// Nomi come si leggono nelle schede ([Session.sessionName]).
  final Set<String> agents;
  final Set<WorkPhase> phases;

  /// Nomi come si leggono nelle schede ([Session.project]).
  final Set<String> projects;

  /// Fra chi aspetta, soltanto chi chiede un permesso ([Status.approval]) o
  /// chi ha fatto una domanda ([Status.input]). Si sceglie a voce; toccando un
  /// riquadro si torna a tutti quelli che aspettano.
  final Status? asks;
  final WorkOrder order;

  /// Vero se può lasciare fuori qualcosa: l'ordine da solo non lo fa.
  bool get active =>
      agents.isNotEmpty || phases.isNotEmpty || projects.isNotEmpty;

  bool lets(Session session) =>
      (agents.isEmpty || agents.contains(session.sessionName)) &&
      (phases.isEmpty || phases.contains(phaseOf(session))) &&
      (asks == null ||
          phaseOf(session) != WorkPhase.waiting ||
          session.shownStatus == asks) &&
      (projects.isEmpty || projects.contains(session.project));

  List<Session> apply(List<Session> sessions) =>
      sessions.where(lets).toList()..sort(_compare);

  /// In fondo ciò che la persona ha messo da parte.
  int _compare(Session a, Session b) {
    if ((a.setAside == null) != (b.setAside == null)) {
      return a.setAside == null ? -1 : 1;
    }
    if (order == WorkOrder.waiting) {
      int rank(Session s) => phaseOf(s) == WorkPhase.waiting ? 0 : 1;
      final byWaiting = rank(a).compareTo(rank(b));
      if (byWaiting != 0) return byWaiting;
    }
    return compareSessions(a, b);
  }

  WorkFilter toggleAgent(String name) => _with(agents: _toggled(agents, name));

  WorkFilter togglePhase(WorkPhase phase) =>
      _with(phases: _toggled(phases, phase));

  WorkFilter toggleProject(String name) =>
      _with(projects: _toggled(projects, name));

  WorkFilter sortedBy(WorkOrder order) => _with(order: order);

  /// Lascia passare tutto, nello stesso ordine.
  WorkFilter get open => WorkFilter(order: order);

  WorkFilter _with({
    Set<String>? agents,
    Set<WorkPhase>? phases,
    Set<String>? projects,
    WorkOrder? order,
  }) => WorkFilter(
    agents: agents ?? this.agents,
    phases: phases ?? this.phases,
    projects: projects ?? this.projects,
    asks: phases == null ? asks : null,
    order: order ?? this.order,
  );

  static Set<T> _toggled<T>(Set<T> chosen, T value) => chosen.contains(value)
      ? chosen.difference(<T>{value})
      : <T>{...chosen, value};

  @override
  bool operator ==(Object other) =>
      other is WorkFilter &&
      setEquals(other.agents, agents) &&
      setEquals(other.phases, phases) &&
      setEquals(other.projects, projects) &&
      other.asks == asks &&
      other.order == order;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(agents),
    Object.hashAllUnordered(phases),
    Object.hashAllUnordered(projects),
    asks,
    order,
  );
}

/// Gli agenti che hanno lavori, da quello che si è mosso per ultimo.
List<String> agentsIn(List<Session> sessions) =>
    _names(sessions, (s) => s.sessionName);

/// I progetti che hanno un nome, da quello che si è mosso per ultimo.
List<String> projectsIn(List<Session> sessions) =>
    _names(sessions, (s) => s.project);

List<String> _names(List<Session> sessions, String Function(Session) name) =>
    <String>{
      for (final s in <Session>[...sessions]..sort(compareSessions))
        if (name(s).isNotEmpty) name(s),
    }.toList();
