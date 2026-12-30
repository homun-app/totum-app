import 'package:flutter/foundation.dart';

import '../data/agent_catalog.dart';
import '../l10n/l10n.dart';
import '../logic/later.dart';
import '../logic/markdown_text.dart';
import '../logic/user_messages.dart';
import '../protocol/protocol_models.dart';

enum AgentId {
  claude,
  codex,
  gemini,
  opencode,
  cursor,
  copilot,
  grok,
  zcode,
  goose,
  droid,
  qoder,
  hermes,

  /// Un agente che questa versione dell'app non conosce.
  other,
  homun,
}

enum Status { working, approval, input, completed, error, paused, offline }

@immutable
class Agent {
  const Agent({
    required this.id,
    required this.name,
    required this.maker,
  });

  final AgentId id;
  final String name;
  final String maker;
}

enum TimelineItemKind { you, agent, action, result, error }

@immutable
class TimelineItem {
  const TimelineItem({
    required this.atMs,
    required this.kind,
    required this.text,
    this.code,
  });

  /// Quando è successo, in millisecondi dall'epoca: l'ora si scrive nella
  /// lingua e nel formato di quando la si mostra.
  /// Quando è successo, se il telefono era in ascolto. Di ciò che arriva con
  /// l'elenco si sa soltanto quando è arrivato, e non si mostra.
  final int? atMs;
  final TimelineItemKind kind;

  /// Cosa è successo, da risolvere nella lingua corrente.
  final LocalizedText text;
  final String? code;
}

@immutable
class AgentRequest {
  const AgentRequest({
    required this.title,
    this.why,
    required this.command,
    this.saysAll = true,
    this.whole,
    this.files,
    this.sensitive = false,
    this.requestId = '',
    this.revision = 1,
    this.actionDigest = '',
    this.kind = RequestKind.approval,
    this.risk = RiskClass.low,
    this.riskBasis = RiskBasis.reported,
    this.reportedRisk,
    this.state = RequestState.pending,
    this.expiresAtUnixMs,
  });

  final String title;
  final String? why;
  final String command;

  /// Vero se [command] dice tutto ciò che si approverebbe (AD-118).
  final bool saysAll;

  /// Il testo intero, se [command] non basta e il computer lo può mostrare.
  final WholeText? whole;

  /// Vero se da qui si può dire sì.
  bool get approvable => saysAll || whole != null;
  final List<String>? files;

  /// Vero quando la classe di rischio effettiva dell'hub è `high` (AD-019):
  /// richiede conferma esplicita (`confirmed: true`).
  final bool sensitive;

  final String requestId;
  final int revision;
  final String actionDigest;
  final RequestKind kind;
  final RiskClass risk;
  final RiskBasis riskBasis;
  final RiskClass? reportedRisk;
  final RequestState state;
  final int? expiresAtUnixMs;

  String get shortDigest =>
      actionDigest.length <= 16 ? actionDigest : actionDigest.substring(0, 16);
}

@immutable
class FileChange {
  const FileChange({required this.path, required this.add, required this.del});

  final String path;
  final int add;
  final int del;
}

@immutable
class CommandNotice {
  const CommandNotice({
    required this.commandId,
    required this.state,
    required this.message,
    this.errorCode,
    this.isUncertain = false,
    this.isError = false,
    this.modeUnreadable = false,
    this.sessionId,
  });

  final String commandId;
  final CommandState state;

  /// Cosa si dice della ricevuta, in parole; il codice tecnico sta in
  /// [UserMessage.code].
  final UserMessage message;
  final ProtocolErrorCode? errorCode;
  final bool isUncertain;
  final bool isError;

  /// Vero se manca una modalità: si dice accanto a dove la si sceglie.
  final bool modeUnreadable;

  /// Sessione nata da un avvio, quando la ricevuta la nomina (AD-059).
  final String? sessionId;
}

/// Stato dell'elenco dei progetti in cui il controller può avviare una
/// sessione (AD-059, TB-15): vive soltanto in memoria e non si persiste.
enum ProjectCatalogStatus {
  /// Mai richiesto su questa connessione.
  idle,

  /// Richiesta inviata, risposta in arrivo.
  loading,

  /// Elenco ricevuto dall'hub.
  ready,

  /// L'hub non ha risposto o la richiesta non è partita.
  failed,

  /// Nessuno stream aperto: la richiesta non può viaggiare.
  offline,
}

@immutable
class ProjectCatalog {
  const ProjectCatalog({
    this.status = ProjectCatalogStatus.idle,
    this.projects = const <ProjectSummary>[],
    this.truncated = false,
    this.newProjects,
  });

