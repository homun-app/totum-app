import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/data/agent_looks.dart';
import 'package:totum_flutter/logic/watch_board.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/local_notification_center.dart'
    show requestsNotificationId;
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/notifications/notification_controller.dart'
    show watchedFor;
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/state/watch_link.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/fake_notification_center.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';

Session _job(
  String id,
  Status status, {
  String? message,
  bool recent = false,
  bool oldFailure = false,
  AgentRequest? request,
}) => Session(
  id: id,
  agent: AgentId.codex,
  device: 'Mac',
  project: 'negozio',
  task: '',
  title: 'Lavoro $id',
  status: status,
  timeline: const <TimelineItem>[],
  lastMessage: message,
  recent: recent,
  oldFailure: oldFailure,
  request: request,
  canApprove: request != null,
);

Map<String, Object?> _read(String board) =>
    jsonDecode(board) as Map<String, Object?>;

List<Map<String, Object?>> _jobs(Map<String, Object?> board) =>
    (board['jobs']! as List).cast<Map<String, Object?>>();

/// L'orologio che chiede, e ciò che il telefono gli manda.
final class _Watch {
  _Watch(WidgetTester tester) : _messenger = tester.binding.defaultBinaryMessenger {
    _messenger.setMockMethodCallHandler(watchChannel, (call) async {
      switch (call.method) {
        case 'send':
          got.add((call.arguments as Map).cast<String, Object?>());
        case 'mark':
          marks.add(_read((call.arguments as Map)['mark'] as String));
        case 'done':
          done.add(_read((call.arguments as Map)['done'] as String));
        case 'notice':
          notices.add(_read(call.arguments as String));
        case 'count':
          counts.add(call.arguments as String);
        default:
          fail(call.method);
      }
      return null;
    });
    addTearDown(() => _messenger.setMockMethodCallHandler(watchChannel, null));
  }

  final TestDefaultBinaryMessenger _messenger;
  final List<Map<String, Object?>> got = <Map<String, Object?>>[];

  final List<Map<String, Object?>> done = <Map<String, Object?>>[];
  final List<Map<String, Object?>> notices = <Map<String, Object?>>[];
  final List<Map<String, Object?>> marks = <Map<String, Object?>>[];
  final List<String> counts = <String>[];
  int _acts = 0;

  /// Il lavoro come l'orologio l'ha appena ricevuto.
  Future<Map<String, Object?>> job(WidgetTester tester) async {
    await says('ask');
    await tester.pump(watchSettles);
    return _jobs(last).single;
  }

  /// Una risposta dal polso a [job], com'era quando lo si è visto.
  Future<void> does(
    WidgetTester tester,
    Map<String, Object?> job,
    String verb, {
    int? option,
    String? text,
    bool secure = true,
    String? id,
  }) async {
    unawaited(
      _messenger.handlePlatformMessage(
        watchChannel.name,
        watchChannel.codec.encodeMethodCall(
          MethodCall('act', <String, Object>{
            'node': 'polso',
            'act': jsonEncode(<String, Object?>{
              'cid': id ?? 'a${_acts++}',
              'id': job['id'],
              'seen': job['r'],
              'do': verb,
              'secure': secure,
              'option': ?option,
              'text': ?text,
            }),
          }),
        ),
        (_) {},
      ),
    );
    await settleScene(tester);
    await tester.pump(const Duration(seconds: 1));
  }

  Map<String, Object?> get last => _read(got.last['board']! as String);

  Future<void> says(String method, {bool secure = true}) =>
      _messenger.handlePlatformMessage(
        watchChannel.name,
        watchChannel.codec.encodeMethodCall(
          MethodCall(method, <String, Object>{
            'node': 'polso',
            'secure': secure,
          }),
        ),
        (_) {},
      );
}

