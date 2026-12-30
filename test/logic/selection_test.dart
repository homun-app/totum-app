// Su quale sessione agisce la barra: la regola, senza schermo.

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/selection.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

Session _s(
  String id,
  Status status, {
  String? request,
  int? replied,
  int? moved,
  bool here = true,
}) => Session(
      id: id,
      agent: AgentId.claude,
      device: 'Mac',
      project: 'p',
      task: '',
      status: status,
      timeline: const <TimelineItem>[],
      repliedAtMs: replied,
      movedAtMs: moved,
      unseenReply: replied != null,
      canApprove: here && request != null,
      awaiting: <AwaitingRequest>[
        if (request != null)
          AwaitingRequest(
            requestId: request,
            sessionId: id,
            kind: RequestKind.approval,
          ),
      ],
    );

SelectionStep _from(List<Session> sessions, String selected) => decideSelection(
      SelectionMemory(chosen: selected),
      sessions: sessions,
      selectedId: selected,
    );

void main() {
  final work = _s('w', Status.working);
  final ask = _s('a', Status.approval, request: 'r1');
  final done = _s('d', Status.completed, replied: 5);

  test('all\'inizio vale chi aspetta, o la prima dell\'elenco', () {
    expect(
      decideSelection(
        const SelectionMemory(),
        sessions: <Session>[done, work],
        selectedId: null,
      ).selectedId,
      'd',
    );
    final step = decideSelection(
      const SelectionMemory(),
      sessions: <Session>[work, ask],
      selectedId: null,
    );
    expect(step.selectedId, 'a');
    expect(step.notice, isNull);
  });

  test('chi chiama si annuncia una volta, e la selezione non si muove', () {
    final before = _from(<Session>[work], 'w').memory;
    final arrived = decideSelection(
      before,
      sessions: <Session>[ask, done, work],
      selectedId: 'w',
    );
    expect(arrived.selectedId, 'w');
    expect(arrived.notice?.id, 'a');
    final again = decideSelection(
      arrived.memory,
      sessions: <Session>[work, ask, done],
      selectedId: 'w',
    );
    expect(again.notice, isNull);
    expect(again.selectedId, 'w');
  });

  test('prima di una scelta segue chi aspetta, e non lo lascia', () {
    final other = _s('b', Status.approval, request: 'r2');
    var step = decideSelection(
      const SelectionMemory(),
      sessions: <Session>[work],
      selectedId: null,
    );
    for (final list in <List<Session>>[
      <Session>[done, work, ask],
      <Session>[other, done, work, ask],
    ]) {
      step = decideSelection(
        step.memory,
        sessions: list,
        selectedId: step.selectedId,
      );
      expect(step.selectedId, 'a');
    }
  });

  test('aprire l\'app non annuncia ciò che è successo prima', () {
    final before = _from(<Session>[work], 'w').memory;
    Session? notice(int movedAt) => decideSelection(
          before,
          sessions: <Session>[work, _s('d', Status.completed, replied: 5, moved: movedAt)],
          selectedId: 'w',
          since: 100,
        ).notice;
    expect(notice(99), isNull);
    expect(notice(100)?.id, 'd');
  });

  test('risolta una richiesta si resta sulla stessa sessione', () {
    final other = _s('b', Status.input, request: 'q1');
    final before = _from(<Session>[ask, other], 'a').memory;
    final step = decideSelection(
      before,
      sessions: <Session>[other, _s('a', Status.working)],
      selectedId: 'a',
    );
    expect(step.selectedId, 'a');
  });

  test('la sessione scelta torna scelta dopo un elenco ricaricato', () {
    var step = const SelectionStep(SelectionMemory(chosen: 'w'), 'w');
    for (final (list, expected) in <(List<Session>, String?)>[
      (const <Session>[], null),
      (<Session>[ask], 'a'),
      (<Session>[ask, work], 'w'),
    ]) {
      step = decideSelection(
        step.memory,
        sessions: list,
        selectedId: step.selectedId,
      );
      expect(step.selectedId, expected);
    }
  });

  test('un elenco ricaricato non ripete le novità già viste', () {
    var step = _from(<Session>[ask, done], 'a');
    // Per un attimo l'elenco è vuoto, poi arrivano le sessioni, infine i testi.
    for (final list in <List<Session>>[
      const <Session>[],
      <Session>[ask, _s('d', Status.completed)],
      <Session>[ask, done],
    ]) {
      step = decideSelection(
        step.memory,
        sessions: list,
        selectedId: step.selectedId,
      );
      expect(step.notice, isNull);
    }
    // Una risposta nuova invece si dice.
    step = decideSelection(
      step.memory,
      sessions: <Session>[ask, _s('d', Status.completed, replied: 9)],
      selectedId: 'a',
    );
    expect(step.notice?.id, 'd');
  });

  test('un errore che torna si dice di nuovo', () {
    var step = _from(<Session>[work, _s('e', Status.error)], 'w');
    step = decideSelection(
      step.memory,
      sessions: <Session>[work, _s('e', Status.working)],
      selectedId: 'w',
    );
    step = decideSelection(
      step.memory,
      sessions: <Session>[work, _s('e', Status.error)],
      selectedId: 'w',
    );
    expect(step.notice?.id, 'e');
  });

  test('una sessione sparita lascia il posto alla prima', () {
    final before = _from(<Session>[work, done], 'w').memory;
    final step = decideSelection(
      before,
      sessions: <Session>[done],
      selectedId: 'w',
    );
    expect(step.selectedId, 'd');
  });
}
