import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

/// Azione concessa al controller (AD-059): oggi il solo `startSession`.
const ControllerAction _startAction = ControllerAction.startSession;

Map<String, Object?> _fixture(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

Map<String, Object?> _envelope(
  String type, {
  String surface = 'controller',
  String? correlationId,
  String id = 'fixture-id',
}) =>
    <String, Object?>{
      'surface': surface,
      'version': <String, Object?>{'major': 1, 'minor': 0},
      'id': id,
      'correlationId': ?correlationId,
      'type': type,
    };

Map<String, Object?> _start(Map<String, Object?> overrides) =>
    <String, Object?>{
      ..._envelope('startSession'),
      'commandId': 'cmd-1765800123456-4242-3',
      'productId': 'gemini-cli',
      'projectId': 'prj.5e1d9c4b7a3028f6',
      'prompt': 'Spiega cosa cambia in questa branch.',
      'confirmed': true,
      ...overrides,
    };

Map<String, Object?> _project(
  String projectId, {
  String? label,
  List<Object?> agents = const <Object?>['gemini-cli'],
}) =>
    <String, Object?>{
      'projectId': projectId,
      'label': ?label,
      'agents': agents,
    };

Map<String, Object?> _list(List<Object?> projects, {bool truncated = false}) =>
    <String, Object?>{
      ..._envelope('projectList', correlationId: 'client.projects.1'),
      'projects': projects,
      'truncated': truncated,
    };

Map<String, Object?> _receipt(
  String state, {
  Object? sessionId,
  Object? outcome,
  Object? error,
}) =>
    <String, Object?>{
      ..._envelope('commandReceipt'),
      'commandId': 'cmd-1765800123456-4242-3',
      'state': state,
      'outcome': ?outcome,
      'error': ?error,
      'sessionId': ?sessionId,
    };

/// Identificativo di progetto ben formato: `prj.` più 16 esadecimali.
String _prj(int n) => 'prj.${n.toRadixString(16).padLeft(16, '0')}';

ProtocolMessage _decode(Map<String, Object?> document) {
  final decoded = decodeProtocolDocument(document);
  expect(decoded, isA<SupportedProtocolDocument>());
  return (decoded as SupportedProtocolDocument).message;
}

Matcher _invalidOn(String field) => throwsA(
      isA<InvalidFieldDecodeException>()
          .having((e) => e.field, 'field', field),
    );

Matcher _limitOn(String field, int limit) => throwsA(
      isA<LimitExceededDecodeException>()
          .having((e) => e.field, 'field', field)
          .having((e) => e.limit, 'limit', limit),
    );

void main() {
  const validDir = 'test/fixtures/valid';

  group('AD-059: startSession', () {
    test('la fixture del contratto si decodifica e si ricodifica identica', () {
      final raw = _fixture('$validDir/start-session.json');
      final message = _decode(raw) as StartSessionMessage;

      expect(message.messageType, ProtocolMessageType.startSession);
      expect(message.commandId, 'cmd-1765800123456-4242-3');
      expect(message.productId, 'example-product');
      expect(message.projectId, 'prj.5e1d9c4b7a3028f6');
      expect(message.prompt, 'Explain what changes in this branch.');
      expect(message.confirmed, isTrue);
      expect(message.expiresAtUnixMs, 1765800780000);
      expect(jsonDecode(encodeProtocolMessage(message)), equals(raw));
    });

    test('campo sconosciuto (`path`) ignorato e non riscritto', () {
      final message =
          _decode(_start(<String, Object?>{'path': '/Users/x/segreto'}))
              as StartSessionMessage;
      expect(jsonEncode(message.toJson()), isNot(contains('path')));
      expect(jsonEncode(message.toJson()), isNot(contains('segreto')));
    });

    test('senza expiresAtUnixMs il campo facoltativo resta assente', () {
      final raw = _start(<String, Object?>{'confirmed': false})
        ..remove('expiresAtUnixMs');
      final message = _decode(raw) as StartSessionMessage;
      expect(message.expiresAtUnixMs, isNull);
      expect(message.confirmed, isFalse);
      expect(message.toJson().containsKey('expiresAtUnixMs'), isFalse);
    });

    test('campi obbligatori: commandId, productId, projectId, prompt, confirmed',
        () {
      for (final field in <String>[
        'commandId',
        'productId',
        'projectId',
        'prompt',
        'confirmed',
      ]) {
        final doc = _start(<String, Object?>{})..remove(field);
        expect(
          () => decodeProtocolDocument(doc),
          throwsA(isA<ProtocolDecodeException>()),
          reason: '$field mancante deve essere rifiutato',
        );
      }
    });

    test('prompt vuoto, oltre 4096 caratteri o con controllo è rifiutato', () {
      expect(
        () => _decode(_start(<String, Object?>{'prompt': ''})),
        _invalidOn('prompt'),
      );
      expect(
        () => _decode(_start(<String, Object?>{'prompt': ' ' * 4097})),
        _limitOn('prompt', 4096),
      );
      // Un carattere Unicode fuori dal BMP conta come un carattere.
      final astral = '\u{1F680}' * 4096;
      expect((_decode(_start(<String, Object?>{'prompt': astral}))
              as StartSessionMessage)
          .prompt
          .runes
          .length, 4096);
      expect(
        () => _decode(_start(<String, Object?>{'prompt': '$astral\u{1F680}'})),
        _limitOn('prompt', 4096),
      );
      expect(
        () => _decode(_start(<String, Object?>{'prompt': 'a\u0000b'})),
        _invalidOn('prompt'),
      );
      // A capo, ritorno e tabulazione sono ammessi come nel testo di `reply`.
      expect(
        (_decode(_start(<String, Object?>{'prompt': 'riga 1\nriga 2\tok\r'}))
                as StartSessionMessage)
            .prompt,
        'riga 1\nriga 2\tok\r',
      );
    });

    test('expiresAtUnixMs deve essere maggiore di zero', () {
      expect(
        () => _decode(_start(<String, Object?>{'expiresAtUnixMs': 0})),
        _invalidOn('expiresAtUnixMs'),
      );
      expect(
        () => _decode(_start(<String, Object?>{'expiresAtUnixMs': -1})),
        _invalidOn('expiresAtUnixMs'),
      );
    });

    test('identificatori fuori formato sono rifiutati sul proprio campo', () {
      expect(
        () => _decode(_start(<String, Object?>{'commandId': ''})),
        _invalidOn('commandId'),
      );
      expect(
        () => _decode(_start(<String, Object?>{'productId': 'a/b'})),
        _invalidOn('productId'),
      );
      expect(
        () => _decode(_start(<String, Object?>{'projectId': 'x' * 129})),
        _limitOn('projectId', 128),
      );
    });

    test('la correlazione è vietata e il tipo esiste solo sul controller', () {
      expect(
        () => _decode(_start(<String, Object?>{'correlationId': 'resp-1'})),
        _invalidOn('correlationId'),
      );
      expect(
        () => decodeProtocolDocument(
          _start(<String, Object?>{'surface': 'adapter'}),
        ),
        throwsA(isA<UnknownMessageTypeDecodeException>()),
      );
    });

    test('la codifica scrive esattamente i campi della tabella', () {
      const message = StartSessionMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'client.start.1',
          type: 'startSession',
        ),
        commandId: 'cmd-1',
        productId: 'gemini-cli',
        projectId: 'prj.5e1d9c4b7a3028f6',
        prompt: 'Spiega cosa cambia in questa branch.',
        confirmed: true,
        expiresAtUnixMs: 1765800780000,
      );
      expect(message.toJson().keys.toSet(), <String>{
        'surface',
        'version',
        'id',
        'type',
        'commandId',
        'productId',
        'projectId',
        'prompt',
        'confirmed',
        'expiresAtUnixMs',
      });
      expect(message.toJson()['confirmed'], isTrue);
    });
  });

  group('AD-059: listProjects e projectList', () {
    test('le fixture del contratto si decodificano e si ricodificano identiche',
        () {
      final listRaw = _fixture('$validDir/list-projects.json');
      final list = _decode(listRaw) as ListProjectsMessage;
      expect(list.messageType, ProtocolMessageType.listProjects);
      expect(list.payloadToJson(), isEmpty);
      expect(jsonDecode(encodeProtocolMessage(list)), equals(listRaw));

      final raw = _fixture('$validDir/project-list.json');
      final message = _decode(raw) as ProjectListMessage;
      expect(message.messageType, ProtocolMessageType.projectList);
      expect(message.envelope.correlationId, 'fixture-list-projects');
      expect(message.truncated, isFalse);
      expect(message.projects, hasLength(2));
      expect(message.projects.first.projectId, 'prj.0f3e8a2c5b7d9146');
      expect(message.projects.first.label, 'example-project');
      expect(message.projects.first.agents, ['example-product', 'second-product']);
      expect(message.projects.last.label, isNull);
      expect(message.projects.last.agents, ['example-product']);
      expect(jsonDecode(encodeProtocolMessage(message)), equals(raw));
    });

    test('la correlazione è obbligatoria nella risposta e vietata nella richiesta',
        () {
      final noCorrelation = _list(const <Object?>[])..remove('correlationId');
      expect(
        () => decodeProtocolDocument(noCorrelation),
        throwsA(isA<MissingFieldDecodeException>()),
      );
      expect(
        () => _decode(_envelope('listProjects', correlationId: 'x')),
        _invalidOn('correlationId'),
      );
    });

    test('campi sconosciuti ignorati, mai percorsi riscritti', () {
      final doc = _list(<Object?>[
        <String, Object?>{..._project(_prj(1)), 'path': '/Users/x/segreto'},
      ]);
      doc['futureField'] = 1;
      final message = _decode(doc) as ProjectListMessage;
      expect(jsonEncode(message.toJson()), isNot(contains('segreto')));
      expect(message.toJson().containsKey('futureField'), isFalse);
      expect(message.projects.single.toJson().containsKey('path'), isFalse);
    });

    test('truncated obbligatorio e booleano; un elenco vuoto è valido', () {
      final missing = _list(const <Object?>[])..remove('truncated');
      expect(
        () => decodeProtocolDocument(missing),
        throwsA(isA<MissingFieldDecodeException>()),
      );
      expect(
        () => _decode(_list(const <Object?>[], truncated: true)
            ..['truncated'] = 'no'),
        throwsA(isA<InvalidFieldDecodeException>()),
      );
      final empty = _decode(_list(const <Object?>[])) as ProjectListMessage;
      expect(empty.projects, isEmpty);
      expect(empty.truncated, isFalse);
      final truncated =
          _decode(_list(const <Object?>[], truncated: true)) as ProjectListMessage;
      expect(truncated.truncated, isTrue);
    });

    test('projectId malformato è rifiutato: serve prj. più 16 esadecimali', () {
      for (final bad in <String>[
        'proj.alpha', // prefisso dell'adapter, non dell'elenco
        'prj.5e1d9c4b7a3028f', // 15 cifre
        'prj.5e1d9c4b7a3028f60', // 17 cifre
        'prj.5e1d9c4b7a3028zz', // non esadecimale
        'prj.', // vuoto
        'prj../Users/x', // mai un percorso
        'PRJ.5E1D9C4B7A3028F6', // prefisso esatto
        '',
      ]) {
        expect(
          () => _decode(_list(<Object?>[_project(bad)])),
          _invalidOn('projects.projectId'),
          reason: '$bad deve essere rifiutato',
        );
      }
      // Le cifre esadecimali sono accette senza distinzione di maiuscole.
      final upper = _decode(_list(<Object?>[
        _project('prj.5E1D9C4B7A3028F6'),
      ])) as ProjectListMessage;
      expect(upper.projects.single.projectId, 'prj.5E1D9C4B7A3028F6');
    });

    test('oltre 64 voci è oltre il limite; 64 voci entrano', () {
      expect(
        () => _decode(_list(<Object?>[
          for (var i = 0; i <= 64; i++) _project(_prj(i)),
        ])),
        _limitOn('projects', 64),
      );
      final full = _decode(_list(<Object?>[
        for (var i = 0; i < 64; i++) _project(_prj(i)),
      ])) as ProjectListMessage;
      expect(full.projects, hasLength(64));
    });

    test('voci fuori ordine o ripetute sono rifiutate', () {
      expect(
        () => _decode(_list(<Object?>[_project(_prj(2)), _project(_prj(1))])),
        _invalidOn('projects'),
      );
      expect(
        () => _decode(_list(<Object?>[_project(_prj(1)), _project(_prj(1))])),
        _invalidOn('projects'),
      );
    });

    test('agents: distinti, in ordine, al più 16, identificatori validi', () {
      expect(
        () => _decode(_list(<Object?>[
          _project(_prj(1), agents: <Object?>['zcode', 'gemini-cli']),
        ])),
        _invalidOn('projects.agents'),
      );
      expect(
        () => _decode(_list(<Object?>[
          _project(_prj(1), agents: <Object?>['a', 'a']),
        ])),
        _invalidOn('projects.agents'),
      );
      final many = <String>[
        for (var i = 0; i < 16; i++) 'agent.${i.toString().padLeft(2, '0')}',
      ];
      expect(
        () => _decode(_list(<Object?>[
          _project(_prj(1), agents: <Object?>[...many, 'agent.zz']),
        ])),
        _limitOn('projects.agents', 16),
      );
      expect(
        () => _decode(_list(<Object?>[
          _project(_prj(1), agents: <Object?>['non valido']),
        ])),
        _invalidOn('projects.agents'),
      );
      final ok = _decode(_list(<Object?>[
        _project(_prj(1), agents: <Object?>[...many]),
        _project(_prj(2), agents: const <Object?>[]),
      ])) as ProjectListMessage;
      expect(ok.projects.first.agents, hasLength(16));
      expect(ok.projects.last.agents, isEmpty);
    });

    test('agents obbligatorio, anche vuoto; non una lista è rifiutato', () {
      final missing = _project(_prj(1))..remove('agents');
      expect(
        () => _decode(_list(<Object?>[missing])),
        _invalidOn('projects'),
      );
      expect(
        () => _decode(_list(<Object?>[
          <String, Object?>{..._project(_prj(1)), 'agents': 'gemini-cli'},
        ])),
        throwsA(isA<InvalidFieldDecodeException>()),
      );
    });

    test('label facoltativa: non vuota, al più 256 caratteri, senza controlli',
        () {
      expect(
        () => _decode(_list(<Object?>[_project(_prj(1), label: '')])),
        _invalidOn('projects.label'),
      );
      expect(
        () => _decode(_list(<Object?>[_project(_prj(1), label: 'l' * 257)])),
        _limitOn('projects.label', 256),
      );
      expect(
        () => _decode(_list(<Object?>[_project(_prj(1), label: 'a\u0007b')])),
        _invalidOn('projects.label'),
      );
      final ok = _decode(_list(<Object?>[
        _project(_prj(1), label: 'l' * 256),
      ])) as ProjectListMessage;
      expect(ok.projects.single.label, 'l' * 256);
    });

    test('una voce che non è un oggetto è rifiutata', () {
      expect(
        () => _decode(_list(<Object?>['prj.5e1d9c4b7a3028f6'])),
        _invalidOn('projects'),
      );
    });
  });

  group('AD-059: sessionId nella ricevuta di un comando', () {
    test('la fixture del contratto si decodifica e si ricodifica identica', () {
      final raw = _fixture('$validDir/command-receipt-start-session.json');
      final message = _decode(raw) as CommandReceiptMessage;
      expect(message.state, CommandState.succeeded);
      expect(message.sessionId, 'totum.session.7');
      expect(jsonDecode(encodeProtocolMessage(message)), equals(raw));
    });

    test('la fixture `sessionId` in uno stato non ammesso è rifiutata', () {
      expect(
        () => decodeProtocolJson(
          File('test/fixtures/invalid/command-receipt-session-id-early.json')
              .readAsStringSync(),
        ),
        _invalidOn('sessionId'),
      );
    });

    test('ammesso soltanto in succeeded, failed e outcomeUnknown', () {
      const outcomeSucceeded = <String, Object?>{'outcome': 'succeeded'};
      const outcomeFailed = <String, Object?>{
        'outcome': 'failed',
        'error': <String, Object?>{
          'code': 'invalidPayload',
          'retryable': false,
        },
      };
      const outcomeUnknown = <String, Object?>{
        'outcome': 'outcomeUnknown',
        'reason': 'connectionLost',
      };
      for (final (state, outcome) in <(String, Map<String, Object?>)>[
        ('succeeded', outcomeSucceeded),
        ('failed', outcomeFailed),
        ('outcomeUnknown', outcomeUnknown),
      ]) {
        final message =
            _decode(_receipt(state, outcome: outcome, sessionId: 'totum.s.1'))
                as CommandReceiptMessage;
        expect(message.sessionId, 'totum.s.1', reason: state);
        expect(message.toJson()['sessionId'], 'totum.s.1');
      }

      const rejected = <String, Object?>{
        'code': 'permissionDenied',
        'retryable': false,
      };
      final notAllowed = <String, Object?>{
        'submitted': null,
        'accepted': null,
        'dispatched': null,
        'cancelled': null,
        'rejected': rejected,
        'expired': <String, Object?>{
          'code': 'requestExpired',
          'retryable': false,
        },
      };
      for (final entry in notAllowed.entries) {
        expect(
          () => _decode(_receipt(
            entry.key,
            error: entry.value,
            sessionId: 'totum.session.7',
          )),
          _invalidOn('sessionId'),
          reason: 'sessionId con stato ${entry.key} deve essere rifiutato',
        );
      }
    });

    test('un sessionId malformato è rifiutato anche in uno stato ammesso', () {
      const ok = <String, Object?>{'outcome': 'succeeded'};
      for (final bad in <Object>[
        '',
        'non valido',
        'x' * 129,
        7,
      ]) {
        expect(
          () => _decode(_receipt('succeeded', outcome: ok, sessionId: bad)),
          throwsA(isA<ProtocolDecodeException>()),
          reason: '$bad deve essere rifiutato',
        );
      }
    });

    test('senza sessionId il campo non si riscrive e la ricevuta resta uguale', () {
      const body = CommandReceiptBody(
        commandId: 'cmd-1',
        state: CommandState.dispatched,
      );
      expect(body.sessionId, isNull);
      expect(body.toJson().containsKey('sessionId'), isFalse);
      const withSession = CommandReceiptBody(
        commandId: 'cmd-1',
        state: CommandState.succeeded,
        outcome: OperationSucceeded(),
        sessionId: 'totum.session.7',
      );
      expect(withSession, isNot(equals(body)));
      expect(
        withSession,
        equals(
          const CommandReceiptBody(
            commandId: 'cmd-1',
            state: CommandState.succeeded,
            outcome: OperationSucceeded(),
            sessionId: 'totum.session.7',
          ),
        ),
      );
      expect(
        withSession.hashCode,
        isNot(
          const CommandReceiptBody(
            commandId: 'cmd-1',
            state: CommandState.succeeded,
            outcome: OperationSucceeded(),
          ).hashCode,
        ),
      );
    });
  });

  group('AD-059: azioni concesse al controller', () {
    test("l'azione viaggia con il nome del filo", () {
      expect(_startAction.wireName, 'startSession');
      expect(ControllerAction.parse('startSession'), ControllerAction.startSession);
      expect(ControllerAction.parse('pauseSession'), isNull);
    });

    test('i tipi nuovi restano sulla superficie del controller', () {
      for (final type in <ProtocolMessageType>[
        ProtocolMessageType.startSession,
        ProtocolMessageType.listProjects,
        ProtocolMessageType.projectList,
      ]) {
        expect(ProtocolMessageType.parse(ApiSurface.controller, type.wireName),
            type);
        expect(ProtocolMessageType.parse(ApiSurface.adapter, type.wireName),
            isNull);
        expect(ProtocolMessageType.parse(ApiSurface.admin, type.wireName),
            isNull);
      }
      expect(ProtocolMessageType.projectList.correlationRule,
          CorrelationRule.required);
      expect(ProtocolMessageType.startSession.correlationRule,
          CorrelationRule.forbidden);
      expect(ProtocolMessageType.listProjects.correlationRule,
          CorrelationRule.forbidden);
    });
  });
}
