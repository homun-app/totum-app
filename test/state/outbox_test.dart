// I messaggi in attesa (AD-107): partono da soli quando il computer torna, in
// ordine e una volta sola; si annullano; un permesso non attende mai.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/logic/outbox.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/outbox_store.dart';

import '../support/fake_secure_records.dart';
import '../support/language_harness.dart';
import 'support/scripted_channel.dart';

const String _id = 'totum.session.coda';

SessionUpdateMessage _session({
  String id = _id,
  ProtocolSessionState state = ProtocolSessionState.completed,
  int revision = 1,
}) => SessionUpdateMessage(
  envelope: hubEnvelope('sessionUpdate'),
  session: SessionView(
    sessionId: id,
    productId: 'opencode',
    projectId: 'proj.alpha',
    revision: revision,
    mode: SessionMode.observed,
    state: state,
    conversation: const OpaqueConversationRef('chat.uno'),
    execution: const OpaqueExecutionRef('esecuzione.uno'),
    capabilities: const <String>['readStatus', 'decideApproval', 'instruct'],
  ),
);

final class _Phone {
  _Phone({FakeSecureRecords? records, this.now = 1800000000000, String? id})
    : records = records ?? FakeSecureRecords(),
      channel = ScriptedChannel(
        snapshotEvents: <ProtocolMessage>[_session(id: id ?? _id)],
      ) {
    channel.onClient = _answer;
    container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(channel),
        outboxStoreProvider.overrideWithValue(
          OutboxStore(records: this.records),
        ),
        commandClockProvider.overrideWithValue(() => now),
        startLookupIntervalProvider.overrideWithValue(
          const Duration(hours: 1),
        ),
        deviceUnlockProvider.overrideWithValue(
          DeviceUnlock(
            authenticate:
                ({
                  required String localizedReason,
                  required bool biometricOnly,
                }) async => true,
          ),
        ),
        ...italianLanguage(),
      ],
    );
    addTearDown(container.dispose);
    container.listen(totumProvider, (_, _) {});
  }

  final FakeSecureRecords records;
  final ScriptedChannel channel;
  late final ProviderContainer container;
  int now;

  /// Se il computer dice che cosa ne ha fatto.
  bool answers = true;

  /// I comandi che il computer ha preso.
  final Set<String> taken = <String>{};

  TotumState get state => container.read(totumProvider);
  TotumNotifier get notifier => container.read(totumProvider.notifier);
  List<Map<String, Object?>> get commands =>
      channel.ofType('commandSubmit').toList();
  List<Object?> get texts => <Object?>[
    for (final it in commands) (it['command']! as Map<String, Object?>)['text'],
  ];
  Session get only => state.sessions.single;

  void _answer(Map<String, Object?> document) {
    final id = document['commandId'];
    if (id is! String) return;
    if (document['type'] == 'commandSubmit') {
      taken.add(id);
      if (answers) receipt(id, CommandState.succeeded);
    } else if (document['type'] == 'commandLookup') {
      channel.push(
        CommandLookupResultMessage(
          envelope: hubEnvelope('commandLookupResult'),
          commandId: id,
          foundReceipt: taken.contains(id)
              ? _receipt(id, CommandState.succeeded)
              : null,
        ),
      );
    }
  }

  static CommandReceiptBody _receipt(String id, CommandState state) =>
      CommandReceiptBody(
        commandId: id,
        state: state,
        outcome: state == CommandState.succeeded
            ? const OperationSucceeded()
            : null,
      );

  void receipt(String id, CommandState state) => channel.push(
    CommandReceiptMessage(
      envelope: hubEnvelope('commandReceipt'),
      receipt: _receipt(id, state),
    ),
  );

  Future<void> rest() => Future<void>.delayed(const Duration(milliseconds: 30));

  Future<void> online() async {
    channel.failConnect = false;
    await notifier.reconnect();
    await rest();
    expect(state.connectionState, ConnectionLifecycleState.streaming);
  }

  Future<void> offline() async {
    channel.failConnect = true;
    channel.drop();
    await rest();
  }
}

