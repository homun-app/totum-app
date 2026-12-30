import 'dart:async';
import 'dart:ui'
    show
        DisplayFeature,
        DisplayFeatureState,
        DisplayFeatureType,
        SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/flex_view.dart';
import 'package:totum_flutter/views/onboarding_view.dart';

import 'package:totum_flutter/widgets/hand_off_page.dart';
import 'package:totum_flutter/widgets/page_key.dart';
import 'package:totum_flutter/widgets/work_card.dart' show tapSettle;
import 'support/home_harness.dart' show coverHome, fullHome;
import 'support/fake_notification_center.dart';
import 'support/fixture_channel.dart';
import 'support/language_harness.dart';

enum _Mode { full, cover, flex }

const _daemonProject = 'prj.0f3e8a2c5b7d9146';
const _clientProject = 'prj.5e1d9c4b7a3028f6';
const _controllerId = '00112233445566778899aabbccddeeff';

const DisplayFeature _tabletopFold = DisplayFeature(
  bounds: Rect.fromLTWH(0, 380, 390, 36),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

DeviceUnlock _gate({bool success = true, List<String>? calls}) => DeviceUnlock(
      authenticate: ({
        required String localizedReason,
        required bool biometricOnly,
      }) async {
        calls?.add('$localizedReason|$biometricOnly');
        return success;
      },
    );

Widget _harness(
  ProviderContainer container, {
  List<DisplayFeature> features = const <DisplayFeature>[],
}) {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  return UncontrolledProviderScope(
    container: container,
    // L'app vera (`TotumApp`), con la lingua letta dallo stato.
    child: TotumApp(
      builder: (context, child) => MediaQuery(
        data: MediaQueryData.fromView(view).copyWith(
          displayFeatures: features,
        ),
        child: child!,
      ),
    ),
  );
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

Future<void> _waitFor(
  WidgetTester tester,
  bool Function() condition, {
  String? because,
  int attempts = 300,
}) async {
  for (var i = 0; i < attempts; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (condition()) return;
  }
  fail('condizione non raggiunta${because == null ? '' : ' ($because)'}');
}

/// Monte la modalità voluta sopra un hub sintetico il cui controller può
/// avviare sessioni, visto come canale reale: il gate biometrico vale.
Future<(ScenarioHub, ProviderContainer)> _pump(
  WidgetTester tester,
  _Mode mode, {
  ScenarioHub? hub,
  bool noHub = false,
  DeviceUnlock? gate,
  SendConfirmation confirm = SendConfirmation.start,
  Duration lookupInterval = const Duration(milliseconds: 40),
}) async {
  final scenario = hub ?? ScenarioHub.sessionStart();
  addTearDown(scenario.transport.close);
  final container = ProviderContainer(
    overrides: [
      if (noHub)
        hubBindingProvider.overrideWith((ref) async => null)
      else
        totumTransportProvider.overrideWithValue(
          FixtureChannel(scenario.transport, controllerId: _controllerId),
        ),
      deviceUnlockProvider.overrideWithValue(gate ?? _gate()),
      sendConfirmationProvider.overrideWithBuild((ref, _) => confirm),
      startLookupIntervalProvider.overrideWithValue(lookupInterval),
      notificationCenterProvider.overrideWithValue(FakeNotificationCenter()),
      appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
    ],
  );
  addTearDown(container.dispose);
  tester.view.physicalSize = mode == _Mode.cover
      ? const Size(360, 360)
      : const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    _harness(
      container,
      features: mode == _Mode.flex
          ? const <DisplayFeature>[_tabletopFold]
          : const <DisplayFeature>[],
    ),
  );
  await _waitFor(
    tester,
    () =>
        container.read(totumProvider).connectionState ==
        (noHub
            ? ConnectionLifecycleState.disconnected
            : ConnectionLifecycleState.streaming),
    because: 'stream aperto',
  );
  await tester.pump(const Duration(milliseconds: 300));
  // Senza computer associato c'è il benvenuto in ogni modalità; altrimenti
  // la modalità è quella attesa: Full, Cover o Flex.
  expect(
    noHub
        ? find.byType(OnboardingView)
        : switch (mode) {
            _Mode.cover => coverHome,
            _Mode.flex => find.byType(FlexView),
            _Mode.full => fullHome,
          },
    findsOneWidget,
  );
  return (scenario, container);
}

/// Apre il foglio «Nuova attività» come fa l'utente: con il tasto in Full e
/// in Flex e sulla Cover, dallo store quando il tasto non c'è.
Future<void> _openSheet(
  WidgetTester tester,
  _Mode mode,
  ProviderContainer container,
) async {
  // Senza l'azione concessa il «+» non si offre: il foglio può essere rimasto
  // aperto mentre il permesso spariva.
  if (find.byKey(const Key('home.new')).evaluate().isEmpty) {
    container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
  } else {
    await tester.tap(find.byKey(const Key('home.new')));
  }
  await _pumpFrames(tester);
  await _waitFor(
    tester,
    () =>
        container.read(totumProvider).projects.status ==
        ProjectCatalogStatus.ready,
    because: 'elenco dei progetti',
  );
  await _pumpFrames(tester);
}

PageKey _startKey(WidgetTester tester) =>
    tester.widget<PageKey>(find.byKey(const Key('new-task.start')));

Finder _chip(String id) => find.byKey(Key(id));

bool _active(WidgetTester tester, String id) => tester
    .widgetList<Semantics>(
      find.descendant(of: _chip(id), matching: find.byType(Semantics)),
    )
    .any((semantics) => semantics.properties.selected ?? false);

/// Sceglie l'agente o il progetto [id]: sulla Cover la pagina scorre.
Future<void> _choose(WidgetTester tester, String id) async {
  await tester.ensureVisible(_chip(id));
  await _pumpFrames(tester);
  await tester.tap(_chip(id));
  await _pumpFrames(tester);
}

/// Il tasto «Affida a …», sempre in vista: si tocca quando la pagina è ferma
/// da un attimo.
Future<void> _tapStart(WidgetTester tester) async {
  await tester.pump(tapSettle);
  await tester.tap(find.byKey(const Key('new-task.start')));
  await _pumpFrames(tester);
}

Future<void> _enterPrompt(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('new-task.prompt')), text);
  await _pumpFrames(tester);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final mode in _Mode.values) {
    testWidgets(
        'C4-W01 ${mode.name}: la pagina mostra agente e progetto '
        'dell\'elenco e il tasto si abilita con l\'istruzione', (tester) async {
      final (hub, container) = await _pump(tester, mode);
      await _openSheet(tester, mode, container);

      expect(find.text('Cosa ti serve?'), findsOneWidget);
      expect(find.text('A chi lo affido?'), findsOneWidget);
      expect(find.text('Dove lavora?'), findsOneWidget);
      // Agenti = unione degli agents dell'elenco, con il marchio noto.
      expect(_chip('new-task.agent.gemini-cli'), findsOneWidget);
      expect(_chip('new-task.agent.claude-code'), findsOneWidget);
      expect(
        find.descendant(
          of: _chip('new-task.agent.gemini-cli'),
          matching: find.text('Gemini CLI'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _chip('new-task.agent.claude-code'),
          matching: find.text('Claude Code'),
        ),
        findsOneWidget,
      );
      // L'agente predefinito è il primo dell'unione; i progetti sono le voci
      // dell'elenco che lo offrono, con l'etichetta quando c'è.
      expect(_active(tester, 'new-task.agent.claude-code'), isTrue);
      expect(_chip('new-task.project.$_daemonProject'), findsOneWidget);
      expect(find.text('totum-daemon'), findsOneWidget);
      expect(_chip('new-task.project.$_clientProject'), findsNothing);
      expect(hub.transport.projectListRequests, hasLength(1));

      // Scegliere un agente restringe ai progetti che lo offrono: Gemini
      // CLI parte anche da totum-client.
      await _choose(tester, 'new-task.agent.gemini-cli');
      expect(_active(tester, 'new-task.agent.gemini-cli'), isTrue);
      expect(_active(tester, 'new-task.agent.claude-code'), isFalse);
      expect(_chip('new-task.project.$_clientProject'), findsOneWidget);
      expect(find.text('totum-client'), findsOneWidget);

      await _choose(tester, 'new-task.agent.claude-code');
      expect(_chip('new-task.project.$_clientProject'), findsNothing);
      expect(find.text('totum-client'), findsNothing);

      // Senza istruzione il tasto resta spento, e dice a chi si affida.
      expect(
        find.descendant(
          of: find.byKey(const Key('new-task.start')),
          matching: find.text('Affida a Claude Code'),
        ),
        findsOneWidget,
      );
      expect(_startKey(tester).onTap, isNull);

      await _enterPrompt(tester, 'Spiega la branch');
      expect(_startKey(tester).onTap, isNotNull);
      expect(hub.transport.startSessions, isEmpty);
    });

    testWidgets(
        'C4-W02 ${mode.name}: un tocco chiede l\'impronta, poi la sessione '
        'nasce e si apre',
        (tester) async {
      final calls = <String>[];
      // L'esito si chiede dopo un attimo: così lo stato intermedio della
      // ricevuta si vede nel foglio prima che arrivi quello finale.
      final (hub, container) = await _pump(
        tester,
        mode,
        gate: _gate(calls: calls),
        lookupInterval: const Duration(seconds: 3),
      );
      await _openSheet(tester, mode, container);
      await _choose(tester, 'new-task.agent.gemini-cli');
      await _enterPrompt(tester, 'Spiega cosa cambia in questa branch.');

      expect(calls, isEmpty);
      await _tapStart(tester);
      expect(calls, ['Conferma che sei tu|true']);
      expect(hub.transport.startSessions, hasLength(1));
      final sent = hub.transport.startSessions.single;
      expect(sent.productId, 'gemini-cli');
      expect(sent.projectId, _daemonProject);
      expect(sent.prompt, 'Spiega cosa cambia in questa branch.');
      expect(sent.confirmed, isTrue);

      // Il foglio mostra la ricevuta mentre l'esito è in corso.
      await _waitFor(
        tester,
        () => container.read(totumProvider).startNotice?.state ==
            CommandState.dispatched,
        because: 'ricevuta dispatched',
      );
      await _pumpFrames(tester);
      expect(
        find.byKey(const Key('new-task.receipt')),
        findsOneWidget,
        reason: 'lo stato della ricevuta sta nel foglio',
      );
      expect(
        find.text(
          "L'agente sta creando la sessione…",
        ),
        findsOneWidget,
      );
      // Un avvio in corso: il tasto resta spento anche con l'istruzione.
      expect(_startKey(tester).onTap, isNull);
      expect(hub.startedSessions, isEmpty);

      // L'esito arriva con la consultazione e la sessione nata si apre.
      await tester.pump(const Duration(seconds: 4));
      await _waitFor(
        tester,
        () =>
            container.read(totumProvider).startNotice?.state ==
                CommandState.succeeded,
        because: 'esito dell\'avvio',
      );
      await _pumpFrames(tester);
      final state = container.read(totumProvider);
      final sessionId = hub.startedSessions.single.sessionId;
      expect(state.sheet, _detailOf(sessionId));
      expect(state.startNotice?.message.title(itL10n), 'Sessione avviata.');
      expect(state.startBusy, isFalse);
      expect(hub.transport.startSessions, hasLength(1));
      // Una sola consultazione: l'esito finale ferma le successive.
      await tester.pump(const Duration(milliseconds: 200));
      expect(hub.transport.lookups, [sent.commandId]);
    });
  }

  testWidgets(
      'C4-W03 Full: l\'annullamento biometrico non invia e non avvisa; '
      'biometria non disponibile blocca con un messaggio', (tester) async {
    final (hub, container) = await _pump(
      tester,
      _Mode.full,
      gate: _gate(success: false),
    );
    final notifier = container.read(totumProvider.notifier);
    await _openSheet(tester, _Mode.full, container);
    await _enterPrompt(tester, 'Spiega la branch');
    await _tapStart(tester);

    expect(hub.transport.startSessions, isEmpty);
    final silent = container.read(totumProvider);
    expect(silent.sheet, isA<NewTaskSheet>());
    expect(silent.toast, isNull);
    expect(silent.startNotice, isNull);
    expect(silent.startBusy, isFalse);
    // L'istruzione resta nella bozza: l'utente può riprovare.
    expect(silent.startDraft.prompt, 'Spiega la branch');

    // La bozza sopravvive alla riapertura del foglio.
    notifier.setSheet(const NewTaskSheet());
    await _pumpFrames(tester);
    await _waitFor(
      tester,
      () => container.read(totumProvider).projects.status ==
          ProjectCatalogStatus.ready,
      because: 'elenco',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('new-task.prompt')))
          .controller!
          .text,
      'Spiega la branch',
    );
    expect(hub.transport.startSessions, isEmpty);

    // Biometria non disponibile: nessun invio, e il motivo è visibile.
    final faultHub = ScenarioHub.sessionStart();
    addTearDown(faultHub.transport.close);
    final (_, fault) = await _pump(
      tester,
      _Mode.full,
      hub: faultHub,
      gate: DeviceUnlock(
        authenticate: ({
          required String localizedReason,
          required bool biometricOnly,
        }) async => throw const LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricHardware,
        ),
      ),
    );
    await _openSheet(tester, _Mode.full, fault);
    await _enterPrompt(tester, 'Un\'altra');
    await _tapStart(tester);
    expect(faultHub.transport.startSessions, isEmpty);
    expect(
      find.text('Sblocco biometrico non disponibile.'),
      findsOneWidget,
    );
  });

  testWidgets('C4-W04 Full: senza l\'azione concessa il foglio lo dice, '
      'senza comandi da terminale', (tester) async {
    // Il `local-test` del daemon non ha l'azione: è lo scenario di default.
    final (hub, container) = await _pump(tester, _Mode.full, hub: ScenarioHub());
    await _openSheet(tester, _Mode.full, container);

    expect(
      find.textContaining(
        'Questo telefono non può avviare sessioni',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Totum → Connessioni → Modifica permessi',
        findRichText: true,
      ),
      findsOneWidget,
    );
    // `totum` non è nel PATH di chi installa l'app dal DMG: nessun comando.
    expect(
      find.textContaining('totum controllers', findRichText: true),
      findsNothing,
    );
    expect(find.byKey(const Key('command.block')), findsNothing);
    expect(find.text('Riprova'), findsNothing);
    expect(_chip('new-task.agent.gemini-cli'), findsNothing);
    expect(find.text('A chi lo affido?'), findsNothing);
    expect(_startKey(tester).onTap, isNull);
    // L'hub restituisce un elenco vuoto a chi non ha l'azione.
    expect(hub.transport.projectListRequests, hasLength(1));
    expect(container.read(totumProvider).projects.projects, isEmpty);
  });

  testWidgets(
      'C4-W05 Full: con l\'azione ma nessun progetto pronto il foglio dice '
      'come aggiungerlo; un elenco troncato è dichiarato', (tester) async {
    final empty = ScenarioHub.sessionStart(projects: const <ProjectSummary>[]);
    final (_, container) = await _pump(tester, _Mode.full, hub: empty);
    await _openSheet(tester, _Mode.full, container);

    expect(
      find.textContaining(
        'Totum non ha ancora un progetto',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Totum → Progetti', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('totum projects add', findRichText: true),
      findsNothing,
    );
    expect(_startKey(tester).onTap, isNull);

    final truncatedHub = ScenarioHub.sessionStart();
    truncatedHub.transport.projectListTruncated = true;
    final (truncated, truncatedContainer) = await _pump(
      tester,
      _Mode.full,
      hub: truncatedHub,
    );
    await _openSheet(tester, _Mode.full, truncatedContainer);
    expect(
      find.text("L'elenco è stato accorciato dal computer: alcuni progetti "
          'non compaiono.'),
      findsOneWidget,
    );
    expect(truncated.transport.projectListRequests, hasLength(1));
  });

  testWidgets('C4-W06 Full: senza computer associato c\'è il benvenuto, non '
      '«Affida»', (tester) async {
    final (_, container) = await _pump(tester, _Mode.full, noHub: true);
    container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
    await _pumpFrames(tester);
    expect(find.byType(HandOffPage), findsNothing);
    expect(find.byType(OnboardingView), findsOneWidget);
    expect(container.read(totumProvider).projects.status,
        ProjectCatalogStatus.offline);
  });

  testWidgets(
      'C4-W07 Cover: la sessione nata diventa la sessione selezionata e resta '
      'quando il dettaglio si chiude', (tester) async {
    final (hub, container) = await _pump(tester, _Mode.cover);
    final notifier = container.read(totumProvider.notifier);
    await _openSheet(tester, _Mode.cover, container);
    await _enterPrompt(tester, 'Avvia dalla cover');

    await _tapStart(tester);
    expect(hub.transport.startSessions, hasLength(1));

    await _waitFor(
      tester,
      () => container.read(totumProvider).startNotice?.state ==
          CommandState.succeeded,
      because: 'esito dell\'avvio',
    );
    await _pumpFrames(tester);
    final born = hub.startedSessions.single.sessionId;
    expect(container.read(totumProvider).sheet, _detailOf(born));

    // Il dettaglio della sessione nata, come per una sessione toccata.
    await tester.tap(find.byKey(const Key('detail.back')));
    await _pumpFrames(tester);
    expect(container.read(totumProvider).sheet, isNull);
    // Il progetto porta l'etichetta dell'elenco, non l'identificativo.
    expect(
      find.descendant(
        of: coverHome,
        matching: find.textContaining('totum-daemon'),
      ),
      findsOneWidget,
      reason: 'la Cover resta sulla sessione nata',
    );
    expect(container.read(totumProvider).selectedId, born);
    // La pagina, riaperta, è pulita: né l'istruzione consumata né l'esito
    // di un lavoro che si è già visto aprire.
    notifier.setSheet(const NewTaskSheet());
    await _pumpFrames(tester);
    expect(find.byKey(const Key('new-task.receipt')), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('new-task.prompt')))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets(
      'C4-W08 Full: TalkBack e VoiceOver affidano con l\'azione '
      'semantica, una volta sola, e trovano le azioni principali',
      (tester) async {
    final handle = tester.ensureSemantics();
    final (hub, container) = await _pump(tester, _Mode.full);
    expect(
      find.semantics
          .byLabel('Affida')
          .evaluate()
          .single
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    await _openSheet(tester, _Mode.full, container);
    await _enterPrompt(tester, 'Spiega');

    // Il tasto nomina l'agente e l'azione è esposta come abilitata.
    final start = find.semantics.byLabel('Affida a Claude Code');
    expect(start, findsOne);
    expect(
      start.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap),
      isTrue,
    );
    // Il microfono dell'istruzione è «Detta l'istruzione».
    expect(find.semantics.byLabel('Detta l\'istruzione'), findsOne);
    await tester.pump(tapSettle);
    tester.semantics.tap(start);
    await _pumpFrames(tester);
    expect(hub.transport.startSessions, hasLength(1));
    expect(hub.transport.startSessions.single.confirmed, isTrue);
    await tester.pump(const Duration(milliseconds: 200));
    expect(hub.transport.startSessions, hasLength(1));
    handle.dispose();
  });

  testWidgets(
      'C4-W09 Full: un rifiuto dell\'hub appare nel foglio con il motivo '
      'leggibile e l\'istruzione resta per riprovare', (tester) async {
    final hub = ScenarioHub.sessionStart()
      ..armStart(outcome: SimulatedStartOutcome.rejectedByAdapter);
    final (_, container) = await _pump(tester, _Mode.full, hub: hub);
    await _openSheet(tester, _Mode.full, container);
    await _enterPrompt(tester, 'Spiega');
    await _tapStart(tester);

    await _waitFor(
      tester,
      () => container.read(totumProvider).startNotice?.state ==
          CommandState.rejected,
      because: 'rifiuto dell\'adapter',
    );
    await _pumpFrames(tester);
    // Il motivo sta nella pagina, una volta sola.
    final reason = find.textContaining(
        "non ha accettato la cartella o l'istruzione");
    expect(reason, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('new-task.receipt')),
        matching: reason,
      ),
      findsOneWidget,
    );
    expect(container.read(totumProvider).startBusy, isFalse);
    expect(container.read(totumProvider).startDraft.prompt, 'Spiega');
    expect(_startKey(tester).onTap, isNotNull,
        reason: 'un rifiuto concluso lascia ripartire');
  });

  testWidgets('C4-W10: la bozza dell\'avvio resta in memoria tra Full, Cover '
      'e Flex, sullo stesso store', (tester) async {
    final (_, container) = await _pump(tester, _Mode.full);
    await _openSheet(tester, _Mode.full, container);
    await _enterPrompt(tester, 'Bozza condivisa');
    await _choose(tester, 'new-task.agent.claude-code');

    // Cambio di modalità con il foglio aperto: lo stesso store.
    for (final mode in <_Mode>[_Mode.cover, _Mode.flex]) {
      tester.view.physicalSize = mode == _Mode.cover
          ? const Size(360, 360)
          : const Size(390, 844);
      await tester.pumpWidget(
        _harness(
          container,
          features: mode == _Mode.flex
              ? const <DisplayFeature>[_tabletopFold]
              : const <DisplayFeature>[],
        ),
      );
      await _pumpFrames(tester);
      expect(
        mode == _Mode.cover ? coverHome : find.byType(FlexView),
        findsOneWidget,
      );
      expect(find.byType(HandOffPage), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('new-task.prompt')))
            .controller!
            .text,
        'Bozza condivisa',
        reason: mode.name,
      );
      expect(
        _chip('new-task.project.$_clientProject'),
        findsNothing,
        reason: 'Claude Code non è offerto da totum-client',
      );
      expect(_startKey(tester).onTap, isNotNull);
    }
    expect(container.read(totumProvider).startDraft.productId, 'claude-code');
    expect(_active(tester, 'new-task.project.$_daemonProject'), isTrue);
  });

  group('AD-089: affidare vuole l\'impronta, a meno di scegliere altro', () {
    for (final (confirm, unlocks) in <(SendConfirmation, int)>[
      (SendConfirmation.start, 1),
      (SendConfirmation.all, 1),
      (SendConfirmation.none, 0),
    ]) {
      testWidgets('$confirm: impronte chieste $unlocks', (tester) async {
        final calls = <String>[];
        final (hub, container) = await _pump(
          tester,
          _Mode.full,
          gate: _gate(calls: calls),
          confirm: confirm,
        );
        await _openSheet(tester, _Mode.full, container);
        await _enterPrompt(tester, 'Spiega');
        await _tapStart(tester);
        expect(calls, hasLength(unlocks));
        expect(hub.transport.startSessions, hasLength(1));
        expect(hub.transport.startSessions.single.confirmed, isTrue);
        await tester.pump(const Duration(seconds: 1));
      });
    }

    testWidgets('due tocchi mentre si chiede l\'impronta: un solo avvio', (
      tester,
    ) async {
      final asked = <Completer<bool>>[];
      final (hub, container) = await _pump(
        tester,
        _Mode.full,
        gate: DeviceUnlock(
          authenticate: ({
            required String localizedReason,
            required bool biometricOnly,
          }) {
            final answer = Completer<bool>();
            asked.add(answer);
            return answer.future;
          },
        ),
      );
      await _openSheet(tester, _Mode.full, container);
      await _enterPrompt(tester, 'Spiega');
      await _tapStart(tester);
      await _tapStart(tester);
      expect(asked, hasLength(1));
      expect(hub.transport.startSessions, isEmpty);
      asked.single.complete(true);
      await _pumpFrames(tester);
      expect(hub.transport.startSessions, hasLength(1));
      await tester.pump(const Duration(seconds: 1));
    });
  });

  for (final size in const <Size>[Size(316, 349), Size(360, 360)]) {
    testWidgets('Cover ${size.width.toInt()}: un avvio rifiutato si legge e i '
        'tasti restano al loro posto', (tester) async {
      final (hub, container) = await _pump(tester, _Mode.cover);
      // I margini della barra di stato e dei gesti, come sul telefono.
      tester.view.physicalSize = size;
      tester.view.padding = const FakeViewPadding(top: 28, bottom: 24);
      addTearDown(tester.view.resetPadding);
      await tester.pumpWidget(_harness(container));
      await _pumpFrames(tester);
      await _openSheet(tester, _Mode.cover, container);
      await _enterPrompt(tester, 'Un lavoro');
      await tester.drag(
        find.byKey(const ValueKey<String>('hand-off.body')),
        const Offset(0, -400),
      );
      await _pumpFrames(tester);
      hub.transport.nextStartOutcome = SimulatedStartOutcome.rejectedByAdapter;
      await _tapStart(tester);
      final receipt = find.byKey(const Key('new-task.receipt'));
      await _waitFor(
        tester,
        () => receipt.evaluate().isNotEmpty,
        because: 'rifiuto',
      );
      await _pumpFrames(tester);
      await _pumpFrames(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(receipt).dy, lessThan(size.height / 2));
      expect(
        tester.getBottomLeft(find.byKey(const Key('new-task.start'))).dy,
        lessThanOrEqualTo(size.height),
      );
      // Il testo c'è ancora, e ci si arriva.
      await _enterPrompt(tester, 'Un lavoro, di nuovo');
      expect(tester.takeException(), isNull);
    });
  }

  for (final mode in _Mode.values) {
    testWidgets('${mode.name}: la tastiera che si apre non toglie il campo a '
        'chi scrive', (tester) async {
      final (_, container) = await _pump(tester, mode);
      await _openSheet(tester, mode, container);
      final prompt = find.byKey(const Key('new-task.prompt'));
      await tester.tap(prompt);
      await _pumpFrames(tester);
      final focus = FocusManager.instance.primaryFocus;
      expect(tester.testTextInput.isVisible, isTrue);
      tester.view.viewInsets = FakeViewPadding(
        bottom: mode == _Mode.cover ? 200 : 330,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        _harness(
          container,
          features: mode == _Mode.flex
              ? const <DisplayFeature>[_tabletopFold]
              : const <DisplayFeature>[],
        ),
      );
      await _pumpFrames(tester);
      expect(FocusManager.instance.primaryFocus, same(focus));
      expect(tester.testTextInput.isVisible, isTrue);
      expect(prompt.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  group('AD-093: progetto nuovo', () {
    const agents = <String>['claude-code', 'zcode'];
    ScenarioHub hub({
      bool? approved = true,
      List<ProjectSummary> projects = const <ProjectSummary>[],
    }) {
      final hub = ScenarioHub.sessionStart(
        journal: const <ProtocolMessage>[],
        projects: projects,
      );
      hub.transport.newProjects = approved == null
          ? null
          : NewProjects(approved: approved, agents: agents);
      return hub;
    }

    for (final mode in _Mode.values) {
      testWidgets('${mode.name}: si dà il nome, con un\'impronta sola nasce '
          'e l\'agente parte da lì', (tester) async {
        final calls = <String>[];
        final (scenario, container) = await _pump(
          tester,
          mode,
          hub: hub(),
          gate: _gate(calls: calls),
        );
        await _openSheet(tester, mode, container);
        // Senza altri progetti è già scelto.
        expect(_active(tester, 'new-task.project.new'), isTrue);
        await _enterPrompt(tester, 'Fammi una lista della spesa');
        expect(_startKey(tester).onTap, isNull, reason: 'manca il nome');
        await tester.ensureVisible(_chip('new-task.name'));
        await tester.enterText(_chip('new-task.name'), 'Lista/della: spesa');
        await _pumpFrames(tester);
        expect(find.text('Listadella spesa'), findsOneWidget,
            reason: 'ciò che una cartella non accetta non si scrive');
        await tester.enterText(_chip('new-task.name'), 'Lista della spesa');
        await _pumpFrames(tester);
        await _tapStart(tester);
        await _waitFor(
          tester,
          () => scenario.transport.startSessions.isNotEmpty,
        );
        expect(calls, hasLength(1));
        expect(scenario.transport.createdProjects, ['Lista della spesa']);
        expect(
          scenario.transport.startSessions.single.projectId,
          scenario.transport.projects.single.projectId,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('${mode.name}: la cartella non è ancora approvata: si dice '
          'dove farlo, e non si parte', (tester) async {
        final (_, container) = await _pump(
          tester,
          mode,
          hub: hub(approved: false),
        );
        await _openSheet(tester, mode, container);
        await _enterPrompt(tester, 'Fammi una lista della spesa');
        expect(_chip('new-task.name'), findsNothing);
        // La cartella dei progetti nuovi, e quelli che ci sono già.
        expect(find.textContaining('Totum → Progetti'), findsNWidgets(2));
        expect(_startKey(tester).onTap, isNull);
      });
    }

    testWidgets('senza progetti si dice il passo esatto, e appena fatto la '
        'pagina si aggiorna da sé con il testo intatto', (tester) async {
      final scenario = hub(approved: false);
      final (_, container) = await _pump(tester, _Mode.full, hub: scenario);
      await _openSheet(tester, _Mode.full, container);
      await _enterPrompt(tester, 'Fammi una lista della spesa');
      expect(find.textContaining('aggiungi quelli che ti propone'), findsOneWidget);
      expect(find.textContaining('si aggiorna da sola'), findsOneWidget);
      final asked = scenario.transport.projectListRequests.length;
      scenario.transport
        ..projects = defaultFixtureProjects
        ..newProjects = NewProjects(approved: true, agents: agents);
      var flickered = false;
      final watch = container.listen(
        totumProvider.select((st) => st.projects.status),
        (_, status) => flickered |= status != ProjectCatalogStatus.ready,
      );
      await tester.pump(const Duration(seconds: 6));
      await _pumpFrames(tester);
      expect(scenario.transport.projectListRequests.length, greaterThan(asked));
      expect(flickered, isFalse, reason: 'la pagina non lampeggia');
      expect(_chip('new-task.project.$_daemonProject'), findsOneWidget);
      expect(find.text('Fammi una lista della spesa'), findsOneWidget);
      // Sistemato tutto, non chiede più.
      final settled = scenario.transport.projectListRequests.length;
      await tester.pump(const Duration(seconds: 20));
      expect(scenario.transport.projectListRequests.length, settled);
      watch.close();
    });

    testWidgets('dice che l\'agente chiuso si avvia da solo', (tester) async {
      final (_, container) = await _pump(
        tester,
        _Mode.full,
        hub: hub(projects: defaultFixtureProjects),
      );
      await _openSheet(tester, _Mode.full, container);
      expect(find.textContaining('si avvia da solo'), findsOneWidget);
    });

    testWidgets('con altri progetti si sceglie, e si torna indietro', (
      tester,
    ) async {
      final (scenario, container) = await _pump(
        tester,
        _Mode.full,
        hub: hub(projects: defaultFixtureProjects),
      );
      await _openSheet(tester, _Mode.full, container);
      expect(_active(tester, 'new-task.project.new'), isFalse);
      expect(_chip('new-task.name'), findsNothing);
      await _choose(tester, 'new-task.project.new');
      expect(_active(tester, 'new-task.project.new'), isTrue);
      expect(_active(tester, 'new-task.project.$_daemonProject'), isFalse);
      await tester.enterText(_chip('new-task.name'), 'Prova');
      await _pumpFrames(tester);
      // Cambiare agente non butta il nome.
      await _choose(tester, 'new-task.agent.gemini-cli');
      expect(find.text('Prova'), findsOneWidget);
      await _choose(tester, 'new-task.project.$_daemonProject');
      expect(_chip('new-task.name'), findsNothing);
      await _enterPrompt(tester, 'Ciao');
      await _tapStart(tester);
      await _waitFor(
        tester,
        () => scenario.transport.startSessions.isNotEmpty,
      );
      expect(scenario.transport.createdProjects, isEmpty);
    });

    testWidgets('Cover: scegliendolo, il campo del nome viene in vista', (
      tester,
    ) async {
      final (_, container) = await _pump(
        tester,
        _Mode.cover,
        hub: hub(
          projects: <ProjectSummary>[
            for (var p = 0; p < 6; p++)
              ProjectSummary(
                projectId: 'prj.000000000000000$p',
                label: 'un progetto lungo $p',
                agents: agents,
              ),
          ],
        ),
      );
      await _openSheet(tester, _Mode.cover, container);
      await _choose(tester, 'new-task.project.new');
      await _pumpFrames(tester);
      expect(_chip('new-task.name').hitTestable(), findsOneWidget);
      expect(
        tester.getBottomLeft(_chip('new-task.name')).dy,
        lessThan(tester.getTopLeft(_chip('new-task.start')).dy),
      );
    });

    testWidgets('un computer che non lo sa fare: la scelta non c\'è', (
      tester,
    ) async {
      final (_, container) = await _pump(
        tester,
        _Mode.full,
        hub: hub(approved: null, projects: defaultFixtureProjects),
      );
      await _openSheet(tester, _Mode.full, container);
      expect(_chip('new-task.project.new'), findsNothing);
    });

    testWidgets('nome già preso: si legge, e il nome resta da correggere', (
      tester,
    ) async {
      final scenario = hub()
        ..transport.nextNewProjectRefusal = NewProjectRefusal.nameTaken;
      final (_, container) = await _pump(tester, _Mode.cover, hub: scenario);
      await _openSheet(tester, _Mode.cover, container);
      await _enterPrompt(tester, 'Fammi una lista');
      await tester.ensureVisible(_chip('new-task.name'));
      await tester.enterText(_chip('new-task.name'), 'Prova');
      await _pumpFrames(tester);
      await _tapStart(tester);
      await _waitFor(
        tester,
        () => find
            .text('C\'è già una cartella con questo nome.')
            .evaluate()
            .isNotEmpty,
      );
      expect(scenario.transport.startSessions, isEmpty);
      expect(container.read(totumProvider).startDraft.newName, 'Prova');
    });
  });

  group('molti agenti e molti progetti', () {
    ScenarioHub crowded() => ScenarioHub.sessionStart(
      journal: const <ProtocolMessage>[],
      projects: <ProjectSummary>[
        for (var p = 0; p < 9; p++)
          ProjectSummary(
            projectId: 'prj.000000000000000$p',
            label: 'progetto $p',
            // Un progetto ne porta al più sedici: i venti stanno in due.
            agents: <String>[
              for (var a = 10; a < 30; a++)
                if (a < 14 || (p == 8 ? a >= 20 : a < 20)) 'agente-$a',
            ],
          ),
      ],
    );

    for (final mode in _Mode.values) {
      testWidgets('${mode.name}: tre in vista, gli altri si cercano', (
        tester,
      ) async {
        final (_, container) = await _pump(tester, mode, hub: crowded());
        await _openSheet(tester, mode, container);
        expect(_chip('new-task.agent.agente-10'), findsOneWidget);
        expect(_chip('new-task.agent.agente-12'), findsOneWidget);
        expect(_chip('new-task.agent.agente-13'), findsNothing);
        expect(find.text('Altri 17'), findsOneWidget);
        await _choose(tester, 'new-task.agent.more');
        await _pumpFrames(tester);
        await tester.enterText(_chip('pick.find'), '17');
        await _pumpFrames(tester);
        await tester.tap(_chip('pick.agente-17'));
        await _pumpFrames(tester);
        await _pumpFrames(tester);
        // Scelto dall'elenco, si vede fra i primi.
        expect(_active(tester, 'new-task.agent.agente-17'), isTrue);
        expect(find.text('Altri 17'), findsOneWidget);
        expect(container.read(totumProvider).startDraft.productId, 'agente-17');

        await _choose(tester, 'new-task.project.more');
        await _pumpFrames(tester);
        await tester.enterText(_chip('pick.find'), 'non esiste');
        await _pumpFrames(tester);
        expect(find.text('Nessun risultato.'), findsOneWidget);
        await tester.enterText(_chip('pick.find'), 'progetto 7');
        await _pumpFrames(tester);
        await tester.tap(_chip('pick.prj.0000000000000007'));
        await _pumpFrames(tester);
        await _pumpFrames(tester);
        expect(_active(tester, 'new-task.project.prj.0000000000000007'), isTrue);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('chi lavora intanto non sposta i tasti sotto il dito', (
      tester,
    ) async {
      final (hub, container) = await _pump(tester, _Mode.full, hub: crowded());
      await _openSheet(tester, _Mode.full, container);
      final before = tester.getCenter(_chip('new-task.agent.agente-10'));
      hub.publishSession(
        const SessionView(
          sessionId: 's.new',
          productId: 'agente-19',
          projectId: 'prj.0000000000000004',
          revision: 1,
          mode: SessionMode.managed,
          state: ProtocolSessionState.working,
          capabilities: <String>['readStatus'],
        ),
      );
      await _pumpFrames(tester);
      expect(tester.getCenter(_chip('new-task.agent.agente-10')), before);
      // Riaprendo la pagina è fra i primi.
      container.read(totumProvider.notifier).closeSheet();
      await _pumpFrames(tester);
      await _openSheet(tester, _Mode.full, container);
      expect(_active(tester, 'new-task.agent.agente-19'), isTrue);
    });
  });
}

/// Il foglio dei dettagli di una certa sessione.
Matcher _detailOf(String sessionId) =>
    isA<DetailSheet>().having((sheet) => sheet.id, 'id', sessionId);
