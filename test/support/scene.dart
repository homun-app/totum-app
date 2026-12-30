// Una sessione sul telefono con l'hub sintetico: la si fa chiedere, lavorare e
// finire, e si guarda che cosa parte.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/l10n/language_state.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show tapSettle;

import 'fake_dictation_engine.dart';
import 'fixture_channel.dart';
import 'home_harness.dart';

const String sceneId = 'totum.session.agire';
const String sceneRequest = 'req.domanda';
const String sceneDigest = '0123456789abcdef';
const List<String> sceneActs = <String>[
  'answerQuestion',
  'instruct',
  'queueInstructions',
  'withdrawInstruction',
  'stop',
];

const SessionQuestion libraryQuestion = SessionQuestion(
  text: 'Quale libreria uso per le date?',
  options: <QuestionOption>[
    QuestionOption(label: 'date-fns', description: 'Piccola'),
    QuestionOption(label: 'Luxon'),
  ],
  freeAnswer: true,
);

const SessionQuestion testsQuestion = SessionQuestion(
  text: 'Che prove scrivo?',
  options: <QuestionOption>[
    QuestionOption(label: 'Unità'),
    QuestionOption(label: 'Widget'),
  ],
  multiSelect: true,
);

Envelope sceneEnvelope(ProtocolMessageType type) => Envelope(
      surface: ApiSurface.controller,
      version: ProtocolVersion.v1_0,
      id: 'hub.${type.wireName}',
      type: type.wireName,
    );

Future<void> settleScene(WidgetTester tester) => settle(tester);

final class Scene {
  Scene(this.tester, this.hub, this.channel, this.container);

  final WidgetTester tester;
  final ScenarioHub hub;
  final CountingChannel channel;
  final ProviderContainer container;
  int _revision = 1;

  static Future<Scene> open(
    WidgetTester tester, {
    ProtocolSessionState state = ProtocolSessionState.completed,
    List<String> acts = sceneActs,
    Size? size,
    double textScale = 1,
    FakeDictationEngine? dictation,
    SendConfirmation confirm = SendConfirmation.start,
    List<String>? unlocks,
    bool unlocked = true,

    /// Il telefono può avviare lavori, e il computer ha agenti pronti.
    bool startable = false,
    String product = 'opencode',
  }) async {
    final hub = startable
        ? ScenarioHub.sessionStart(
            journal: const <ProtocolMessage>[],
            projects: const <ProjectSummary>[
              ProjectSummary(
                projectId: 'prj.0000000000000001',
                label: 'negozio',
                agents: <String>['claude-code', 'opencode'],
              ),
            ],
          )
        : ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final channel = CountingChannel(FixtureChannel(hub.transport));
    final container = await pumpHome(
      tester,
      size: size ?? modeWindows[MobileMode.full]!,
      textScale: textScale,
      transport: channel,
      overrides: <Override>[
        if (dictation != null)
          dictationEngineProvider.overrideWithValue(dictation),
        sendConfirmationProvider.overrideWithBuild((ref, _) => confirm),
        if (unlocks != null)
          deviceUnlockProvider.overrideWithValue(
            DeviceUnlock(
              authenticate: ({
                required String localizedReason,
                required bool biometricOnly,
              }) async {
                unlocks.add(localizedReason);
                return unlocked;
              },
            ),
          ),
      ],
    );
    final scene = Scene(tester, hub, channel, container);
    await scene.session(state, acts: acts, product: product);
    return scene;
  }

  Session get only => container.read(totumProvider).sessions.single;
  SheetState? get sheet => container.read(totumProvider).sheet;

  Future<void> session(
    ProtocolSessionState state, {
    List<String> acts = sceneActs,
    String product = 'opencode',
  }) async {
    hub.publishSession(
      SessionView(
        sessionId: sceneId,
        productId: product,
        projectId: 'proj.alpha',
        projectLabel: 'negozio',
        revision: _revision++,
        mode: SessionMode.observed,
        state: state,
        capabilities: <String>['readStatus', 'decideApproval', ...acts],
        unavailableCapabilities: <UnavailableCapability>[
          for (final act in sceneActs)
            if (!acts.contains(act))
              UnavailableCapability(
                capability: act,
                reason: UnavailableCapabilityReason.notImplemented,
              ),
        ],
      ),
    );
    await settle(tester);
  }