  final ProjectCatalogStatus status;

  /// Voci dell'elenco, in ordine di `projectId` come le manda l'hub.
  final List<ProjectSummary> projects;

  /// Vero quando l'hub ha lasciato fuori qualche voce per far stare
  /// l'elenco in un messaggio.
  final bool truncated;

  /// Se da qui può nascere un progetto (AD-093); `null` se non si offre.
  final NewProjects? newProjects;

  ProjectCatalog copyWith({
    ProjectCatalogStatus? status,
    List<ProjectSummary>? projects,
    bool? truncated,
  }) {
    return ProjectCatalog(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      truncated: truncated ?? this.truncated,
      newProjects: newProjects,
    );
  }
}

/// Bozza di un avvio nel foglio «Nuova attività» (AD-059): agente, progetto e
/// istruzione. Vive soltanto nella memoria del processo (TB-15) e sopravvive
/// alla chiusura del foglio e al cambio di modalità finché non viene inviata.
@immutable
class StartDraft {
  const StartDraft({
    this.productId,
    this.projectId,
    this.prompt = '',
    this.passedFrom,
    this.newName,
  });

  final String? productId;
  final String? projectId;
  final String prompt;

  /// Il prodotto della risposta che si sta passando: finché la persona non
  /// sceglie, si propone un altro agente.
  final String? passedFrom;

  /// Il nome del progetto nuovo, anche vuoto; `null` se si lavora in uno che
  /// c'è già.
  final String? newName;

  StartDraft copyWith({
    String? productId,
    String? projectId,
    String? prompt,
    String? newName,
    bool inExisting = false,
    bool clearPassedFrom = false,
  }) => StartDraft(
    productId: productId ?? this.productId,
    projectId: projectId ?? this.projectId,
    prompt: prompt ?? this.prompt,
    passedFrom: clearPassedFrom ? null : passedFrom,
    newName: inExisting ? null : newName ?? this.newName,
  );

  /// Vero quando agente, progetto e istruzione non vuota consentirebbero un
  /// invio: dice se i dati ci sono, non se il canale e i grant lo permettono.
  bool get isComplete =>
      productId != null && projectId != null && prompt.trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is StartDraft &&
      other.productId == productId &&
      other.projectId == projectId &&
      other.prompt == prompt &&
      other.passedFrom == passedFrom &&
      other.newName == newName;

  @override
  int get hashCode =>
      Object.hash(productId, projectId, prompt, passedFrom, newName);
}

/// Ricevuta di un avvio di sessione come la mostra il foglio (AD-059): è la
/// ricevuta dell'hub, parola per parola nel suo stato, con un testo leggibile
/// che non inventa esiti.
@immutable
class StartNotice {
  const StartNotice({
    required this.commandId,
    required this.state,
    required this.message,
    required this.productId,
    required this.projectId,
    this.errorCode,
    this.errorDetail,
    this.sessionId,
    this.isUncertain = false,
    this.isError = false,
  });

  final String commandId;
  final CommandState state;

  /// Cosa si dice della ricevuta, in parole; il codice tecnico sta in
  /// [UserMessage.code].
  final UserMessage message;
  final String productId;
  final String projectId;
  final ProtocolErrorCode? errorCode;
  final String? errorDetail;

  /// Sessione nata dall'avvio, se la ricevuta la nomina.
  final String? sessionId;
  final bool isUncertain;
  final bool isError;

  /// Vero negli stati in cui l'hub non cambierà più la ricevuta.
  bool get isSettled => switch (state) {
        CommandState.succeeded ||
        CommandState.failed ||
        CommandState.outcomeUnknown ||
        CommandState.rejected ||
        CommandState.expired ||
        CommandState.cancelled =>
          true,
        CommandState.submitted ||
        CommandState.accepted ||
        CommandState.dispatched =>
          false,
      };
}

/// Una richiesta che aspetta la decisione della persona, ridotta a
/// identificativi e tipo: è la forma in cui lo store parla delle richieste a
/// chi non deve vederne il contenuto, come le notifiche (TB-15).
@immutable
class AwaitingRequest {
  const AwaitingRequest({
    required this.requestId,
    required this.sessionId,
    required this.kind,
  });

  final String requestId;
  final String sessionId;
  final RequestKind kind;

  @override
  bool operator ==(Object other) =>
      other is AwaitingRequest &&
      other.requestId == requestId &&
      other.sessionId == sessionId &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(requestId, sessionId, kind);

