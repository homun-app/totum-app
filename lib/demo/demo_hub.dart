// Il computer finto di «Prova senza computer»: quattro lavori inventati, che
// reagiscono a ciò che la persona fa. Non apre alcun collegamento: sotto c'è
// l'hub sintetico, che parla lo stesso contratto di quello vero.

import 'dart:async';

import '../l10n/l10n.dart';
import '../protocol/protocol_models.dart';
import '../transport/fixture_transport.dart';
import '../transport/totum_transport.dart';

/// A chi si può affidare un lavoro nuovo: Claude Code no, come nella prima
/// versione per Mac (AD-153).
const List<String> _startable = <String>['codex', 'opencode'];

const ProjectSummary _bakery = ProjectSummary(
  projectId: 'prj.0000000000000001',
  label: 'bakery-website',
  agents: _startable,
);
const ProjectSummary _recipes = ProjectSummary(
  projectId: 'prj.0000000000000002',
  label: 'recipe-app',
  agents: _startable,
);
const ProjectSummary _garden = ProjectSummary(
  projectId: 'prj.0000000000000003',
  label: 'garden-notes',
  agents: _startable,
);

const List<String> _capabilities = <String>[
  'readStatus',
  'receiveApproval',
  'decideApproval',
  'receiveInput',
  'reply',
  'answerQuestion',
  'instruct',
  'queueInstructions',
  'stop',
];

/// Con Claude Code si legge, si danno permessi e si risponde a ciò che chiede.
const List<String> _claudeCapabilities = <String>[
  'readStatus',
  'receiveApproval',
  'decideApproval',
  'receiveInput',
  'reply',
  'answerQuestion',
];

/// Quanto l'agente finto lavora prima di rispondere.
const Duration demoWork = Duration(seconds: 5);

/// Ogni quanto chi lavora passa a fare altro.
const Duration demoStep = Duration(seconds: 7);

final class DemoHub implements TotumTransport, ChannelGrantSource {
  DemoHub(this._l10n) {
    final now = _now;
    const minute = 60 * 1000;
    _jobs = <_Job>[
      _Job(
          id: 'demo.deploy',
          product: 'claude-code',
          project: _bakery,
          title: _l10n.demoDeployTitle,
          state: ProtocolSessionState.approval,
          activeAt: now - minute,
        )
        ..person(_l10n.demoDeployAsk, now - 6 * minute)
        ..agent(_l10n.demoDeploySaid, now - minute)
        ..request = 'demo.deploy.ask',
      _Job(
          id: 'demo.search',
          product: 'codex',
          project: _recipes,
          title: _l10n.demoSearchTitle,
          state: ProtocolSessionState.input,
          activeAt: now - 3 * minute,
        )
        ..person(_l10n.demoSearchAsk, now - 9 * minute)
        ..request = 'demo.search.ask'
        ..question = SessionQuestion(
          text: _l10n.demoSearchQuestion,
          options: <QuestionOption>[
            QuestionOption(label: _l10n.demoSearchYes),
            QuestionOption(label: _l10n.demoSearchNo),
          ],
          freeAnswer: true,
        ),
      _Job(
          id: 'demo.tests',
          product: 'claude-code',
          project: _garden,
          title: _l10n.demoTestsTitle,
          state: ProtocolSessionState.working,
          activeAt: now,
        )
        ..person(_l10n.demoTestsAsk, now - 4 * minute)
        ..agent(_l10n.demoTestsSaid, now - 3 * minute)
        ..activity = _steps.first(now),
      _Job(
          id: 'demo.photos',
          product: 'codex',
          project: _bakery,
          title: _l10n.demoPhotosTitle,
          state: ProtocolSessionState.completed,
          activeAt: now - 12 * minute,
        )
        ..person(_l10n.demoPhotosAsk, now - 25 * minute)
        ..agent(_l10n.demoPhotosDone, now - 12 * minute)
        ..repliedAt = now - 12 * minute,
    ];
    _hub = FixtureTransport(
      grants: const ControllerGrantConfig(
        actions: <ControllerAction>{ControllerAction.startSession},
      ),
      projects: const <ProjectSummary>[_bakery, _recipes, _garden],
      initialJournal: <ProtocolMessage>[
        for (final job in _jobs) _update(job),
        _ask(_jobs[0], RequestKind.approval),
        _ask(_jobs[1], RequestKind.input),
      ],
    )..conversation = _read;
    _pace = Timer.periodic(demoStep, (_) => _stepOn());
  }