void main() {
  test('Ogni lavoro nel suo gruppo; i fermi e i messi da parte no', () {
    final board = _read(
      watchBoard(
        TotumState(
          sessions: <Session>[
            _job('a', Status.input),
            _job('b', Status.approval),
            _job('c', Status.error),
            _job('d', Status.working),
            _job('e', Status.completed, recent: true),
            _job('f', Status.completed),
            _job('g', Status.offline),
            _job('h', Status.error, oldFailure: true),
          ],
        ),
        itL10n,
        texts: true,
      ),
    );
    expect(
      <Object?, Object?>{for (final job in _jobs(board)) job['id']: job['g']},
      <String, int>{'a': 0, 'b': 0, 'c': 0, 'd': 1, 'e': 2},
    );
  });

  test('Tanti lavori lunghi stanno in un messaggio', () {
    final text = '€' * 4000;
    final board = watchBoard(
      TotumState(
        sessions: <Session>[
          for (var i = 0; i < 80; i++) _job('$i', Status.input, message: text),
        ],
      ),
      itL10n,
      texts: true,
    );
    expect(utf8.encode(board).length, lessThanOrEqualTo(watchBytes));
    expect(_jobs(_read(board)), hasLength(80));
    expect(_jobs(_read(board)).first['x'], endsWith('…'));
  });

  test('Senza testi non passa una parola', () {
    final board = watchBoard(
      TotumState(
        sessions: <Session>[_job('a', Status.input, message: 'segreto')],
      ),
      itL10n,
      texts: false,
    );
    expect(board, isNot(contains('segreto')));
    expect(board, isNot(contains('Lavoro')));
    expect(_jobs(_read(board)).single.keys, <String>['id', 'g', 'a']);
  });

  testWidgets('Il telefono tace finché l\'orologio non chiede', (tester) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await scene.ask(<SessionQuestion>[libraryQuestion]);
    expect(watch.got, isEmpty);

    await watch.says('ask');
    await tester.pump();
    expect(watch.got.single['node'], 'polso');
    final job = _jobs(watch.last).single;
    expect(job['g'], 0);
    expect(job['t'], 'Sistemare le date');
    expect(job['q'], 'Quale libreria uso per le date?');
    expect(job['o'], <String>['date-fns', 'Luxon']);

    // Cambia qualcosa: arriva da sé, finché l'orologio guarda.
    await scene.session(ProtocolSessionState.working);
    await tester.pump(watchSettles);
    expect(_jobs(watch.last).single['g'], 1);
  });

  Future<void> askPermission(
    Scene scene, {
    RiskClass risk = RiskClass.low,
    String action = 'Read: /p/a.txt',
    int revision = 1,
    String request = sceneRequest,
    String? explanation,
  }) async {
    await scene.session(ProtocolSessionState.approval);
    scene.hub.publishRequest(
      RequestUpdateMessage(
        envelope: sceneEnvelope(ProtocolMessageType.requestUpdate),
        request: RequestDescriptor(
          requestId: request,
          sessionId: sceneId,
          sessionRevision: 1,
          kind: RequestKind.approval,
          action: StructuredAction(description: action, digest: sceneDigest),
          risk: risk,
          riskBasis: RiskBasis.reported,
          reportedRisk: risk,
          explanation: explanation,
        ),
        state: RequestState.pending,
        revision: revision,
      ),
    );
    await settleScene(scene.tester);
  }

  testWidgets('Un permesso dice prima a che cosa serve, poi il comando', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await askPermission(
      scene,
      risk: RiskClass.high,
      action: 'Bash: echo Totum > prova.txt',
      explanation: 'Scrive il file di prova',
    );
    final job = await watch.job(tester);
    expect(job['q'], 'Scrive il file di prova');
    expect(job['c'], 'Bash: echo Totum > prova.txt');
    // Le parole dell'agente non cambiano ciò che il polso può fare.
    expect(job['w'], 'phone');

    scene.container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet(sceneId));
    await settleScene(tester);
    final why = find.byKey(const Key('request.why'));
    expect(
      tester.widget<Text>(why).data,
      'OpenCode: «Scrive il file di prova»',
    );
    expect(
      tester.getBottomLeft(why).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('request.command'))).dy),
    );
    await tester.pump(const Duration(seconds: 1));
  });

  for (final (verb, kind) in <(String, String)>[
    ('yes', 'approve'),
    ('no', 'reject'),
  ]) {
    testWidgets('Un permesso a rischio basso: $verb dal polso', (tester) async {
      final watch = _Watch(tester);
      final unlocks = <String>[];
      final scene = await Scene.open(tester, unlocks: unlocks);
      await askPermission(scene);
      final job = await watch.job(tester);
      expect(job['w'], 'decide');
      await watch.does(tester, job, verb);
      expect(scene.sent['kind'], kind);
      expect(scene.sent['requestId'], sceneRequest);
      expect(watch.done.single['ok'], 'yes');
      expect(unlocks, isEmpty);
    });
  }

  testWidgets('Un permesso rischioso dal polso non passa', (tester) async {
    final watch = _Watch(tester);
    final unlocks = <String>[];
    final scene = await Scene.open(tester, unlocks: unlocks);
    await askPermission(scene, risk: RiskClass.high);
    final job = await watch.job(tester);
    expect(job['w'], 'phone');
    await watch.does(tester, job, 'yes');
    expect(scene.channel.commands, isEmpty);
    expect(scene.sheet, isNull);
    expect(unlocks, isEmpty);
    expect(watch.done.single['why'], 'phone');

    await watch.does(tester, job, 'open');
    expect(scene.sheet, isA<DetailSheet>());
    expect(watch.done.last['ok'], 'yes');
    expect(scene.channel.commands, isEmpty);
  });

  test('Un comando che al polso non arriva intero si apre sul telefono', () {
    for (final (length, act) in <(int, String)>[(400, 'decide'), (401, 'phone')]) {
      final board = watchBoard(
        TotumState(
          sessions: <Session>[
            _job(
              'a',
              Status.approval,
              request: AgentRequest(title: '', command: 'x' * length),
            ),
          ],
        ),
        itL10n,
        texts: true,
      );
      expect(_jobs(_read(board)).single['w'], act);
    }
  });

  testWidgets('L\'avviso del telefono arriva anche al polso, e se ne va', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final phone = FakeNotificationCenter();
    final container = await pumpHome(
      tester,
      size: modeWindows[MobileMode.full]!,
      transport: FixtureChannel(hub.transport),
      overrides: <Override>[
        notificationCenterProvider.overrideWithValue(phone),
        // Di giorno: la notte può tacere.
        commandClockProvider.overrideWithValue(
          () => DateTime(2026, 12, 28, 12).millisecondsSinceEpoch,
        ),
      ],
    );
    expect(watch.notices, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await settle(tester);
    hub.raiseApprovalRequest(sessionId: 'uno', action: 'segreto');
    await waitFor(tester, () => phone.visible != null, because: 'notifica');
    expect(watch.notices.single, <String, Object?>{
      'slot': requestsNotificationId,
      'body': phone.visible!.body,
      'id': 'uno',
    });
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(watch.notices.last, <String, Object?>{
      'slot': requestsNotificationId,
    });
    await closeHome(tester, container);
  });

  testWidgets('Telefono aperto ma lasciato lì: il polso avvisa lo stesso', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 28, 12).millisecondsSinceEpoch;
    final watch = _Watch(tester);
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final phone = FakeNotificationCenter();
    final container = await pumpHome(
      tester,
      size: modeWindows[MobileMode.full]!,
      transport: FixtureChannel(hub.transport),
      overrides: <Override>[
        notificationCenterProvider.overrideWithValue(phone),
        commandClockProvider.overrideWithValue(() => now),
      ],
    );
    // Appena toccato: lo si sta guardando, e il polso non vibra. Il quadrante
    // però lo sa subito.
    await tester.tapAt(Offset.zero);
    hub.raiseApprovalRequest(sessionId: 'uno', action: 'segreto');
    await waitFor(
      tester,
      () => watch.counts.lastOrNull?.startsWith('1,') ?? false,
      because: 'quadrante',
    );
    expect(watch.notices, isEmpty);

    now += watchedFor.inMilliseconds;
    hub.raiseApprovalRequest(sessionId: 'due', action: 'segreto');
    await waitFor(tester, () => watch.notices.isNotEmpty, because: 'polso');
    expect(watch.notices.single['id'], 'due');
    expect(watch.notices.single['body'], isNot(contains('segreto')));
    expect(watch.counts.last, startsWith('2,'));
    expect(phone.visible, isNull);

    // Chi torna a toccare il telefono non ha più bisogno dell'avviso.
    await tester.tapAt(Offset.zero);
    await settle(tester);
    expect(watch.notices.last, <String, Object?>{
      'slot': requestsNotificationId,
    });
    await closeHome(tester, container);
  });

  testWidgets('Senza un computer associato il quadrante non ha numeri', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final container = await pumpHome(
      tester,
      overrides: <Override>[
        hubBindingProvider.overrideWith((ref) async => null),
      ],
    );
    await settle(tester);
    expect(watch.counts, <String>[watchUnknown]);
    await closeHome(tester, container);
  });

  testWidgets('La richiesta è cambiata: il sì di prima non parte', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await askPermission(scene);
    final job = await watch.job(tester);
    await askPermission(scene, action: 'Read: /p/altro.txt', revision: 2);
    await watch.does(tester, job, 'yes');
    expect(scene.channel.commands, isEmpty);
    expect(watch.done.single['why'], 'changed');
  });

  testWidgets('Un orologio senza blocco non risponde', (tester) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await askPermission(scene);
    await watch.does(tester, await watch.job(tester), 'yes', secure: false);
    expect(scene.channel.commands, isEmpty);
    expect(watch.done.single['why'], 'lock');
  });

  testWidgets('La stessa risposta arrivata due volte parte una volta', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await askPermission(scene);
    final job = await watch.job(tester);
    await watch.does(tester, job, 'yes', id: 'x');
    await watch.does(tester, job, 'yes', id: 'x');
    expect(scene.channel.commands, hasLength(1));
    expect(watch.done, hasLength(2));
  });

  testWidgets('Si sceglie, o si detta, e la bozza del telefono resta', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await scene.ask(<SessionQuestion>[libraryQuestion]);
    final job = await watch.job(tester);
    expect(job['w'], 'pick');
    expect(job['v'], isTrue);
    await watch.does(tester, job, 'pick', option: 7);
    expect(scene.channel.commands, isEmpty);

    final key = scene.only.answerKey(0);
    scene.container.read(totumProvider.notifier).updateDraft(key, 'a metà');
    await watch.does(tester, job, 'pick', option: 1);
    expect(scene.sent['kind'], 'answer');
    expect(scene.sent['answers'], <Object?>[
      <String, Object?>{
        'options': <int>[1],
      },
    ]);
    expect(watch.done.last['ok'], 'yes');
    expect(scene.container.read(totumProvider).drafts[key], 'a metà');
  });

  testWidgets('Un testo dettato a chi ha finito', (tester) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await scene.session(ProtocolSessionState.completed);
    final session = scene.only;
    expect(watchActOf(session, confirmsReplies: false), WatchAct.say);
    expect(watchActOf(session, confirmsReplies: true), isNull);
    await watch.does(tester, <String, Object?>{
      'id': session.id,
      'r': watchSeen(session),
    }, 'say', text: 'Fai anche le prove');
    expect(scene.sent['kind'], 'instruct');
    expect(scene.sent['text'], 'Fai anche le prove');
    expect(watch.done.single['ok'], 'yes');
  });

  testWidgets('Un messaggio attende già: il polso lo dice', (tester) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await scene.session(ProtocolSessionState.completed);
    scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
      commandId: id,
      state: CommandState.rejected,
      error: const ProtocolError(
        code: ProtocolErrorCode.targetUnavailable,
        retryable: true,
        detail: 'another message is already waiting',
      ),
    );
    final session = scene.only;
    await watch.does(tester, <String, Object?>{
      'id': session.id,
      'r': watchSeen(session),
    }, 'say', text: 'Fai anche le prove');
    expect(watch.done.single['ok'], 'no');
    expect(watch.done.single['say'], 'Un messaggio è già in attesa');
    final drafts = scene.container.read(totumProvider).drafts;
    expect(drafts[session.id], 'Fai anche le prove');
  });

  testWidgets('Se il telefono vuole l\'impronta per tutto, il polso apre lui', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester, confirm: SendConfirmation.all);
    await scene.ask(<SessionQuestion>[libraryQuestion]);
    final job = await watch.job(tester);
    expect(job['w'], 'phone');
    await watch.does(tester, job, 'pick', option: 0);
    expect(scene.channel.commands, isEmpty);
    expect(scene.sheet, isNull);
  });

  testWidgets('Il computer non risponde: il polso non dice che è andata', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await askPermission(scene);
    final job = await watch.job(tester);
    scene.channel.holdsCommands = true;
    await watch.does(tester, job, 'yes');
    expect(watch.done, isEmpty);
    await tester.pump(watchAnswerWait);
    expect(watch.done.single['ok'], 'unsure');
  });

  testWidgets('Con il blocco dell\'app, i testi solo a un orologio bloccato', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await scene.ask(<SessionQuestion>[libraryQuestion]);
    final locked = scene.container.read(appSettingsProvider).lock;
    await watch.says('ask', secure: false);
    await tester.pump();
    expect(watch.last['texts'], !locked);
    if (locked) expect(watch.marks, isEmpty);
    await watch.says('ask');
    await tester.pump();
    expect(watch.last['texts'], isTrue);
  });

  testWidgets('Il segno scelto sul telefono arriva al polso, una volta sola', (
    tester,
  ) async {
    final watch = _Watch(tester);
    final scene = await Scene.open(tester);
    await scene.ask(<SessionQuestion>[libraryQuestion]);
    // Disegnare un segno è lavoro vero, che il tempo finto non fa passare.
    Future<void> drawn() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(watchSettles);
      }
    }

    await watch.says('ask');
    await drawn();
    final name = _jobs(watch.last).single['n']! as String;
    expect(watch.marks.single['n'], name);
    final first = watch.marks.single['p']! as String;
    expect(base64Decode(first).sublist(1, 4), 'PNG'.codeUnits);

    await scene.container
        .read(appSettingsProvider.notifier)
        .change(
          (now) => now.copyWith(
            agentLooks: <String, AgentLook>{
              name: const AgentLook(AgentSign.cloud, AgentTint.blue),
            },
          ),
        );
    await drawn();
    expect(watch.marks, hasLength(2));
    expect(watch.marks.last['p'], isNot(first));

    // Chi richiede può essere ripartito da capo: li riceve di nuovo.
    await watch.says('ask');
    await drawn();
    expect(watch.marks, hasLength(3));
  });
}
