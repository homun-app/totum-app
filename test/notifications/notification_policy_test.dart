import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_policy.dart';

import '../support/language_harness.dart';

SessionNotice _request(
  String id, {
  String session = 'totum.session.a',
  NoticeKind kind = NoticeKind.authorization,
  String agent = 'OpenCode',
  bool fromTexts = false,
}) =>
    SessionNotice(
      id: id,
      sessionId: session,
      kind: kind,
      agentName: agent,
      fromTexts: fromTexts,
    );

const _empty = NotificationMemory();

/// Lo store a stream aperto: l'elenco è la verità intera.
NotificationStep _background(
  NotificationMemory memory,
  List<SessionNotice> awaiting, {
  bool complete = true,
  Set<String> withoutTexts = const <String>{},
}) =>
    decideNotification(
      memory,
      notices: awaiting,
      complete: complete,
      withoutTexts: withoutTexts,
      foreground: false,
    );

NotificationStep _foreground(NotificationMemory memory, List<SessionNotice> awaiting) =>
    decideNotification(
      memory,
      notices: awaiting,
      complete: true,
      foreground: true,
    );

NotificationEffect _effect(NotificationStep step) => step.effect;

void main() {
  group('quando notificare', () {
    test('una richiesta nuova in attesa, in background, si notifica', () {
      final step = _background(_empty, <SessionNotice>[_request('req.1')]);
      expect(step.effect, isA<ShowRequests>().having((e) => e.body(itL10n), 'corpo', itL10n.noticeAuthorization('OpenCode')));
      expect(step.memory.seen, contains('req.1'));
      expect(step.memory.notified.keys, contains('req.1'));
      expect(step.memory.recent, <String>['totum.session.a']);
    });

    test('il corpo dipende dal tipo: autorizzazione o risposta', () {
      final approval = _background(_empty, <SessionNotice>[_request('req.1')]);
      final answer = _background(_empty, <SessionNotice>[
        _request('req.1', kind: NoticeKind.answer),
      ]);
      expect((approval.effect as ShowRequests).body(itL10n), itL10n.noticeAuthorization('OpenCode'));
      expect((answer.effect as ShowRequests).body(itL10n), itL10n.noticeAnswer('OpenCode'));
      for (final body in <String>[
        (approval.effect as ShowRequests).body(itL10n),
        (answer.effect as ShowRequests).body(itL10n),
      ]) {
        expect(body, isNot(contains('req.1')));
        expect(body, isNot(contains('totum.session')));
      }
      expect(itL10n.appName, 'Totum');
    });

    test('una fine e un errore dicono quale strumento, e nient\'altro', () {
      String body(NoticeKind kind, String agent) =>
          (_background(_empty, <SessionNotice>[
            _request('n.1', kind: kind, agent: agent),
          ]).effect as ShowRequests)
              .body(itL10n);
      expect(body(NoticeKind.finished, 'OpenCode'), 'OpenCode ha finito');
      expect(
        body(NoticeKind.authorization, 'ZCode'),
        'ZCode chiede un\'autorizzazione',
      );
      expect(
        body(NoticeKind.failed, 'Claude Code'),
        'Claude Code si è fermato per un errore',
      );
    });

    test('chi aspetta e chi ha finito insieme si contano come novità', () {
      final step = _background(_empty, <SessionNotice>[
        _request('n.1', kind: NoticeKind.finished),
        _request('n.2', session: 'totum.session.b'),
      ]);
      expect(
        (step.effect as ShowRequests).body(itL10n),
        '${itL10n.notificationNewsBody(2)}: OpenCode',
      );
    });

    test('finché i testi non sono tornati, una domanda che manca non è chiusa', () {
      final asked = _background(_empty, <SessionNotice>[
        _request('question.1', kind: NoticeKind.answer, fromTexts: true),
      ]);
      final reopened = _background(
        asked.memory,
        <SessionNotice>[],
        withoutTexts: <String>{'totum.session.a'},
      );
      expect(_effect(reopened), isA<KeepRequests>());
      expect(reopened.memory.recent, <String>['totum.session.a']);
      final closed = _background(reopened.memory, <SessionNotice>[]);
      expect(_effect(closed), isA<ClearRequests>());
    });

    test('la stessa richiesta, con una revisione nuova, non si notifica più', () {
      final first = _background(_empty, <SessionNotice>[_request('req.1')]);
      final again = _background(
        first.memory,
        <SessionNotice>[_request('req.1', kind: NoticeKind.answer)],
      );
      expect(_effect(again), isA<KeepRequests>());
      // La notifica che c'è resta com'era: conta ancora la richiesta.
      expect(again.memory.notified.keys, contains('req.1'));
    });

    test('una risincronizzazione che ripresenta le stesse richieste non notifica', () {
      final first = _background(_empty, <SessionNotice>[
        _request('req.1'),
        _request('req.2', session: 'totum.session.b', kind: NoticeKind.answer),
      ]);
      // Il momento in cui l'elenco si svuota non è la verità: la notifica resta.
      final cleared = _background(first.memory, <SessionNotice>[], complete: false);
      expect(_effect(cleared), isA<KeepRequests>());
      expect(cleared.memory.notified, hasLength(2));
      // Poi lo snapshot ripresenta tutto: nessuna notifica nuova.
      final replayed = _background(cleared.memory, <SessionNotice>[
        _request('req.1'),
        _request('req.2', session: 'totum.session.b', kind: NoticeKind.answer),
      ]);
      expect(_effect(replayed), isA<KeepRequests>());
      expect(replayed.memory.notified, hasLength(2));
    });

    test('in primo piano una richiesta nuova non si notifica, e mai dopo', () {
      final seen = _foreground(_empty, <SessionNotice>[_request('req.1')]);
      expect(_effect(seen), isA<KeepRequests>());
      expect(seen.memory.seen, contains('req.1'));
      expect(seen.memory.notified, isEmpty);
      // La persona lascia l'app con la richiesta ancora in attesa: è stata
      // vista, non si notifica.
      final later = _background(seen.memory, <SessionNotice>[_request('req.1')]);
      expect(_effect(later), isA<KeepRequests>());
      expect(later.memory.notified, isEmpty);
    });

    test('il ritorno in primo piano toglie la notifica e segna viste le richieste', () {
      final first = _background(_empty, <SessionNotice>[_request('req.1')]);
      final back = _foreground(first.memory, <SessionNotice>[_request('req.1')]);
      expect(_effect(back), isA<ClearRequests>());
      expect(back.memory.notified, isEmpty);
      // Di nuovo in background, la stessa richiesta resta muta.
      final again = _background(back.memory, <SessionNotice>[_request('req.1')]);
      expect(_effect(again), isA<KeepRequests>());
    });

    test('una richiesta risolta toglie la sua notifica', () {
      final first = _background(_empty, <SessionNotice>[_request('req.1')]);
      final resolved = _background(first.memory, <SessionNotice>[]);
      expect(_effect(resolved), isA<ClearRequests>());
      expect(resolved.memory.notified, isEmpty);
      expect(resolved.memory.recent, isEmpty);
      // L'identificativo resta fra i visti: mai due notifiche per la stessa.
      expect(resolved.memory.seen, contains('req.1'));
    });

    test('una richiesta scomparsa mentre l\'elenco può essere incompleto non si dà per risolta', () {
      final first = _background(_empty, <SessionNotice>[_request('req.1')]);
      final partial = _background(first.memory, <SessionNotice>[], complete: false);
      expect(_effect(partial), isA<KeepRequests>());
      expect(partial.memory.notified, hasLength(1));
    });

    test('nulla da fare senza richieste', () {
      expect(_effect(_background(_empty, <SessionNotice>[])), isA<KeepRequests>());
      expect(_effect(_foreground(_empty, <SessionNotice>[])), isA<KeepRequests>());
    });
  });

  group('raggruppamento', () {
    test('più sessioni si contano: «3 sessioni aspettano te»', () {
      var memory = _empty;
      for (final id in <String>['req.1', 'req.2', 'req.3']) {
        final step = _background(memory, <SessionNotice>[
          for (final seen in <String>['req.1', 'req.2', 'req.3'])
            if (seen.compareTo(id) <= 0)
              _request(seen, session: 'totum.session.$seen'),
        ]);
        memory = step.memory;
      }
      expect(
        (memory.notified),
        hasLength(3),
      );
      final three = _background(memory, <SessionNotice>[
        _request('req.1', session: 'totum.session.req.1'),
        _request('req.2', session: 'totum.session.req.2'),
        _request('req.3', session: 'totum.session.req.3'),
      ]);
      // Nessuna nuova: la notifica resta quella di prima.
      expect(_effect(three), isA<KeepRequests>());
      expect(
        notificationBodyFor(memory.notified.values)(itL10n),
        '3 sessioni aspettano te: OpenCode',
      );
    });

    test('due sessioni, poi una risolta: si torna alla richiesta sola', () {
      final first = _background(_empty, <SessionNotice>[
        _request('req.1', session: 'totum.session.a'),
        _request(
          'req.2',
          session: 'totum.session.b',
          kind: NoticeKind.answer,
          agent: 'ZCode',
        ),
      ]);
      // Si contano, e si dice con quali strumenti, una volta ciascuno.
      expect(
        (first.effect as ShowRequests).body(itL10n),
        '2 sessioni aspettano te: OpenCode, ZCode',
      );
      final one = _background(first.memory, <SessionNotice>[
        _request(
          'req.2',
          session: 'totum.session.b',
          kind: NoticeKind.answer,
          agent: 'ZCode',
        ),
      ]);
      expect(_effect(one), isA<ShowRequests>().having((e) => e.body(itL10n), 'corpo', itL10n.noticeAnswer('ZCode')));
      final none = _background(one.memory, <SessionNotice>[]);
      expect(_effect(none), isA<ClearRequests>());
    });

    test('due richieste della stessa sessione contano una sessione e dicono l\'ultima', () {
      final step = _background(_empty, <SessionNotice>[
        _request('req.1'),
        _request('req.2', kind: NoticeKind.answer),
      ]);
      expect(step.memory.notified, hasLength(2));
      expect(
        (step.effect as ShowRequests).body(itL10n),
        itL10n.noticeAnswer('OpenCode'),
      );
    });

    test('una nuova richiesta accanto a una già notificata aggiorna il testo', () {
      final first = _background(_empty, <SessionNotice>[_request('req.1')]);
      final second = _background(first.memory, <SessionNotice>[
        _request('req.1'),
        _request('req.2', session: 'totum.session.b'),
      ]);
      expect(_effect(second), isA<ShowRequests>().having((e) => e.body(itL10n), 'corpo', '${itL10n.notificationGroupedBody(2)}: OpenCode'));
    });
  });

  group('il tocco', () {
    test('porta all\'ultima notificata che aspetta ancora', () {
      final first = _background(_empty, <SessionNotice>[
        _request('req.1', session: 'totum.session.a'),
      ]);
      final second = _background(first.memory, <SessionNotice>[
        _request('req.1', session: 'totum.session.a'),
        _request('req.2', session: 'totum.session.b'),
      ]);
      expect(
        notificationTapTarget(second.memory, <SessionNotice>[
          _request('req.1', session: 'totum.session.a'),
          _request('req.2', session: 'totum.session.b'),
        ]),
        'totum.session.b',
      );
      // L'ultima è stata risolta: si torna alla prima.
      expect(
        notificationTapTarget(second.memory, <SessionNotice>[
          _request('req.1', session: 'totum.session.a'),
        ]),
        'totum.session.a',
      );
      // Nessuna aspetta più: si resta dove si era.
      expect(notificationTapTarget(second.memory, <SessionNotice>[]), isNull);
      expect(notificationTapTarget(_empty, <SessionNotice>[_request('req.1')]), isNull);
    });

    test('il tocco arriva dopo il ritorno in primo piano e trova ancora la richiesta', () {
      final first = _background(_empty, <SessionNotice>[_request('req.1')]);
      final back = _foreground(first.memory, <SessionNotice>[_request('req.1')]);
      expect(back.memory.notified, isEmpty);
      expect(notificationTapTarget(back.memory, <SessionNotice>[_request('req.1')]), 'totum.session.a');
    });
  });

  test('senza computer associato non resta nulla e la notifica si toglie', () {
    final first = _background(_empty, <SessionNotice>[_request('req.1')]);
    final forgotten = forgetNotifications();
    expect(forgotten.memory.seen, isEmpty);
    expect(forgotten.memory.notified, isEmpty);
    expect(forgotten.memory.recent, isEmpty);
    expect(_effect(forgotten), isA<ClearRequests>());
    // La stessa richiesta, se tornasse, sarebbe nuova.
    expect(_effect(_background(forgotten.memory, <SessionNotice>[_request('req.1')])), isA<ShowRequests>());
    expect(first.memory.notified, hasLength(1));
  });

  test('la memoria è immutabile e non cambia dopo la decisione', () {
    final first = _background(_empty, <SessionNotice>[_request('req.1')]);
    expect(() => first.memory.seen.add('req.9'), throwsUnsupportedError);
    expect(() => first.memory.notified['req.9'] = _request('req.9'), throwsUnsupportedError);
    expect(() => first.memory.recent.add('s'), throwsUnsupportedError);
  });

  test('l\'identificativo di una richiesta non si stampa', () {
    final request = _request('req.segreto', session: 'totum.session.segreta');
    expect(request.toString(), 'SessionNotice(authorization)');
    expect(request.toString(), isNot(contains('segret')));
  });
}