  /// Ciò che fa chi lavora, un passo dopo l'altro.
  static final List<SessionActivity Function(int)> _steps =
      <SessionActivity Function(int)>[
        (at) => SessionActivity(
          kind: ActivityKind.edit,
          target: 'reminders_test.dart',
          startedAtUnixMs: at,
        ),
        (at) => SessionActivity(
          kind: ActivityKind.execute,
          target: 'npm test',
          program: 'npm',
          startedAtUnixMs: at,
        ),
        (at) => SessionActivity(
          kind: ActivityKind.read,
          target: 'reminders.dart',
          startedAtUnixMs: at,
        ),
      ];

  final AppLocalizations _l10n;
  late final FixtureTransport _hub;
  late final List<_Job> _jobs;
  late final Timer _pace;
  final Map<String, Timer> _replies = <String, Timer>{};
  final Set<String> _taken = <String>{};
  int _step = 0;
  int _events = 0;
  int _started = 0;

  static int get _now => DateTime.now().millisecondsSinceEpoch;

  @override
  ControllerGrantConfig get grants => _hub.grants;

  @override
  int get grantRevision => 1;

  @override
  String get hubName => _l10n.demoComputer;

  @override
  bool get isConnected => _hub.isConnected;

  @override
  Future<void> connect() => _hub.connect();

  @override
  Future<Map<String, Object?>?> receive() => _hub.receive();

  @override
  Future<void> close() => _hub.close();

  /// Ferma tutto: la prova è finita.
  Future<void> dispose() {
    _pace.cancel();
    for (final timer in _replies.values) {
      timer.cancel();
    }
    return close();
  }

  @override
  Future<void> send(Map<String, Object?> document) async {
    await _hub.send(document);
    final decoded = decodeProtocolDocument(document);
    if (decoded is! SupportedProtocolDocument) return;
    switch (decoded.message) {
      case StreamOpenMessage():
        _say(_jobs);
      case CommandSubmitMessage(
        :final commandId,
        :final sessionId,
        :final command,
      ):
        final job = _jobs.where((job) => job.id == sessionId).firstOrNull;
        if (job != null && _taken.add(commandId)) _react(job, command);
      case CommandLookupMessage():
        _adoptStarted();
      default:
        break;
    }
  }

  void _react(_Job job, CommandBody command) {
    switch (command) {
      case ApproveCommand(:final requestId) ||
              ApproveAlwaysCommand(:final requestId) ||
              ApproveReadCommand(:final requestId)
          when requestId == job.request:
        job.request = null;
        _work(
          job,
          _l10n.demoDeployDone,
          SessionActivity(
            kind: ActivityKind.execute,
            target: _command,
            program: 'npm',
            startedAtUnixMs: _now,
          ),
        );
      case RejectCommand(:final requestId) when requestId == job.request:
        job.request = null;
        _work(job, _l10n.demoDeployRefused);
      case ReplyCommand(:final requestId, :final text)
          when requestId == job.request:
        _answered(job, text);
      case AnswerCommand(:final requestId, :final answers)
          when requestId == job.request:
        _answered(
          job,
          <String>[
            for (final answer in answers) ...[
              for (final option in answer.options)
                job.question!.options[option].label,
              ?answer.text,
            ],
          ].join('\n'),
        );
      case InstructCommand(:final text, confirmed: true):
        job.person(text, _now);
        _work(job, _l10n.demoReply);
      case StopCommand(confirmed: true):
        _replies.remove(job.id)?.cancel();
        job
          ..state = ProtocolSessionState.paused
          ..activity = null
          ..activeAt = _now;
        _publish(job);
      default:
        break;
    }
  }

  void _answered(_Job job, String text) {
    job
      ..agent(job.question!.text, job.activeAt)
      ..person(text, _now)
      ..request = null
      ..question = null;
    _work(
      job,
      _l10n.demoSearchDone,
      SessionActivity(
        kind: ActivityKind.edit,
        target: 'search.dart',
        startedAtUnixMs: _now,
      ),
    );
  }

  /// L'agente lavora un poco, poi dice [reply] e ha finito.
  void _work(_Job job, String reply, [SessionActivity? activity]) {
    job
      ..state = ProtocolSessionState.working
      ..activity = activity
      ..repliedAt = null
      ..activeAt = _now;
    _publish(job);
    _replies.remove(job.id)?.cancel();
    _replies[job.id] = Timer(demoWork, () {
      _replies.remove(job.id);
      final now = _now;
      job
        ..agent(reply, now)
        ..state = ProtocolSessionState.completed
        ..activity = null
        ..repliedAt = now
        ..activeAt = now;
      _publish(job);
    });
  }

