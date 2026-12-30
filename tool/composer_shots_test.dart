// La zona in fondo a un lavoro, com'è sul telefono: aperto, socchiuso, chiuso.
//
//   SHOTS_DIR=/una/cartella flutter test --no-pub tool/composer_shots_test.dart
//
// Senza SHOTS_DIR le immagini vanno in `build/composer-shots`. Dati inventati.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import '../test/flutter_test_config.dart' as config;
import '../test/support/fixture_channel.dart';
import '../test/support/home_harness.dart';
import '../test/support/scene.dart';

final String _dir =
    Platform.environment['SHOTS_DIR'] ?? 'build/composer-shots';

// Un Galaxy Z Flip, misurato sulle schermate vere: 360 punti di larghezza e
// caratteri di sistema appena più grandi del normale.
const Size _phone = Size(360, 840);
const double _keys = 300;

const SessionAutonomy _automatic = SessionAutonomy(
  now: Autonomy.automatic,
  choices: <Autonomy>[Autonomy.asks, Autonomy.edits, Autonomy.automatic],
);

final String _talk = <String>[
  'Ho collegato i nuovi agenti e le prove passano.',
  '- **Gemini:** risponde, ma va detto dove si trova.\n'
      '- **Goose:** risponde e chiede i permessi.\n'
      '- **Qoder:** risponde; manca una prova con un lavoro lungo.',
  'Restano due cose da decidere con te:',
  '- se creare il collegamento a Gemini in `~/.local/bin`;\n'
      '- quando provare tutto con il programma vero sul Mac.',
  'Intanto lancio il giro completo dei controlli e ti dico com\'è andato.',
].join('\n\n');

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
    Size size = _phone,
    MobileMode mode = MobileMode.full,
    bool working = true,
    bool passage = true,
    bool typing = false,
    bool info = false,
    String? text,
    double scale = 1.09,
  }) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: size,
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
    final acts = <String>[
      if (passage) 'takeOver' else ...<String>['instruct', 'setAutonomy'],
      if (passage) 'setAutonomy',
      if (working) 'stop',
      if (working && !passage) 'queueInstructions',
    ];
    hub.publishSession(
      SessionView(
        sessionId: sceneId,
        productId: 'claude-code',
        projectId: 'proj.alpha',
        projectLabel: 'negozio',
        revision: 1,
        mode: SessionMode.observed,
        state: working
            ? ProtocolSessionState.working
            : ProtocolSessionState.completed,
        capabilities: <String>['readStatus', ...acts],
      ),
    );
    await settle(tester);
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: sceneId,
            title: 'Collegare nuovi agenti al negozio',
            lastMessage: _talk,
            passage: passage
                ? (working ? Passage.busy : Passage.ready)
                : null,
            linked: passage ? true : null,
            autonomy: _automatic,
          ),
        ],
      ),
    );
    await settle(tester);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet(sceneId));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    if (typing) {
      tester.view.viewInsets = const FakeViewPadding(bottom: _keys);
      addTearDown(tester.view.resetViewInsets);
      await tester.showKeyboard(find.byKey(const Key('detail.reply')));
      await settle(tester);
      if (text != null) {
        await tester.enterText(find.byKey(const Key('detail.reply')), text);
      }
      await settle(tester);
    }
    if (info) {
      await tester.tap(find.byKey(const Key('detail.tab.info')));
      await settle(tester);
    }
    await tester.pump(const Duration(seconds: 1));
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final image = await layer.toImage(Offset.zero & size, pixelRatio: 2);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..drawImage(image, Offset.zero, Paint());
      if (typing) {
        // Dove sul telefono c'è la tastiera di sistema.
        canvas.drawRect(
          Rect.fromLTWH(
            0,
            (size.height - _keys) * 2,
            size.width * 2,
            _keys * 2,
          ),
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
          Offset(size.width - label.width / 2, (size.height - _keys / 2) * 2),
        );
      }
      final out = await recorder.endRecording().toImage(
        (size.width * 2).round(),
        (size.height * 2).round(),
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

  testWidgets('chiuso', (t) => shot(t, '1-lavora'));
  testWidgets('scrivo', (t) => shot(t, '2-scrivo', typing: true, text: 'Sì, crea il collegamento e poi vai avanti'));
  testWidgets('finito', (t) => shot(t, '3-finito', working: false, passage: false));
  testWidgets('flex', (t) => shot(t, '4-socchiuso', mode: MobileMode.flex));
  testWidgets('flex scrivo', (t) => shot(t, '5-socchiuso-scrivo', mode: MobileMode.flex, typing: true, text: 'Sì, vai avanti'));
  testWidgets('cover', (t) => shot(t, '6-esterno', size: const Size(474, 419)));
  testWidgets('grandi', (t) => shot(t, '8-caratteri-grandi', scale: 1.5));
  testWidgets('grandi scrivo', (t) => shot(t, '9-caratteri-grandi-scrivo', scale: 1.5, typing: true, text: 'Sì, vai avanti'));
  if (Platform.environment['SHOTS_BEFORE'] == null) {
    testWidgets('dettagli', (t) => shot(t, '7-dettagli', info: true));
  }
}
