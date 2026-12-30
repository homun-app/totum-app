// La ricerca fra i lavori, com'è sul telefono.
//
//   SHOTS_DIR=/una/cartella flutter test --no-pub tool/search_shots_test.dart
//
// Senza SHOTS_DIR le immagini vanno in `build/search-shots`. Dati inventati.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import '../test/flutter_test_config.dart' as config;
import '../test/support/fixture_channel.dart';
import '../test/support/home_harness.dart';
import '../test/support/scene.dart';

final String _dir =
    Platform.environment['SHOTS_DIR'] ?? 'build/search-shots';

// Un Galaxy Z Flip, misurato sulle schermate vere: 360 punti di larghezza e
// caratteri di sistema appena più grandi del normale.
const Size _phone = Size(360, 840);
const double _keys = 300;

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
  (agent: 'codex', project: 'totum', title: 'Avvisi doppi', does: 'Corretto: gli avvisi arrivavano due volte quando il carrello del negozio restava aperto su due schermi.', state: ProtocolSessionState.completed, ago: 3 * _day),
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
    bool search = true,
    String? text,
    WorkFilter? filter,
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
    if (filter != null) {
      container.read(totumProvider.notifier).setFilter(filter);
      await settle(tester);
    }
    if (search) {
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const Key('home.search')));
      tester.view.viewInsets = const FakeViewPadding(bottom: _keys);
      addTearDown(tester.view.resetViewInsets);
      await settle(tester);
      if (text != null) {
        await tester.enterText(find.byKey(const Key('search.text')), text);
        await settle(tester);
      }
    }
    await tester.pump(const Duration(seconds: 1));
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final image = await layer.toImage(Offset.zero & _phone, pixelRatio: 2);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..drawImage(image, Offset.zero, Paint());
      if (search) {
        // Dove sul telefono c'è la tastiera di sistema.
        canvas.drawRect(
          Rect.fromLTWH(0, (_phone.height - _keys) * 2, _phone.width * 2, _keys * 2),
          Paint()..color = const Color(0xFF2B2D31),
        );
        final label = TextPainter(
          text: TextSpan(
            text: 'tastiera del telefono',
            style: TotumFonts.sans(fontSize: 28, color: Colors.white54),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        label.paint(
          canvas,
          Offset(_phone.width - label.width / 2, (_phone.height - _keys / 2) * 2),
        );
      }
      final out = await recorder.endRecording().toImage(
        (_phone.width * 2).round(),
        (_phone.height * 2).round(),
      );
      final bytes = await out.toByteData(format: ui.ImageByteFormat.png);
      File('$_dir/$name.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    final trouble = tester.takeException();
    await closeHome(tester, container);
    expect(trouble, isNull);
  }

  testWidgets('elenco', (t) => shot(t, '1-elenco', search: false));
  testWidgets('filtro', (t) => shot(t, '8-filtro', search: false, filter: const WorkFilter(agents: <String>{'Claude Code'})));
  testWidgets('vuota', (t) => shot(t, '2-recenti'));
  testWidgets('trovati', (t) => shot(t, '3-trovati', text: 'carrello'));
  testWidgets('progetto', (t) => shot(t, '4-progetto', text: 'ricette'));
  testWidgets('nulla', (t) => shot(t, '5-nulla', text: 'fatture'));
  testWidgets('flex', (t) => shot(t, '6-socchiuso', mode: MobileMode.flex, text: 'carrello'));
  testWidgets('grandi', (t) => shot(t, '7-caratteri-grandi', scale: 1.5, text: 'carrello'));
}
