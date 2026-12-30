import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

import '../support/language_harness.dart';

const String _sessionId = 'totum.session.c3.1';
const String _requestId = 'req.c3.1';
const String _digest = '0123456789abcdef';

const ControllerGrantConfig _wideGrants = ControllerGrantConfig(
  destinations: <String>{'hub'},
  allowedKinds: <RequestKind>{RequestKind.approval, RequestKind.input},
  maxClass: RiskClass.high,
);

SessionUpdateMessage _session({
  ProtocolSessionState state = ProtocolSessionState.approval,
  List<String> capabilities = const [
    'readStatus',
    'decideApproval',
    'reply',
  ],
}) =>
    SessionUpdateMessage(
      envelope: const Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.event.c3.session',
        type: 'sessionUpdate',
      ),
      session: SessionView(
        sessionId: _sessionId,
        productId: 'claude-code',
        projectId: 'p1',
        revision: 3,
        mode: SessionMode.managed,
        state: state,
        capabilities: capabilities,
      ),
    );

RequestUpdateMessage _approval({
  RiskClass risk = RiskClass.low,
  RiskClass? reportedRisk,
  bool reported = true,
}) =>
    RequestUpdateMessage(
      envelope: const Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.event.c3.request',
        type: 'requestUpdate',
      ),
      request: RequestDescriptor(
        requestId: _requestId,
        sessionId: _sessionId,
        sessionRevision: 3,
        kind: RequestKind.approval,
        action: const StructuredAction(
          description: 'Applica la migrazione sul database di prova',
          digest: _digest,
        ),
        risk: risk,
        riskBasis: !reported
            ? RiskBasis.absent
            : (reportedRisk ?? risk) == risk
                ? RiskBasis.reported
                : RiskBasis.policy,
        reportedRisk: reported ? (reportedRisk ?? risk) : null,
      ),
      state: RequestState.pending,
      revision: 2,
    );

RequestUpdateMessage _input() => RequestUpdateMessage(
      envelope: const Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.event.c3.input',
        type: 'requestUpdate',
      ),
      request: const RequestDescriptor(
        requestId: 'req.c3.input',
        sessionId: _sessionId,
        sessionRevision: 3,
        kind: RequestKind.input,
        action: StructuredAction(
          description: 'Deprecare il vecchio endpoint?',
          digest: _digest,
        ),
        risk: RiskClass.medium,
        riskBasis: RiskBasis.reported,
        reportedRisk: RiskClass.medium,
      ),
      state: RequestState.pending,
      revision: 1,
    );

Map<String, Object?> _snapshot(
  String? correlationId,
  List<ProtocolMessage> events,
) =>
    StreamSnapshotMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'hub.c3.snapshot',
        type: 'streamSnapshot',
        correlationId: correlationId,
      ),
      events: events,
      isFinal: true,
      cursor: 'c1.g1.s9',
    ).toJson();

/// Canale scriptato in-process che risponde a ogni `streamOpen` e registra i
/// documenti inviati dal client (nessuna rete, nessun daemon).
final class _C3Channel implements TotumTransport, ChannelGrantSource {
  _C3Channel({
    required this.events,
    this.grants = _wideGrants,
  });

  final List<ProtocolMessage> events;
  @override
  final ControllerGrantConfig grants;
  final List<Map<String, Object?>> sent = <Map<String, Object?>>[];
  final List<Map<String, Object?>> _buffer = <Map<String, Object?>>[];
  Completer<Map<String, Object?>?>? _pendingReceiver;
  bool _connected = false;

  /// Le ricevute che il computer conserva: di un comando che non c'è dice che
  /// non l'ha mai visto.
  final Map<String, CommandReceiptBody> kept = <String, CommandReceiptBody>{};

  /// Vero se la linea cade mentre un comando sta partendo.
  bool breaksOnCommand = false;

  /// `true` quando il cursore è sconosciuto: risponde `resyncRequired`.
  bool resyncOnNextCursor = false;