  @override
  String toString() => 'AwaitingRequest(${kind.wireName})';
}

/// Di che cosa si avvisa la persona: due cose la aspettano, due sono novità.
enum NoticeKind {
  authorization,
  answer,
  finished,
  failed;

  bool get waits =>
      this == NoticeKind.authorization || this == NoticeKind.answer;
}

/// Una cosa di cui avvisare. Di contenuto porta soltanto il nome dello
/// strumento: né titoli né testi degli agenti.
@immutable
class SessionNotice {
  const SessionNotice({
    required this.id,
    required this.sessionId,
    required this.kind,
    required this.agentName,
    this.fromTexts = false,
    this.said = false,
  });

  /// Uguale finché la cosa è la stessa: si avvisa una volta sola.
  final String id;
  final String sessionId;
  final NoticeKind kind;
  final String agentName;

  /// Vero se lo dicono i testi della sessione, che dopo una riapertura
  /// arrivano più tardi dello stato.
  final bool fromTexts;

  /// Vero se lo ha già detto il suo promemoria: non si dice due volte.
  final bool said;

  @override
  bool operator ==(Object other) =>
      other is SessionNotice &&
      other.id == id &&
      other.sessionId == sessionId &&
      other.kind == kind &&
      other.agentName == agentName &&
      other.fromTexts == fromTexts &&
      other.said == said;

  @override
  int get hashCode =>
      Object.hash(id, sessionId, kind, agentName, fromTexts, said);

  @override
  String toString() => 'SessionNotice(${kind.name})';
}

/// La risposta intera di una sessione aperta: sta arrivando, è arrivata o non
/// arriverà ([message] nullo).
@immutable
class FullReply {
  const FullReply.loading()
      : loading = true,
        message = null;
  const FullReply.settled(this.message) : loading = false;

  final bool loading;
  final SessionFullMessage? message;
}

/// Che cosa diventa, per una sessione, il testo che la persona scrive.
enum TextUse {
  /// La risposta libera a una richiesta di input.
  reply,

  /// La risposta alle domande che si leggono (AD-079).
  answer,

  /// Un'istruzione che nessuno ha chiesto (AD-079).
  instruct,

  /// Un'istruzione che porta in Totum una chat aperta altrove (AD-099).
  takeOver,
}

@immutable
class Session {
  const Session({
    required this.id,
    required this.agent,
    required this.device,
    required this.project,
    required this.task,
    required this.status,
    this.taskFallback,
    this.agentName = '',
    this.updatedAtMs,
    this.request,
    this.question,
    this.files,
    required this.timeline,
    this.view,
    this.canApprove = false,
    this.canReply = false,
    this.textUse,
    this.questionRequestId,
    this.requestSent = false,
    this.sentAnswer,
    this.suggestion,
    this.reopenToSee = false,
    this.background = const SessionBackground(),
    this.nextStep,
    this.passage,
    this.linked,
    this.autonomy,
    this.lasting,
    this.canSetAutonomy = false,
    this.canStop = false,
    this.approveUnavailableReason,
    this.replyUnavailableReason,
    this.lastCommandNotice,
    this.awaiting = const <AwaitingRequest>[],
    this.title,
    this.activity,
    this.lastMessage,
    this.hasTexts = false,
    this.fullReply,
    this.failure,
    this.interrupted = false,
    this.queued,
    this.queuedFor,
    this.mayNeedYou = false,
    this.left = false,
    this.canLeave = false,
    this.canWithdraw = false,
    this.waitsForComputer = false,
    this.stateEpisode = 0,
    this.questions = const <SessionQuestion>[],
    this.repliedAtMs,
    this.unseenReply = false,
    this.recent = false,
    this.movedAtMs,
    this.oldFailure = false,
    this.setAside,
    this.reminded = false,
  });

  final String id;
  final AgentId agent;

  /// Nome dell'agente da mostrare: quello del prodotto quando è noto, altrimenti
  /// il suo identificativo. Vuoto soltanto per una sessione costruita a mano:
  /// vale allora il nome del catalogo per [agent].
  final String agentName;

  /// Nome del computer associato, come lo mostra l'interfaccia.
  final String device;

  /// Progetto da mostrare: l'etichetta dell'elenco quando è nota, altrimenti
  /// l'identificativo accorciato. L'identificativo intero resta in
  /// [SessionView.projectId].
  final String project;

  /// Computer e progetto; di un progetto senza nome non si dice nulla.
  String get place =>
      <String>[device, if (project.isNotEmpty) project].join(' · ');

