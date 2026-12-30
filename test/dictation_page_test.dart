// La dettatura dove si scrive: nel campo di un lavoro e in «Affida», con un
// motore finto. Parziali, finale, guasti, permesso negato, motore assente,
// riconoscimento non sul dispositivo. Nulla parte da sé, e l'ascolto
// attraversa i cambi di postura (UX-12).

import 'dart:async';
import 'dart:ui' show DisplayFeature;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/flex_view.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/voice/dictation_controller.dart';
import 'package:totum_flutter/voice/voice_platform.dart';
import 'package:totum_flutter/widgets/page_key.dart';
import 'package:totum_flutter/widgets/work_card.dart' show tapSettle;

import 'support/fake_dictation_engine.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const String _session = 'totum.session.3';

/// Dove si detta: il campo di un lavoro, o «Affida».
enum _Place {
  work(Key('detail.mic'), ReplyTarget(_session)),
  handOff(Key('new-task.dictate'), StartTarget());

  const _Place(this.mic, this.target);

  final Key mic;
  final DictationTarget target;
}

final class _Page {
  _Page(this.tester, this.place, this.engine, this.channel, this.hub, this.container);

  final WidgetTester tester;
  final _Place place;
  final FakeDictationEngine engine;
  final CountingChannel channel;
  final ScenarioHub hub;
  final ProviderContainer container;

