// «Consenti sempre» (AD-113): si leggono tutte le regole, si conferma ogni
// volta, e senza regole il tasto non c'è.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

import 'support/home_harness.dart' show modeWindows, settle;
import 'support/scene.dart';

const Key always = Key('detail.always');
const Key hold = Key('confirm.hold');

SessionText offers(List<String> rules, {String request = sceneRequest}) =>
    SessionText(
      sessionId: sceneId,
      title: 'Sistemare le date',
      lasting: rules.isEmpty
          ? null
          : LastingApproval(requestId: request, rules: rules),
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<Scene> asked(
    WidgetTester tester,
    SessionText text, {
    List<String>? unlocks,
    bool unlocked = true,
    Size? size,
  }) async {
    final scene = await Scene.open(
      tester,
      unlocks: unlocks,
      unlocked: unlocked,
      size: size,
    );
    await scene.session(ProtocolSessionState.approval);
    // Anche se da sola basterebbe un tocco.
    scene.hub.publishRequest(
      RequestUpdateMessage(
        envelope: sceneEnvelope(ProtocolMessageType.requestUpdate),
        request: const RequestDescriptor(
          requestId: sceneRequest,
          sessionId: sceneId,
          sessionRevision: 1,
          kind: RequestKind.approval,
          action: StructuredAction(
            description: 'Read: /p/a.txt',
            digest: sceneDigest,
          ),
          risk: RiskClass.low,
          riskBasis: RiskBasis.reported,
          reportedRisk: RiskClass.low,
        ),
        state: RequestState.pending,
        revision: 1,
      ),
    );
    await settle(tester);
    await scene.texts(text);
    await scene.openDetail();
    await tester.pump(const Duration(seconds: 1));
    return scene;
  }

  Future<void> press(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(hold));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(hold)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 950));
    await gesture.up();
    await settle(tester);
  }

  test('si legge e si riscrive; ciò che non si capisce non si offre', () {
    final text = offers(<String>['Bash(npm test:*)', 'mcp__a__b']);
    expect(SessionText.fromJson(text.toJson()), text);
    for (final odd in <Object?>[
      'x',
      <String, Object?>{'requestId': 'r'},
      <String, Object?>{'requestId': 'r', 'rules': <Object?>[]},
      <String, Object?>{
        'requestId': 'r',
        'rules': <Object?>['a', 7],
      },
    ]) {
      final read = SessionText.fromJson(<String, Object?>{
        'sessionId': sceneId,
        'lasting': odd,
      });
      expect(read.lasting, isNull, reason: '$odd');
    }
  });

  testWidgets('le regole si leggono, e servono pressione e sblocco', (
    tester,
  ) async {
    final unlocks = <String>[];
    final scene = await asked(
      tester,
      offers(<String>['Bash(npm test:*)', 'mcp__a__b']),
      unlocks: unlocks,
    );
    await scene.tap(find.byKey(always));
    expect(scene.channel.commands, isEmpty);
    expect(find.text('Bash(npm test:*)'), findsOneWidget);
    expect(find.text('mcp__a__b'), findsOneWidget);
    await press(tester);
    expect(unlocks, hasLength(1));
    expect(scene.sent, <String, Object?>{
      'kind': 'approveAlways',
      'requestId': sceneRequest,
      'requestRevision': 1,
      'actionDigest': sceneDigest,
      'confirmed': true,
    });
    await scene.close();
  });

  testWidgets('senza sblocco non parte nulla', (tester) async {
    final unlocks = <String>[];
    final scene = await asked(
      tester,
      offers(<String>['Bash(npm test:*)']),
      unlocks: unlocks,
      unlocked: false,
    );
    await scene.tap(find.byKey(always));
    await press(tester);
    expect(unlocks, hasLength(1));
    expect(scene.channel.commands, isEmpty);
    await scene.close();
  });

  testWidgets('senza regole, o con quelle di un\'altra richiesta, non c\'è', (
    tester,
  ) async {
    final scene = await asked(tester, offers(<String>[]));
    expect(find.byKey(const Key('detail.approve')), findsOneWidget);
    expect(find.byKey(always), findsNothing);
    await scene.texts(offers(<String>['Bash(ls)'], request: 'req.altra'));
    expect(find.byKey(always), findsNothing);
    await scene.close();
  });

  testWidgets('se le regole spariscono non si conferma più', (tester) async {
    final scene = await asked(tester, offers(<String>['Bash(ls)']));
    await scene.tap(find.byKey(always));
    await scene.texts(offers(<String>[]));
    expect(find.byKey(const Key('confirm.gone')), findsOneWidget);
    expect(find.byKey(hold), findsNothing);
    await scene.close();
  });

  testWidgets('sta anche nella finestra piccola con testo grande', (
    tester,
  ) async {
    final scene = await asked(
      tester,
      offers(<String>[
        for (var i = 0; i < 5; i++) 'Bash(comando-$i ${'x' * 180})',
      ]),
      size: modeWindows.values.last,
    );
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    await tester.ensureVisible(find.byKey(always));
    await settle(tester);
    await scene.tap(find.byKey(always));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(hold));
    expect(tester.takeException(), isNull);
    await scene.close();
  });
}