void main() {
  test('scritto senza collegamento attende, e parte da solo al ritorno',
      () async {
    final phone = _Phone();
    await phone.rest();
    await phone.offline();
    expect(phone.only.canReply, isTrue);
    expect(phone.only.waitsForComputer, isTrue);

    phone.notifier.updateDraft(_id, 'Prima');
    await phone.notifier.instruct(_id, 'Prima');
    await phone.notifier.instruct(_id, 'Seconda');
    expect(phone.commands, isEmpty);
    expect(phone.state.drafts[_id], isNull);
    expect(phone.state.outbox.map((it) => it.text), <String>[
      'Prima',
      'Seconda',
    ]);
    expect(phone.records.values[outboxRecordKey], contains('Prima'));

    await phone.online();
    await phone.rest();
    expect(phone.texts, <String>['Prima', 'Seconda']);
    expect(phone.state.outbox, isEmpty);
    expect(phone.records.values.containsKey(outboxRecordKey), isFalse);
  });

  test('uno alla volta: il secondo attende che il primo sia preso', () async {
    final phone = _Phone()..answers = false;
    await phone.rest();
    await phone.offline();
    await phone.notifier.instruct(_id, 'Prima');
    await phone.notifier.instruct(_id, 'Seconda');
    await phone.online();
    expect(phone.texts, <String>['Prima']);
    phone.receipt(
      phone.commands.single['commandId']! as String,
      CommandState.succeeded,
    );
    await phone.rest();
    expect(phone.texts, <String>['Prima', 'Seconda']);
  });

  test('ad agente al lavoro, o con un permesso aperto, attende ancora',
      () async {
    final phone = _Phone();
    await phone.rest();
    await phone.offline();
    await phone.notifier.instruct(_id, 'Dopo');
    phone.channel.holdSnapshot = true;
    phone.channel.failConnect = false;
    await phone.notifier.reconnect();
    phone.channel.releaseSnapshot();
    phone.channel.holdSnapshot = false;
    phone.answers = false;
    await phone.rest();
    expect(phone.texts, <String>['Dopo']);
    phone.receipt(
      phone.commands.single['commandId']! as String,
      CommandState.succeeded,
    );
    phone.channel.deliver(
      _session(state: ProtocolSessionState.working, revision: 2),
    );
    await phone.rest();
    await phone.offline();
    // L'agente lavorava e non mette in coda: il telefono sì.
    expect(phone.only.canReply, isTrue);
    await phone.notifier.instruct(_id, 'A lavoro finito');
    await phone.online();
    expect(phone.texts, hasLength(1));
    phone.channel.deliver(_session(revision: 3));
    await phone.rest();
    expect(phone.texts.last, 'A lavoro finito');
  });

  test('si annulla prima che parta, e il testo torna nel campo', () async {
    final phone = _Phone();
    await phone.rest();
    await phone.offline();
    await phone.notifier.instruct(_id, 'Ci ripenso');
    phone.notifier.cancelQueued(phone.state.outbox.single.commandId);
    expect(phone.state.outbox, isEmpty);
    expect(phone.state.drafts[_id], 'Ci ripenso');
    await phone.rest();
    expect(phone.records.values.containsKey(outboxRecordKey), isFalse);
    await phone.online();
    expect(phone.commands, isEmpty);
  });

  test('sopravvive alla chiusura dell\'app, anche se il computer riparte',
      () async {
    final records = FakeSecureRecords();
    final before = _Phone(records: records);
    await before.rest();
    await before.offline();
    await before.notifier.instruct(_id, 'Domani');
    await before.rest();
    before.container.dispose();

    // La stessa chat, con il nome nuovo che le dà il computer ripartito.
    final after = _Phone(records: records, id: 'totum.session.nuova');
    await after.rest();
    await after.rest();
    expect(after.texts, <String>['Domani']);
    expect(after.commands.single['sessionId'], 'totum.session.nuova');
  });

  test('mandato e mai confermato: prima si chiede, e non parte due volte',
      () async {
    final records = FakeSecureRecords();
    final before = _Phone(records: records)..answers = false;
    await before.rest();
    await before.notifier.instruct(_id, 'Una volta');
    await before.rest();
    final id = before.commands.single['commandId']! as String;
    expect(before.state.outbox, isEmpty, reason: 'è appena partito');
    expect(records.values[outboxRecordKey], contains(id));
    before.container.dispose();

    final arrived = _Phone(records: records)..taken.add(id);
    await arrived.rest();
    await arrived.rest();
    expect(arrived.commands, isEmpty);
    expect(records.values.containsKey(outboxRecordKey), isFalse);
  });

  test('mandato su una linea già morta: il computer non l\'ha visto e riparte '
      'con lo stesso nome', () async {
    final records = FakeSecureRecords();
    final before = _Phone(records: records)..answers = false;
    await before.rest();
    await before.notifier.instruct(_id, 'Perso');
    await before.rest();
    final id = before.commands.single['commandId']! as String;
    before.container.dispose();

    final after = _Phone(records: records);
    await after.rest();
    await after.rest();
    expect(after.commands.single['commandId'], id);
    expect(records.values.containsKey(outboxRecordKey), isFalse);
  });

  test('la linea cade durante l\'invio: resta in attesa, con lo stesso nome',
      () async {
    final phone = _Phone();
    await phone.rest();
    phone.channel.failSendTypes.add('commandSubmit');
    await phone.notifier.instruct(_id, 'A metà');
    await phone.offline();
    expect(phone.state.outbox.single.text, 'A metà');
    phone.channel.failSendTypes.clear();
    await phone.online();
    await phone.rest();
    expect(phone.commands.map((it) => it['commandId']).toSet(), hasLength(1));
    expect(phone.state.outbox, isEmpty);
  });

  test('dopo dodici ore non parte più: si cancella, e il testo torna alla '
      'persona', () async {
    final records = FakeSecureRecords();
    final before = _Phone(records: records);
    await before.rest();
    await before.offline();
    await before.notifier.instruct(_id, 'Vecchio');
    await before.rest();
    before.container.dispose();

    final after = _Phone(
      records: records,
      now: before.now + outboxLife.inMilliseconds,
    );
    await after.rest();
    await after.rest();
    expect(after.commands, isEmpty);
    expect(records.values.containsKey(outboxRecordKey), isFalse);
    expect(after.state.drafts[_id], 'Vecchio');
    expect(after.only.lastCommandNotice?.state, CommandState.expired);
  });

  test('un permesso senza collegamento non attende: si decide di nuovo',
      () async {
    final phone = _Phone();
    await phone.rest();
    phone.channel
      ..deliver(_session(state: ProtocolSessionState.approval, revision: 2))
      ..deliver(
        RequestUpdateMessage(
          envelope: hubEnvelope('requestUpdate'),
          request: const RequestDescriptor(
            requestId: 'req.coda',
            sessionId: _id,
            sessionRevision: 2,
            kind: RequestKind.approval,
            action: StructuredAction(
              description: 'rm -r build',
              digest: '0123456789abcdef',
            ),
            risk: RiskClass.high,
            riskBasis: RiskBasis.absent,
          ),
          state: RequestState.pending,
          revision: 1,
        ),
      );
    await phone.rest();
    await phone.offline();
    expect(phone.only.canReply, isFalse);
    await phone.notifier.decide(_id, 'approve', confirmed: true);
    await phone.notifier.instruct(_id, 'Sì');
    expect(phone.state.outbox, isEmpty);
    await phone.online();
    expect(phone.commands, isEmpty);
    expect(phone.records.values.containsKey(outboxRecordKey), isFalse);
  });

  group('un messaggio in attesa sul computer', () {
    Future<void> tell(_Phone phone, QueuedInstruction? queued) async {
      phone.channel.push(
        SessionTextsMessage(
          envelope: hubEnvelope('sessionTexts'),
          sessions: <SessionText>[SessionText(sessionId: _id, queued: queued)],
        ),
      );
      await phone.rest();
    }

    Future<FakeSecureRecords> waiting() async {
      final phone = _Phone();
      await phone.rest();
      await phone.notifier.instruct(_id, 'Poi le prove');
      await tell(phone, QueuedInstruction.waiting);
      expect(phone.records.values[handedRecordKey], contains('Poi le prove'));
      return phone.records;
    }

    test('se non parte, il testo si riprende anche a app riaperta', () async {
      final records = await waiting();
      final again = _Phone(records: records);
      await again.rest();
      await tell(again, QueuedInstruction.lost);
      expect(again.state.sent[_id]?.text, 'Poi le prove');
      again.notifier.recoverLost(_id);
      await again.rest();
      expect(again.state.drafts[_id], 'Poi le prove');
      expect(records.values.containsKey(handedRecordKey), isFalse);
      // Non riparte da solo.
      expect(again.commands, isEmpty);
    });

    test('se intanto è partito, non resta nulla', () async {
      final records = await waiting();
      final again = _Phone(records: records);
      await again.rest();
      await tell(again, null);
      expect(again.state.sent, isEmpty);
      expect(records.values.containsKey(handedRecordKey), isFalse);
    });
  });

  test('un record rovinato vale vuoto, e non se ne tengono troppi', () async {
    final records = FakeSecureRecords()..values[outboxRecordKey] = '{"a":1}';
    expect(await OutboxStore(records: records).load(), isEmpty);
    final phone = _Phone();
    await phone.rest();
    await phone.offline();
    for (var i = 0; i <= outboxSize; i++) {
      await phone.notifier.instruct(_id, 'n. $i');
    }
    expect(phone.state.outbox, hasLength(outboxSize));
    await phone.rest();
    final kept =
        jsonDecode(phone.records.values[outboxRecordKey]!)
            as Map<String, Object?>;
    expect(kept['texts'], hasLength(outboxSize));
  });
}