  /// Il compito dell'agente come lo dice l'hub: la descrizione dell'ultima
  /// richiesta. Vuoto quando l'hub non ne ha detto nessuna e lo stato della
  /// sessione parla al suo posto ([taskFallback]).
  final String task;

  /// Cosa dice lo stato della sessione quando l'hub non ha dato un compito
  /// («Esecuzione in corso», «Sessione conclusa»), da risolvere nella lingua
  /// corrente.
  final LocalizedText? taskFallback;
  final Status status;

  /// Quando è arrivato l'ultimo aggiornamento della sessione, in millisecondi
  /// dall'epoca: è l'ora di ricezione tenuta in memoria (TB-15), perché il
  /// contratto non porta una data di aggiornamento.
  final int? updatedAtMs;
  final AgentRequest? request;
  final String? question;
  final List<FileChange>? files;
  final List<TimelineItem> timeline;

  /// Vista contrattuale della sessione sulla superficie B (`SessionView`).
  final SessionView? view;

  /// Vero solo se la capability effettiva (`decideApproval`) è presente,
  /// la richiesta è `pending`/`deliveryFailed`, il grant del controller copre
  /// sessione/tipo/rischio e lo stream è aperto.
  final bool canApprove;

  /// Vero se adesso si può mandare un testo, di qualunque [textUse]: lo
  /// strumento e i permessi del telefono lo consentono e lo stream è aperto.
  final bool canReply;

  /// Che cosa diventa il testo; `null` se non se ne può mandare.
  final TextUse? textUse;

  /// La richiesta a cui rispondono [questions], se si risponde da qui.
  final String? questionRequestId;

  /// Vero se alla richiesta aperta questo telefono ha già risposto, e nulla dice
  /// che non sia arrivato: non si risponde due volte.
  final bool requestSent;

  /// Che cosa si è risposto, se era una domanda.
  final String? sentAnswer;

  /// Presente se un'istruzione le arriva come un suggerimento (AD-083).
  final SuggestionStatus? suggestion;

  /// Chi l'ha aperta sul computer vede ciò che si scrive da qui soltanto quando
  /// la riapre (AD-094).
  final bool reopenToSee;

  /// Ciò che il turno finito ha lasciato in corso (AD-096).
  final SessionBackground background;

  /// Ciò che l'agente propone per dopo (AD-095).
  final SessionQuestion? nextStep;

  /// Che cosa succede a un messaggio, se la chat è aperta in un'altra
  /// applicazione del computer (AD-099).
  final Passage? passage;

  /// Se la chat resta, o resterebbe, anche nell'applicazione del suo agente;
  /// falso se l'agente ha rifiutato (AD-131).
  final bool? linked;

  /// Quanto fa senza chiedere, se il computer lo dice (AD-112).
  final SessionAutonomy? autonomy;

  /// Presente se il permesso che attende si può dare anche per le volte dopo.
  final LastingApproval? lasting;

  /// Vero se adesso lo si può cambiare da qui.
  final bool canSetAutonomy;

  /// Vero se adesso lavora e la si può interrompere da qui.
  final bool canStop;

  /// Dove sta la bozza della risposta alla domanda [index]. Porta la richiesta:
  /// una scelta non passa alla domanda che ne prende il posto.
  String answerKey(int index) => '$questionRequestId#$index';

  /// Dove stanno le bozze di ciò che si può mandare adesso.
  List<String> get draftKeys => textUse == TextUse.answer
      ? <String>[for (var i = 0; i < questions.length; i++) answerKey(i)]
      : <String>[id];

  /// Perché da qui non si può decidere o rispondere, quando non si può.
  final UnavailableReason? approveUnavailableReason;
  final UnavailableReason? replyUnavailableReason;
  final CommandNotice? lastCommandNotice;

  /// Le richieste di questa sessione che aspettano una decisione, anche
  /// quando questo telefono non può decidere: lo dice alle notifiche, che
  /// sanno soltanto che una sessione chiede.
  final List<AwaitingRequest> awaiting;

  /// I testi dell'agente (AD-073), solo in memoria: il titolo del lavoro, che
  /// cosa sta facendo adesso, l'ultimo messaggio e le domande aperte. Assenti finché l'hub non li
  /// manda, o se l'agente non li dichiara.
  final String? title;
  final SessionActivity? activity;
  final String? lastMessage;

  /// Vero se i testi sono arrivati: dopo una riapertura tardano un momento, e
  /// finché mancano non si sa se una domanda è ancora aperta.
  final bool hasTexts;

