import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/sheet_confirm.dart';
import 'package:totum_flutter/widgets/ui.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

ScenarioHub _hub() {
  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  return hub;
}

/// Apre una richiesta ad alto rischio e arriva al foglio di conferma.
Future<ProviderContainer> _openConfirm(WidgetTester tester) async {
  final container = await pumpHome(
    tester,
    transport: FixtureChannel(_hub().transport),
  );
  container.read(totumProvider.notifier).setSheet(const ConfirmSheet('totum.session.2'));
  await settle(tester);
  expect(find.text('Tieni premuto per approvare'), findsOneWidget);
  return container;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('etichette per il lettore di schermo', () {
    testWidgets('righe, glifi, tasti icona e filtri hanno un nome', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester, transport: FixtureChannel(_hub().transport));

      // La riga dice agente, computer, progetto, stato, compito e quando è
      // stata aggiornata, in una sola etichetta da pulsante.
      final row = find.semantics.byLabel(
        RegExp(
          r'^Codex, Mac di casa, proj\.alpha\. Chiede il permesso\. '
          r'Run the project test suite\. Aggiornato (ora|\d+ min fa)',
        ),
      );
      expect(row, findsOne);
      expect(
        row.evaluate().single.getSemanticsData().flagsCollection.isButton,
        isTrue,
      );
      expect(
        find.semantics.byLabel(RegExp(r'^Cursor, Mac di casa, proj\.frontend\. Ti chiede\. ')),
        findsOne,
      );

      // I tasti della barra e il wordmark.
      for (final label in <String>['Filtri', 'Affida', 'Impostazioni']) {
        expect(find.semantics.byLabel(label), findsOne, reason: label);
      }
      expect(find.semantics.byLabel('Totum: impostazioni'), findsOne);

      // I pulsanti con un testo sono pulsanti anche per il lettore di schermo.
      await tester.tap(find.text('Run the project test suite'));
      await settle(tester);
      for (final label in <String>['Rifiuta', 'Approva']) {
        final node = find.semantics.byLabel(label);
        expect(node, findsOne, reason: label);
        expect(
          node.evaluate().single.getSemanticsData().flagsCollection.isButton,
          isTrue,
          reason: label,
        );
      }

      // I filtri, aperti, portano nome e conteggio.
      await tester.tap(find.byKey(const Key('detail.back')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('home.filters')));
      await settle(tester);
      for (final label in <String>[
        'Ti aspettano',
        'Al lavoro',
        'Finiti',
        'Fermi',
      ]) {
        // Lo stato si legge anche sulle righe.
        expect(
          find.textContaining(label, findRichText: true),
          findsWidgets,
          reason: 'nome visibile: $label',
        );
        expect(
          find.semantics.byLabel(RegExp('^$label: \\d+ lavor[io]\$')),
          findsOne,
          reason: 'etichetta semantica: $label',
        );
      }
      handle.dispose();
    });

    testWidgets('ogni tasto icona di ogni foglio ha un\'etichetta', (tester) async {
      final handle = tester.ensureSemantics();
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(_hub().transport),
      );

      Future<void> expectIconKeysLabelled(String where) async {
        for (final element in find.byType(TotumKey).evaluate()) {
          final key = element.widget as TotumKey;
          final iconOnly = key.size == TotumKeySize.icon ||
              key.size == TotumKeySize.iconSm;
          if (!iconOnly) continue;
          expect(
            key.semanticLabel,
            isNotNull,
            reason: 'tasto icona senza etichetta in $where',
          );
        }
      }

      await expectIconKeysLabelled('la home');

      container.read(totumProvider.notifier).setSheet(const SettingsSheet());
      await settle(tester);
      await expectIconKeysLabelled('le impostazioni');

      container.read(totumProvider.notifier).setSheet(const DetailSheet('totum.session.3'));
      await settle(tester);
      await expectIconKeysLabelled('il dettaglio di una sessione in input');
      expect(find.semantics.byLabel(itL10n.semanticDictateReply), findsOne);

      container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
      await settle(tester);
      await expectIconKeysLabelled('«Nuova attività»');
      expect(find.semantics.byLabel('Detta l\'istruzione'), findsOne);
      handle.dispose();
    });

    testWidgets('una riga con lo Stato ignoto lo dice anche a chi non vede il glifo',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(
        tester,
        transport: FixtureChannel(_hub().transport),
      );
      // La sessione dallo stato non verificabile sta in un progetto chiuso.
      await openProjects(tester);
      await tester.ensureVisible(find.textContaining('Stato non verificabile'));
      await settle(tester);
      expect(
        find.semantics.byLabel(
          RegExp(r'^Reference, Mac di casa, proj\.lab\. Stato ignoto\. '),
        ),
        findsOne,
      );
      expect(find.text('Ignoto'), findsNothing, reason: 'in italiano e per esteso');
      expect(find.textContaining('Stato non verificabile'), findsOneWidget);
      handle.dispose();
    });
  });

  group('conferma accessibile in due passi', () {
    testWidgets('con la navigazione accessibile ogni tocco prepara e poi conferma',
        (tester) async {
      final handle = tester.ensureSemantics();
      final channel = CountingChannel(FixtureChannel(_hub().transport));
      await pumpHome(tester, transport: channel, accessibleNavigation: true);
      await tester.tap(find.text('Reload production reverse proxy configuration'));
      await settle(tester);
      await press(tester, workKey('approve'));

      // Il tasto dice cosa fare, senza pressione prolungata.
      expect(find.text('Tocca due volte per approvare'), findsOneWidget);
      expect(find.text('Tieni premuto per approvare'), findsNothing);
      final before = channel.decisions;

      // Il primo tocco prepara la conferma e non invia nulla.
      await tester.tap(find.text('Tocca due volte per approvare'));
      await settle(tester);
      expect(find.text('Tocca ancora per approvare'), findsOneWidget);
      expect(channel.decisions, before);

      // Il secondo la invia, una volta sola.
      await tester.tap(find.text('Tocca ancora per approvare'));
      await settle(tester);
      expect(channel.decisions, before + 1);
      expect(find.text('Tocca ancora per approvare'), findsNothing);
      handle.dispose();
    });

    testWidgets('senza il secondo passo la conferma si disarma da sola', (tester) async {
      final handle = tester.ensureSemantics();
      final channel = CountingChannel(FixtureChannel(_hub().transport));
      await pumpHome(tester, transport: channel, accessibleNavigation: true);
      await tester.tap(find.text('Reload production reverse proxy configuration'));
      await settle(tester);
      await press(tester, workKey('approve'));
      final before = channel.decisions;

      await tester.tap(find.text('Tocca due volte per approvare'));
      await settle(tester);
      expect(find.text('Tocca ancora per approvare'), findsOneWidget);

      // Passa la finestra di conferma: si torna a due passi.
      await tester.pump(confirmArmWindow);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Tocca due volte per approvare'), findsOneWidget);
      // Un tocco solo, adesso, non basta più.
      await tester.tap(find.text('Tocca due volte per approvare'));
      await settle(tester);
      expect(channel.decisions, before);
      handle.dispose();
    });

    testWidgets('l\'azione semantica esplicita mantiene i due passi anche senza navigazione accessibile',
        (tester) async {
      final handle = tester.ensureSemantics();
      final container = await _openConfirm(tester);
      final confirm = find.semantics.byLabel('Conferma esplicita per approvare');
      expect(
        confirm.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
      expect(
        confirm.evaluate().single.getSemanticsData().hint,
        contains('la prima prepara la conferma, la seconda la invia'),
      );

      tester.semantics.tap(confirm);
      await settle(tester);
      expect(container.read(totumProvider).sheet, isA<ConfirmSheet>());
      expect(
        confirm.evaluate().single.getSemanticsData().hint,
        contains('Attiva ancora per confermare'),
      );

      tester.semantics.tap(confirm);
      await settle(tester);
      expect(container.read(totumProvider).sheet, isNull);
      handle.dispose();
    });
  });

  group('testo ingrandito', () {
    const scale = 1.3;
    for (final mode in MobileMode.values) {
      testWidgets('a 1,3× in modalità ${mode.name} niente va in overflow', (tester) async {
        final container = await pumpHome(
          tester,
          size: modeWindows[mode]!,
          features: modeFeatures(mode),
          transport: FixtureChannel(_hub().transport),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);

        // L'elenco e i filtri, con i loro nomi, nella geometria di ogni
        // modalità.
        switch (mode) {
          case MobileMode.full:
            await tester.tap(find.text('Run the project test suite').first);
            await settle(tester);
            expect(find.byKey(const Key('request.command')), findsOneWidget);
            await tester.tap(find.byKey(const Key('detail.back')));
            await settle(tester);
            await tester.tap(find.byKey(const Key('home.filters')));
            await settle(tester);
            await tester.tap(find.byKey(const Key('page.close')));
          case MobileMode.flex:
            await tester.tap(find.byKey(const Key('home.filters')));
            await settle(tester);
            expect(find.text('Ti aspettano'), findsWidgets);
            await tester.tap(find.byKey(const Key('page.close')));
          case MobileMode.cover:
            while (find.byKey(const Key('desk.agents')).evaluate().isEmpty) {
              await tester.fling(
                find.byKey(const Key('cover.pages')),
                const Offset(-250, 0),
                1500,
              );
              await tester.pumpAndSettle(const Duration(milliseconds: 50));
              expect(tester.takeException(), isNull);
            }
        }
        await settle(tester);
        expect(tester.takeException(), isNull);

        // Il foglio di conferma.
        container.read(totumProvider.notifier).setSheet(const ConfirmSheet('totum.session.2'));
        await settle(tester);
        expect(find.text('Tieni premuto per approvare'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Le impostazioni, con i dettagli tecnici aperti e la sezione di sviluppo.
        container.read(totumProvider.notifier).setSheet(const SettingsSheet());
        await settle(tester);
        await tester.ensureVisible(find.byKey(const Key('technical.toggle')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('technical.toggle')));
        await settle(tester);
        await tester.dragUntilVisible(
          find.byKey(const Key('dev.unlock')),
          find.byType(SingleChildScrollView).last,
          const Offset(0, -200),
        );
        await settle(tester);
        expect(find.byKey(const Key('dev.unlock')).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Il dettaglio, con il composer.
        container.read(totumProvider.notifier).setSheet(const DetailSheet('totum.session.3'));
        await settle(tester);
        expect(find.byKey(const Key('detail.title')), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Il benvenuto.
        await closeHome(tester, container);
        await pumpHome(
          tester,
          size: modeWindows[mode]!,
          features: modeFeatures(mode),
          overrides: <Override>[
            hubBindingProvider.overrideWith((ref) async => null),
          ],
          textScale: scale,
        );
        expect(find.byKey(const Key('onboarding.action')).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a 1,3× il tasto del benvenuto resta sotto la cerniera', (tester) async {
      await pumpHome(
        tester,
        size: modeWindows[MobileMode.flex]!,
        features: modeFeatures(MobileMode.flex),
        overrides: <Override>[hubBindingProvider.overrideWith((ref) async => null)],
        textScale: 1.3,
      );
      final hinge = tester.getRect(find.byKey(const Key('onboarding.hinge')));
      final action = tester.getRect(find.byKey(const Key('onboarding.action')));
      expect(action.top, greaterThanOrEqualTo(hinge.bottom));
      expect(tester.takeException(), isNull);
    });
  });
}