  @override
  bool get isConnected => _connected;

  @override
  int get grantRevision => 4;

  @override
  String get hubName => 'Hub C3';

  @override
  Future<void> connect() async {
    _connected = true;
  }

  @override
  Future<void> send(Map<String, Object?> document) async {
    sent.add(document);
    if (breaksOnCommand && document['type'] == 'commandSubmit') {
      breaksOnCommand = false;
      throw Exception('linea caduta durante l\'invio');
    }
    if (document['type'] == 'commandLookup') {
      final commandId = document['commandId']! as String;
      _deliver(
        CommandLookupResultMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'hub.c3.lookup',
            type: 'commandLookupResult',
          ),
          commandId: commandId,
          foundReceipt: kept[commandId],
        ).toJson(),
      );
      return;
    }
    if (document['type'] != 'streamOpen') return;
    final correlationId = document['id'] as String?;
    final cursor = document['cursor'] as String?;
    if (resyncOnNextCursor && cursor != null) {
      resyncOnNextCursor = false;
      _deliver(
        ResyncRequiredMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'hub.c3.resync',
            type: 'resyncRequired',
            correlationId: correlationId,
          ),
          reason: ResyncReason.invalidCursor,
        ).toJson(),
      );
      return;
    }
    if (cursor == null) {
      _deliver(_snapshot(correlationId, events));
      return;
    }
    _deliver(
      StreamResumedMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.c3.resumed',
          type: 'streamResumed',
          correlationId: correlationId,
        ),
        cursor: cursor,
        upToDate: true,
      ).toJson(),
    );
  }

  @override
  Future<Map<String, Object?>?> receive() {
    if (_buffer.isNotEmpty) {
      return Future<Map<String, Object?>?>.value(_buffer.removeAt(0));
    }
    final receiver = Completer<Map<String, Object?>?>();
    _pendingReceiver = receiver;
    return receiver.future;
  }

  @override
  Future<void> close() async {
    _connected = false;
    final receiver = _pendingReceiver;
    _pendingReceiver = null;
    if (receiver != null && !receiver.isCompleted) receiver.complete(null);
  }

  void push(ProtocolMessage message) => _deliver(message.toJson());

  /// Simula una caduta del trasporto durante la ricezione: il client
  /// programma la riconnessione automatica con il backoff.
  void failPendingReceive() {
    final receiver = _pendingReceiver;
    if (receiver != null && !receiver.isCompleted) {
      _pendingReceiver = null;
      receiver.completeError(Exception('caduta simulata'));
    }
  }

  void _deliver(Map<String, Object?> document) {
    final receiver = _pendingReceiver;
    if (receiver != null && !receiver.isCompleted) {
      _pendingReceiver = null;
      receiver.complete(document);
      return;
    }
    _buffer.add(document);
  }

  Iterable<Map<String, Object?>> get commands =>
      sent.where((doc) => doc['type'] == 'commandSubmit');
}

/// Gate finto: registra ogni chiamata e restituisce l'esito scelto.
DeviceUnlock _unlock({
  bool success = true,
  Object? error,
  List<String>? calls,
}) =>
    DeviceUnlock(
      authenticate: ({
        required String localizedReason,
        required bool biometricOnly,
      }) async {
        calls?.add('$localizedReason|$biometricOnly');
        if (error != null) throw error;
        return success;
      },
    );

