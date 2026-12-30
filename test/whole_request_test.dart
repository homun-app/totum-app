// Un comando che la sua riga non dice tutto (AD-118): lo si apre con un tocco,
// lo si legge per intero e si approva in fondo. Se intero non c'è, da qui si può
// soltanto rifiutare.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

import 'support/home_harness.dart' show settle;
import 'support/scene.dart';

const Key read = Key('detail.read');
const Key approve = Key('detail.approve');
const Key whole = Key('confirm.whole');
const Key yes = Key('confirm.yes');
const Key hold = Key('confirm.hold');

final String longText = 'Bash: ${'echo ciao\n' * 120}rm -rf dist';

SessionText texts({String? text, bool covered = false}) => SessionText(
      sessionId: sceneId,
      title: 'Pulire',
      requestTexts: <String, WholeText>{
        if (text != null) sceneRequest: WholeText(text: text, covered: covered),
      },
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<Scene> asked(
    WidgetTester tester,
    SessionText text, {
    RiskClass risk = RiskClass.low,
    String line = 'Bash: echo ciao …rm -rf dist$notWhole',
    bool open = true,
  }) async {
    final scene = await Scene.open(tester, unlocks: <String>[]);
    await scene.session(ProtocolSessionState.approval);
    scene.hub.publishRequest(
      RequestUpdateMessage(
        envelope: sceneEnvelope(ProtocolMessageType.requestUpdate),
        request: RequestDescriptor(
          requestId: sceneRequest,
          sessionId: sceneId,
          sessionRevision: 1,
          kind: RequestKind.approval,
          action: StructuredAction(description: line, digest: sceneDigest),
          risk: risk,
          riskBasis: RiskBasis.reported,
          reportedRisk: risk,
        ),
        state: RequestState.pending,
        revision: 1,
      ),
    );
    await settle(tester);
    await scene.texts(text);
    if (open) await scene.openDetail();
    await tester.pump(const Duration(seconds: 1));
    return scene;
  }

  test('il testo intero si legge e si riscrive', () {
    final text = texts(text: longText, covered: true);
    expect(SessionText.fromJson(text.toJson()), text);
  });

  test('una riga accorciata non dice tutto', () {
    expect(saysAll('Bash: ls'), isTrue);
    expect(saysAll('Bash: ls$notWhole'), isFalse);
    expect(saysAll('${'x' * 190}…${'y' * 65}'), isFalse);
    expect(shownAction('Bash: ls$notWhole'), 'Bash: ls');
  });

  testWidgets('si apre con un tocco e si approva in fondo', (tester) async {
    final scene = await asked(tester, texts(text: longText));
    expect(find.byKey(approve), findsNothing);
    expect(find.textContaining(notWhole.trim()), findsNothing);
    await scene.tap(find.byKey(read));
    expect(scene.channel.commands, isEmpty);
    expect(find.byKey(whole), findsOneWidget);
    expect(find.textContaining('rm -rf dist'), findsWidgets);
    // Il tasto sta dopo il testo: per premerlo lo si scorre tutto.
    final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getTopLeft(find.byKey(yes)).dy, greaterThan(height));
    await tester.ensureVisible(find.byKey(yes));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    await scene.tap(find.byKey(yes));
    expect(scene.sent, <String, Object?>{
      'kind': 'approveRead',
      'requestId': sceneRequest,
      'requestRevision': 1,
      'actionDigest': sceneDigest,
      'confirmed': true,
    });
    await scene.close();
  });

  testWidgets('anche dalla scheda', (tester) async {
    final scene = await asked(tester, texts(text: longText), open: false);
    expect(find.byKey(const Key('card.approve.$sceneId')), findsNothing);
    await scene.tap(find.byKey(const Key('card.read.$sceneId')));
    expect(find.byKey(whole), findsOneWidget);
    expect(scene.channel.commands, isEmpty);
    await scene.close();
  });

  testWidgets('un comando a rischio vuole ancora la pressione', (tester) async {
    final scene = await asked(
      tester,
      texts(text: longText),
      risk: RiskClass.high,
    );
    await scene.tap(find.byKey(read));
    expect(find.byKey(whole), findsOneWidget);
    expect(find.byKey(yes), findsNothing);
    expect(find.byKey(hold), findsOneWidget);
    await scene.close();
  });

  testWidgets('un segreto coperto si dice', (tester) async {
    final scene = await asked(tester, texts(text: longText, covered: true));
    await scene.tap(find.byKey(read));
    expect(find.byKey(const Key('confirm.covered')), findsOneWidget);
    await scene.close();
  });

  testWidgets('senza il testo intero si può soltanto rifiutare', (tester) async {
    final scene = await asked(tester, texts());
    expect(find.byKey(approve), findsNothing);
    expect(find.byKey(read), findsNothing);
    expect(find.byKey(const Key('detail.onlyRefuse')), findsOneWidget);
    await scene.tap(find.byKey(const Key('detail.reject')));
    expect(scene.sent['kind'], 'reject');
    await scene.close();
  });
}