  /// La risposta intera, soltanto mentre il dettaglio è aperto e soltanto se
  /// [lastMessage] è accorciato (AD-076).
  final FullReply? fullReply;

  /// Perché si è fermata per un errore, se lo strumento lo dice.
  final String? failure;

  /// Si è fermato a metà perché il suo programma si è chiuso: un messaggio lo
  /// riprende (AD-091).
  final bool interrupted;

  /// Che ne è del messaggio mandato mentre lavorava (AD-092).
  final QueuedInstruction? queued;

  /// Che cosa attende, se il computer lo dice (AD-123).
  final QueuedFor? queuedFor;

  /// È fermo e non si sa perché: forse chiede qualcosa sul computer (AD-123).
  final bool mayNeedYou;

  /// Vero se alla sua domanda si è scelto di non rispondere, da qui o da un
  /// altro dispositivo: non aspetta più (AD-148).
  final bool left;

  /// Vero se da qui la si può lasciare senza risposta o, se [left], rimettere
  /// fra chi aspetta.
  final bool canLeave;

  /// Vero se quel messaggio si può annullare da qui.
  final bool canWithdraw;

  /// Il computer non si raggiunge: ciò che si scrive attende sul telefono
  /// (AD-107).
  final bool waitsForComputer;

  /// Cambia ogni volta che la sessione entra in uno stato diverso: due errori
  /// di seguito sono due cose di cui avvisare.
  final int stateEpisode;
  final List<SessionQuestion> questions;

  /// Quando l'agente ha finito l'ultimo turno.
  final int? repliedAtMs;

  /// Vero se ha finito da poco e la persona non l'ha ancora aperta su questo
  /// telefono: sta nell'elenco principale invece che fra le ferme.
  final bool unseenReply;

  /// Vero se il computer dice che ha fatto qualcosa da poco: resta
  /// nell'elenco principale anche se è ferma e già letta.
  final bool recent;

  /// Quando si è mossa l'ultima volta, se si sa: ordina l'elenco.
  final int? movedAtMs;

  /// Vero se l'errore è di ore fa, o la persona l'ha già aperto: non chiama
  /// più.
  final bool oldFailure;

  /// Presente se la persona l'ha messo da parte su questo telefono: aspetta
  /// ancora, ma non la chiama.
  final Later? setAside;

  /// Vero se l'aveva messo da parte e il promemoria è già suonato.
  final bool reminded;

  /// Vero se aspetta la persona adesso.
  bool get needsPerson =>
      needsYou(status) && !left && !oldFailure && setAside == null;

  /// Vero se il turno è finito ma l'agente ha ancora lavori in corso, e
  /// ripartirà da solo (AD-096).
  bool get inBackground =>
      status == Status.completed && background.jobs > 0;

  /// Lo stato come si vede: con dei lavori in corso l'agente è al lavoro, anche
  /// se intanto gli si può scrivere; chi non avrà risposta sta con chi ha
  /// finito.
  Status get shownStatus => inBackground
      ? Status.working
      : left
      ? Status.completed
      : status;

  /// Vero se chiede qualcosa, anche se la persona l'ha messo da parte.
  bool get asks =>
      !left && (status == Status.approval || status == Status.input);

  /// Di che cosa avvisare la persona quando non guarda l'app.
  List<SessionNotice> get notices {
    SessionNotice notice(String id, NoticeKind kind, {bool texts = false}) =>
        SessionNotice(
          id: id,
          sessionId: this.id,
          kind: kind,
          agentName: sessionName,
          fromTexts: texts,
          said: reminded,
        );
    return <SessionNotice>[
      if (unseenReply)
        notice('finished.$id.$repliedAtMs', NoticeKind.finished, texts: true),
      if (status == Status.error && !oldFailure && stateEpisode > 0)
        notice('failed.$id.$stateEpisode', NoticeKind.failed),
      // Di ciò che è da parte avvisa il suo promemoria.
      if (setAside == null) ...[
        // Un permesso che si dà soltanto sul computer non è una richiesta del
        // contratto, ma qualcuno lo deve dare. Dove si può decidere da qui si
        // aspetta la richiesta, che arriva subito dopo.
        if (status == Status.approval &&
            stateEpisode > 0 &&
            awaiting.isEmpty &&
            !(view?.hasCapability('decideApproval') ?? false))
          notice('approval.$id.$stateEpisode', NoticeKind.authorization),
        for (final request in awaiting)
          notice(
            request.requestId,
            request.kind == RequestKind.input
                ? NoticeKind.answer
                : NoticeKind.authorization,
            texts: request.requestId.startsWith('question.'),
          ),
      ],
    ];
  }