Future<void> _waitFor(
  ProviderContainer container,
  bool Function(TotumState) predicate, {
  String? because,
}) async {
  final watch = Stopwatch()..start();
  while (!predicate(container.read(totumProvider))) {
    if (watch.elapsed > const Duration(seconds: 8)) {
      fail(
        'condizione non raggiunta${because == null ? '' : ' ($because)'}: '
        'stato=${container.read(totumProvider).connectionState}',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

ProviderContainer _container(
  _C3Channel channel, {
  DeviceUnlock? unlock,
  int Function()? clock,
}) {
  return ProviderContainer(
    overrides: [
      totumTransportProvider.overrideWithValue(channel),
      if (unlock != null) deviceUnlockProvider.overrideWithValue(unlock),
      if (clock != null) commandClockProvider.overrideWithValue(clock),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
    ],
  );
}

Future<ProviderContainer> _streaming(
  ProviderContainer container,
) async {
  container.read(totumProvider);
  await _waitFor(
    container,
    (st) => st.connectionState == ConnectionLifecycleState.streaming,
    because: 'snapshot iniziale',
  );
  return container;
}

void main() {
  test('C3-P01: senza grant la decisione resta spenta con il motivo dei permessi',
      () async {
    final channel = _C3Channel(
      events: [_session(), _approval()],
      grants: const ControllerGrantConfig(
        destinations: <String>{'project:altro'},
        allowedKinds: <RequestKind>{RequestKind.approval},
        maxClass: RiskClass.medium,
      ),
    );
    final container = _container(channel);
    addTearDown(container.dispose);
    await _streaming(container);

    final session = container.read(totumProvider).sessions.single;
    expect(session.canApprove, isFalse);
    expect(
      session.approveUnavailableReason?.text(itL10n),
      'Questo telefono non ha il permesso per questa sessione.',
    );
  });

  test('C3-P01: classe oltre il grant e tipo non concesso hanno i loro motivi',
      () async {
    final overClass = _C3Channel(
      events: [_session(), _approval(risk: RiskClass.high)],
      grants: const ControllerGrantConfig(
        destinations: <String>{'hub'},
        allowedKinds: <RequestKind>{RequestKind.approval},
        maxClass: RiskClass.medium,
      ),
    );
    final classContainer = _container(overClass);
    addTearDown(classContainer.dispose);
    await _streaming(classContainer);
    expect(
      classContainer.read(totumProvider).sessions.single.approveUnavailableReason?.text(itL10n),
      'Rischio troppo alto per i permessi di questo telefono.',
    );

    final noKind = _C3Channel(
      events: [_session(), _approval(risk: RiskClass.medium)],
      grants: const ControllerGrantConfig(
        destinations: <String>{'hub'},
        allowedKinds: <RequestKind>{RequestKind.input},
        maxClass: RiskClass.high,
      ),
    );
    final kindContainer = _container(noKind);
    addTearDown(kindContainer.dispose);
    await _streaming(kindContainer);
    expect(
      kindContainer.read(totumProvider).sessions.single.approveUnavailableReason?.text(itL10n),
      'Questo telefono non può autorizzare le azioni degli agenti.',
    );
  });

  test('C3-P02: approve e reject legano revisione, impronta, conferma e 60 s',
      () async {
    const now = 1800000000000;
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel, clock: () => now);
    addTearDown(container.dispose);
    await _streaming(container);

    await container.read(totumProvider.notifier).decide(
          _sessionId,
          'approve',
          confirmed: true,
        );
    final approve = channel.commands.single;
    expect(approve['sessionId'], _sessionId);
    expect(approve['expiresAtUnixMs'], now + 60000);
    final approveBody = approve['command'] as Map<String, Object?>;
    expect(approveBody['kind'], 'approve');
    expect(approveBody['requestId'], _requestId);
    expect(approveBody['requestRevision'], 2);
    expect(approveBody['actionDigest'], _digest);
    expect(approveBody['confirmed'], isTrue);

    await container.read(totumProvider.notifier).decide(
          _sessionId,
          'reject',
          reason: 'procedura non approvata',
        );
    final commands = channel.commands.toList();
    expect(commands, hasLength(2));
    final reject = commands.last;
    expect(reject['commandId'], isNot(commands.first['commandId']));
    expect(reject['expiresAtUnixMs'], now + 60000);
    final rejectBody = reject['command'] as Map<String, Object?>;
    expect(rejectBody['kind'], 'reject');
    expect(rejectBody['reason'], 'procedura non approvata');
    expect(rejectBody['requestRevision'], 2);
  });

  test('C3-P03: reply invia il testo; una richiesta non decidibile non parte',
      () async {
    final channel = _C3Channel(
      events: [
        _session(state: ProtocolSessionState.input),
        _input(),
      ],
    );
    final container = _container(channel);
    addTearDown(container.dispose);
    await _streaming(container);

    await container.read(totumProvider.notifier).reply(_sessionId, '  Sì  ');
    final body =
        channel.commands.single['command'] as Map<String, Object?>;
    expect(body['kind'], 'reply');
    expect(body['text'], 'Sì');
    expect(body['requestRevision'], 1);

    await container.read(totumProvider.notifier).reply(_sessionId, '   ');
    expect(channel.commands, hasLength(1));
  });

  test('C3-P04: alreadyResolved è una spiegazione; staleRevision e scadenza no',
      () async {
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel);
    addTearDown(container.dispose);
    await _streaming(container);

    await container.read(totumProvider.notifier).decide(
          _sessionId,
          'approve',
          confirmed: true,
        );
    final commandId = channel.commands.single['commandId'] as String;

    channel.push(
      CommandReceiptMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.c3.receipt.1',
          type: 'commandReceipt',
        ),
        receipt: CommandReceiptBody(
          commandId: commandId,
          state: CommandState.rejected,
          error: const ProtocolError(
            code: ProtocolErrorCode.alreadyResolved,
            retryable: false,
          ),
        ),
      ),
    );
    await _waitFor(
      container,
      (st) => st.sessions.single.lastCommandNotice?.errorCode ==
          ProtocolErrorCode.alreadyResolved,
      because: 'ricevuta alreadyResolved',
    );
    final resolved = container.read(totumProvider).sessions.single;
    expect(resolved.lastCommandNotice!.isError, isFalse);
    expect(resolved.lastCommandNotice!.isUncertain, isFalse);
    // Il codice tecnico sta nel suo campo: il titolo parla di una richiesta
    // già chiusa.
    expect(resolved.lastCommandNotice!.message.code, 'alreadyResolved');
    expect(resolved.lastCommandNotice!.message.title(itL10n), 'Richiesta già chiusa.');
    expect(channel.commands, hasLength(1));

    // Una decisione già chiusa non riparte alla riconnessione.
    await container.read(totumProvider.notifier).reconnect();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(channel.commands, hasLength(1));

    channel.push(
      CommandReceiptMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.c3.receipt.2',
          type: 'commandReceipt',
        ),
        receipt: CommandReceiptBody(
          commandId: commandId,
          state: CommandState.expired,
          error: const ProtocolError(
            code: ProtocolErrorCode.requestExpired,
            retryable: false,
          ),
        ),
      ),
    );
    await _waitFor(
      container,
      (st) => st.sessions.single.lastCommandNotice?.state ==
          CommandState.expired,
      because: 'ricevuta expired',
    );
    expect(
      container.read(totumProvider).sessions.single.lastCommandNotice!.isError,
      isTrue,
    );
    expect(channel.commands, hasLength(1));
  });

  test('C3-P06/P08: lo sblocco vale per singolo comando e solo per classe alta',
      () async {
    final calls = <String>[];
    final channel = _C3Channel(
      events: [_session(), _approval(risk: RiskClass.high)],
    );
    final container = _container(channel, unlock: _unlock(calls: calls));
    addTearDown(container.dispose);
    await _streaming(container);

    final notifier = container.read(totumProvider.notifier);
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    expect(calls, ['Conferma che sei tu|true']);
    expect(channel.commands, hasLength(1));

    // Rifiutare non chiede lo sblocco (AD-077).
    await notifier.decide(_sessionId, 'reject', confirmed: true);
    expect(calls, hasLength(1));
    expect(channel.commands, hasLength(2));
  });

  test('AD-077: una lettura si approva con un tocco; se l\'hub non è più '
      'd\'accordo tornano tutti i passi', () async {
    final calls = <String>[];
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel, unlock: _unlock(calls: calls));
    addTearDown(container.dispose);
    await _streaming(container);
    final notifier = container.read(totumProvider.notifier);
    await notifier.decide(_sessionId, 'approve');
    expect(calls, isEmpty);
    final command = channel.commands.single;
    expect((command['command'] as Map<String, Object?>)['confirmed'], isFalse);

    channel.push(
      CommandReceiptMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.ad077.receipt',
          type: 'commandReceipt',
        ),
        receipt: CommandReceiptBody(
          commandId: command['commandId'] as String,
          state: CommandState.rejected,
          error: const ProtocolError(
            code: ProtocolErrorCode.confirmationRequired,
            retryable: true,
          ),
        ),
      ),
    );
    await _waitFor(
      container,
      (st) => st.sessions.single.request?.sensitive ?? false,
      because: 'la richiesta torna delicata',
    );
    await notifier.decide(_sessionId, 'approve');
    expect(container.read(totumProvider).sheet, isA<ConfirmSheet>());
    expect(channel.commands, hasLength(1));
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    expect(calls, hasLength(1));
    expect(channel.commands, hasLength(2));
  });

  test('AD-077: solo il rischio basso salta i passi, qualunque cosa dica '
      'l\'agente', () async {
    for (final (risk, reported) in <(RiskClass, RiskClass)>[
      (RiskClass.medium, RiskClass.medium),
      (RiskClass.high, RiskClass.low),
    ]) {
      final calls = <String>[];
      final channel = _C3Channel(
        events: [_session(), _approval(risk: risk, reportedRisk: reported)],
      );
      final container = _container(channel, unlock: _unlock(calls: calls));
      addTearDown(container.dispose);
      await _streaming(container);
      final notifier = container.read(totumProvider.notifier);
      await notifier.decide(_sessionId, 'approve');
      expect(container.read(totumProvider).sheet, isA<ConfirmSheet>());
      expect(channel.commands, isEmpty);
      await notifier.decide(_sessionId, 'approve', confirmed: true);
      expect(calls, hasLength(1), reason: '$risk, detto $reported');
      expect(channel.commands, hasLength(1));
    }
  });

  test('AD-077: rifiutare è un tocco, anche a rischio alto', () async {
    final calls = <String>[];
    final channel = _C3Channel(
      events: [_session(), _approval(risk: RiskClass.high)],
    );
    final container = _container(channel, unlock: _unlock(calls: calls));
    addTearDown(container.dispose);
    await _streaming(container);
    await container.read(totumProvider.notifier).decide(_sessionId, 'reject');
    expect(calls, isEmpty);
    expect(container.read(totumProvider).sheet, isNull);
    final body = channel.commands.single['command'] as Map<String, Object?>;
    expect(body['kind'], 'reject');
    // Il tocco su «Rifiuta» è la conferma che l'hub chiede.
    expect(body['confirmed'], isTrue);
  });

  test('C3-P06: una richiesta a classe bassa non chiede lo sblocco', () async {
    final calls = <String>[];
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(
      channel,
      unlock: _unlock(error: Exception('non deve essere chiamato'), calls: calls),
    );
    addTearDown(container.dispose);
    await _streaming(container);

    await container.read(totumProvider.notifier).decide(
          _sessionId,
          'approve',
          confirmed: true,
        );
    expect(calls, isEmpty);
    expect(channel.commands, hasLength(1));
  });

  test('C3-P06: una classe assente è trattata come alta e chiede lo sblocco',
      () async {
    final calls = <String>[];
    final channel = _C3Channel(
      events: [
        _session(),
        _approval(risk: RiskClass.high, reported: false),
      ],
    );
    final container = _container(channel, unlock: _unlock(calls: calls));
    addTearDown(container.dispose);
    await _streaming(container);

    await container.read(totumProvider.notifier).decide(
          _sessionId,
          'approve',
          confirmed: true,
        );
    expect(calls, hasLength(1));
    expect(channel.commands, hasLength(1));
  });

  test('C3-P07: annullamento non invia e non avvisa; guasto blocca con messaggio',
      () async {
    final cancelChannel = _C3Channel(
      events: [_session(), _approval(risk: RiskClass.high)],
    );
    final cancelContainer = _container(
      cancelChannel,
      unlock: _unlock(success: false),
    );
    addTearDown(cancelContainer.dispose);
    await _streaming(cancelContainer);

    await cancelContainer.read(totumProvider.notifier).decide(
          _sessionId,
          'approve',
          confirmed: true,
        );
    expect(cancelChannel.commands, isEmpty);
    final cancelled = cancelContainer.read(totumProvider);
    expect(cancelled.toast, isNull);
    expect(cancelled.sessions.single.lastCommandNotice, isNull);

    final faultChannel = _C3Channel(
      events: [_session(), _approval(risk: RiskClass.high)],
    );
    final faultContainer = _container(
      faultChannel,
      unlock: _unlock(
        error: LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricHardware,
        ),
      ),
    );
    addTearDown(faultContainer.dispose);
    await _streaming(faultContainer);

    await faultContainer.read(totumProvider.notifier).decide(
          _sessionId,
          'approve',
          confirmed: true,
        );
    expect(faultChannel.commands, isEmpty);
    final blocked = faultContainer.read(totumProvider);
    expect(
      blocked.sessions.single.lastCommandNotice!.message,
      decisionUnlockUnavailableMessage,
    );
    expect(blocked.sessions.single.lastCommandNotice!.isError, isTrue);
    expect(blocked.toast?.isError, isTrue);
  });

  test('C3-P05: alla riconnessione il comando non risolto riparte con lo stesso id',
      () async {
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel);
    addTearDown(container.dispose);
    await _streaming(container);

    final notifier = container.read(totumProvider.notifier);
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    final first = channel.commands.single;

    channel.push(
      CommandReceiptMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.c3.receipt.accepted',
          type: 'commandReceipt',
        ),
        receipt: CommandReceiptBody(
          commandId: first['commandId'] as String,
          state: CommandState.accepted,
        ),
      ),
    );
    await _waitFor(
      container,
      (st) => st.sessions.single.lastCommandNotice?.state ==
          CommandState.accepted,
      because: 'ricevuta accepted',
    );

    await notifier.reconnect();
    await _waitFor(
      container,
      (_) => channel.commands.length == 2,
      because: 'reinvio idempotente',
    );
    final resent = channel.commands.last;
    expect(resent['commandId'], first['commandId']);
    expect(resent['expiresAtUnixMs'], first['expiresAtUnixMs']);
    expect(resent['command'], first['command']);

    channel.push(
      CommandReceiptMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.c3.receipt.done',
          type: 'commandReceipt',
        ),
        receipt: CommandReceiptBody(
          commandId: first['commandId'] as String,
          state: CommandState.succeeded,
          outcome: const OperationSucceeded(),
        ),
      ),
    );
    await _waitFor(
      container,
      (st) => st.sessions.single.lastCommandNotice?.state ==
          CommandState.succeeded,
      because: 'ricevuta succeeded',
    );

    await notifier.reconnect();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(channel.commands, hasLength(2));
  });

  test('C3-P05: la riconnessione automatica reinvia il comando non risolto',
      () async {
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel);
    addTearDown(container.dispose);
    await _streaming(container);

    await container.read(totumProvider.notifier).decide(
          _sessionId,
          'approve',
          confirmed: true,
        );
    final first = channel.commands.single;

    channel.failPendingReceive();
    await _waitFor(
      container,
      (_) => channel.commands.length == 2,
      because: 'reinvio dopo il backoff',
    );
    final resent = channel.commands.last;
    expect(resent['commandId'], first['commandId']);
    expect(resent['expiresAtUnixMs'], first['expiresAtUnixMs']);
    expect(resent['command'], first['command']);
  });

  test('C3-P09: un comando in coda oltre la scadenza non viene reinviato',
      () async {
    var now = 1800000000000;
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel, clock: () => now);
    addTearDown(container.dispose);
    await _streaming(container);

    final notifier = container.read(totumProvider.notifier);
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    expect(channel.commands, hasLength(1));

    now += commandTimeToLive.inMilliseconds + 1000;
    await notifier.reconnect();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(channel.commands, hasLength(1));
    final notice = container.read(totumProvider).sessions.single
        .lastCommandNotice!;
    expect(notice.state, CommandState.expired);
    expect(notice.isError, isTrue);
  });

  test('AD-104: scaduto mentre la linea era giù, ma arrivato: lo dice il computer',
      () async {
    var now = 1800000000000;
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel, clock: () => now);
    addTearDown(container.dispose);
    await _streaming(container);

    final notifier = container.read(totumProvider.notifier);
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    final commandId = channel.commands.single['commandId']! as String;
    channel.kept[commandId] = CommandReceiptBody(
      commandId: commandId,
      state: CommandState.succeeded,
      outcome: const OperationSucceeded(),
    );

    now += commandTimeToLive.inMilliseconds + 1000;
    await notifier.reconnect();
    await _waitFor(
      container,
      (st) => st.sessions.single.lastCommandNotice?.state ==
          CommandState.succeeded,
      because: 'la ricevuta conservata',
    );
    expect(channel.commands, hasLength(1));
  });

  test('AD-104: la linea cade durante l\'invio e si preme ancora: è lo stesso '
      'comando', () async {
    final channel = _C3Channel(events: [_session(), _approval()])
      ..breaksOnCommand = true;
    final container = _container(channel);
    addTearDown(container.dispose);
    await _streaming(container);

    final notifier = container.read(totumProvider.notifier);
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    expect(channel.commands, hasLength(2));
    expect(channel.commands.map((doc) => doc['commandId']).toSet(), hasLength(1));

    // Una volta che il computer ha risposto, la stessa frase è un'altra.
    final first = channel.commands.first['commandId']! as String;
    channel.push(
      CommandReceiptMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.c3.receipt.accepted',
          type: 'commandReceipt',
        ),
        receipt: CommandReceiptBody(
          commandId: first,
          state: CommandState.accepted,
        ),
      ),
    );
    await _waitFor(
      container,
      (st) => st.sessions.single.lastCommandNotice?.state ==
          CommandState.accepted,
    );
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    expect(channel.commands.last['commandId'], isNot(first));
  });

  test('C3-P10: dopo una risincronizzazione non riparte una decisione già chiusa',
      () async {
    final channel = _C3Channel(events: [_session(), _approval()]);
    final container = _container(channel);
    addTearDown(container.dispose);
    await _streaming(container);

    final notifier = container.read(totumProvider.notifier);
    await notifier.decide(_sessionId, 'approve', confirmed: true);
    expect(channel.commands, hasLength(1));

    channel.resyncOnNextCursor = true;
    await notifier.reconnect();
    await _waitFor(
      container,
      (st) => st.lastResyncReason == ResyncReason.invalidCursor,
      because: 'risincronizzazione richiesta',
    );
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.streaming,
      because: 'snapshot dopo la risincronizzazione',
    );
    await Future<void>.delayed(const Duration(milliseconds: 80));

    // Il cursore non era valido: il comando non è stato reinviato alla cieca
    // e lo snapshot fresco ha azzerato la coda.
    expect(channel.commands, hasLength(1));

    await notifier.reconnect();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(channel.commands, hasLength(1));
  });
}
