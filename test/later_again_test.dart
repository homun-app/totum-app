// Una richiesta uguale che torna con un altro identificativo: finché l'agente
// non si è mosso, «Più tardi» resta e il telefono non avvisa di nuovo.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/later_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/fake_notification_center.dart';
import 'support/fake_secure_records.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const String _id = 's.qoder';
const String _same =
    'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';
const String _other =
    '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

final class _Phone {
  _Phone(this.tester, this.hub, this.container, this.center);

  final WidgetTester tester;
  final ScenarioHub hub;
  final ProviderContainer container;
  final FakeNotificationCenter center;
  static DateTime now = DateTime(2026, 12, 29, 23, 6);

  static Future<_Phone> open(
    WidgetTester tester, {
    FakeSecureRecords? records,
  }) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final center = FakeNotificationCenter();
    final container = await pumpHome(
      tester,
      size: modeWindows[MobileMode.full]!,
      transport: CountingChannel(FixtureChannel(hub.transport)),
      overrides: <Override>[
        commandClockProvider.overrideWithValue(
          () => now.millisecondsSinceEpoch,
        ),
        notificationCenterProvider.overrideWithValue(center),
        laterStoreProvider.overrideWithValue(
          LaterStore(records: records ?? FakeSecureRecords()),
        ),
      ],
    );
    return _Phone(tester, hub, container, center);
  }

  Session get only => container.read(totumProvider).sessions.single;
  TotumNotifier get notifier => container.read(totumProvider.notifier);

  Envelope _envelope(ProtocolMessageType type) => Envelope(
    surface: ApiSurface.controller,
    version: ProtocolVersion.v1_0,
    id: 'test.${type.wireName}',
    type: type.wireName,
  );

  void request(String id, RequestState state, {String digest = _same}) =>
      hub.publishRequest(
        RequestUpdateMessage(
          envelope: _envelope(ProtocolMessageType.requestUpdate),
          request: RequestDescriptor(
            requestId: id,
            sessionId: _id,
            sessionRevision: 1,
            kind: RequestKind.input,
            action: StructuredAction(
              description: 'La sessione attende un messaggio',
              digest: digest,
            ),
            risk: RiskClass.high,
            riskBasis: RiskBasis.absent,
          ),
          state: state,
          revision: 1,
        ),
      );

  void moved(int? at) => hub.transport.emitProtocolMessage(
    SessionTextsMessage(
      envelope: _envelope(ProtocolMessageType.sessionTexts),
      sessions: <SessionText>[
        SessionText(sessionId: _id, title: 'Prova', activeAtUnixMs: at),
      ],
    ),
  );

  /// Una chat di Qoder ferma, che aspetta un messaggio con la richiesta [id].
  Future<void> waits(String id, {int? movedAt = 100}) async {
    hub.publishSession(
      const SessionView(
        sessionId: _id,
        productId: 'qoder-cli',
        projectId: 'proj.alpha',
        revision: 1,
        mode: SessionMode.managed,
        state: ProtocolSessionState.input,
        capabilities: <String>['readStatus', 'receiveInput', 'reply'],
      ),
    );
    moved(movedAt);
    request(id, RequestState.pending);
    await settle(tester);
  }

  /// La richiesta [old] scade e ne nasce un'altra.
  Future<void> again(String old, String next, {String digest = _same}) async {
    request(old, RequestState.expired);
    await settle(tester);
    request(next, RequestState.pending, digest: digest);
    await settle(tester);
  }

  Future<void> tomorrowAtNine() async {
    notifier.setAside(_id, until: DateTime(2026, 12, 30, 9));
    await settle(tester);
  }

  void pocket() => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.paused);

  Future<void> close() async {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await closeHome(tester, container);
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => _Phone.now = DateTime(2026, 12, 29, 23, 6));

  testWidgets('la stessa richiesta rinasce ogni cinque minuti: resta da parte, '
      'non avvisa, e alle 9 suona una volta sola', (tester) async {
    final phone = await _Phone.open(tester);
    await phone.waits('acp.r.1');
    await phone.tomorrowAtNine();
    phone.pocket();
    for (var n = 1; n < 6; n++) {
      _Phone.now = _Phone.now.add(const Duration(minutes: 5));
      await phone.again('acp.r.$n', 'acp.r.${n + 1}');
      expect(phone.only.setAside, isNotNull, reason: 'dopo la $n');
    }
    expect(phone.center.shown, isEmpty);
    expect(
      phone.center.reminders.values.single.at,
      DateTime(2026, 12, 30, 9),
    );

    final left = DateTime(2026, 12, 30, 9).difference(
      DateTime(2026, 12, 29, 23, 6),
    );
    _Phone.now = DateTime(2026, 12, 30, 9);
    await tester.pump(left);
    await settle(tester);
    expect(phone.center.rung, hasLength(1));
    expect(phone.center.shown, isEmpty);
    expect(phone.only.needsPerson, isTrue);
    await phone.close();
  });

  testWidgets('se intanto l\'agente si è mosso la domanda è nuova, e avvisa', (
    tester,
  ) async {
    final phone = await _Phone.open(tester);
    await phone.waits('acp.r.1');
    await phone.tomorrowAtNine();
    phone.pocket();
    // La richiesta può arrivare prima dell'ora dell'agente.
    await phone.again('acp.r.1', 'acp.r.2');
    phone.moved(200);
    await settle(tester);
    expect(phone.only.setAside, isNull);
    expect(phone.center.shown, hasLength(1));
    await phone.close();
  });

  testWidgets('se l\'agente non dice quando si è mosso, nel dubbio avvisa', (
    tester,
  ) async {
    final phone = await _Phone.open(tester);
    await phone.waits('acp.r.1', movedAt: null);
    await phone.tomorrowAtNine();
    phone.pocket();
    // La stessa richiesta resta da parte: qui non c'è nessun dubbio.
    phone.request('acp.r.1', RequestState.pending);
    await settle(tester);
    expect(phone.only.setAside, isNotNull);
    expect(phone.center.shown, isEmpty);
    await phone.again('acp.r.1', 'acp.r.2');
    expect(phone.only.setAside, isNull);
    expect(phone.center.shown, hasLength(1));
    await phone.close();
  });

  testWidgets('se chiede un\'altra cosa avvisa', (tester) async {
    final phone = await _Phone.open(tester);
    await phone.waits('acp.r.1');
    await phone.tomorrowAtNine();
    phone.pocket();
    await phone.again('acp.r.1', 'acp.r.2', digest: _other);
    expect(phone.only.setAside, isNull);
    expect(phone.center.shown, hasLength(1));
    await phone.close();
  });

  testWidgets('vale anche se l\'app si è riavviata, e non avvisa di ciò che è '
      'da parte', (tester) async {
    final records = FakeSecureRecords();
    final before = await _Phone.open(tester, records: records);
    await before.waits('acp.r.1');
    await before.tomorrowAtNine();
    await before.close();

    final after = await _Phone.open(tester, records: records);
    after.pocket();
    await after.waits('acp.r.2');
    expect(after.only.setAside, isNotNull);
    expect(after.center.shown, isEmpty);
    await after.close();
  });
}
