// I filtri dell'elenco: per agente, per stato e per progetto, e l'ordine.

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';

Session job(
  String id, {
  String agent = 'Claude',
  Status status = Status.working,
  String project = 'app',
  int moved = 0,
  bool oldFailure = false,
}) => Session(
  id: id,
  agent: AgentId.claude,
  agentName: agent,
  device: 'Mac',
  project: project,
  task: '',
  status: status,
  timeline: const <TimelineItem>[],
  movedAtMs: moved,
  oldFailure: oldFailure,
);

Iterable<String> ids(WorkFilter filter, List<Session> jobs) =>
    filter.apply(jobs).map((s) => s.id);

void main() {
  test('ogni stato sta in un riquadro solo, e uno ignoto in nessuno', () {
    expect(phaseOf(job('a', status: Status.approval)), WorkPhase.waiting);
    expect(phaseOf(job('a', status: Status.input)), WorkPhase.waiting);
    expect(phaseOf(job('a')), WorkPhase.working);
    expect(phaseOf(job('a', status: Status.completed)), WorkPhase.done);
    expect(phaseOf(job('a', status: Status.error)), WorkPhase.stopped);
    expect(phaseOf(job('a', status: Status.paused)), WorkPhase.stopped);
    expect(phaseOf(job('a', status: Status.offline)), isNull);
  });

  final jobs = <Session>[
    job('claude-app', moved: 4),
    job('claude-web', project: 'web', status: Status.input, moved: 1),
    job('zcode-app', agent: 'ZCode', status: Status.completed, moved: 3),
    job('open-web', agent: 'OpenCode', project: 'web', moved: 2),
  ];

  test('senza scelte passa tutto, dal più recente', () {
    expect(const WorkFilter().active, isFalse);
    expect(ids(const WorkFilter(), jobs), <String>[
      'claude-app', 'zcode-app', 'open-web', 'claude-web', //
    ]);
  });

  test('due agenti si sommano, agente e progetto si restringono', () {
    final two = const WorkFilter().toggleAgent('Claude').toggleAgent('ZCode');
    expect(two.active, isTrue);
    expect(ids(two, jobs), <String>['claude-app', 'zcode-app', 'claude-web']);
    expect(ids(two.toggleProject('web'), jobs), <String>['claude-web']);
    expect(
      ids(two.togglePhase(WorkPhase.done), jobs),
      <String>['zcode-app'],
    );
    expect(two.toggleAgent('Claude').toggleAgent('ZCode').active, isFalse);
  });

  test('l\'ordine non è un filtro: mette prima chi aspetta', () {
    final filter = const WorkFilter().sortedBy(WorkOrder.waiting);
    expect(filter.active, isFalse);
    expect(ids(filter, jobs).first, 'claude-web');
    expect(ids(filter, jobs).skip(1).first, 'claude-app');
  });

  test('i nomi vanno dal lavoro più recente, una volta sola e mai vuoti', () {
    final all = <Session>[...jobs, job('x', project: '', moved: 9)];
    expect(agentsIn(all), <String>['Claude', 'ZCode', 'OpenCode']);
    expect(projectsIn(all), <String>['app', 'web']);
  });
}
