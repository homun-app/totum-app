import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/widgets/work_page.dart';
import 'package:totum_flutter/widgets/sheet_detail.dart' show InfoSheetBody;
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

ScenarioHub _hub([ScenarioHub Function()? make]) {
  final hub = (make ?? ScenarioHub.new)();
  addTearDown(hub.transport.close);
  return hub;
}

Future<void> _openDetail(WidgetTester tester, ProviderContainer container, String id) async {
  container.read(totumProvider.notifier).setSheet(DetailSheet(id));
  await settle(tester);
}

/// Cerca un testo soltanto dentro il foglio del dettaglio: la home sta
/// sotto, attenuata, con i nomi degli agenti.
Finder inSheet(String text) => find.descendant(
      of: find.byWidgetPredicate((w) => w is WorkPage || w is InfoSheetBody),
      matching: find.text(text),
    );

/// Nessun testo visibile porta il gergo del contratto.
void expectNoJargon(WidgetTester tester) {
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final data = text.data ?? '';
    expect(data, isNot(contains('(managed)')));
    expect(data, isNot(contains('(policy)')));
    expect(data, isNot(contains('(reported)')));
    expect(data, isNot(contains('rev ')));
    expect(data, isNot(contains('digest')));
    expect(data, isNot(contains('(M1)')));
    expect(data, isNot(contains('wire')));
    expect(data, isNot(contains('opaca')));
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('si apre su ciò che succede; i dettagli sono in un foglio', (tester) async {
    final container = await pumpHome(tester, transport: FixtureChannel(_hub().transport));
    await _openDetail(tester, container, 'totum.session.1');

    expect(find.byType(WorkPage), findsOneWidget);
    expect(find.byKey(const Key('detail.tab.info')), findsOneWidget);
    expect(find.text('Eventi'), findsNothing);
    expect(find.textContaining('Capability'), findsNothing);
    // Attività: il comando com'è, una volta sola, con il rischio.
    final command = find.byKey(const Key('request.command'));
    expect(
      find.descendant(
        of: command,
        matching: find.byWidgetPredicate(
          (w) => w is SelectableText && w.data == 'Run the project test suite',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: command, matching: find.text('Rischio medio')),
      findsOneWidget,
    );
    expectNoJargon(tester);

    await tester.tap(find.byKey(const Key('detail.tab.info')));
    await settle(tester);
    expect(find.text('COSA PUOI FARE DA QUI'), findsOneWidget);
    // La cronologia sta con le informazioni.
    expect(
      find.descendant(
        of: find.byType(InfoSheetBody),
        matching: find.textContaining('Richiesta · Rischio medio:'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('«Info»: agente, computer, progetto, origine e cosa si può fare da qui', (tester) async {
    // `totum.session.1`: Codex, osservata da Totum ma decidibile.
    final container = await pumpHome(tester, transport: FixtureChannel(_hub().transport));
    await _openDetail(tester, container, 'totum.session.1');
    await tester.tap(find.byKey(const Key('detail.tab.info')));
    await settle(tester);

    for (final row in <String>['Agente', 'Computer', 'Progetto', 'Stato', 'Origine']) {
      expect(inSheet(row), findsOneWidget, reason: row);
    }
    expect(inSheet('Codex'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(WorkPage),
        matching: find.textContaining('Codex · '),
      ),
      findsNothing,
      reason: 'il titolo è già il progetto: la riga piccola non lo ripete',
    );
    expect(inSheet('Mac di casa'), findsOneWidget);
    expect(inSheet('proj.alpha'), findsNWidgets(3), reason: 'le due intestazioni e la riga');
    expect(inSheet('Aperta sul computer, seguita da Totum'), findsOneWidget);
    expect(inSheet('Avviata da Totum'), findsNothing);
    expect(find.byKey(const Key('detail.abilities')), findsOneWidget);
    expect(inSheet('Puoi approvare e rifiutare.'), findsOneWidget);
    expect(inSheet('Puoi seguire l\'attività dell\'agente.'), findsOneWidget);
    expectNoJargon(tester);
  });

  testWidgets('una sessione avviata da Totum lo dice', (tester) async {
    final container = await pumpHome(tester, transport: FixtureChannel(_hub().transport));
    // `totum.session.5`: sessione in lavorazione avviata da Totum.
    await _openDetail(tester, container, 'totum.session.5');
    await tester.tap(find.byKey(const Key('detail.tab.info')));
    await settle(tester);
    expect(inSheet('Avviata da Totum'), findsOneWidget);
    expect(inSheet('Puoi seguire l\'attività dell\'agente.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(WorkPage),
        matching: find.textContaining('Puoi solo osservare'),
      ),
      findsNothing,
      reason: 'un agente al lavoro non chiede nulla: non è un limite',
    );
    expect(inSheet(itL10n.abilityNothingAsked), findsOneWidget);
  });

  testWidgets('i dettagli tecnici stanno chiusi e si aprono soltanto su richiesta', (tester) async {
    final container = await pumpHome(tester, transport: FixtureChannel(_hub().transport));
    await _openDetail(tester, container, 'totum.session.1');
    await tester.tap(find.byKey(const Key('detail.tab.info')));
    await settle(tester);

    // Chiusi per default: niente identificativi né nomi del contratto.
    expect(find.byKey(const Key('technical.body')), findsNothing);
    expect(find.text('totum.session.1'), findsNothing);
    expect(find.text('decideApproval'), findsNothing);
    expect(find.text('DETTAGLI TECNICI'), findsOneWidget);
    expectNoJargon(tester);

    // Si aprono con un tocco esplicito...
    await tester.ensureVisible(find.byKey(const Key('technical.toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('technical.toggle')));
    await settle(tester);
    expect(find.byKey(const Key('technical.body')), findsOneWidget);
    await tester.ensureVisible(find.text('CAPABILITY ASSENTI'));
    await settle(tester);
    expect(inSheet('totum.session.1'), findsOneWidget);
    expect(inSheet('decideApproval'), findsOneWidget);
    expect(inSheet('CAPABILITY PRESENTI'), findsOneWidget);
    expect(inSheet('CAPABILITY ASSENTI'), findsOneWidget);
    expect(
      inSheet(unavailableCapabilityReasonLabel(itL10n, 
        UnavailableCapabilityReason.sessionNotPrepared,
      )),
      findsOneWidget,
    );

    // ...e si richiudono.
    await tester.ensureVisible(find.byKey(const Key('technical.toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('technical.toggle')));
    await settle(tester);
    expect(find.byKey(const Key('technical.body')), findsNothing);
  });

  testWidgets('una sessione che non si può decidere dice il motivo vero e che cosa fare',
      (tester) async {
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_hub(() => ScenarioHub.capabilityGaps()).transport),
    );
    // `totum.session.readonly`: in approvazione, osservata, senza
    // `decideApproval`.
    await _openDetail(tester, container, 'totum.session.readonly');
    await tester.tap(find.byKey(const Key('detail.tab.info')));
    await settle(tester);

    expect(inSheet('Aperta sul computer, seguita da Totum'), findsOneWidget);
    expect(inSheet('Gemini CLI'), findsWidgets);
    expect(
      inSheet(unavailableCapabilityReasonLabel(itL10n,
        UnavailableCapabilityReason.notImplemented,
      )),
      findsWidgets,
    );
    expect(inSheet('Puoi approvare e rifiutare.'), findsNothing);
    // Il motivo, e nessun tasto di decisione.
    expect(workKey('approve'), findsNothing);
    expect(workKey('reject'), findsNothing);
    expectNoJargon(tester);
  });

  testWidgets('una sessione osservata con stato ignoto dice che non è verificabile', (tester) async {
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_hub(() => ScenarioHub.capabilityGaps()).transport),
    );
    await _openDetail(tester, container, 'totum.session.unknown');
    await tester.tap(find.byKey(const Key('detail.tab.info')));
    await settle(tester);

    expect(inSheet('Stato ignoto'), findsWidgets);
    expect(inSheet('Aperta sul computer, seguita da Totum'), findsOneWidget);
    expect(inSheet('L\'agente non accetta decisioni da qui.'), findsOneWidget);
    expect(workKey('mic'), findsNothing);
    expectNoJargon(tester);
  });
}