  bool get isStateUnknown => view?.state == ProtocolSessionState.unknown;

  SemanticSessionState get semanticState =>
      view?.semanticState ??
      switch (status) {
        Status.working => SemanticSessionState.working,
        Status.approval ||
        Status.input ||
        Status.error =>
          SemanticSessionState.waitingForUser,
        Status.completed || Status.paused => SemanticSessionState.active,
        Status.offline => SemanticSessionState.unknown,
      };

  /// Il nome dello stato dell'app, con «Stato ignoto» quando è l'agente a non
  /// poterlo verificare.
  String displayStatusLabel(AppLocalizations l10n, {int? nowMs}) {
    if (setAside case Later(:final remindAtMs)) {
      return remindAtMs == null
          ? l10n.statusSetAside
          : reminderStatus(
              l10n,
              remindAtMs,
              nowMs: nowMs ?? DateTime.now().millisecondsSinceEpoch,
            );
    }
    if (isStateUnknown) return l10n.stateUnknown;
    if (left) return l10n.statusUnanswered;
    if (status == Status.input) return l10n.statusAsks;
    if (inBackground) {
      return background.jobs > 1
          ? '${l10n.statusBackground} (${background.jobs})'
          : l10n.statusBackground;
    }
    return unseenReply ? l10n.statusFinished : statusLabel(l10n, status);
  }

  /// La riga principale, ferma mentre l'agente lavora: che lavoro è. Senza un
  /// titolo dice dove, senza nemmeno quello chi. Che cosa succede sta sotto
  /// ([taskLabel]).
  String headline(AppLocalizations l10n) =>
      title ?? (project.isNotEmpty ? project : sessionName);

  /// Il nome dell'agente, anche per una sessione costruita a mano.
  String get sessionName =>
      agentName.isNotEmpty ? agentName : agentsMap[agent]!.name;

  /// La riga piccola: agente e progetto, se non è già la riga principale.
  String get origin => <String>[
        if (title != null || project.isNotEmpty) sessionName,
        if (title != null && project.isNotEmpty) project,
      ].join(' · ');

  /// Titolo e ciò che succede, per il lettore di schermo.
  String spokenLabel(AppLocalizations l10n) =>
      <String>[?title, taskLabel(l10n)].join('. ');

  /// Cosa succede in una riga: la richiesta aperta, la domanda, poi che cosa
  /// l'agente sta facendo o, a lavoro fermo, il suo ultimo messaggio. Senza
  /// nulla di questo, ciò che ha detto l'hub dello stato.
  String taskLabel(AppLocalizations l10n) {
    final request = this.request;
    if (request != null) return request.title;
    if (questions.isNotEmpty) return plainText(questions.first.text);
    final lastMessage = this.lastMessage;
    // Una richiesta di input dice solo che l'agente aspetta: che cosa, lo dice
    // il suo ultimo messaggio.
    final question = this.question;
    if (question != null && lastMessage == null) return question;
    if (status == Status.working) {
      // L'ultimo messaggio è del turno prima: di un agente al lavoro
      // direbbe una cosa vecchia.
      final activity = activityLabel(l10n);
      if (activity != null) return activity;
      if (title != null) return l10n.taskRunning;
    } else if (status == Status.error && failure != null) {
      return failure!;
    } else if (interrupted) {
      return l10n.interruptedWork;
    } else if (lastMessage != null && status != Status.error) {
      // In errore l'ultimo messaggio è di prima: resta nel dettaglio.
      return plainText(lastMessage);
    }
    if (task.isNotEmpty) return task;
    return taskFallback?.call(l10n) ?? '';
  }

  /// Che cosa l'agente sta facendo adesso, in una frase: la sua, se l'ha
  /// detta. `null` se non si sa.
  String? activityLabel(AppLocalizations l10n) {
    final description = activity?.description;
    if (description != null) return description;
    if (activity?.kind == ActivityKind.retry) return l10n.activityRetry;
    final target = activity?.program ?? activity?.target;
    if (target == null) return null;
    return switch (activity!.kind) {
      ActivityKind.read => l10n.activityRead(target),
      ActivityKind.edit => l10n.activityEdit(target),
      ActivityKind.execute => l10n.activityExecute(target),
      ActivityKind.search => l10n.activitySearch(target),
      ActivityKind.fetch => l10n.activityFetch(target),
      ActivityKind.delegate => l10n.activityDelegate(target),
      ActivityKind.retry || ActivityKind.other => l10n.activityOther(target),
    };
  }

