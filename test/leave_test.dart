// «Non rispondere» (AD-148): una domanda lasciata non aspetta più e non avvisa,
// finché il computer non dice che l'agente ha scritto altro.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/watch_board.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show listTapSettle;

import 'support/fake_notification_center.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const String _id = 's.resi';
final int _now = DateTime(2026, 12, 30, 9).millisecondsSinceEpoch;

final class _Phone {
  _Phone(this.tester, this.hub, this.container, this.channel);

  final WidgetTester tester;
  final ScenarioHub hub;
  final ProviderContainer container;
  final CountingChannel channel;

  static Future<_Phone> open(WidgetTester tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final channel = CountingChannel(FixtureChannel(hub.transport));
    final container = await pumpHome(
      tester,
      size: modeWindows[MobileMode.full]!,
      transport: channel,
      overrides: <Override>[
        commandClockProvider.overrideWithValue(() => _now),
        notificationCenterProvider.overrideWithValue(
          FakeNotificationCenter(),
        ),
      ],
    );
    return _Phone(tester, hub, container, channel);
  }

  CommandBody get sent => CommandBody.fromJson(
    channel.commands.last['command'],
  );
  Session get only => container.read(totumProvider).sessions.single;

  Envelope _envelope(ProtocolMessageType type) => Envelope(
    surface: ApiSurface.controller,
    version: ProtocolVersion.v1_0,
    id: 'test.${type.wireName}',
    type: type.wireName,
  );

  Future<void> texts({
    bool? unanswered,
    String question = 'Quanto tempo ha il cliente per il reso?',
  }) async {
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: _envelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: _id,
            title: 'Pagina dei resi',
            activeAtUnixMs: _now - 60000,
            questions: <SessionQuestion>[SessionQuestion(text: question)],
            questionRequestId: 'req.1',
            unanswered: unanswered,
          ),
        ],
      ),
    );
    await settle(tester);
  }

  Future<void> asks({
    bool? unanswered,
    ProtocolSessionState state = ProtocolSessionState.input,
  }) async {
    hub.publishSession(
      SessionView(
        sessionId: _id,
        productId: 'claude-code',
        projectId: 'proj.alpha',
        projectLabel: 'negozio',
        revision: 7,
        mode: SessionMode.managed,
        state: state,
        capabilities: const <String>['readStatus', 'answerQuestion'],
      ),
    );
    hub.publishRequest(
      RequestUpdateMessage(
        envelope: _envelope(ProtocolMessageType.requestUpdate),
        request: const RequestDescriptor(
          requestId: 'req.1',
          sessionId: _id,
          sessionRevision: 7,
          kind: RequestKind.input,
          action: StructuredAction(
            description: 'Una domanda',
            digest:
                'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789',
          ),
          risk: RiskClass.high,
          riskBasis: RiskBasis.absent,
        ),
        state: RequestState.pending,
        revision: 1,
      ),
    );
    await texts(unanswered: unanswered);
  }
}

final Finder _leave = find.byKey(const Key('card.leave.$_id'));

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('una domanda si lascia dalla scheda, e «Annulla» la riporta', (
    tester,
  ) async {
    final phone = await _Phone.open(tester);
    await phone.asks(unanswered: false);
    expect(phone.only.needsPerson, isTrue);
    expect(find.text('Rispondi'), findsOneWidget);

    // Un tasto appena comparso non risponde subito.
    await tester.pump(listTapSettle);
    await tester.tap(_leave);
    await settle(tester);
    expect(
      phone.sent,
      const LeaveUnansweredCommand(sessionRevision: 7),
    );
    await phone.texts(unanswered: true);

    expect(find.text('Non ti aspetta più'), findsOneWidget);
    expect(_leave, findsNothing);
    expect(phone.only.needsPerson, isFalse);
    expect(phone.only.notices, isEmpty);
    expect(phone.only.lastCommandNotice, isNull);
    expect(phaseOf(phone.only), WorkPhase.done);
    expect(watchGroupOf(phone.only), isNull);
    // Si può ancora rispondere, dalla sua pagina.
    expect(phone.only.canReply, isTrue);

    await tester.tap(find.text('Annulla'));
    await settle(tester);
    expect(
      phone.sent,
      const AwaitAnswerCommand(),
    );
    await phone.texts(unanswered: false);
    expect(phone.only.needsPerson, isTrue);
  });

  testWidgets('la riga dice «Senza risposta», e la pagina fa ripensarci', (
    tester,
  ) async {
    final phone = await _Phone.open(tester);
    await phone.asks(unanswered: true);
    expect(find.textContaining('Senza risposta'), findsWidgets);
    phone.container.read(totumProvider.notifier).setSheet(DetailSheet(_id));
    await settle(tester);
    expect(find.byKey(const Key('detail.later')), findsNothing);
    expect(find.text('Rimetti fra chi aspetta'), findsOneWidget);
  });

  testWidgets('un computer di prima, o un permesso, non offre di lasciare', (
    tester,
  ) async {
    final phone = await _Phone.open(tester);
    await phone.asks();
    expect(_leave, findsNothing);
    expect(phone.only.needsPerson, isTrue);
    await phone.asks(unanswered: false, state: ProtocolSessionState.approval);
    expect(phone.only.canLeave, isFalse);
  });

  testWidgets('si avvisa di nuovo soltanto per ciò che è nuovo', (
    tester,
  ) async {
    final phone = await _Phone.open(tester);
    await phone.asks(unanswered: true);
    expect(phone.only.notices, isEmpty);
    await phone.texts(unanswered: false, question: 'Allora 30 giorni?');
    expect(phone.only.notices.single.kind, NoticeKind.answer);
  });
}