  /// Un lavoro avviato da qui: l'hub sintetico l'ha appena fatto nascere.
  void _adoptStarted() {
    while (_started < _hub.startedSessions.length) {
      final view = _hub.startedSessions[_started];
      final start = _hub.startSessions
          .where((it) => it.projectId == view.projectId)
          .last;
      _started += 1;
      final job = _Job(
        id: view.sessionId,
        product: view.productId,
        project: _hub.projects.firstWhere(
          (project) => project.projectId == view.projectId,
        ),
        title: _short(start.prompt),
        state: ProtocolSessionState.working,
        activeAt: _now,
      )..person(start.prompt, _now);
      _jobs.add(job);
      _work(job, _l10n.demoReply);
    }
  }

  static String _short(String prompt) {
    final line = prompt.trim().split('\n').first;
    return line.runes.length <= 60
        ? line
        : '${String.fromCharCodes(line.runes.take(59))}…';
  }

  void _stepOn() {
    _step += 1;
    final job = _jobs.firstWhere((job) => job.id == 'demo.tests');
    if (job.state != ProtocolSessionState.working ||
        _replies.containsKey(job.id)) {
      return;
    }
    job
      ..activity = _steps[_step % _steps.length](_now)
      ..activeAt = _now;
    _say(<_Job>[job]);
  }

  void _publish(_Job job) {
    // L'hub sintetico avanza da sé di una revisione quando si decide.
    job.revision += 2;
    _hub.publishStreamDocument(_update(job));
    _say(<_Job>[job]);
  }

  void _say(List<_Job> jobs) => _hub.emitProtocolMessage(
    SessionTextsMessage(
      envelope: _envelope(ProtocolMessageType.sessionTexts),
      sessions: <SessionText>[for (final job in jobs) job.text],
    ),
  );

  SessionUpdateMessage _update(_Job job) => SessionUpdateMessage(
    envelope: _envelope(ProtocolMessageType.sessionUpdate),
    session: job.view,
  );

  static const String _command = 'npm run deploy';

  RequestUpdateMessage _ask(_Job job, RequestKind kind) {
    final approval = kind == RequestKind.approval;
    return RequestUpdateMessage(
      envelope: _envelope(ProtocolMessageType.requestUpdate),
      request: RequestDescriptor(
        requestId: job.request!,
        sessionId: job.id,
        sessionRevision: job.revision,
        kind: kind,
        action: StructuredAction(
          description: approval ? _command : job.question!.text,
          digest: (approval ? 'a' : 'b') * 64,
        ),
        explanation: approval ? _l10n.demoDeployWhy : null,
        risk: approval ? RiskClass.medium : RiskClass.low,
        riskBasis: RiskBasis.reported,
        reportedRisk: approval ? RiskClass.medium : RiskClass.low,
      ),
      state: RequestState.pending,
      revision: 1,
    );
  }

  ConversationPage? _read(String sessionId, String? before) {
    final job = _jobs.where((job) => job.id == sessionId).firstOrNull;
    return job == null
        ? null
        : ConversationPage(messages: List<SpokenMessage>.of(job.talk));
  }

  Envelope _envelope(ProtocolMessageType type) => Envelope(
    surface: ApiSurface.controller,
    version: ProtocolVersion.v1_0,
    id: 'demo.event.${_events++}',
    type: type.wireName,
  );
}

final class _Job {
  _Job({
    required this.id,
    required this.product,
    required this.project,
    required this.title,
    required this.state,
    required this.activeAt,
  });

  final String id;
  final String product;
  final ProjectSummary project;
  final String title;
  final List<SpokenMessage> talk = <SpokenMessage>[];
  ProtocolSessionState state;
  int activeAt;
  int revision = 1;
  int? repliedAt;
  SessionActivity? activity;

  /// La richiesta che aspetta la persona, e la domanda che porta.
  String? request;
  SessionQuestion? question;

  void person(String text, int at) => _add(Speaker.person, text, at);
  void agent(String text, int at) => _add(Speaker.agent, text, at);

  void _add(Speaker from, String text, int at) => talk.add(
    SpokenMessage(id: 'm${talk.length}', from: from, text: text, atUnixMs: at),
  );

  SessionView get view => SessionView(
    sessionId: id,
    productId: product,
    projectId: project.projectId,
    projectLabel: project.label,
    revision: revision,
    mode: SessionMode.managed,
    state: state,
    capabilities: product == 'claude-code'
        ? _claudeCapabilities
        : _capabilities,
  );

  SessionText get text => SessionText(
    sessionId: id,
    title: title,
    activity: activity,
    lastMessage: talk.where((it) => it.from == Speaker.agent).lastOrNull?.text,
    hasConversation: true,
    repliedAtUnixMs: repliedAt,
    activeAtUnixMs: activeAt,
    questions: <SessionQuestion>[?question],
    questionRequestId: question == null ? null : request,
  );
}