  /// L'oggetto intero dell'attività (il comando) quando [activityLabel] ne
  /// dice una forma più breve: per il dettaglio.
  String? get activityDetail =>
      activity?.description != null || activity?.program != null
          ? activity?.target
          : null;

  Session copyWith({
    String? id,
    AgentId? agent,
    String? device,
    String? project,
    String? task,
    LocalizedText? taskFallback,
    Status? status,
    String? agentName,
    int? updatedAtMs,
    AgentRequest? request,
    bool clearRequest = false,
    String? question,
    bool clearQuestion = false,
    List<FileChange>? files,
    List<TimelineItem>? timeline,
    SessionView? view,
    bool? canApprove,
    bool? canReply,
    UnavailableReason? approveUnavailableReason,
    bool clearApproveUnavailableReason = false,
    UnavailableReason? replyUnavailableReason,
    bool clearReplyUnavailableReason = false,
    CommandNotice? lastCommandNotice,
    bool clearCommandNotice = false,
    List<AwaitingRequest>? awaiting,
  }) {
    return Session(
      id: id ?? this.id,
      agent: agent ?? this.agent,
      device: device ?? this.device,
      project: project ?? this.project,
      task: task ?? this.task,
      taskFallback: taskFallback ?? this.taskFallback,
      status: status ?? this.status,
      agentName: agentName ?? this.agentName,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      request: clearRequest ? null : (request ?? this.request),
      question: clearQuestion ? null : (question ?? this.question),
      files: files ?? this.files,
      timeline: timeline ?? this.timeline,
      view: view ?? this.view,
      canApprove: canApprove ?? this.canApprove,
      canReply: canReply ?? this.canReply,
      textUse: textUse,
      questionRequestId: questionRequestId,
      requestSent: requestSent,
      sentAnswer: sentAnswer,
      suggestion: suggestion,
      reopenToSee: reopenToSee,
      background: background,
      nextStep: nextStep,
      passage: passage,
      linked: linked,
      autonomy: autonomy,
      lasting: lasting,
      canSetAutonomy: canSetAutonomy,
      canStop: canStop,
      approveUnavailableReason: clearApproveUnavailableReason
          ? null
          : (approveUnavailableReason ?? this.approveUnavailableReason),
      replyUnavailableReason: clearReplyUnavailableReason
          ? null
          : (replyUnavailableReason ?? this.replyUnavailableReason),
      lastCommandNotice: clearCommandNotice
          ? null
          : (lastCommandNotice ?? this.lastCommandNotice),
      awaiting: awaiting ?? this.awaiting,
      title: title,
      activity: activity,
      lastMessage: lastMessage,
      hasTexts: hasTexts,
      fullReply: fullReply,
      failure: failure,
      interrupted: interrupted,
      queued: queued,
      queuedFor: queuedFor,
      mayNeedYou: mayNeedYou,
      left: left,
      canLeave: canLeave,
      canWithdraw: canWithdraw,
      waitsForComputer: waitsForComputer,
      stateEpisode: stateEpisode,
      questions: questions,
      repliedAtMs: repliedAtMs,
      unseenReply: unseenReply,
      recent: recent,
      movedAtMs: movedAtMs,
      oldFailure: oldFailure,
    );
  }
}

@immutable
class DeviceInfo {
  const DeviceInfo({
    required this.id,
    required this.name,
    required this.kind,
    required this.online,
    required this.agents,
    required this.latency,
    this.hubFingerprintCorrelation,
  });

  final String id;
  final String name;
  final String kind;
  final bool online;
  final List<AgentId> agents;
  final int latency;
  final String? hubFingerprintCorrelation;
}

const Map<Status, int> statusPriority = {
  Status.approval: 0,
  Status.input: 1,
  Status.error: 2,
  Status.working: 3,
  Status.completed: 4,
  Status.paused: 5,
  Status.offline: 6,
};

/// Il nome di uno stato visivo, nella lingua dell'app.
String statusLabel(AppLocalizations l10n, Status status) => switch (status) {
      Status.working => l10n.statusWorking,
      Status.approval => l10n.statusApproval,
      Status.input => l10n.statusInput,
      Status.completed => l10n.statusCompleted,
      Status.error => l10n.statusError,
      Status.paused => l10n.statusPaused,
      Status.offline => l10n.statusOffline,
    };

bool needsYou(Status s) =>
    s == Status.approval || s == Status.input || s == Status.error;