  Future<void> ask(
    List<SessionQuestion> questions, {
    String request = sceneRequest,
    bool answerable = true,
  }) async {
    await session(ProtocolSessionState.input);
    if (answerable) {
      hub.publishRequest(
        RequestUpdateMessage(
          envelope: sceneEnvelope(ProtocolMessageType.requestUpdate),
          request: RequestDescriptor(
            requestId: request,
            sessionId: sceneId,
            sessionRevision: 1,
            kind: RequestKind.input,
            action: const StructuredAction(
              description: 'OpenCode chiede qualcosa',
              digest: sceneDigest,
            ),
            risk: RiskClass.high,
            riskBasis: RiskBasis.absent,
          ),
          state: RequestState.pending,
          revision: 1,
        ),
      );
    }
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: sceneId,
            title: 'Sistemare le date',
            questions: questions,
            questionRequestId: answerable ? request : null,
          ),
        ],
      ),
    );
    await settle(tester);
  }

  /// Ciò che l'hub dice di chi legge i suggerimenti (AD-083).
  Future<void> suggestion(
    bool ready, {
    Autonomy? autonomy = Autonomy.asks,
    List<SessionQuestion> questions = const <SessionQuestion>[],
  }) async {
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: sceneId,
            title: 'Sistemare le date',
            questions: questions,
            suggestion: SuggestionStatus(ready: ready, autonomy: autonomy),
          ),
        ],
      ),
    );
    await settle(tester);
  }

  /// Ciò che il computer dice della sessione, com'è.
  Future<void> texts(SessionText text) async {
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[text],
      ),
    );
    await settle(tester);
  }

  /// La chat è aperta in una finestra che non si aggiorna da sola (AD-094).
  Future<void> openElsewhere() async {
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: const <SessionText>[
          SessionText(
            sessionId: sceneId,
            title: 'Sistemare le date',
            reopenToSee: true,
          ),
        ],
      ),
    );
    await settle(tester);
  }

  /// Che ne è del messaggio mandato mentre lavorava (AD-092).
  Future<void> queued(QueuedInstruction? queued) async {
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: sceneId,
            title: 'Sistemare le date',
            queued: queued,
          ),
        ],
      ),
    );
    await settle(tester);
  }

  /// Scrive un suggerimento, lo rilegge e lo conferma.
  Future<void> suggest(String text) async {
    await openDetail();
    await tester.enterText(find.byKey(const Key('detail.reply')), text);
    await settle(tester);
    await send();
  }

  String get notice {
    final l10n = container.read(appLocalizationsProvider);
    final message = only.lastCommandNotice!.message;
    return <String>[message.title(l10n), ?message.action?.call(l10n)].join(' ');
  }

  Future<void> openDetail() async {
    container.read(totumProvider.notifier).setSheet(const DetailSheet(sceneId));
    await settle(tester);
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Finder option(int question, int index) =>
      find.byKey(Key('question.$question.option.$index'));

  Finder free(int question) => find.byKey(Key('question.$question.text'));

  /// Tocca «Invia», passato l'istante in cui un tasto appena comparso non
  /// risponde.
  Future<void> send() async {
    await tester.pump(tapSettle);
    await tap(find.byKey(const Key('detail.send')));
  }

  /// Tiene premuto il tasto di conferma fino in fondo.
  Future<void> confirm() async {
    final hold = find.byKey(const Key('confirm.hold'));
    final gesture = await tester.startGesture(tester.getCenter(hold));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    await gesture.up();
    await settle(tester);
  }

  Map<String, Object?> get sent =>
      channel.commands.single['command']! as Map<String, Object?>;

  Future<void> close() => closeHome(tester, container);
}
