import 'dart:async';

import 'package:flutter/material.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/session_mapping.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/notifications/notification_controller.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

import '../support/fake_notification_center.dart';
import '../support/fake_secure_records.dart';
import '../support/fixture_channel.dart';
import '../support/scene.dart' show sceneEnvelope;
import 'package:totum_flutter/state/new_devices.dart';
import 'package:totum_flutter/state/quiet_line.dart';
import '../support/home_harness.dart'
    show FailingChannel, pairedRecords, settle, waitFor;
import '../support/language_harness.dart';
import 'package:totum_flutter/models/models.dart' show DetailSheet, NoticeKind;
import 'package:totum_flutter/state/app_settings.dart';

const _canary = 'CANARY-TB15-notifiche-9c1d4e';

const _digest =
    'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';

final Expando<bool> _disposed = Expando<bool>();

/// Chiude un contenitore una volta sola: una prova può chiuderlo prima della
/// fine, quando lo store ha un timer in corso.
void _dispose(ProviderContainer container) {
  if (_disposed[container] == true) return;
  _disposed[container] = true;
  container.dispose();
}

/// Il palcoscenico di una prova: il contenitore, il telefono finto e l'hub.
final class _Rig {
  const _Rig(this.container, this.phone, this.hub);

  final ProviderContainer container;
  final FakeNotificationCenter phone;
  final ScenarioHub hub;

  TotumNotifier get store => container.read(totumProvider.notifier);
  TotumState get state => container.read(totumProvider);
  NotificationsState get notifications => container.read(notificationsProvider);
}

/// Attende una condizione facendo avanzare il tempo finto, come il resto
/// delle prove dell'interfaccia: l'hub sintetico e lo store vivono lì.
Future<void> _until(
  WidgetTester tester,
  bool Function() ready, {
  required String because,
}) =>
    waitFor(tester, ready, because: because);

/// La persona sceglie di che cosa essere avvisata.
Future<void> _want(_Rig rig, Set<NoticeKind> kinds) => rig.container
    .read(appSettingsProvider.notifier)
    .change((settings) => settings.copyWith(notices: kinds));

/// La persona lascia l'app (schermo spento, un'altra app).
Future<void> _toBackground(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  await settle(tester);
}

/// La persona riapre l'app.
Future<void> _toForeground(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await settle(tester);
}

/// La sessione [sessionId] ha una richiesta in attesa.
bool Function() _awaits(_Rig rig, String sessionId) => () => rig
    .state
    .sessions
    .any((s) => s.id == sessionId && s.awaiting.isNotEmpty);

/// Pubblica dal vivo una richiesta di input, con dentro il canarino.
void _raiseInput(ScenarioHub hub) {
  hub.publishSession(
    const SessionView(
      sessionId: 'totum.session.input',
      productId: 'gemini-cli',
      projectId: 'prj.5e1d9c4b7a3028f6',
      revision: 1,
      mode: SessionMode.managed,
      state: ProtocolSessionState.input,
      capabilities: <String>['readStatus', 'receiveInput', 'reply'],
    ),
  );
  hub.publishRequest(
    const RequestUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.test.input.1',
        type: 'requestUpdate',
      ),
      request: RequestDescriptor(
        requestId: 'req.input.1',
        sessionId: 'totum.session.input',
        sessionRevision: 1,
        kind: RequestKind.input,
        action: StructuredAction(
          description: 'Domanda con segreto $_canary',
          digest: _digest,
        ),
        risk: RiskClass.low,
        riskBasis: RiskBasis.reported,
        reportedRisk: RiskClass.low,
      ),
      state: RequestState.pending,
      revision: 1,
    ),
  );
}

/// Chiude dal vivo la richiesta di input: non aspetta più nulla.
void _resolveInput(ScenarioHub hub) {
  hub.publishRequest(
    const RequestUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.test.input.2',
        type: 'requestUpdate',
      ),
      request: RequestDescriptor(
        requestId: 'req.input.1',
        sessionId: 'totum.session.input',
        sessionRevision: 1,
        kind: RequestKind.input,
        action: StructuredAction(
          description: 'Domanda con segreto $_canary',
          digest: _digest,
        ),
        risk: RiskClass.low,
        riskBasis: RiskBasis.reported,
        reportedRisk: RiskClass.low,
      ),
      state: RequestState.decided,
      revision: 1,
    ),
  );
}