/// Le sessioni ferme da ore, concluse o di stato ignoto: non chiedono nulla e
/// non lavorano, dunque stanno fuori dall'elenco principale. Quella fermata da
/// qui resta: di solito le si vuole dire che cosa fare adesso.
bool isResting(Session s) =>
    !s.unseenReply &&
    !s.recent &&
    !s.inBackground &&
    !(s.status == Status.paused && s.lastCommandNotice != null) &&
    (s.status == Status.completed ||
        s.left ||
        s.status == Status.paused ||
        s.oldFailure ||
        s.status == Status.offline);

/// L'ordine dell'elenco: l'attività più recente in alto, qualunque sia lo
/// stato. A pari ora prima chi chiede, poi l'identificativo: così le righe non
/// si scambiano da sole.
int compareSessions(Session a, Session b) {
  int rank(Session s) =>
      statusPriority[s.oldFailure ? Status.completed : s.shownStatus]!;
  final byTime = (b.movedAtMs ?? 0).compareTo(a.movedAtMs ?? 0);
  if (byTime != 0) return byTime;
  final byRank = rank(a).compareTo(rank(b));
  return byRank != 0 ? byRank : a.id.compareTo(b.id);
}

/// Che cosa vuole dalla persona una sessione, con il solo nome dello
/// strumento: vale per l'avviso nell'app e per la notifica.
LocalizedText noticeFor(Session session) {
  final agent = session.sessionName;
  return (l10n) => switch (session.status) {
        Status.approval => l10n.noticeAuthorization(agent),
        Status.input => l10n.noticeAnswer(agent),
        Status.error => l10n.noticeFailed(agent),
        _ => l10n.noticeFinished(agent),
      };
}

sealed class SheetState {
  const SheetState();
}

class DetailSheet extends SheetState {
  const DetailSheet(this.id);
  final String id;
}

/// «Affida»: un lavoro nuovo.
class NewTaskSheet extends SheetState {
  const NewTaskSheet();
}

/// Impostazioni: computer associato, tema, sblocco biometrico, versione e
/// dettagli tecnici.
class SettingsSheet extends SheetState {
  const SettingsSheet();
}

class ConfirmSheet extends SheetState {
  const ConfirmSheet(
    this.id, {
    this.decision = 'approve',
    this.replyText,
    this.requestId,
    this.answers = const <QuestionAnswer>[],
    this.returnTo,
  });
  final String id;

  /// Il lavoro da cui si è arrivati: confermando o annullando si torna lì.
  final DetailSheet? returnTo;

  /// La richiesta che la persona aveva davanti: si conferma soltanto quella.
  final String? requestId;
  final String decision; // approve | reject | reply | answer | instruct | stop
  final String? replyText;

  /// Le risposte da confermare, com'erano quando si è premuto «Invia».
  final List<QuestionAnswer> answers;
}

/// «Quando te lo ricordo?», per un lavoro che aspetta.
class RemindSheet extends SheetState {
  const RemindSheet(this.id, {this.returnTo});
  final String id;

  /// Il lavoro da cui si è arrivati.
  final DetailSheet? returnTo;
}

/// Quanto un lavoro fa senza chiedere: le scelte, tutte in vista.
class ModeSheet extends SheetState {
  const ModeSheet(this.id, {this.returnTo});
  final String id;

  /// Il lavoro da cui si è arrivati.
  final DetailSheet? returnTo;
}

/// Agente, computer, progetto e che cosa si può fare da qui: serve di rado.
class InfoSheet extends SheetState {
  const InfoSheet(this.id, {this.returnTo});
  final String id;

  /// Il lavoro da cui si è arrivati.
  final DetailSheet? returnTo;
}

/// L'ultimo testo mandato da questo telefono a un lavoro, solo in memoria: la
/// persona rilegge ciò che ha chiesto.
@immutable
class SentText {
  const SentText(this.text, {required this.atMs});

  final String text;
  final int atMs;
}

@immutable
class ToastMessage {
  const ToastMessage({
    required this.id,
    required this.sessionId,
    required this.text,
    this.isError = false,
    this.action = ToastAction.open,
  });

  final int id;
  final String sessionId;

  /// Cosa dice l'avviso: un testo dell'app, da risolvere nella lingua
  /// corrente, oppure la descrizione che ha dato l'agente.
  final LocalizedText text;
  final bool isError;
  final ToastAction action;
}

/// Che cosa fa il tasto di un avviso.
enum ToastAction { open, remind, undoLeave, none }