  static Future<_Page> open(
    WidgetTester tester,
    _Place place, {
    FakeDictationEngine? engine,
    FakeVoicePlatform? platform,
    List<Override> overrides = const <Override>[],
  }) async {
    final hub = place == _Place.work
        ? ScenarioHub()
        : ScenarioHub.sessionStart(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final voice = engine ?? FakeDictationEngine();
    final channel = CountingChannel(FixtureChannel(hub.transport));
    final container = await pumpHome(
      tester,
      transport: channel,
      overrides: <Override>[
        dictationEngineProvider.overrideWithValue(voice),
        if (platform != null) voicePlatformProvider.overrideWithValue(platform),
        ...overrides,
      ],
    );
    final page = _Page(tester, place, voice, channel, hub, container);
    await page.show();
    return page;
  }

  Future<void> show() async {
    container
        .read(totumProvider.notifier)
        .setSheet(
          place == _Place.work
              ? const DetailSheet(_session)
              : const NewTaskSheet(),
        );
    if (place == _Place.handOff) {
      await waitFor(
        tester,
        () =>
            container.read(totumProvider).projects.status ==
            ProjectCatalogStatus.ready,
        because: 'elenco dei progetti',
      );
    }
    await settle(tester);
  }

  Future<void> talk() async {
    await tester.pump(tapSettle);
    await tester.ensureVisible(find.byKey(place.mic));
    await tester.tap(find.byKey(place.mic));
    await settle(tester);
  }

  DictationState get voice => container.read(dictationProvider);
  String get draft => place == _Place.work
      ? container.read(totumProvider).drafts[_session] ?? ''
      : container.read(totumProvider).startDraft.prompt;

  void expectNothingSent() {
    expect(channel.commands, isEmpty);
    expect(hub.startSessions, isEmpty);
  }
}

FakeDictationEngine _without(DictationUnavailableReason reason) =>
    FakeDictationEngine()..availability = DictationAvailability.unavailable(reason);

/// La persona ha già detto sì al servizio vocale di Apple o Google.
final Override _serviceChosen = appSettingsProvider.overrideWithBuild(
  (ref, _) => const AppSettings(dictationService: true),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final place in _Place.values) {
    group('${place.name}:', () {
      testWidgets('il testo cresce nel campo, un altro giro si aggiunge, '
          'nulla parte da sé', (tester) async {
        final page = await _Page.open(tester, place);
        await page.talk();
        expect(page.voice.phase, DictationPhase.listening);
        expect(page.voice.target, place.target);
        expect(page.engine.listens.single.localeId, 'it-IT');
        page.engine.emitPartial('Riassumi');
        await settle(tester);
        expect(find.text('Riassumi'), findsOneWidget);
        page.engine.emitFinal('Riassumi le modifiche.');
        await settle(tester);
        expect(page.voice.phase, DictationPhase.edit);
        page.expectNothingSent();
        // Col testo pronto si invia, si corregge o si riprende a parlare.
        await page.talk();
        page.engine.emitPartial('Poi');
        await settle(tester);
        expect(page.draft, 'Riassumi le modifiche. Poi');
        page.engine.emitFinal('Poi apri la richiesta.');
        await settle(tester);
        expect(page.draft, 'Riassumi le modifiche. Poi apri la richiesta.');
        page.expectNothingSent();
      });

      testWidgets('chi scrive ha smesso di dettare', (tester) async {
        final page = await _Page.open(tester, place);
        await page.talk();
        page.engine.emitPartial('Usa una schem');
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'Usa una scheda');
        await settle(tester);
        expect(page.engine.isListening, isFalse);
        expect(page.voice.phase, DictationPhase.edit);
        // Un ritardo del motore non cambia più ciò che si è scritto.
        page.engine.emitFinal('Usa una schermata dedicata.');
        await settle(tester);
        expect(page.draft, 'Usa una scheda');
      });

      for (final mode in [MobileMode.full, MobileMode.cover]) {
        testWidgets('toccare il testo ferma l\'ascolto, e la correzione resta '
            '(${mode.name})', (tester) async {
          final page = await _Page.open(tester, place);
          tester.view.physicalSize = modeWindows[mode]!;
          await settle(tester);
          await page.talk();
          page.engine.emitPartial('Usa una schermata');
          await settle(tester);
          await tester.tap(find.byType(TextField));
          await settle(tester);
          expect(page.engine.isListening, isFalse);
          expect(page.voice.phase, DictationPhase.edit);
          // Il motore non lo sa ancora, e manda ciò che aveva in canna.
          page.engine.emitPartial('Usa una schermata dedicata');
          await settle(tester);
          expect(page.draft, 'Usa una schermata');

          // Si corregge in mezzo: il cursore resta dov'è.
          tester.testTextInput.updateEditingValue(
            const TextEditingValue(
              text: 'Usa una scheda',
              selection: TextSelection.collapsed(offset: 8),
            ),
          );
          await settle(tester);
          page.engine.emitFinal('Usa una schermata dedicata.');
          await settle(tester);
          expect(page.draft, 'Usa una scheda');
          final field = tester.widget<TextField>(find.byType(TextField));
          expect(field.controller!.selection.baseOffset, 8);

          // Si riprende a parlare: in coda, anche se intanto arriva ancora
          // qualcosa di prima.
          final gate = Completer<void>();
          page.engine.listenGate = gate;
          await page.talk();
          page.engine.emitFinal('Usa una schermata dedicata.');
          await settle(tester);
          expect(page.draft, 'Usa una scheda');
          gate.complete();
          await settle(tester);
          expect(page.voice.phase, DictationPhase.listening);
          page.engine.emitPartial('per i filtri');
          await settle(tester);
          expect(page.draft, 'Usa una scheda per i filtri');
          page.expectNothingSent();
        });
      }

      testWidgets('spostare il cursore è già correggere', (tester) async {
        final page = await _Page.open(tester, place);
        await tester.enterText(find.byType(TextField), 'Prima');
        await settle(tester);
        await page.talk();
        page.engine.emitPartial('poi');
        await settle(tester);
        expect(page.voice.phase, DictationPhase.listening);
        final field = tester.widget<TextField>(find.byType(TextField));
        tester.testTextInput.updateEditingValue(
          field.controller!.value.copyWith(
            selection: const TextSelection.collapsed(offset: 2),
          ),
        );
        await settle(tester);
        expect(page.voice.phase, DictationPhase.edit);
        expect(page.draft, 'Prima poi');
      });

      testWidgets('«Fine» vale anche mentre il microfono si prepara', (
        tester,
      ) async {
        final page = await _Page.open(tester, place);
        final gate = page.engine.initializeGate = Completer<void>();
        await page.talk();
        expect(page.voice.phase, DictationPhase.preparing);
        await page.talk();
        gate.complete();
        await settle(tester);
        expect(page.engine.listens, isEmpty);
        expect(page.voice.phase, DictationPhase.edit);
      });

      testWidgets('un errore della rete lascia il testo sentito e dice cosa '
          'fare', (tester) async {
        final page = await _Page.open(tester, place);
        await page.talk();
        page.engine.emitPartial('Riassumi le');
        await tester.pump();
        page.engine.fail(
          const DictationFailure(
            DictationFailureKind.network,
            code: 'error_network',
          ),
        );
        await settle(tester);
        expect(find.text('Il servizio vocale non ha risposto.'), findsOneWidget);
        expect(find.text(itL10n.actionOpenSettings), findsNothing);
        expect(page.draft, 'Riassumi le');
        page.expectNothingSent();
      });

      testWidgets('il silenzio si dice, si può riprovare, e scrivendo se ne '
          'va', (tester) async {
        final page = await _Page.open(tester, place);
        await page.talk();
        page.engine.fail(
          const DictationFailure(
            DictationFailureKind.noSpeech,
            code: 'error_no_match',
          ),
        );
        await settle(tester);
        expect(find.text('Non ti ho sentito.'), findsOneWidget);
        expect(page.draft, isEmpty);
        await page.talk();
        expect(page.voice.phase, DictationPhase.listening);
        expect(find.text('Non ti ho sentito.'), findsNothing);
        page.engine.fail(
          const DictationFailure(
            DictationFailureKind.noSpeech,
            code: 'error_no_match',
          ),
        );
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'Scritto');
        await settle(tester);
        expect(find.text('Non ti ho sentito.'), findsNothing);
      });

      testWidgets('l\'ascolto che non parte lo dice', (tester) async {
        final page = await _Page.open(
          tester,
          place,
          engine: FakeDictationEngine(listenStarts: false),
        );
        await page.talk();
        expect(find.text('L\'ascolto non è partito.'), findsOneWidget);
      });

      testWidgets('permesso negato: apre le impostazioni, si può scrivere, e '
          'concesso si riparte', (tester) async {
        final platform = FakeVoicePlatform();
        final page = await _Page.open(
          tester,
          place,
          engine: _without(DictationUnavailableReason.permissionDenied),
          platform: platform,
        );
        await page.talk();
        expect(find.text('Totum non può usare il microfono.'), findsOneWidget);
        expect(page.engine.listens, isEmpty);
        await tester.tap(find.text(itL10n.actionOpenSettings));
        await settle(tester);
        expect(platform.settingsRequests, 1);
        expect(find.byType(TextField), findsOneWidget);
        page.engine.availability = const DictationAvailability(available: true);
        await page.talk();
        expect(page.voice.phase, DictationPhase.listening);
        expect(find.text('Totum non può usare il microfono.'), findsNothing);
      });

      testWidgets('se le impostazioni non si aprono lo si dice', (
        tester,
      ) async {
        final page = await _Page.open(
          tester,
          place,
          engine: _without(DictationUnavailableReason.permissionDenied),
          platform: FakeVoicePlatform(opensSettings: false),
        );
        await page.talk();
        await tester.tap(find.text(itL10n.actionOpenSettings));
        await settle(tester);
        expect(
          find.textContaining('Non riesco ad aprire le impostazioni'),
          findsOneWidget,
        );
      });

      testWidgets('il permesso concesso alla domanda fa partire l\'ascolto', (
        tester,
      ) async {
        final engine = FakeDictationEngine();
        final gate = engine.initializeGate = Completer<void>();
        final page = await _Page.open(tester, place, engine: engine);
        await page.talk();
        // La domanda del sistema copre l'app, che resta a schermo.
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();
        gate.complete();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await settle(tester);
        expect(page.voice.phase, DictationPhase.listening);
      });

      testWidgets('chi lascia l\'app non viene ascoltato', (tester) async {
        addTearDown(
          () => tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          ),
        );
        final engine = FakeDictationEngine();
        final gate = engine.initializeGate = Completer<void>();
        final page = await _Page.open(tester, place, engine: engine);
        await page.talk();
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        gate.complete();
        await tester.pump();
        await tester.pump();
        expect(engine.listens, isEmpty);
        // Né se stava già ascoltando.
        for (final back in const <AppLifecycleState>[
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(back);
        }
        await settle(tester);
        await page.talk();
        expect(engine.isListening, isTrue);
        for (final away in const <AppLifecycleState>[
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(away);
        }
        await tester.pump();
        expect(engine.isListening, isFalse);
      });

      testWidgets('senza servizio vocale lo dice, senza impostazioni', (
        tester,
      ) async {
        final page = await _Page.open(
          tester,
          place,
          engine: _without(DictationUnavailableReason.speechServiceMissing),
        );
        await page.talk();
        expect(
          find.text('Il riconoscimento vocale del telefono non è disponibile.'),
          findsOneWidget,
        );
        expect(find.text(itL10n.actionOpenSettings), findsNothing);
        expect(find.byType(TextField), findsOneWidget);
      });

      for (final (kind, text) in <(DictationFailureKind, String)>[
        (
          DictationFailureKind.permissionDenied,
          'Totum non può usare il microfono.',
        ),
        (
          DictationFailureKind.speechDisabled,
          'Il riconoscimento vocale è spento.',
        ),
      ]) {
        testWidgets('$kind mentre si detta: le impostazioni', (tester) async {
          final page = await _Page.open(tester, place);
          await page.talk();
          page.engine.fail(DictationFailure(kind, code: 'x'));
          await settle(tester);
          expect(find.text(text), findsOneWidget);
          expect(find.text(itL10n.actionOpenSettings), findsOneWidget);
        });
      }

      for (final onDevice in <bool>[true, false]) {
        testWidgets('dove va l\'audio si dice (sul telefono: $onDevice)', (
          tester,
        ) async {
          final page = await _Page.open(
            tester,
            place,
            engine: FakeDictationEngine(onDevice: onDevice),
            overrides: <Override>[_serviceChosen],
          );
          expect(find.byKey(const Key('voice.privacy')), findsNothing);
          await page.talk();
          expect(page.engine.listens.single.onDevice, onDevice);
          expect(
            find.text(
              onDevice
                  ? itL10n.dictationOnDeviceNotice
                  : itL10n.dictationServiceNotice,
            ),
            findsOneWidget,
          );
        });
      }

      testWidgets('il servizio di Apple o Google si usa soltanto dopo un sì', (
        tester,
      ) async {
        final page = await _Page.open(
          tester,
          place,
          engine: FakeDictationEngine(onDevice: false),
        );
        await page.talk();
        expect(page.engine.listens, isEmpty);
        expect(find.text(itL10n.dictationAskServiceTitle), findsOneWidget);
        await tester.tap(find.byKey(const Key('voice.service')));
        await settle(tester);
        expect(page.engine.listens.single.onDevice, isFalse);
        expect(find.text(itL10n.dictationServiceNotice), findsOneWidget);
      });

      testWidgets('rifiutato sul posto, senza un sì non passa al servizio', (
        tester,
      ) async {
        final page = await _Page.open(tester, place);
        await page.talk();
        page.engine.fail(
          const DictationFailure(
            DictationFailureKind.listenFailed,
            code: 'on device recognition is not supported on this device',
          ),
        );
        await settle(tester);
        expect(find.text(itL10n.dictationAskServiceTitle), findsOneWidget);
        expect(page.engine.listens.where((heard) => !heard.onDevice), isEmpty);
      });

      testWidgets('rifiutato sul posto, il giro dopo usa il servizio già scelto '
          'e lo dichiara', (tester) async {
        final page = await _Page.open(
          tester,
          place,
          overrides: <Override>[_serviceChosen],
        );
        await page.talk();
        page.engine.fail(
          const DictationFailure(
            DictationFailureKind.listenFailed,
            code: 'on device recognition is not supported on this device',
          ),
        );
        await settle(tester);
        await page.talk();
        expect(page.engine.listens.last.onDevice, isFalse);
        expect(find.text(itL10n.dictationServiceNotice), findsOneWidget);
      });

      testWidgets('la lingua è quella del telefono fra quelle del motore', (
        tester,
      ) async {
        final page = await _Page.open(
          tester,
          place,
          overrides: <Override>[
            deviceSpeaks(const <Locale>[Locale('it', 'CH')]),
          ],
        );
        await page.talk();
        expect(page.engine.listens.single.localeId, 'it-IT');
      });

      testWidgets('chiudere la pagina chiude il microfono e tiene il testo', (
        tester,
      ) async {
        final page = await _Page.open(tester, place);
        await page.talk();
        page.engine.emitPartial('Riassumi le');
        await tester.pump();
        page.container.read(totumProvider.notifier).closeSheet();
        await settle(tester);
        expect(page.voice.phase, DictationPhase.idle);
        expect(page.engine.isListening, isFalse);
        expect(page.draft, 'Riassumi le');
        await page.show();
        expect(find.text('Riassumi le'), findsOneWidget);
        expect(page.engine.isListening, isFalse);
        page.expectNothingSent();
      });

      testWidgets('l\'ascolto attraversa Full, Flex e Cover', (tester) async {
        final engine = FakeDictationEngine();
        final hub = place == _Place.work
            ? ScenarioHub()
            : ScenarioHub.sessionStart(journal: const <ProtocolMessage>[]);
        addTearDown(hub.transport.close);
        final fold = ValueNotifier(const <DisplayFeature>[]);
        addTearDown(fold.dispose);
        final channel = CountingChannel(FixtureChannel(hub.transport));
        final container = await pumpHome(
          tester,
          transport: channel,
          fold: fold,
          overrides: <Override>[
            dictationEngineProvider.overrideWithValue(engine),
          ],
        );
        final page = _Page(tester, place, engine, channel, hub, container);
        await page.show();
        await page.talk();
        engine.emitPartial('Riassumi');
        await settle(tester);
        fold.value = modeFeatures(MobileMode.flex);
        await settle(tester);
        expect(find.byType(FlexView), findsOneWidget);
        expect(page.voice.phase, DictationPhase.listening);
        expect(find.text('Riassumi'), findsOneWidget);
        tester.view.physicalSize = modeWindows[MobileMode.cover]!;
        fold.value = const <DisplayFeature>[];
        await settle(tester);
        expect(page.voice.phase, DictationPhase.listening);
        expect(find.text('Riassumi'), findsOneWidget);
        // La pagina si è rifatta, l'ascolto no.
        expect(engine.listens, hasLength(1));
        expect(engine.cancels, 0);
        engine.emitFinal('Riassumi le modifiche.');
        await settle(tester);
        expect(page.draft, 'Riassumi le modifiche.');
      });
    });
  }

  testWidgets('in «Affida» si cambia agente mentre si detta, e mentre ascolta '
      'non si affida', (tester) async {
    final page = await _Page.open(tester, _Place.handOff);
    await page.talk();
    page.engine.emitPartial('Spiega cosa');
    await settle(tester);
    PageKey start() =>
        tester.widget<PageKey>(find.byKey(const Key('new-task.start')));
    expect(start().onTap, isNull);
    await tester.tap(find.byKey(const Key('new-task.agent.gemini-cli')));
    await settle(tester);
    expect(page.voice.phase, DictationPhase.listening);
    page.engine.emitFinal('Spiega cosa cambia.');
    await settle(tester);
    expect(
      page.container.read(totumProvider).startDraft,
      const StartDraft(productId: 'gemini-cli', prompt: 'Spiega cosa cambia.'),
    );
    expect(start().onTap, isNotNull);
    page.expectNothingSent();
  });
}