/// Apre l'app con l'hub sintetico visto come canale reale («Mac di casa») e il
/// telefono finto, a stream aperto e col permesso letto dal telefono.
Future<_Rig> _open(
  WidgetTester tester, {
  ScenarioHub? hub,
  FakeNotificationCenter? phone,
  TotumTransport? transport,
  bool paired = true,
  bool streaming = true,
  List<Override> overrides = const <Override>[],
}) async {
  final scenario = hub ?? ScenarioHub(journal: const <ProtocolMessage>[]);
  final fake = phone ?? FakeNotificationCenter();
  final container = ProviderContainer(
    overrides: <Override>[
      totumTransportProvider.overrideWithValue(
        transport ?? FixtureChannel(scenario.transport),
      ),
      notificationCenterProvider.overrideWithValue(fake),
      appSettingsStoreProvider.overrideWithValue(
        AppSettingsStore(records: FakeSecureRecords()),
      ),
      if (paired)
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: pairedRecords()),
        ),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
      ...overrides,
    ],
  );
  addTearDown(() => _dispose(container));
  addTearDown(scenario.transport.close);
  // Le prove lasciano il telefono com'era.
  addTearDown(
    () => tester.binding.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    ),
  );
  await _until(
    tester,
    () =>
        container.read(notificationsProvider).authorization !=
        NotificationAuthorization.unknown &&
        (!streaming ||
            container.read(totumProvider).connectionState ==
                ConnectionLifecycleState.streaming),
    because: 'stream aperto e permesso letto dal telefono',
  );
  return _Rig(container, fake, scenario);
}

/// Tutto ciò che è passato al telefono, in una sola stringa.
String _passed(FakeNotificationCenter phone) => phone.shown
    .map((shown) => '${shown.title} ${shown.body}')
    .join('\n');

List<Matcher> get _noSecrets => <Matcher>[
  contains(_canary), // il testo della richiesta
  contains('totum.session'), // le sessioni
  contains('req.'), // le richieste
  contains('claude'), // l'agente
  contains('codex'),
  contains('gemini'),
  contains('Mac di casa'), // il computer
  contains('proj.'), // il progetto
  contains('prj.'),
  contains('Domanda'),
];

