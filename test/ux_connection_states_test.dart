import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/onboarding_view.dart';
import 'package:totum_flutter/views/pairing/pairing_screen.dart';
import 'package:totum_flutter/widgets/surfaces.dart';

import 'state/support/scripted_channel.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const String _firstRequest = 'Run the project test suite';

/// L'hub sintetico visto come canale reale, con il nome del computer.
FixtureChannel _channel(ScenarioHub hub) => FixtureChannel(hub.transport);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('in connessione la home mostra righe scheletro, mai «lista vuota»',
      (tester) async {
    final channel = ScriptedChannel(
      snapshotEvents: buildDefaultFixtureJournal(),
      hubName: 'Mac di casa',
    )..holdSnapshot = true;
    final container = await pumpHome(tester, transport: channel);

    // Il collegamento è riuscito e il primo snapshot non è ancora arrivato.
    expect(
      container.read(totumProvider).connectionState,
      ConnectionLifecycleState.syncingSnapshot,
    );
    expect(find.byKey(const Key('skeleton')), findsOneWidget);
    expect(find.text('Nessuna sessione al momento.'), findsNothing);
    expect(find.text('Nessun lavoro con questi filtri.'), findsNothing);
    expect(find.text('Mac di casa · Sincronizzazione…'), findsOneWidget);
    // Il nome del computer si conosce già dal canale, prima dello stream.
    expect(find.textContaining('hub:'), findsNothing);
    expect(tester.takeException(), isNull);
    // Il nome del computer si conosce già dal canale, prima dello stream.
    expect(find.textContaining('hub:'), findsNothing);

    // Lo stream si apre: le righe vere prendono il posto dello scheletro.
    channel.releaseSnapshot();
    await waitFor(
      tester,
      () => container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.streaming,
      because: 'stream aperto',
    );
    await settle(tester);
    expect(find.byKey(const Key('skeleton')), findsNothing);
    expect(find.text(_firstRequest), findsOneWidget);
    expect(find.bySemanticsLabel('Mac di casa · Connesso'), findsOneWidget);
  });

  testWidgets('finché il collegamento non si apre resta «Connessione…», con lo scheletro',
      (tester) async {
    final container = await pumpHome(tester, transport: NeverConnects());
    expect(
      container.read(totumProvider).connectionState,
      ConnectionLifecycleState.connecting,
    );
    expect(find.byKey(const Key('skeleton')), findsOneWidget);
    expect(find.textContaining('· Connessione…'), findsOneWidget);
    expect(find.text('Nessuna sessione al momento.'), findsNothing);
    await closeHome(tester, container);
  });

  testWidgets('sincronizzazione iniziale con snapshot a parti: scheletro finché non c\'è nulla',
      (tester) async {
    final hub = ScenarioHub(snapshotChunkSize: 1);
    addTearDown(hub.transport.close);
    final channel = GatedChannel(_channel(hub))..holdAfter(3);
    final container = await pumpHome(tester, transport: channel);

    await waitFor(
      tester,
      () => container.read(totumProvider).sessions.length == 2,
      because: 'prima parte dello snapshot',
    );
    await settle(tester);
    final state = container.read(totumProvider);
    expect(state.connectionState, ConnectionLifecycleState.syncingSnapshot);
    // Le righe già arrivate si vedono, attenuate: non sono correnti.
    expect(find.text(_firstRequest), findsOneWidget);
    expect(find.text('Mac di casa · Sincronizzazione…'), findsOneWidget);
    final first = state.sessions.firstWhere((s) => s.id == 'totum.session.1');
    expect(first.canApprove, isFalse, reason: 'lo stream non è ancora aperto');
    expect(first.approveUnavailableReason?.text(itL10n), startsWith('Non collegato a Mac di casa'));
    expect(find.text('Nessuna sessione al momento.'), findsNothing);
    channel.release();
    await closeHome(tester, container);
  });

  testWidgets('computer irraggiungibile: titolo con il nome, consigli e «Riprova» che riconnette',
      (tester) async {
    final channel = FailingChannel(
      ChannelCloseReason.connectionFailed,
      hubName: 'Mac di casa',
    );
    final container = await pumpHome(
      tester,
      transport: channel,
      overrides: <Override>[
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: pairedRecords()),
        ),
      ],
    );
    await waitFor(
      tester,
      () => container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.reconnecting,
      because: 'riconnessione',
    );
    await settle(tester);
    // Il nome viene dalla custodia, non dal canale che non si è mai aperto.
    await waitFor(
      tester,
      () => container.read(totumProvider).hubName == 'Mac di casa',
      because: 'nome del computer dalla custodia',
    );
    await settle(tester);

    expect(find.text('Non riesco a raggiungere Mac di casa.'), findsOneWidget);
    expect(find.text('Il computer è acceso'), findsOneWidget);
    expect(find.text('Totum è in esecuzione'), findsOneWidget);
    expect(find.text('Telefono e computer sono sulla stessa rete'), findsOneWidget);
    expect(find.text('Mac di casa · Riconnessione…'), findsOneWidget);
    expect(find.text('Nessuna sessione al momento.'), findsNothing);
    expect(find.text('Nessun lavoro con questi filtri.'), findsNothing);

    // «Riprova» chiama la riconnessione esistente: un collegamento nuovo.
    final before = channel.connects;
    await tester.tap(find.byKey(const Key('empty.action')));
    await settle(tester);
    expect(channel.connects, greaterThan(before));
    expect(
      find.text('Non riesco a raggiungere Mac di casa.'),
      findsOneWidget,
      reason: 'senza rete lo stato resta, con il suo tasto',
    );
    // Il backoff di riconnessione resta programmato: si rilascia qui.
    await closeHome(tester, container);
  });

  testWidgets('riconnessione con dati vecchi: elenco attenuato, etichetta dell\'età e decisioni sospese',
      (tester) async {
    final channel = ScriptedChannel(
      snapshotEvents: buildDefaultFixtureJournal(),
      hubName: 'Mac di casa',
    );
    final container = await pumpHome(tester, transport: channel);
    var session = container.read(totumProvider).sessions.first;
    expect(session.canApprove, isTrue);
    expect(find.bySemanticsLabel('Mac di casa · Connesso'), findsOneWidget);

    // Lo stream cade: la rete non torna subito.
    channel.failPendingReceive();
    await waitFor(
      tester,
      () => container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.reconnecting,
      because: 'riconnessione',
    );
    await settle(tester);

    // I dati vecchi restano a schermo, attenuati...
    expect(find.byKey(const Key('sessions.list')), findsOneWidget);
    expect(find.text(_firstRequest), findsOneWidget);
    final opacity = tester.widget<Opacity>(
      find.ancestor(
        of: find.byKey(const Key('sessions.list')),
        matching: find.byType(Opacity),
      ).first,
    );
    expect(opacity.opacity, lessThan(1.0));
    // ...con l'età e lo stato del tentativo...
    expect(
      find.byKey(const Key('connection.stale')),
      findsOneWidget,
    );
    expect(
      find.textContaining(RegExp(r'^Aggiornato (ora|\d+ min fa) · riconnessione…$')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Riprova la connessione'), findsOneWidget);

    // ...e le decisioni sospese, con il motivo.
    session = container.read(totumProvider).sessions.first;
    expect(session.canApprove, isFalse);
    expect(session.canReply, isFalse);
    final paused = decisionsPausedReason(computer: 'Mac di casa', retrying: true);
    expect(
      session.approveUnavailableReason?.text(itL10n),
      paused.text(itL10n),
    );
    expect(session.approveUnavailableReason?.pausedByConnection, isTrue);
    expect(paused.pausedByConnection, isTrue);
    await tester.tap(find.text(_firstRequest));
    await settle(tester);
    final why = session.approveUnavailableReason!.text(itL10n);
    expect(workKey('approve'), findsNothing);
    expect(workKey('reject'), findsNothing);
    expect(find.text(why), findsOneWidget);
    // Un rifiuto locale non compare: non si è nemmeno tentato l'invio.
    expect(channel.sent.where((d) => d['type'] == 'commandSubmit'), isEmpty);

    // La rete torna: dopo il backoff lo stream si riapre e le decisioni
    // tornano, nella riga rimasta aperta.
    await tester.pump(const Duration(seconds: 2));
    await waitFor(
      tester,
      () => container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.streaming,
      because: 'stream riaperto',
    );
    await settle(tester);
    expect(find.byKey(const Key('connection.stale')), findsNothing);
    expect(container.read(totumProvider).sessions.first.canApprove, isTrue);
    expect(find.text(session.approveUnavailableReason!.text(itL10n)), findsNothing);
    expect(workKey('approve'), findsOneWidget);
    expect(workKey('reject'), findsOneWidget);
  });

  testWidgets('controller revocato: messaggio umano e tasto che apre l\'associazione',
      (tester) async {
    await pumpHome(
      tester,
      transport: FailingChannel(ChannelCloseReason.revoked),
    );
    await waitFor(
      tester,
      () => find.text(itL10n.actionPairAgain).evaluate().isNotEmpty,
      because: 'revoca',
    );
    await settle(tester);

    expect(
      find.text('Il computer non autorizza più questo telefono.'),
      findsOneWidget,
    );
    expect(find.text('Associa di nuovo il telefono per continuare a usarlo.'), findsOneWidget);
    expect(find.text('Mac di casa'), findsNothing, reason: 'senza nome non si inventa');
    expect(find.text('Controller revocato'), findsNothing);
    await tester.tap(find.byKey(const Key('empty.action')));
    await settle(tester);
    expect(find.byType(PairingScreen), findsOneWidget);
  });

  testWidgets('computer cambiato: lo si dice e si associa di nuovo', (tester) async {
    final channel = FailingChannel(ChannelCloseReason.pinMismatch);
    await pumpHome(tester, transport: channel);
    await waitFor(
      tester,
      () => find.text(itL10n.actionPairAgain).evaluate().isNotEmpty,
      because: 'cambio di computer',
    );
    await settle(tester);

    expect(find.text('Il computer associato ha cambiato identità.'), findsOneWidget);
    expect(find.textContaining('reinstallazione di Totum'), findsOneWidget);
    expect(find.text(itL10n.actionPairAgain), findsOneWidget);
    expect(find.text('pinMismatch'), findsNothing);
  });

  testWidgets('protocollo non supportato: da aggiornare, senza il testo inglese dell\'hub',
      (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    final container = await pumpHome(tester, transport: _channel(hub));

    hub.transport.emitRawDocument(<String, Object?>{
      'schemaVersion': 1,
      'surface': 'controller',
      'version': <String, Object?>{'major': 2, 'minor': 0},
      'id': 'hub.prova.futuro',
      'type': 'streamDelivery',
      'seq': 1,
      'cursor': 'c1.g1.s13',
      'message': <String, Object?>{},
    });
    await turnEventLoop(tester);
    await waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.unsupportedProtocol,
      because: 'protocollo non supportato',
    );
    await settle(tester);

    expect(find.text('Versione non compatibile.'), findsOneWidget);
    expect(
      find.text(
        'Aggiorna l\'app sul telefono o Totum sul computer, poi riprova.',
      ),
      findsOneWidget,
    );
    expect(find.text('Mac di casa · Da aggiornare'), findsOneWidget);
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.data, isNot(contains('future protocol')));
      expect(text.data, isNot(contains('unsupported')));
    }
    expect(find.byType(InstrumentSurface), findsOneWidget);
  });

  testWidgets('a zero sessioni la scritta è un invito, e «in questo stato» resta al filtro',
      (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final container = await pumpHome(tester, transport: _channel(hub));

    expect(find.bySemanticsLabel('Mac di casa · Connesso'), findsOneWidget);
    expect(find.text('Nessuna sessione al momento.'), findsOneWidget);
    expect(find.text('Le sessioni degli agenti compariranno qui.'), findsOneWidget);
    expect(find.text('Nessun lavoro con questi filtri.'), findsNothing);

    container.read(totumProvider.notifier).setFilter(
      const WorkFilter(phases: <WorkPhase>{WorkPhase.stopped}),
    );
    await settle(tester);
    expect(find.text('Nessun lavoro con questi filtri.'), findsOneWidget);
    expect(find.text('Nessuna sessione al momento.'), findsNothing);
  });

  testWidgets('nessuna regola nascosta: a stream aperto le decisioni sono possibili',
      (tester) async {
    // La sospensione vale solo senza stream: qui lo store non ha alcun
    // blocco da "rendere visibile", dunque la prova fissa il confine.
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    final container = await pumpHome(tester, transport: _channel(hub));
    final sessions = container.read(totumProvider).sessions;
    final approval = sessions.firstWhere((s) => s.id == 'totum.session.1');
    expect(approval.canApprove, isTrue);
    expect(approval.approveUnavailableReason?.text(itL10n), isNull);
    final observed = sessions.firstWhere((s) => s.id == 'totum.session.4');
    expect(observed.canApprove, isFalse);
    expect(observed.approveUnavailableReason?.text(itL10n), isNotNull);
    expect(fullHome, findsOneWidget);
    expect(find.byType(OnboardingView), findsNothing);
  });
}
