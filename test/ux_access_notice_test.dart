// La riga dell'accesso non concesso: capita con un `welcome` a grant vuoti,
// cioè con un computer che ha ancora il daemon precedente a quello che
// assegna i permessi al pairing. È una riga sobria in cima alla home, senza
// comandi né comandi da terminale, e sparisce da sé appena i grant arrivano.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/connection_status.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/ui.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const String _line =
    'Il computer non ha ancora dato accesso a questo telefono. '
    'Sul computer: Totum → Connessioni → Modifica permessi.';
final Finder _notice = find.byKey(const Key('access.notice'));

/// Un telefono appena associato, con un computer che parte da grant vuoti.
ScenarioHub _freshPhone() {
  final hub = ScenarioHub(grants: ControllerGrantConfig.none);
  addTearDown(hub.transport.close);
  return hub;
}

/// Dopo che l'hub ha chiuso lo stream per `grantsChanged`: il canale si
/// riapre (la chiusura e la riapertura nascono fuori dal tempo finto) e
/// arriva lo snapshot con i grant [granted] o senza.
Future<void> _reopened(
  WidgetTester tester,
  ProviderContainer container, {
  required bool granted,
}) async {
  await turnEventLoop(tester, turns: 6);
  await waitFor(
    tester,
    () =>
        container.read(totumProvider).connectionState ==
            ConnectionLifecycleState.streaming &&
        container.read(totumProvider).grants.allowsNothing == !granted,
    because: granted ? 'stream riaperto con i grant nuovi' : 'stream riaperto senza grant',
  );
  await settle(tester);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('telefono appena associato: una riga sobria in cima, senza comandi',
      (tester) async {
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_freshPhone().transport),
    );

    final state = container.read(totumProvider);
    expect(state.connectionState, ConnectionLifecycleState.streaming);
    expect(state.grants.allowsNothing, isTrue);

    expect(_notice, findsOneWidget);
    expect(find.text(_line), findsOneWidget);
    // Una riga e basta: nessun comando, nessun «Copia», nessun tasto, e le
    // parole del terminale non ci sono.
    expect(
      find.descendant(of: _notice, matching: find.byType(TotumKey)),
      findsNothing,
    );
    expect(find.textContaining('totum '), findsNothing);
    expect(find.textContaining('Copia'), findsNothing);
    expect(find.textContaining('terminale'), findsNothing);
    expect(find.byKey(const Key('command.block')), findsNothing);

    // Sta in cima, prima dell'elenco.
    expect(
      tester.getRect(_notice).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(const Key('connection.label'))).top + 300,
      ),
    );
    // Sobria: testo attenuato, nessuna carta né bordo d'avviso.
    final text = tester.widget<Text>(find.text(_line));
    expect(text.style?.color, TotumColors.dark.mutedForeground);
  });

  testWidgets(
      'grant vuoti → la riga appare → grant concessi con grantsChanged → la riga '
      'sparisce e le azioni compaiono, senza riavvio', (tester) async {
    // Sulla Cover i tasti della richiesta in approvazione stanno in basso,
    // pronti per un controllo a colpo d'occhio.
    final hub = _freshPhone();
    final container = await pumpHome(
      tester,
      size: modeWindows[MobileMode.cover]!,
      transport: FixtureChannel(hub.transport),
    );

    expect(container.read(totumProvider).grants.allowsNothing, isTrue);
    expect(find.text(_line), findsOneWidget);
    expect(find.text('Approva'), findsNothing);
    expect(find.text('Rifiuta'), findsNothing);
    expect(
      container.read(totumProvider).sessions.any((s) => s.canApprove),
      isFalse,
    );

    // Dal computer il proprietario concede i permessi: l'hub chiude lo stream
    // con `resyncRequired(grantsChanged)`.
    hub.updateGrants(ControllerGrantConfig.localTest);
    await _reopened(tester, container, granted: true);

    // La riga sparisce e le azioni compaiono, senza riavvio né gesti.
    expect(_notice, findsNothing);
    expect(find.text(_line), findsNothing);
    expect(showsAccessNotice(container.read(totumProvider)), isFalse);
    expect(
      container.read(totumProvider).sessions.any(
            (s) => s.canApprove && s.status == Status.approval,
          ),
      isTrue,
    );
    expect(workKey('approve'), findsWidgets);
    expect(workKey('reject'), findsWidgets);
    expect(tester.takeException(), isNull);

    // E se l'amministrazione li toglie di nuovo, la riga torna.
    hub.updateGrants(ControllerGrantConfig.none);
    await _reopened(tester, container, granted: false);
    expect(find.text(_line), findsOneWidget);
    // Senza permessi non arriva nessuna sessione: non c'è nulla da comandare.
    expect(workKey('approve'), findsNothing);
  });

  test('la riga non si mostra senza stream aperto', () {
    for (final state in ConnectionLifecycleState.values) {
      if (state == ConnectionLifecycleState.streaming) continue;
      expect(
        showsAccessNotice(
          TotumState(
            sessions: const <Session>[],
            connectionState: state,
            grants: ControllerGrantConfig.none,
          ),
        ),
        isFalse,
        reason: state.name,
      );
    }
    // A stream aperto conta solo che i grant consentano qualcosa.
    expect(
      showsAccessNotice(
        TotumState(
          sessions: const <Session>[],
          connectionState: ConnectionLifecycleState.streaming,
          grants: ControllerGrantConfig.fullAccess,
        ),
      ),
      isFalse,
    );
  });

  testWidgets('con i grant concessi la riga non compare', (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await pumpHome(tester, transport: FixtureChannel(hub.transport));

    expect(_notice, findsNothing);
    expect(find.text(_line), findsNothing);
  });

  testWidgets('su Flex la riga sta nella metà superiore, sopra la cerniera',
      (tester) async {
    await pumpHome(
      tester,
      size: modeWindows[MobileMode.flex]!,
      features: modeFeatures(MobileMode.flex),
      transport: FixtureChannel(_freshPhone().transport),
    );

    final line = tester.getRect(_notice);
    final hinge = tester.getRect(find.byKey(const Key('flex.hinge')));
    expect(line.bottom, lessThanOrEqualTo(hinge.top));
    expect(find.text(_line), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'con grant parziali niente righe d\'avviso: le azioni non concesse si '
      'aprono col loro motivo', (tester) async {
    // Un telefono che vede le sessioni e può rispondere, ma non approvare:
    // nessuna riga in cima, e la richiesta in approvazione resta senza tasti.
    final hub = ScenarioHub(
      grants: const ControllerGrantConfig(
        destinations: <String>{'hub'},
        allowedKinds: <RequestKind>{RequestKind.input},
      ),
    );
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: modeWindows[MobileMode.cover]!,
      transport: FixtureChannel(hub.transport),
    );

    expect(_notice, findsNothing);
    final approval = container
        .read(totumProvider)
        .sessions
        .where((s) => s.status == Status.approval)
        .toList();
    expect(approval, isNotEmpty);
    for (final session in approval) {
      expect(session.canApprove, isFalse, reason: session.id);
      expect(session.approveUnavailableReason, isNotNull, reason: session.id);
    }
    expect(workKey('approve'), findsNothing);
    container
        .read(totumProvider.notifier)
        .setSheet(DetailSheet(approval.first.id));
    await settle(tester);
    expect(
      inWork(
        find.text(approval.first.approveUnavailableReason!.text(itL10n)),
      ),
      findsOneWidget,
    );
    expect(workKey('approve'), findsNothing);
    expect(workKey('reject'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