void main() {
  testWidgets('un dispositivo nuovo si dice sempre, senza il suo nome', (
    tester,
  ) async {
    final rig = await _open(
      tester,
      overrides: <Override>[
        knownDevicesStoreProvider.overrideWithValue(
          CustodyKnownDevicesStore(records: FakeSecureRecords()),
        ),
      ],
    );
    void list(List<String> ids) => rig.hub.transport.emitProtocolMessage(
          DevicesMessage(
            envelope: sceneEnvelope(ProtocolMessageType.devices),
            devices: <AssociatedDevice>[
              for (final id in ids)
                AssociatedDevice(id: id, name: 'nome $id $_canary'),
            ],
          ),
        );
    await _want(rig, const <NoticeKind>{});
    list(<String>['a']);
    await _toBackground(tester);
    expect(rig.phone.rung, isEmpty);
    list(<String>['a', 'b']);
    await settle(tester);
    expect(rig.phone.rung, <int, String>{
      newDeviceSlot: 'Un nuovo dispositivo può comandare i tuoi agenti',
    });
    rig.phone.rung.clear();
    list(<String>['a', 'b']);
    await settle(tester);
    expect(rig.phone.rung, isEmpty);
    await _toForeground(tester);
    expect(rig.container.read(newDevicesProvider), hasLength(1));
    _dispose(rig.container);
  });

  testWidgets('il computer che va in stop si dice solo con un agente al lavoro', (
    tester,
  ) async {
    final rig = await _open(tester);
    Future<void> hear(HubRest rest) async {
      rig.hub.transport.emitProtocolMessage(
        HubRestMessage(
          envelope: sceneEnvelope(ProtocolMessageType.hubRest),
          rest: rest,
        ),
      );
      await settle(tester);
    }

    Future<void> session(ProtocolSessionState state) async {
      rig.hub.publishSession(
        SessionView(
          sessionId: 'totum.session.riposo',
          productId: 'gemini-cli',
          projectId: 'prj.5e1d9c4b7a3028f6',
          revision: state == ProtocolSessionState.working ? 2 : 1,
          mode: SessionMode.managed,
          state: state,
          capabilities: const <String>['readStatus'],
        ),
      );
      await settle(tester);
    }

    await session(ProtocolSessionState.completed);
    await _toBackground(tester);
    await hear(HubRest.sleeping);
    expect(rig.phone.rung.keys, isNot(contains(restSlot)));
    await hear(HubRest.awake);
    await session(ProtocolSessionState.working);
    await hear(HubRest.lowBattery);
    expect(rig.phone.rung[restSlot], contains('poca batteria'));
    await hear(HubRest.sleeping);
    expect(rig.phone.rung[restSlot], contains('in stop con un agente al lavoro'));
    await _toForeground(tester);
    _dispose(rig.container);
  });

  testWidgets('il computer senza la copia dei dati si dice una volta, e si toglie', (
    tester,
  ) async {
    final rig = await _open(tester);
    Future<void> hear(DataNotSaved? reason) async {
      rig.hub.transport.emitProtocolMessage(
        HubNoticesMessage(
          envelope: sceneEnvelope(ProtocolMessageType.hubNotices),
          dataNotSaved: reason,
        ),
      );
      await settle(tester);
    }

    await _toBackground(tester);
    await hear(null);
    expect(rig.phone.rung.keys, isNot(contains(dataSlot)));
    await hear(DataNotSaved.noSpace);
    expect(rig.phone.rung[dataSlot], contains('Libera spazio'));
    await hear(null);
    expect(rig.phone.rung.keys, isNot(contains(dataSlot)));
    await _toForeground(tester);
    _dispose(rig.container);
  });

  group('TB-15: la notifica non porta contenuti fuori dal processo', () {
    testWidgets('una richiesta nuova in background avvisa con testi fissi', (
      tester,
    ) async {
      final records = pairedRecords(computer: 'Mac di casa');
      final rig = await _open(
        tester,
        paired: false,
        overrides: <Override>[
          channelRepositoryProvider.overrideWithValue(
            DeviceIdentityRepository(records: records),
          ),
        ],
      );
      final writesBefore = records.writes;
      await _toBackground(tester);

      rig.hub.raiseApprovalRequest(
        sessionId: 'totum.session.canary',
        action: 'Azione con segreto $_canary',
        productId: 'claude-code',
        projectId: 'proj.alpha',
      );
      await _until(
        tester,
        () => rig.phone.shown.isNotEmpty,
        because: 'la notifica è arrivata al telefono',
      );

      // Titolo e corpo sono quelli fissi, e nient'altro è passato.
      expect(rig.phone.shown, hasLength(1));
      expect(rig.phone.shown.single.title, 'Totum');
      expect(rig.phone.shown.single.body, itL10n.noticeAuthorization('Claude Code'));
      expect(_passed(rig.phone), isNot(anyOf(_noSecrets)));

      // La custodia non ha saputo nulla: come il resto, tutto resta in memoria.
      await settle(tester);
      expect(records.writes, writesBefore);
      for (final value in records.values.values) {
        expect(value, isNot(contains(_canary)));
        expect(value, isNot(contains('totum.session.canary')));
      }
    });

    testWidgets('una domanda dell\'agente avvisa senza il suo testo', (
      tester,
    ) async {
      final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
      hub.publishSession(
        const SessionView(
          sessionId: 'totum.session.question',
          revision: 1,
          productId: 'opencode',
          projectId: 'prj.5e1d9c4b7a3028f6',
          mode: SessionMode.observed,
          state: ProtocolSessionState.input,
          capabilities: <String>['readStatus'],
        ),
      );
      final rig = await _open(tester, hub: hub);
      await _toBackground(tester);
      hub.transport.emitProtocolMessage(
        const SessionTextsMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'totum.test.texts',
            type: 'sessionTexts',
          ),
          sessions: <SessionText>[
            SessionText(
              sessionId: 'totum.session.question',
              title: 'titolo $_canary',
              lastMessage: 'messaggio $_canary',
              activity: SessionActivity(
                kind: ActivityKind.execute,
                target: 'comando $_canary',
                startedAtUnixMs: 1,
              ),
              questions: <SessionQuestion>[
                SessionQuestion(text: 'Domanda $_canary'),
              ],
            ),
          ],
        ),
      );
      await _until(
        tester,
        () => rig.phone.shown.isNotEmpty,
        because: 'la notifica è arrivata al telefono',
      );
      expect(rig.phone.shown.single.title, 'Totum');
      expect(rig.phone.shown.single.body, itL10n.noticeAnswer('OpenCode'));
      expect(_passed(rig.phone), isNot(anyOf(_noSecrets)));
    });

    testWidgets('fine, errore e permesso visto soltanto avvisano una volta, con '
        'il solo nome dello strumento', (tester) async {
      final rig = await _open(tester);
      var revision = 0;
      void state(ProtocolSessionState state, String product) =>
          rig.hub.publishSession(
            SessionView(
              sessionId: 'totum.session.$product',
              revision: ++revision,
              productId: product,
              projectId: 'prj.5e1d9c4b7a3028f6',
              mode: SessionMode.observed,
              state: state,
              capabilities: const <String>['readStatus'],
            ),
          );
      void texts(String product, {int? repliedAt, String? failure}) =>
          rig.hub.transport.emitProtocolMessage(
            SessionTextsMessage(
              envelope: const Envelope(
                surface: ApiSurface.controller,
                version: ProtocolVersion.v1_0,
                id: 'totum.test.texts',
                type: 'sessionTexts',
              ),
              sessions: <SessionText>[
                SessionText(
                  sessionId: 'totum.session.$product',
                  title: 'titolo $_canary',
                  lastMessage: 'messaggio $_canary',
                  failure: failure,
                  repliedAtUnixMs: repliedAt,
                ),
              ],
            ),
          );
      Future<void> says(String body) => _until(
            tester,
            () => rig.phone.visible?.body == body,
            because: body,
          );
      state(ProtocolSessionState.working, 'opencode');
      state(ProtocolSessionState.working, 'zcode');
      await _toBackground(tester);
      expect(rig.phone.shown, isEmpty);

      final now = DateTime.now().millisecondsSinceEpoch;
      state(ProtocolSessionState.completed, 'opencode');
      texts('opencode', repliedAt: now);
      await says('OpenCode ha finito');
      // Gli stessi testi, rimandati, non avvisano di nuovo.
      texts('opencode', repliedAt: now);
      await settle(tester);
      expect(rig.phone.shown, hasLength(1));

      // Riparte: non è più una novità. Poi si ferma due volte per un errore,
      // e sono due avvisi.
      for (var i = 0; i < 2; i += 1) {
        state(ProtocolSessionState.working, 'opencode');
        await _until(tester, () => rig.phone.visible == null, because: 'tolta');
        state(ProtocolSessionState.error, 'opencode');
        texts('opencode', failure: 'errore $_canary');
        await says('OpenCode si è fermato per un errore');
      }
      state(ProtocolSessionState.working, 'opencode');
      await _until(tester, () => rig.phone.visible == null, because: 'tolta');

      state(ProtocolSessionState.approval, 'zcode');
      await says('ZCode chiede un\'autorizzazione');
      rig.phone.tap();
      await settle(tester);
      expect((rig.state.sheet! as DetailSheet).id, 'totum.session.zcode');
      expect(_passed(rig.phone), isNot(anyOf(_noSecrets)));
    });

    testWidgets('una chat lasciata aperta non è vista da nessuno a telefono '
        'spento: quando finisce lo dice', (tester) async {
      final awake = <int>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        LineAlarm.channel,
        (call) async {
          if (call.method == 'awake') awake.add(call.arguments as int);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          LineAlarm.channel,
          null,
        ),
      );
      final rig = await _open(tester);
      final store = rig.container.read(totumProvider.notifier);
      store.setSheet(const DetailSheet('totum.session.opencode'));
      await tester.pump(const Duration(seconds: 1));
      await _toBackground(tester);
      awake.clear();
      rig.hub.publishSession(
        const SessionView(
          sessionId: 'totum.session.opencode',
          revision: 1,
          productId: 'opencode',
          projectId: 'prj.5e1d9c4b7a3028f6',
          mode: SessionMode.observed,
          state: ProtocolSessionState.completed,
          capabilities: <String>['readStatus'],
        ),
      );
      rig.hub.transport.emitProtocolMessage(
        SessionTextsMessage(
          envelope: const Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'totum.test.texts',
            type: 'sessionTexts',
          ),
          sessions: <SessionText>[
            SessionText(
              sessionId: 'totum.session.opencode',
              repliedAtUnixMs: DateTime.now().millisecondsSinceEpoch,
            ),
          ],
        ),
      );
      await _until(
        tester,
        () => rig.phone.visible?.body == 'OpenCode ha finito',
        because: 'la persona non la sta guardando',
      );
      // Nell'attesa il telefono non si riaddormenta.
      expect(awake, hasLength(1));
      expect(awake.single, greaterThan(finishSettle.inMilliseconds));
      // Tornata sulla chat aperta, l'ha vista.
      await _toForeground(tester);
      await tester.pump(const Duration(seconds: 1));
      open() => rig.container
          .read(totumProvider)
          .sessions
          .firstWhere((now) => now.id == 'totum.session.opencode');
      expect(open().unseenReply, isFalse);
    });

    testWidgets('chi finisce con lavori ancora in corso non ha finito, anche se '
        'il computer lo dice un attimo dopo', (tester) async {
      final rig = await _open(tester);
      final now = DateTime.now().millisecondsSinceEpoch;
      void texts(SessionBackground? left) =>
          rig.hub.transport.emitProtocolMessage(
            SessionTextsMessage(
              envelope: const Envelope(
                surface: ApiSurface.controller,
                version: ProtocolVersion.v1_0,
                id: 'totum.test.texts',
                type: 'sessionTexts',
              ),
              sessions: <SessionText>[
                SessionText(
                  sessionId: 'totum.session.opencode',
                  repliedAtUnixMs: now,
                  background: left,
                ),
              ],
            ),
          );
      await _toBackground(tester);
      rig.hub.publishSession(
        const SessionView(
          sessionId: 'totum.session.opencode',
          revision: 1,
          productId: 'opencode',
          projectId: 'prj.5e1d9c4b7a3028f6',
          mode: SessionMode.observed,
          state: ProtocolSessionState.completed,
          capabilities: <String>['readStatus'],
        ),
      );
      texts(null);
      await tester.pump(const Duration(milliseconds: 300));
      texts(const SessionBackground(jobs: 1));
      await tester.pump(const Duration(seconds: 10));
      expect(rig.phone.shown, isEmpty);
      // Finiti anche i lavori, lo dice.
      texts(null);
      await _until(
        tester,
        () => rig.phone.visible?.body == 'OpenCode ha finito',
        because: 'ha finito davvero',
      );
    });

    testWidgets('anche il raggruppamento e la risposta portano soltanto numeri e nomi di strumenti', (
      tester,
    ) async {
      final rig = await _open(tester);
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(
        sessionId: 'totum.session.one',
        action: 'Azione con segreto $_canary',
      );
      rig.hub.raiseApprovalRequest(
        sessionId: 'totum.session.two',
        action: 'Altra azione con segreto $_canary',
        productId: 'codex',
        projectId: 'prj.1111222233334444',
      );
      await _until(
        tester,
        () => rig.phone.shown.length >= 2,
        because: 'la notifica si aggiorna',
      );
      _raiseInput(rig.hub);
      await _until(
        tester,
        () => rig.phone.shown.length >= 3,
        because: 'tre sessioni',
      );
      expect(rig.phone.shown.last.body, '3 sessioni aspettano te: Claude Code, Codex, Gemini CLI');
      expect(_passed(rig.phone), isNot(anyOf(_noSecrets)));
      // Il canarino è davvero passato per lo store: la prova non è vuota.
      expect(
        rig.state.sessions.any(
          (s) => s.task.contains(_canary) || (s.question ?? '').contains(_canary),
        ),
        isTrue,
      );
    });
  });

  group('quando l\'app è in background', () {
    testWidgets('mostra, aggiorna il numero e toglie quando tutto è risolto', (
      tester,
    ) async {
      final rig = await _open(tester);
      await _toBackground(tester);
      expect(rig.phone.shown, isEmpty, reason: 'nulla prima di una richiesta');

      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(tester, () => rig.phone.visible != null, because: 'prima');
      expect(rig.phone.visible?.body, itL10n.noticeAuthorization('Claude Code'));

      rig.hub.raiseApprovalRequest(
        sessionId: 'totum.session.b',
        action: 'B',
        productId: 'codex',
      );
      await _until(
        tester,
        () => (rig.phone.visible?.body ?? '').startsWith('2 sessioni aspettano te: '),
        because: 'raggruppamento',
      );
      rig.hub.raiseApprovalRequest(
        sessionId: 'totum.session.c',
        action: 'C',
        productId: 'gemini',
      );
      await _until(
        tester,
        () => (rig.phone.visible?.body ?? '').startsWith('3 sessioni aspettano te: '),
        because: 'tre',
      );

      // Due si risolvono: resta una, con la sua richiesta.
      rig.hub.resolveApprovalRequest('totum.session.c');
      await _until(
        tester,
        () => (rig.phone.visible?.body ?? '').startsWith('2 sessioni aspettano te: '),
        because: 'due',
      );
      rig.hub.resolveApprovalRequest('totum.session.b');
      await _until(
        tester,
        () => rig.phone.visible?.body == itL10n.noticeAuthorization('Claude Code'),
        because: 'una',
      );

      // Una richiesta di input accanto a quella: si conta di nuovo, e con
      // una sola in attesa dice che cosa chiede.
      _raiseInput(rig.hub);
      await _until(
        tester,
        () => (rig.phone.visible?.body ?? '').startsWith('2 sessioni aspettano te: '),
        because: 'di nuovo due',
      );
      rig.hub.resolveApprovalRequest('totum.session.a');
      await _until(
        tester,
        () => rig.phone.visible?.body == itL10n.noticeAnswer(sessionProductDisplayName('gemini-cli')),
        because: 'resta la domanda',
      );

      // L'ultima si chiude: la notifica si toglie. Finché ce n'era una si
      // aggiornava, dunque non era mai stata tolta.
      _resolveInput(rig.hub);
      await _until(tester, () => rig.phone.visible == null, because: 'nessuna');
      expect(rig.phone.clears, 1);
    });

    testWidgets('una risincronizzazione non rifà comparire la notifica e non la toglie', (
      tester,
    ) async {
      final rig = await _open(tester);
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(tester, () => rig.phone.visible != null, because: 'prima');
      final shownBefore = rig.phone.shown.length;

      // L'epoca cambia: lo store svuota l'elenco e lo snapshot ripresenta
      // la stessa richiesta.
      rig.hub.advanceEpoch();
      await _until(
        tester,
        () => _awaits(rig, 'totum.session.a')() &&
            rig.state.connectionState == ConnectionLifecycleState.streaming,
        because: 'stream riaperto con la richiesta',
      );
      expect(rig.phone.visible?.body, itL10n.noticeAuthorization('Claude Code'));
      expect(rig.phone.shown.length, shownBefore);
      expect(rig.phone.clears, 0);
    });
  });

  group('quando l\'app è in primo piano', () {
    testWidgets('l\'avvio con richieste in attesa non produce notifiche', (
      tester,
    ) async {
      final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
      hub.raiseApprovalRequest(sessionId: 'totum.session.early', action: 'A');
      final rig = await _open(tester, hub: hub);
      expect(_awaits(rig, 'totum.session.early')(), isTrue);
      expect(rig.phone.shown, isEmpty);
      // E nemmeno dopo, se la persona lascia l'app: le ha viste.
      await _toBackground(tester);
      await settle(tester);
      expect(rig.phone.shown, isEmpty);
    });

    testWidgets('non notifica, e al ritorno toglie la notifica', (tester) async {
      final rig = await _open(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(
        tester,
        _awaits(rig, 'totum.session.a'),
        because: 'richiesta nello store',
      );
      expect(rig.phone.shown, isEmpty);

      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.b', action: 'B');
      await _until(tester, () => rig.phone.visible != null, because: 'notifica');
      // La richiesta vista in primo piano non si conta.
      expect(rig.phone.visible?.body, itL10n.noticeAuthorization('Claude Code'));

      await _toForeground(tester);
      expect(rig.phone.visible, isNull);
      expect(rig.phone.clears, 1);

      // Di nuovo in background: tutto è stato visto, nessuna notifica nuova.
      await _toBackground(tester);
      rig.hub.emitHeartbeat();
      await settle(tester);
      expect(rig.phone.shown, hasLength(1));
      expect(rig.phone.visible, isNull);
    });

    testWidgets('al ritorno si rilegge il permesso, che può essere cambiato', (
      tester,
    ) async {
      final rig = await _open(tester);
      expect(
        rig.notifications.authorization,
        NotificationAuthorization.granted,
      );
      rig.phone.permission = NotificationAuthorization.denied;
      await _toBackground(tester);
      await _toForeground(tester);
      expect(
        rig.notifications.authorization,
        NotificationAuthorization.denied,
      );
      // Senza permesso il collegamento non si tiene più in vita.
      expect(rig.phone.keepAlive.last, isFalse);
    });
  });

  group('l\'interruttore delle impostazioni', () {
    testWidgets('spente, tolgono la notifica e fermano il collegamento', (
      tester,
    ) async {
      final rig = await _open(tester);
      expect(rig.phone.keepAlive, <bool>[true]);
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(tester, () => rig.phone.visible != null, because: 'notifica');

      await _want(rig, const <NoticeKind>{});
      await settle(tester);
      expect(rig.phone.visible, isNull);
      expect(rig.notifications.enabled, isFalse);
      expect(rig.phone.keepAlive.last, isFalse);
      expect(rig.notifications.keepAlive, isFalse);

      // Spente, una richiesta nuova non si notifica.
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.b', action: 'B');
      await _until(
        tester,
        _awaits(rig, 'totum.session.b'),
        because: 'seconda richiesta nello store',
      );
      expect(rig.phone.visible, isNull);
      expect(rig.phone.shown, hasLength(1));

      // Riaccese in background il collegamento non riparte: lo farà al
      // ritorno, come dice il telefono ad Android.
      await _want(rig, NoticeKind.values.toSet());
      await settle(tester);
      expect(rig.notifications.enabled, isTrue);
      expect(rig.phone.keepAlive.last, isFalse);

      await _toForeground(tester);
      expect(rig.phone.keepAlive.last, isTrue);
      expect(rig.notifications.keepAlive, isTrue);
    });
  });

  group('il collegamento in background', () {
    testWidgets('parte con un computer associato e il permesso, e si ferma se il computer si dimentica', (
      tester,
    ) async {
      final rig = await _open(tester);
      expect(rig.phone.keepAlive, <bool>[true]);
      expect(rig.notifications.keepAlive, isTrue);

      // Non si attende: dentro una prova dei widget la chiusura del canale
      // vero dell'hub sintetico non completa mai.
      unawaited(rig.store.forgetComputer());
      await _until(
        tester,
        () => rig.phone.keepAlive.length >= 2,
        because: 'il servizio si ferma',
      );
      expect(
        await rig.container.read(custodyProvider.future),
        isA<CustodyEmpty>(),
      );
      expect(rig.phone.keepAlive, <bool>[true, false]);
      expect(rig.notifications.keepAlive, isFalse);
    });

    testWidgets('senza computer associato non parte', (tester) async {
      final rig = await _open(tester, paired: false);
      await settle(tester);
      expect(rig.phone.keepAlive, isEmpty);
      expect(rig.notifications.keepAlive, isFalse);
    });

    testWidgets('senza permesso non parte, e le notifiche non partono', (
      tester,
    ) async {
      final rig = await _open(
        tester,
        phone: FakeNotificationCenter(
          permission: NotificationAuthorization.denied,
        ),
      );
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(
        tester,
        _awaits(rig, 'totum.session.a'),
        because: 'richiesta nello store',
      );
      expect(rig.phone.shown, isEmpty);
      expect(rig.phone.keepAlive, isEmpty);
    });

    testWidgets('smette quando il canale non si riapre da solo', (tester) async {
      final rig = await _open(
        tester,
        streaming: false,
        transport: FailingChannel(ChannelCloseReason.revoked),
      );
      expect(rig.state.connectionState, ConnectionLifecycleState.revoked);
      expect(rig.phone.keepAlive, isEmpty);
      _dispose(rig.container);
    });

    testWidgets('se il telefono non lo lascia partire, si riprova soltanto con l\'app in primo piano', (
      tester,
    ) async {
      final phone = FakeNotificationCenter(holds: false);
      final rig = await _open(tester, phone: phone);
      await _until(
        tester,
        () => rig.notifications.keepAlive == false,
        because: 'il telefono ha detto di no',
      );
      // In primo piano ogni cambiamento lo ritenta, e il telefono dice
      // ancora di no.
      expect(phone.keepAlive, isNotEmpty);
      expect(phone.keepAlive.last, isTrue);
      final attempts = phone.keepAlive.length;

      // Il telefono ora può, ma l'app è in background: non si riprova,
      // nemmeno quando lo store cambia.
      phone.holds = true;
      await _toBackground(tester);
      rig.hub.emitHeartbeat();
      await settle(tester);
      expect(phone.keepAlive, hasLength(attempts));

      await _toForeground(tester);
      expect(phone.keepAlive, hasLength(attempts + 1));
      expect(phone.keepAlive.last, isTrue);
      expect(rig.notifications.keepAlive, isTrue);
    });

    testWidgets('su iOS non c\'è servizio, ma le notifiche arrivano', (tester) async {
      final phone = FakeNotificationCenter(
        runtime: NotificationRuntime.ios,
        keepsConnectionAlive: false,
      );
      final rig = await _open(tester, phone: phone);
      expect(phone.keepAlive, isEmpty);
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(tester, () => phone.shown.isNotEmpty, because: 'notifica iOS');
      expect(phone.visible?.body, itL10n.noticeAuthorization('Claude Code'));
    });
  });

  group('il tocco sulla notifica', () {
    testWidgets('apre l\'ultima richiesta notificata che aspetta ancora', (
      tester,
    ) async {
      final rig = await _open(tester);
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.b', action: 'B');
      await _until(
        tester,
        () => (rig.phone.visible?.body ?? '').startsWith('2 sessioni aspettano te: '),
        because: 'due',
      );

      // L'ultima notificata (b) è stata risolta: si apre l'altra.
      rig.hub.resolveApprovalRequest('totum.session.b');
      await _until(
        tester,
        () => rig.phone.visible?.body == itL10n.noticeAuthorization('Claude Code'),
        because: 'resta una',
      );
      rig.phone.tap();
      await settle(tester);
      expect(rig.state.selectedId, 'totum.session.a');
      expect((rig.state.sheet! as DetailSheet).id, 'totum.session.a');
      // Il tocco non chiede alcun permesso e non autorizza nulla: nessun
      // comando parte da qui.
      expect(rig.phone.permissionRequests, 0);
    });

    testWidgets('il tocco arriva anche dopo il ritorno in primo piano', (
      tester,
    ) async {
      final rig = await _open(tester);
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(tester, () => rig.phone.visible != null, because: 'notifica');
      // Il telefono porta l'app in primo piano e poi consegna il tocco.
      await _toForeground(tester);
      rig.phone.tap();
      await settle(tester);
      expect(rig.state.selectedId, 'totum.session.a');
    });

    testWidgets('se la richiesta non aspetta più, non fa nulla', (tester) async {
      final rig = await _open(tester);
      await _toBackground(tester);
      rig.hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'A');
      await _until(tester, () => rig.phone.visible != null, because: 'notifica');
      rig.hub.resolveApprovalRequest('totum.session.a');
      await _until(tester, () => rig.phone.visible == null, because: 'risolta');
      rig.phone.tap();
      await settle(tester);
      expect(rig.state.sheet, isNull);
    });
  });

  group('il permesso', () {
    testWidgets('dopo il pairing si chiede una volta sola', (tester) async {
      final phone = FakeNotificationCenter(
        permission: NotificationAuthorization.notDetermined,
        permissionAfterRequest: NotificationAuthorization.granted,
      );
      final rig = await _open(tester, phone: phone);
      expect(phone.permissionRequests, 0, reason: 'mai al primo avvio');
      expect(phone.keepAlive, isEmpty, reason: 'senza permesso non parte');

      await rig.container
          .read(notificationsProvider.notifier)
          .requestPermissionAfterPairing();
      expect(phone.permissionRequests, 1);
      expect(
        rig.notifications.authorization,
        NotificationAuthorization.granted,
      );
      // Il collegamento in background parte ora che il permesso c'è.
      expect(phone.keepAlive.last, isTrue);

      await rig.container
          .read(notificationsProvider.notifier)
          .requestPermissionAfterPairing();
      expect(phone.permissionRequests, 1, reason: 'non a ogni associazione');
      // Dalle impostazioni, invece, si chiede quando la persona lo chiede.
      await rig.container.read(notificationsProvider.notifier).requestPermission();
      expect(phone.permissionRequests, 2);
    });
  });
}
