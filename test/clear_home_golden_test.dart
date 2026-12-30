// La schermata principale con sessioni come quelle vere (AD-073): che cosa fa
// ognuna si deve capire a colpo d'occhio. Dati inventati.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/widgets/desk_theme.dart' show deskClockProvider;
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/mobile_home.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const _now = 1796400000000;

const _envelope = Envelope(
  surface: ApiSurface.controller,
  version: ProtocolVersion.v1_0,
  id: 'hub.example.1',
  type: 'sessionTexts',
);

SessionUpdateMessage _view(
  String id,
  String product,
  String? project,
  ProtocolSessionState state,
) =>
    SessionUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'hub.$id',
        type: 'sessionUpdate',
      ),
      session: SessionView(
        sessionId: id,
        productId: product,
        projectId: 'cc.p.4afff70af4da0123',
        projectLabel: project,
        revision: 1,
        mode: SessionMode.observed,
        state: state,
        capabilities: const <String>['readStatus'],
      ),
    );

/// Il telefono di una persona con più strumenti aperti insieme, e molte
/// sessioni vecchie che il computer ricorda ancora.
List<ProtocolMessage> exampleJournal() => <ProtocolMessage>[
      _view('s.ask', 'claude-code', 'negozio', ProtocolSessionState.input),
      _view('s.joke', 'claude-code', 'Projects', ProtocolSessionState.completed),
      _view('s.login', 'claude-code', 'sito', ProtocolSessionState.working),
      _view('s.tests', 'opencode', 'negozio', ProtocolSessionState.working),
      _view('s.plain', 'zcode', 'ricette', ProtocolSessionState.working),
      _view('s.seen', 'claude-code', 'ricette', ProtocolSessionState.completed),
      for (var i = 0; i < 40; i++)
        _view('s.old$i', 'claude-code', 'Projects', ProtocolSessionState.offline),
    ];

SessionTextsMessage exampleTexts() => const SessionTextsMessage(
      envelope: _envelope,
      sessions: <SessionText>[
        SessionText(
          sessionId: 's.ask',
          title: 'Calendario delle consegne',
          questions: <SessionQuestion>[
            SessionQuestion(
              text: 'Quale libreria uso per le date?',
              options: <QuestionOption>[
                QuestionOption(label: 'date-fns'),
                QuestionOption(label: 'Luxon'),
              ],
            ),
          ],
        ),
        SessionText(
          sessionId: 's.joke',
          title: 'Barzelletta e domanda',
          lastMessage: 'Perché il computer ha freddo? Ha lasciato aperte le '
              'finestre. Ne vuoi un\'altra?',
          repliedAtUnixMs: _now - 60000,
        ),
        SessionText(
          sessionId: 's.login',
          title: 'Sistemare il login',
          activity: SessionActivity(
            kind: ActivityKind.execute,
            target: 'sleep 12; cat /private/tmp/esempio',
            description: 'Controlla l\'esito delle prove',
            program: 'cat',
            startedAtUnixMs: _now - 5000,
          ),
        ),
        SessionText(
          sessionId: 's.tests',
          title: 'Sconti di fine anno',
          activity: SessionActivity(
            kind: ActivityKind.execute,
            target: 'cargo test --workspace',
            program: 'cargo test',
            startedAtUnixMs: _now - 9000,
          ),
        ),
        SessionText(
          sessionId: 's.seen',
          title: 'Ricetta del pane',
          lastMessage: 'Fatto.',
        ),
      ],
    );

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final weight in <FontWeight>[
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ]) {
      TotumFonts.sans(fontWeight: weight);
    }
    TotumFonts.mono();
    TotumFonts.brand();
    await GoogleFonts.pendingFonts();
  });

  for (final mode in MobileMode.values) {
    testWidgets('esempio in ${mode.name}', (tester) async {
      final hub = ScenarioHub(journal: exampleJournal());
      final container = await pumpHome(
        tester,
        size: modeWindows[mode]!,
        features: modeFeatures(mode),
        transport: FixtureChannel(hub.transport),
        overrides: <Override>[
          commandClockProvider.overrideWithValue(() => _now),
          deskClockProvider.overrideWithValue(
        () => DateTime(2026, 1, 1, 10, 8).millisecondsSinceEpoch,
      ),
        ],
      );
      hub.transport.emitProtocolMessage(exampleTexts());
      await settle(tester);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MobileHome),
        matchesGoldenFile('goldens/clear_home_${mode.name}.png'),
      );
      await closeHome(tester, container);
    });
  }
}
