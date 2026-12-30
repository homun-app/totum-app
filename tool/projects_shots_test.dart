// L'elenco dei lavori raccolti per progetto, com'è sul telefono.
//
//   SHOTS_DIR=/una/cartella flutter test --no-pub tool/projects_shots_test.dart
//
// Senza SHOTS_DIR le immagini vanno in `build/projects-shots`. Dati inventati.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import '../test/flutter_test_config.dart' as config;
import '../test/support/fixture_channel.dart';
import '../test/support/home_harness.dart';
import '../test/support/scene.dart';

final String _dir =
    Platform.environment['SHOTS_DIR'] ?? 'build/projects-shots';

// Un Galaxy Z Flip, misurato sulle schermate vere: 360 punti di larghezza e
// caratteri di sistema appena più grandi del normale.
const Size _phone = Size(360, 840);

const int _minute = 60 * 1000;
const int _day = 24 * 60 * _minute;

typedef _Job = ({
  String agent,
  String project,
  String title,
  String does,
  ProtocolSessionState state,
  int ago,
});

const List<_Job> _jobs = <_Job>[
  (agent: 'claude-code', project: 'totum', title: 'Chat più compatta sul telefono', does: 'Quale misura uso per i margini?', state: ProtocolSessionState.input, ago: 1 * _minute),
  (agent: 'claude-code', project: 'totum', title: 'Voce dall\'orologio', does: 'Sto rifacendo le prove', state: ProtocolSessionState.working, ago: 2 * _minute),
  (agent: 'codex', project: 'bottega-web', title: 'Carrello che si svuota', does: 'Cerco dove si perde', state: ProtocolSessionState.working, ago: 3 * _minute),
  (agent: 'opencode', project: 'totum', title: 'Traduzioni in coreano', does: 'Fatto: mancavano tre frasi.', state: ProtocolSessionState.completed, ago: 6 * _minute),
  (agent: 'claude-code', project: 'bottega-web', title: 'Foto dei prodotti più leggere', does: 'Ora pesano un terzo.', state: ProtocolSessionState.completed, ago: 8 * _minute),
  (agent: 'claude-code', project: 'totum', title: 'Icona per il negozio', does: 'Pronta in tre misure.', state: ProtocolSessionState.completed, ago: 2 * _day),
  (agent: 'codex', project: 'totum', title: 'Avvisi doppi', does: 'Corretto.', state: ProtocolSessionState.completed, ago: 3 * _day),
  (agent: 'opencode', project: 'ricette', title: 'Ricerca per ingrediente', does: 'Funziona.', state: ProtocolSessionState.completed, ago: 4 * _day),
  (agent: 'claude-code', project: 'ricette', title: 'Stampa della ricetta', does: 'Sta in una pagina.', state: ProtocolSessionState.completed, ago: 5 * _day),
];

void main() => config.testExecutable(_shots);

void _shots() {
  setUpAll(() async {
    final root = File(Platform.resolvedExecutable).parent.path;
    final icons = <String>[
      '$root/../../../material_fonts/MaterialIcons-Regular.otf',
      '$root/../../artifacts/material_fonts/MaterialIcons-Regular.otf',
      '/opt/homebrew/share/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ].map(File.new).firstWhere((file) => file.existsSync());
    final bytes = icons.readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });

  Future<void> shot(
    WidgetTester tester,
    String name, {
    MobileMode mode = MobileMode.full,
    double scale = 1.09,
    List<String> taps = const <String>[],
  }) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: _phone,
      textScale: scale,
      features: mode == MobileMode.flex
          ? const <ui.DisplayFeature>[
              ui.DisplayFeature(
                bounds: Rect.fromLTWH(0, 420, 360, 0),
                type: ui.DisplayFeatureType.fold,
                state: ui.DisplayFeatureState.postureHalfOpened,
              ),
            ]
          : const <ui.DisplayFeature>[],
      transport: FixtureChannel(hub.transport),
    );
    final now = container.read(commandClockProvider)();
    for (final (at, job) in _jobs.indexed) {
      hub.publishSession(
        SessionView(
          sessionId: 'totum.session.lavoro$at',
          productId: job.agent,
          projectId: 'proj.${job.project}.${job.agent}',
          projectLabel: job.project,
          revision: 1,
          mode: SessionMode.observed,
          state: job.state,
          capabilities: const <String>['readStatus', 'instruct'],
        ),
      );
    }
    await settle(tester);
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          for (final (at, job) in _jobs.indexed)
            SessionText(
              sessionId: 'totum.session.lavoro$at',
              title: job.title,
              lastMessage: job.does,
              activeAtUnixMs: now - job.ago,
              repliedAtUnixMs: job.state == ProtocolSessionState.completed
                  ? now - job.ago
                  : null,
            ),
        ],
      ),
    );
    await settle(tester);
    for (final key in taps) {
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(Key(key)));
      await settle(tester);
    }
    await tester.pump(const Duration(seconds: 1));
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final image = await layer.toImage(Offset.zero & _phone, pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_dir/$name.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    final trouble = tester.takeException();
    await closeHome(tester, container);
    expect(trouble, isNull);
  }

  testWidgets('elenco', (t) => shot(t, '1-elenco'));
  testWidgets('flex', (t) => shot(t, '3-socchiuso', mode: MobileMode.flex));
  testWidgets('grandi', (t) => shot(t, '4-caratteri-grandi', scale: 1.5));
  if (Platform.environment['SHOTS_BEFORE'] == null) {
    testWidgets(
      'aperto',
      (t) => shot(
        t,
        '2-aperto',
        taps: <String>['project.bottega-web', 'project.resting.totum'],
      ),
    );
  }
}
