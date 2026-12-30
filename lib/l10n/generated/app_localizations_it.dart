// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get actionClose => 'Chiudi';

  @override
  String get actionRetry => 'Riprova';

  @override
  String get actionDone => 'Fatto';

  @override
  String get actionApprove => 'Approva';

  @override
  String get actionReject => 'Rifiuta';

  @override
  String get actionReply => 'Rispondi';

  @override
  String get actionSend => 'Invia';

  @override
  String get actionDetails => 'Dettagli';

  @override
  String get actionOpen => 'Apri';

  @override
  String get actionBack => 'Indietro';

  @override
  String get actionPairComputer => 'Associa un computer';

  @override
  String get actionPairAgain => 'Associa di nuovo';

  @override
  String get actionForgetComputer => 'Dimentica questo computer';

  @override
  String get actionForget => 'Dimentica';

  @override
  String get actionRemoveAndPairAgain => 'Rimuovi e associa di nuovo';

  @override
  String get actionOpenSession => 'Apri sessione';

  @override
  String get actionCheckAgain => 'Consulta';

  @override
  String get actionOpenSettings => 'Apri impostazioni';

  @override
  String get actionTypeWithKeyboard => 'Scrivi con la tastiera';

  @override
  String get actionEnableNotifications => 'Attiva le notifiche';

  @override
  String get actionOpenSystemSettings => 'Apri impostazioni di sistema';

  @override
  String get statusWorking => 'Al lavoro';

  @override
  String get statusApproval => 'Chiede il permesso';

  @override
  String get statusInput => 'Risposta';

  @override
  String get statusCompleted => 'Finito';

  @override
  String get statusAsks => 'Ti chiede';

  @override
  String get statusFinished => 'Finito';

  @override
  String get statusError => 'Si è fermato';

  @override
  String get statusPaused => 'In pausa';

  @override
  String get statusOffline => 'Ignoto';

  @override
  String get stateUnknown => 'Stato ignoto';

  @override
  String get filtersTitle => 'Filtri';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count da te',
      one: '$count da te',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'Nessuna sessione al momento.';

  @override
  String get emptySessionsWillAppear =>
      'Le sessioni degli agenti compariranno qui.';

  @override
  String get replyToSession => 'Rispondi a una sessione';

  @override
  String updatedWithTimeState(String time, String state) {
    return 'Aggiornato $time · $state';
  }

  @override
  String updatedState(String state) {
    return 'Aggiornato · $state';
  }

  @override
  String get reconnectingLower => 'riconnessione…';

  @override
  String get connectionClosedLower => 'connessione chiusa';

  @override
  String get loadingSessions => 'Carico le sessioni…';

  @override
  String get semanticBrandSettings => 'Totum: impostazioni';

  @override
  String get semanticSettings => 'Impostazioni';

  @override
  String get semanticNewTask => 'Nuova attività';

  @override
  String get semanticRetryConnection => 'Riprova la connessione';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count richieste da te',
      one: '$count richiesta da te',
    );
    return 'Impostazioni. $_temp0';
  }

  @override
  String get semanticNext => 'Successiva';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. Aggiornato $updated';
  }

  @override
  String get semanticCloseSheet => 'Chiudi';

  @override
  String get semanticCloseDetails => 'Chiudi dettagli';

  @override
  String get semanticBackToCover => 'Torna alla Cover';

  @override
  String get semanticDictateReply => 'Detta la risposta';

  @override
  String get semanticSendReply => 'Invia risposta';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => 'Nascondi i dettagli tecnici';

  @override
  String get semanticShowTechnicalDetails => 'Mostra i dettagli tecnici';

  @override
  String get semanticCloseStartNotice => 'Chiudi l\'avviso dell\'avvio';

  @override
  String semanticMode(String mode) {
    return 'Modalità $mode';
  }

  @override
  String get semanticEndListening => 'Termina l\'ascolto';

  @override
  String get semanticCancelConfirmation => 'Annulla conferma';

  @override
  String get connectionLive => 'Connesso';

  @override
  String get connectionReconnecting => 'Riconnessione…';

  @override
  String get connectionConnecting => 'Connessione…';

  @override
  String get connectionUpdating => 'Aggiornamento…';

  @override
  String get connectionSyncing => 'Sincronizzazione…';

  @override
  String get connectionClosedLabel => 'Connessione chiusa';

  @override
  String get accessRevokedLabel => 'Accesso revocato';

  @override
  String get computerChangedLabel => 'Computer cambiato';

  @override
  String get outdatedLabel => 'Da aggiornare';

  @override
  String get phoneKeysLostLabel => 'Chiavi del telefono perdute';

  @override
  String get noComputerPaired => 'Nessun computer associato';

  @override
  String get computerGeneric => 'il computer';

  @override
  String get computerFallbackName => 'Computer';

  @override
  String get computerShortGeneric => 'computer';

  @override
  String unreachableTitle(String computer) {
    return 'Non riesco a raggiungere $computer.';
  }

  @override
  String get unreachableDetail =>
      'Controlla che il computer sia acceso, che Totum sia in esecuzione e che telefono e computer siano sulla stessa rete.';

  @override
  String get unreachableCompactDetail =>
      'Controlla che sia acceso, con Totum in esecuzione e sulla stessa rete.';

  @override
  String get unreachableTipOn => 'Il computer è acceso';

  @override
  String get unreachableTipRunning => 'Totum è in esecuzione';

  @override
  String get unreachableTipNetwork =>
      'Telefono e computer sono sulla stessa rete';

  @override
  String get unreachableAwayDetail => 'Sei fuori casa? Accendi la VPN.';

  @override
  String get unreachableTipVpn =>
      'Telefono sulla stessa rete, o con la VPN accesa';

  @override
  String get connectionLiveAway => 'Connesso · tramite ponte';

  @override
  String get connectionSearchingAway => 'Ti cerco il computer fuori casa…';

  @override
  String get awayUnreachableDetail =>
      'Il ponte fuori casa non risponde: controlla internet, o che il tuo server sia acceso.';

  @override
  String get awayRefusedDetail =>
      'Il ponte non riconosce più questo telefono: apri Totum a casa una volta, e si rinnova da solo.';

  @override
  String get awayMissingDetail =>
      'Fuori casa non risponde: il computer è spento, in stop o senza internet.';

  @override
  String get unreachableTipAwake => 'Il computer è sveglio e ha internet';

  @override
  String get unreachableTipAway =>
      'Fuori casa: scegli come in Totum sul computer, poi apri l\'app a casa';

  @override
  String get awayTitle => 'Fuori casa';

  @override
  String awayDetail(String bridge) {
    return 'Se il telefono non è sulla stessa rete del computer passa da $bridge, scelto sul computer. Sulla stessa rete il collegamento è diretto.';
  }

  @override
  String get awayNeedsComputer =>
      'Per usarlo fuori casa, scegli come in Totum sul computer: Impostazioni, «Fuori casa». Poi apri l\'app qui, a casa.';

  @override
  String get awayTest => 'Prova collegamento fuori casa';

  @override
  String get awayTry => 'Prova';

  @override
  String get awayTestHint =>
      'Cerca il computer senza passare dalla rete di casa.';

  @override
  String get awayTesting => 'Cerco il computer… può volerci un minuto.';

  @override
  String awayTestWorks(int seconds) {
    return 'Funziona: collegato in $seconds s.';
  }

  @override
  String get awayTestMissing =>
      'Il computer non risponde: controlla che sia sveglio, con internet e «Fuori casa» acceso.';

  @override
  String connectionClosedWithComputer(String computer) {
    return 'La connessione con $computer è chiusa.';
  }

  @override
  String get connectionClosedGeneric =>
      'La connessione con il computer è chiusa.';

  @override
  String get connectionClosedDetail =>
      'Il computer ha inviato dati che questa versione dell\'app non riesce a leggere. Aggiorna l\'app o Totum sul computer, poi riprova.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer non autorizza più questo telefono.';
  }

  @override
  String get noLongerAuthorizesGeneric =>
      'Il computer non autorizza più questo telefono.';

  @override
  String get pairAgainToContinue =>
      'Associa di nuovo il telefono per continuare a usarlo.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer ha cambiato identità.';
  }

  @override
  String get computerChangedIdentityGeneric =>
      'Il computer associato ha cambiato identità.';

  @override
  String get computerChangedDetail =>
      'Può succedere dopo una reinstallazione di Totum. Associa di nuovo il telefono.';

  @override
  String get versionIncompatibleTitle => 'Versione non compatibile.';

  @override
  String get updateAndRetryDetail =>
      'Aggiorna l\'app sul telefono o Totum sul computer, poi riprova.';

  @override
  String get outdatedTipApp => 'Aggiorna l\'app sul telefono';

  @override
  String get outdatedTipTotum => 'Aggiorna Totum sul computer';

  @override
  String get identityLostTitle =>
      'Le chiavi di questo telefono sono andate perdute.';

  @override
  String get identityLostDetail =>
      'Può succedere dopo un ripristino o la cancellazione dei dati. Associa di nuovo il computer: l\'associazione precedente verrà rimossa.';

  @override
  String get resyncComputerRestarted =>
      'Computer riavviato: elenco ricaricato.';

  @override
  String get resyncPermissionsUpdated =>
      'Permessi di questo telefono aggiornati.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer è andato in stop alle $time';
  }

  @override
  String get computerAsleepDetail =>
      'Gli agenti sono fermi finché non si risveglia. Da qui non si può svegliare.';

  @override
  String get computerDataNotSavedNoSpace =>
      'Totum sul computer si è aggiornato e funziona, ma sul disco non c\'era posto per la copia dei dati. Libera spazio: riprova da solo al prossimo avvio.';

  @override
  String get computerDataNotSaved =>
      'Totum sul computer si è aggiornato e funziona, ma la copia dei dati non è riuscita. Riprova da solo al prossimo avvio.';

  @override
  String get computerLowBattery =>
      'Il computer ha poca batteria: può andare in stop e fermare gli agenti. Collegalo alla corrente.';

  @override
  String get computerAsleepWhileWorking =>
      'Il computer è andato in stop con un agente al lavoro. Riprende quando lo svegli.';

  @override
  String get accessNotGranted =>
      'Il computer non ha ancora dato accesso a questo telefono. Sul computer: Totum → Connessioni → Modifica permessi.';

  @override
  String get resyncHistoryReset => 'Cronologia azzerata: elenco ricaricato.';

  @override
  String get resyncIdleTooLong =>
      'Collegamento fermo da troppo tempo: elenco ricaricato.';

  @override
  String get timeNow => 'ora';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min fa',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h fa',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count g fa',
    );
    return '$_temp0';
  }

  @override
  String get timeOverAWeekAgo => 'più di una settimana fa';

  @override
  String get riskHigh => 'Rischio alto';

  @override
  String get riskMedium => 'Rischio medio';

  @override
  String get riskLow => 'Rischio basso';

  @override
  String get riskHighLower => 'rischio alto';

  @override
  String get riskMediumLower => 'rischio medio';

  @override
  String get riskLowLower => 'rischio basso';

  @override
  String get cannotDecideHere =>
      'Da qui non puoi più decidere: continua sul computer.';

  @override
  String get agentNotAwaitingReply =>
      'L\'agente non aspetta una risposta adesso.';

  @override
  String get workingIndicator => 'Sta lavorando…';

  @override
  String get timelineYou => 'Tu';

  @override
  String get timelineRequestKind => 'Richiesta';

  @override
  String get timelineResultKind => 'Esito';

  @override
  String get timelineWarningKind => 'Avviso';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => 'Stato non verificabile';

  @override
  String get taskSessionUnreachable => 'Sessione non più raggiungibile';

  @override
  String get taskSessionCancelled => 'Sessione annullata';

  @override
  String get taskSessionFailed => 'Sessione conclusa con errori';

  @override
  String get taskSessionEnded => 'Sessione conclusa';

  @override
  String get taskAgentReportedError => 'Fermata per un errore';

  @override
  String get taskSessionPaused => 'Sessione in pausa';

  @override
  String get taskRunning => 'Esecuzione in corso';

  @override
  String get taskAwaitingApproval => 'In attesa di autorizzazione';

  @override
  String get taskAwaitingReply => 'In attesa di risposta';

  @override
  String get timelineStateUnverifiable => 'Stato non verificabile dall\'agente';

  @override
  String get timelineSessionRunning => 'Sessione in esecuzione';

  @override
  String get timelineAwaitingDecision =>
      'Sessione in attesa della tua decisione';

  @override
  String get timelineAwaitingReply => 'Sessione in attesa della tua risposta';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'Richiesta · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return 'Decisione registrata: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return 'Decisione applicata: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return 'Decisione non consegnata: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return 'Esito non confermato: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'Richiesta scaduta senza decisione: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'Totum non è ancora collegato a questa sessione: continuala sul computer, o riaprila lì';

  @override
  String get capabilityRuntimeUnsupported =>
      'La versione dell\'agente non supporta questa azione: aggiornalo sul computer';

  @override
  String get capabilityPreviewOff =>
      'Per questo agente l\'azione da telefono non è attiva: falla sul computer';

  @override
  String get capabilityNotImplemented =>
      'L\'agente non permette ancora questa azione da telefono: falla sul computer';

  @override
  String get reasonSessionNotGranted =>
      'Questo telefono non ha il permesso per questa sessione.';

  @override
  String get reasonCannotReply =>
      'Questo telefono non può rispondere alle domande degli agenti.';

  @override
  String get reasonCannotAuthorize =>
      'Questo telefono non può autorizzare le azioni degli agenti.';

  @override
  String get reasonRiskTooHigh =>
      'Rischio troppo alto per i permessi di questo telefono.';

  @override
  String get reasonAgentNoReplies => 'L\'agente non accetta risposte da qui.';

  @override
  String get reasonAgentNoDecisions =>
      'L\'agente non accetta decisioni da qui.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return 'Non collegato a $computer: riapro il collegamento, poi potrai decidere.';
  }

  @override
  String reasonNotConnected(String computer) {
    return 'Non collegato a $computer: ripristina la connessione per decidere.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'Aperta sul computer, seguita da Totum';

  @override
  String get originPrepared => 'Preparata da Totum';

  @override
  String get originManaged => 'Avviata da Totum';

  @override
  String get originEnded => 'Avviata da Totum, ora conclusa';

  @override
  String get abilityApprove => 'Puoi approvare e rifiutare.';

  @override
  String get abilityReply => 'Puoi rispondere alle domande.';

  @override
  String get abilityOnlyObserve => 'Puoi solo osservare.';

  @override
  String get abilityOnlyObserveUntilConnected =>
      'Puoi solo osservare finché la connessione non torna.';

  @override
  String get answerOnComputer =>
      'Rispondi sul computer: da qui per ora puoi solo leggere la domanda.';

  @override
  String get abilityNothingAsked =>
      'Adesso non chiede nulla: qui vedi a che punto è.';

  @override
  String get sectionResting => 'Altri lavori';

  @override
  String get groupNoProject => 'Senza progetto';

  @override
  String activityRead(String target) {
    return 'Legge $target';
  }

  @override
  String activityEdit(String target) {
    return 'Modifica $target';
  }

  @override
  String activityExecute(String target) {
    return 'Esegue $target';
  }

  @override
  String activitySearch(String target) {
    return 'Cerca $target';
  }

  @override
  String activityFetch(String target) {
    return 'Consulta $target';
  }

  @override
  String activityDelegate(String target) {
    return 'Affida a un altro agente: $target';
  }

  @override
  String get activityRetry => 'Il modello non risponde, sta riprovando';

  @override
  String activityOther(String target) {
    return 'Usa $target';
  }

  @override
  String get questionMultiSelect => 'Si può scegliere più di una risposta.';

  @override
  String get abilityFollow => 'Puoi seguire l\'attività dell\'agente.';

  @override
  String get infoAgent => 'Agente';

  @override
  String get infoComputer => 'Computer';

  @override
  String get infoProject => 'Progetto';

  @override
  String get infoStatus => 'Stato';

  @override
  String get infoOrigin => 'Origine';

  @override
  String get abilitiesHeader => 'Cosa puoi fare da qui';

  @override
  String get technicalDetailsTitle => 'Dettagli tecnici';

  @override
  String get capabilitiesPresent => 'Capability presenti';

  @override
  String get capabilitiesMissing => 'Capability assenti';

  @override
  String get techSession => 'Sessione';

  @override
  String get techProduct => 'Prodotto';

  @override
  String get techProject => 'Progetto';

  @override
  String get techMode => 'Modalità';

  @override
  String get techState => 'Stato';

  @override
  String get techRevision => 'Revisione';

  @override
  String get techConversation => 'Conversazione';

  @override
  String get techExecution => 'Esecuzione';

  @override
  String get techRequest => 'Richiesta';

  @override
  String get techRequestRevision => 'Revisione richiesta';

  @override
  String get techActionDigest => 'Impronta dell\'azione';

  @override
  String get techRiskBasis => 'Base del rischio';

  @override
  String get techNotPresent => 'non presente';

  @override
  String holdToVerb(String verb) {
    return 'Tieni premuto per $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'Tocca ancora per $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return 'Tocca due volte per $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return 'Conferma esplicita per $verb';
  }

  @override
  String get semanticActivateAgainToConfirm => 'Attiva ancora per confermare.';

  @override
  String get semanticTwoActivationsHint =>
      'Due attivazioni per confermare: la prima prepara, la seconda invia.';

  @override
  String semanticHoldHint(String verb) {
    return 'Tieni premuto per $verb. Con un lettore di schermo attiva due volte: la prima prepara la conferma, la seconda la invia.';
  }

  @override
  String get alwaysAllow => 'Consenti sempre in questa chat';

  @override
  String alwaysAllowFor(String agent) {
    return 'Approvi questa richiesta e, finché dura questa chat, $agent non ti chiederà più per:';
  }

  @override
  String get verbAlways => 'consentire sempre';

  @override
  String get verbApprove => 'approvare';

  @override
  String get verbReject => 'rifiutare';

  @override
  String get verbSendReply => 'inviare la risposta';

  @override
  String get sensitiveOperation => 'Operazione sensibile';

  @override
  String get startConfirmDetail =>
      'L\'agente lavora nella cartella del progetto con i permessi predefiniti. La sessione si apre sul telefono appena è creata.';

  @override
  String hintNotConnectedToHub(String computer) {
    return 'Nessuna connessione a $computer: riapro il collegamento, poi potrai avviare.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer non ha risposto alla richiesta dei progetti.';
  }

  @override
  String get hintLoadingProjects =>
      'Carico i progetti in cui puoi avviare una sessione…';

  @override
  String get hintEmptyProjectList =>
      'Totum non ha ancora un progetto in cui far lavorare un agente. Sul computer apri Totum → Progetti e aggiungi quelli che ti propone.';

  @override
  String get hintTruncatedProjectList =>
      'L\'elenco è stato accorciato dal computer: alcuni progetti non compaiono.';

  @override
  String hintNoProjectForAgent(String agent) {
    return 'Nessun progetto ha $agent pronto a partire.';
  }

  @override
  String get semanticDictateInstruction => 'Detta l\'istruzione';

  @override
  String get cannotStartNoAction =>
      'Questo telefono non può avviare sessioni. Sul computer: Totum → Connessioni → Modifica permessi.';

  @override
  String get cannotStartClassTooLow =>
      'Questo telefono non può avviare sessioni a rischio alto, e ogni avvio lo è. Sul computer: Totum → Connessioni → Modifica permessi.';

  @override
  String get grantPermissionsFromComputer =>
      'Sul computer: Totum → Connessioni → Modifica permessi.';

  @override
  String get welcomeSentence =>
      'Approva, rispondi e avvia gli agenti dei tuoi computer dal telefono.';

  @override
  String get welcomeStepInstall => 'Installa Totum sul computer';

  @override
  String get welcomeStepPair => 'Associa questo telefono';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get sectionComputer => 'Computer';

  @override
  String get sectionTheme => 'Tema';

  @override
  String get sectionNotifications => 'Notifiche';

  @override
  String get sectionVersion => 'Versione';

  @override
  String get versionNoAway =>
      'Manca il collegamento fuori casa: funziona solo sulla rete del computer.';

  @override
  String get sectionDevelopment => 'Sviluppo';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'Impronta $fingerprint';
  }

  @override
  String get techChannelState => 'Stato del canale';

  @override
  String get techNone => 'nessuno';

  @override
  String get techComputerFingerprint => 'Impronta del computer';

  @override
  String get techNotAvailable => 'non disponibile';

  @override
  String get techPhoneId => 'Identificativo del telefono';

  @override
  String get techUnknownValue => 'non noto';

  @override
  String get techPermissions => 'Permessi';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return 'destinazioni $destinations · classe massima $maxClass · tipi $kinds · azioni $actions';
  }

  @override
  String get techCustody => 'Custodia';

  @override
  String get techCustodyUnreadable => 'non leggibile';

  @override
  String get techCustodyPaired =>
      'computer associato, identità del telefono presente';

  @override
  String get techCustodyIdentityLost => 'identità del telefono perduta';

  @override
  String get techCustodyReading => 'in lettura';

  @override
  String get techChannel => 'Canale';

  @override
  String get techChannelValue =>
      'TLS 1.3 con certificato del computer verificato (pinning)';

  @override
  String get devOnlyInDebug =>
      'Solo nelle build di debug: mai nelle build release.';

  @override
  String get devModeNormal => 'Normale';

  @override
  String get devSimulateRequest => 'Simula nuova richiesta';

  @override
  String get devTestUnlock => 'Sblocco biometrico di prova';

  @override
  String get devUnlockTestReason => 'Prova dello sblocco biometrico';

  @override
  String get devUnlockSuccess => 'Sblocco riuscito';

  @override
  String get devUnlockCancelled => 'Sblocco annullato';

  @override
  String get devUnlockUnavailable => 'Biometria non disponibile';

  @override
  String get devUnlockFailed => 'Sblocco non riuscito';

  @override
  String get forgetComputerTitle => 'Dimenticare questo computer?';

  @override
  String forgetComputerDetail(Object computer) {
    return 'Il telefono smette di ricevere le sessioni di $computer e dimentica le proprie chiavi: alla prossima associazione si presenterà come telefono nuovo. Per toglierlo anche dal computer, revoca il telefono in Totum → Connessioni.';
  }

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get languageSystem => 'Sistema';

  @override
  String languageSystemInUse(String name) {
    return 'Lingua di sistema: $name';
  }

  @override
  String get languageSystemMissing =>
      'Totum non è ancora disponibile nella lingua di questo sistema: si usa l\'inglese.';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameIt => 'Italiano';

  @override
  String get languageNameEs => 'Español';

  @override
  String get languageNameFr => 'Français';

  @override
  String get languageNameDe => 'Deutsch';

  @override
  String get languageNamePtBr => 'Português (Brasil)';

  @override
  String get languageNameJa => '日本語';

  @override
  String get languageNameZhHans => '简体中文';

  @override
  String get languageNameKo => '한국어';

  @override
  String get notificationUnsupportedHere =>
      'Le notifiche non sono disponibili su questo telefono.';

  @override
  String get notificationPermissionUnknown => 'Permesso non verificato.';

  @override
  String get notificationNotAskedYet =>
      'Il permesso non è stato ancora chiesto.';

  @override
  String get notificationAskedAtFirstPairing =>
      'Il permesso si chiede quando associ il primo computer.';

  @override
  String get notificationDeniedForTotum =>
      'Notifiche spente per Totum nelle impostazioni del telefono.';

  @override
  String get notificationAskedWhenPairing =>
      'Il permesso si chiede quando associ un computer.';

  @override
  String get notificationAndroidNote =>
      'Con un computer associato resta una notifica fissa, «Totum è collegato al computer»: serve a tenere aperto il collegamento mentre l\'app è in background.';

  @override
  String get notificationIosNote =>
      'Su iPhone l\'avviso arriva soltanto se l\'app è ancora attiva in background: dopo un po\' iOS la sospende e da lì Totum non può più avvisare, finché non la riapri.';

  @override
  String get notificationIosClosedNote =>
      'Con l\'app chiusa l\'avviso passa dal servizio di Totum e da Apple, e dice soltanto che ci sono novità: né di quale agente né su che cosa. Se spegni gli avvisi, il servizio non si usa.';

  @override
  String get notificationSettingsFailed =>
      'Le impostazioni del telefono non si aprono.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni aspettano te',
      one: '$count sessione aspetta te',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'Richieste';

  @override
  String get channelRequestsDescription =>
      'Le sessioni che aspettano una tua decisione.';

  @override
  String get channelConnectionName => 'Connessione';

  @override
  String get channelConnectionDescription =>
      'La notifica fissa che tiene aperto il collegamento al computer in background.';

  @override
  String get connectionNotificationBody => 'Totum è collegato al computer';

  @override
  String get pairingIntro =>
      'Apri Totum sul computer e avvia l\'associazione: ti mostrerà un codice da inquadrare o da scrivere.';

  @override
  String get pairingScanQr => 'Scansiona il codice QR';

  @override
  String get pairingEnterShortCode => 'Inserisci il codice breve';

  @override
  String get pairingScanPrompt =>
      'Inquadra il codice QR mostrato dal computer.';

  @override
  String get pairingManualIntro =>
      'Il computer mostra un indirizzo e un codice di sei cifre.';

  @override
  String get pairingAddressLabel => 'Indirizzo del computer';

  @override
  String get pairingCodeLabel => 'Codice breve';

  @override
  String get pairingStart => 'Avvia l\'associazione';

  @override
  String get pairingVerificationCode => 'Codice di verifica';

  @override
  String get pairingCompareCode =>
      'Confronta questo codice con quello mostrato dal computer.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return 'Tentativi usati: $used di $total.';
  }

  @override
  String get pairingAwaitingComputer => 'In attesa del computer…';

  @override
  String get pairingSendingRequest => 'Invio della richiesta al computer…';

  @override
  String get pairingVerifyingComputer => 'Verifica del computer…';

  @override
  String get pairingConfirmOnComputer =>
      'Conferma sul computer: attendi l\'esito.';

  @override
  String get pairingInterrupted => 'Associazione interrotta.';

  @override
  String get pairingConfirmedNotSaved =>
      'Il computer ha confermato, ma l\'associazione non è stata salvata: riprova.';

  @override
  String get pairingWaitingForComputer =>
      'Associato, in attesa di conferma dal computer…';

  @override
  String pairingConnectedTo(String computer) {
    return 'Collegato a $computer.';
  }

  @override
  String get pairingFirstContactFailedTitle =>
      'Il computer non ha ancora risposto.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'L\'associazione è salvata. Controlla che $computer sia acceso e sulla stessa rete, poi riprova.';
  }

  @override
  String get removePreviousPairingTitle =>
      'Rimuovere l\'associazione precedente?';

  @override
  String get pairingIdentityLostDetail =>
      'Per associare di nuovo il computer occorre rimuovere l\'associazione precedente: le sue chiavi non servono più.';

  @override
  String get pairingInvalidCode =>
      'Il codice non è valido: controllalo sul computer.';

  @override
  String get pairingInvalidQr =>
      'Il codice QR non è valido o appartiene a un altro computer.';

  @override
  String get pairingInvalidAddress => 'L\'indirizzo del computer non è valido.';

  @override
  String get pairingAskNewCode =>
      'Il codice non è valido: chiedine uno nuovo al computer.';

  @override
  String get pairingExpired =>
      'Il codice è scaduto: chiedine uno nuovo al computer e riprova.';

  @override
  String get pairingCancelled =>
      'Il computer ha annullato l\'associazione. Non è stato associato nessun computer: puoi riprovare.';

  @override
  String get pairingAttemptsExhausted =>
      'Tentativi esauriti: chiedi un nuovo codice al computer.';

  @override
  String get pairingInvalidMessage =>
      'Il computer ha inviato un messaggio non valido: riprova l\'associazione.';

  @override
  String get pairingUnexpectedMessage =>
      'Il computer ha inviato un messaggio inatteso: riprova l\'associazione.';

  @override
  String get pairingUnsupportedSchema =>
      'Versione non compatibile: aggiorna l\'app o Totum sul computer.';

  @override
  String get pairingConfirmationFailed =>
      'La conferma del computer non è valida: riprova l\'associazione.';

  @override
  String get pairingChannelRejected =>
      'Il collegamento sicuro ha rifiutato un messaggio: riprova l\'associazione.';

  @override
  String get pairingInvalidData =>
      'I dati ricevuti dal computer non sono validi: riprova l\'associazione.';

  @override
  String get pairingVerificationMismatch =>
      'Il codice di verifica non coincide: confrontalo con quello mostrato dal computer.';

  @override
  String get pairingOutcomeMismatch =>
      'L\'esito dell\'associazione non è verificabile: riprova.';

  @override
  String get pairingInvalidState =>
      'L\'associazione è in uno stato inatteso: riprova.';

  @override
  String get pairingChannelUnavailable =>
      'Il computer non ha detto al telefono come collegarsi. Aggiorna e riapri Totum sul computer, poi mostra un codice nuovo.';

  @override
  String get pairingConnectionLost =>
      'Il collegamento con il computer è caduto: riprova l\'associazione.';

  @override
  String get pairingMessageTooLarge =>
      'Il computer ha inviato un messaggio troppo grande: riprova l\'associazione.';

  @override
  String get pairingUnreachable =>
      'Il computer non è raggiungibile. Controlla che telefono e computer siano sulla stessa rete, per esempio lo stesso Wi-Fi, e riprova.';

  @override
  String get pairingIdentityNewerApp =>
      'I dati salvati usano una versione più recente di questa app: aggiornala.';

  @override
  String get pairingIdentityUnreadable =>
      'I dati salvati su questo telefono non sono leggibili.';

  @override
  String get pairingFailed => 'L\'associazione non è riuscita: riprova.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'Questo telefono risulta già associato a $computer. Revocalo in Totum → Connessioni e riprova.';
  }

  @override
  String get messageStartNeedsConfirmationTitle =>
      'Questo avvio richiede una conferma esplicita.';

  @override
  String get messageActionNeedsConfirmationTitle =>
      'Questa azione richiede una conferma esplicita.';

  @override
  String get messageHoldConfirmAction =>
      'Tieni premuto il tasto di conferma fino in fondo.';

  @override
  String get messageRequestChangedTitle =>
      'La richiesta è cambiata nel frattempo.';

  @override
  String get messageRequestChangedAction =>
      'Rileggi la versione aggiornata e decidi di nuovo.';

  @override
  String get messageRequestUpdatedTitle => 'La richiesta è stata aggiornata.';

  @override
  String get messageRequestUpdatedAction =>
      'Attendi l\'aggiornamento e decidi di nuovo.';

  @override
  String get messageAlreadyResolvedTitle => 'Richiesta già chiusa.';

  @override
  String get messageAlreadyResolvedAction =>
      'È stata decisa altrove, per esempio dal computer. Non c\'è nulla da fare.';

  @override
  String get messageRequestExpiredTitle => 'Richiesta scaduta.';

  @override
  String get messageRequestExpiredAction =>
      'Non si può più decidere da qui: controlla sul computer se serve ancora.';

  @override
  String get messageStartUnsupportedTitle =>
      'L\'agente non può avviare sessioni da remoto.';

  @override
  String get messageActionUnsupportedTitle =>
      'Questa azione non è disponibile per questa sessione.';

  @override
  String get messageStartFromComputerAction =>
      'Avvia la sessione dal computer.';

  @override
  String get messageContinueFromComputerAction => 'Procedi dal computer.';

  @override
  String get messageNoAgentReadyTitle => 'Nessun agente è pronto a partire.';

  @override
  String get messageNoAgentReadyAction =>
      'Riprova più tardi o controlla l\'agente sul computer.';

  @override
  String get messageTargetUnavailableTitle =>
      'Sessione o richiesta non raggiungibili in questo momento.';

  @override
  String get messageTargetUnavailableAction =>
      'Riprova tra poco; se non torna, controlla sul computer.';

  @override
  String get messageProjectNotListedTitle =>
      'Il progetto non è più nell\'elenco del computer.';

  @override
  String get messageProjectNotListedAction =>
      'Riapri «Nuova attività» per aggiornare l\'elenco, oppure controlla sul computer.';

  @override
  String get messageProductAmbiguousTitle =>
      'Non si può scegliere quale agente avviare da qui.';

  @override
  String get messageOperationRejectedTitle =>
      'L\'agente non ha accettato la cartella o l\'istruzione.';

  @override
  String get messageCheckProjectAction =>
      'Controlla il progetto sul computer e riprova.';

  @override
  String get messageStartRejectedTitle => 'L\'avvio non è stato accettato.';

  @override
  String get messageStartRejectedAction =>
      'Controlla agente e progetto sul computer e riprova.';

  @override
  String get messageCommandInvalidTitle =>
      'Il comando non è valido per questa richiesta.';

  @override
  String get messageCommandInvalidAction => 'Rileggi la richiesta e riprova.';

  @override
  String get messageAnotherStartTitle => 'Un altro avvio è ancora in corso.';

  @override
  String get messageAnotherStartAction => 'Attendi il suo esito e riprova.';

  @override
  String get messageTooManyCommandsTitle => 'Troppi comandi ravvicinati.';

  @override
  String get messageWaitAndRetryAction => 'Attendi qualche istante e riprova.';

  @override
  String get messageAgentStartFailedTitle =>
      'L\'agente non è riuscito ad avviare la sessione.';

  @override
  String get messageAgentRejectedTitle =>
      'L\'agente non ha accettato il comando.';

  @override
  String get messageCheckAgentAction =>
      'Controlla l\'agente sul computer e riprova.';

  @override
  String get messageProtocolTitle => 'Versione del protocollo non compatibile.';

  @override
  String get messageUpdateAction => 'Aggiorna l\'app o Totum sul computer.';

  @override
  String get messageCannotStartTitle =>
      'Questo telefono non può avviare sessioni.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      'Questo telefono non può decidere azioni a rischio così alto.';

  @override
  String get messageAllowStartAction =>
      'Sul computer: Totum → Connessioni → Modifica permessi, oppure avvia da lì.';

  @override
  String get messageRaiseClassAction =>
      'Sul computer: Totum → Connessioni → Modifica permessi, oppure decidi da lì.';

  @override
  String get messageNoSessionPermissionTitle =>
      'Questo telefono non ha il permesso per questa sessione.';

  @override
  String get messageNoProjectPermissionTitle =>
      'Questo telefono non ha il permesso per questo progetto.';

  @override
  String get messageNoKindPermissionTitle =>
      'Questo telefono non può gestire questo tipo di richiesta.';

  @override
  String get messageDecisionsSuspendedTitle =>
      'Le decisioni da remoto sono sospese per questo agente.';

  @override
  String get messageDecideFromComputerAction => 'Decidi dal computer.';

  @override
  String get messageNoPermissionTitle =>
      'Questo telefono non ha il permesso per farlo.';

  @override
  String get messageDecisionAppliedTitle => 'Decisione applicata.';

  @override
  String get messageCommandCancelledTitle => 'Comando annullato.';

  @override
  String get messageNoEffectDecideAgainAction =>
      'Non ha avuto effetto: se serve, decidi di nuovo.';

  @override
  String get messageOutcomeUnknownTitle => 'Esito non confermato.';

  @override
  String get messageCommandExpiredTitle => 'Comando scaduto.';

  @override
  String get messageAgentCouldNotApplyTitle =>
      'L\'agente non è riuscito ad applicare la decisione.';

  @override
  String get messageComputerRejectedTitle =>
      'Il computer ha rifiutato il comando.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'Riprova; se resta rifiutato, controlla i permessi sul computer.';

  @override
  String get messageStartSentTitle => 'Avvio inviato…';

  @override
  String get messageCommandSentTitle => 'Comando inviato…';

  @override
  String get messageStartRegisteredTitle => 'Avvio registrato dal computer…';

  @override
  String get messageCommandRegisteredTitle =>
      'Comando registrato dal computer…';

  @override
  String get messageAgentCreatingSessionTitle =>
      'L\'agente sta creando la sessione…';

  @override
  String get messageDecisionDeliveredTitle => 'Consegnata all\'agente.';

  @override
  String get messageCommandDeliveredTitle => 'Comando consegnato all\'agente…';

  @override
  String get messageSessionStartedTitle => 'Sessione avviata.';

  @override
  String get messageStartCancelledTitle => 'Avvio annullato.';

  @override
  String get messageStartExpiredTitle => 'Avvio scaduto.';

  @override
  String get messageAgentFailedTitle => 'Operazione fallita dall\'agente.';

  @override
  String get messageStartRejectedByComputerTitle =>
      'Avvio rifiutato dal computer.';

  @override
  String get messageCommandRejectedByComputerTitle =>
      'Comando rifiutato dal computer.';

  @override
  String get outcomeAgentNoAckCap => 'L\'agente non ha confermato l\'esito';

  @override
  String get outcomeConnectionLostCap =>
      'La connessione con l\'agente si è interrotta';

  @override
  String get outcomeNoSignCap =>
      'L\'agente non ha dato segno entro la scadenza';

  @override
  String get outcomeUnverifiableCap => 'L\'esito non è verificabile';

  @override
  String get outcomeAgentNoAck => 'l\'agente non ha confermato l\'esito';

  @override
  String get outcomeConnectionLost =>
      'la connessione con l\'agente si è interrotta';

  @override
  String get outcomeNoSign => 'l\'agente non ha dato segno entro la scadenza';

  @override
  String get outcomeUnverifiable => 'l\'esito non è verificabile';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause, ma una sessione risulta creata: controllala sul computer prima di riprovare, potrebbe già stare lavorando.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return 'Non assumere né successo né fallimento: $reason, controlla sul computer prima di riprovare.';
  }

  @override
  String get messageSessionWillAppearAction =>
      'Compare nell\'elenco tra un attimo: se non la vedi, riapri l\'app.';

  @override
  String get messageStartFailedWithSessionTitle =>
      'Avvio fallito: la sessione esiste ma non è partita.';

  @override
  String get messageCheckSessionAction =>
      'Verificala sul computer prima di riprovare.';

  @override
  String get messageStartFailedNoSessionTitle =>
      'Avvio fallito: nessuna sessione è stata creata.';

  @override
  String get messageStartOutcomeUnknownTitle =>
      'Esito dell\'avvio non confermato.';

  @override
  String get messageComputerRestartedAction =>
      'Totum sul computer si è riavviato prima di consegnarlo. Nessuna sessione è stata creata: riprova.';

  @override
  String get messageNotTakenInChargeAction =>
      'Il computer non lo ha preso in carico in tempo. Nessuna sessione è stata creata: riprova.';

  @override
  String get messageComputerRejectedStartTitle =>
      'Il computer ha rifiutato l\'avvio.';

  @override
  String get messageNoConnectionTitle => 'Nessuna connessione al computer.';

  @override
  String get messageCommandNotSentAction =>
      'Il comando non è partito: riprova quando la connessione è tornata.';

  @override
  String get messageSendFailedTitle => 'Invio non riuscito.';

  @override
  String get messageSendFailedAction =>
      'L\'esito non è noto: alla riconnessione l\'app chiede al computer prima di reinviare.';

  @override
  String get messageStartNotSentAction =>
      'L\'avvio non è partito: riprova quando la connessione è tornata.';

  @override
  String get messageExpiredInQueueTitle => 'Comando scaduto prima di partire.';

  @override
  String get messageNeverSentAction =>
      'Non è mai stato inviato: se serve, decidi di nuovo.';

  @override
  String get messageDiscardedTitle => 'L\'app ha scartato il comando.';

  @override
  String get messageDiscardedAction =>
      'Qualcosa nel comando non è valido. Riprova; se succede di nuovo, aggiorna l\'app.';

  @override
  String get messageUnlockUnavailableTitle =>
      'Sblocco biometrico non disponibile.';

  @override
  String get messageUnlockDecideAction =>
      'Configura impronta o volto sul telefono, oppure decidi dal computer. La decisione non è partita.';

  @override
  String get messageUnlockStartAction =>
      'Configura impronta o volto sul telefono, oppure avvia la sessione dal computer. L\'avvio non è partito.';

  @override
  String get messageRequestClosedTitle => 'Questa richiesta non è più aperta.';

  @override
  String get messageNothingToDecideAction =>
      'Non c\'è nulla da decidere: controlla sul computer se serve.';

  @override
  String get messageAgentNotWaitingTitle =>
      'L\'agente non aspetta più una risposta.';

  @override
  String get messageNothingToSendAction => 'Non c\'è nulla da inviare.';

  @override
  String get messageReplyFromComputerAction => 'Rispondi dal computer.';

  @override
  String get messageStartInProgressTitle => 'Un avvio è già in corso.';

  @override
  String get messageWaitOutcomeAction =>
      'Attendi il suo esito prima di avviarne un altro.';

  @override
  String get messageStartExpiredNoReceiptTitle =>
      'Avvio scaduto senza ricevuta.';

  @override
  String get messageStoppedFollowingAction =>
      'Il client ha smesso di seguirlo. Nessun rinvio, nessuna sessione confermata: controlla sul computer.';

  @override
  String get messageStartNotRegisteredTitle =>
      'Avvio scaduto e non registrato dal computer.';

  @override
  String get messageNoSessionRetryAction =>
      'Nessuna sessione è stata creata: riprova.';

  @override
  String get messageStartLateTitle => 'Avvio non confermato.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondi',
      one: '1 secondo',
    );
    return 'Nessun esito entro $_temp0: l\'avvio non è confermato. Consulta di nuovo o controlla sul computer.';
  }

  @override
  String get sessionStartedToast => 'Sessione avviata: tocca qui per aprirla.';

  @override
  String get biometricConfirmReason => 'Conferma che sei tu';

  @override
  String get dictationOnDeviceNotice =>
      'La dettatura avviene su questo telefono: l\'audio non esce dal dispositivo.';

  @override
  String get dictationServiceNotice =>
      'La dettatura usa il servizio vocale del telefono, che può inviare l\'audio ad Apple o Google.';

  @override
  String get dictationAskServiceTitle =>
      'Questo telefono non sa dettare da solo';

  @override
  String get dictationAskServiceAction =>
      'Puoi usare il suo servizio vocale: l\'audio può arrivare ad Apple o Google.';

  @override
  String get dictationUseService => 'Usa il servizio vocale';

  @override
  String get dictationServiceSettingNote =>
      'Serve solo dove il telefono non sa dettare da solo. L\'audio può arrivare ad Apple o Google.';

  @override
  String get dictationNoMicrophoneTitle => 'Totum non può usare il microfono.';

  @override
  String get dictationNoMicrophoneAction =>
      'Per dettare, concedi a Totum il microfono nelle impostazioni del telefono (su iPhone anche il riconoscimento vocale), poi riprova.';

  @override
  String get dictationNoServiceTitle =>
      'Il riconoscimento vocale del telefono non è disponibile.';

  @override
  String get dictationNoServiceAction =>
      'Da questo telefono non si può dettare adesso: scrivi ciò che vuoi dire con la tastiera.';

  @override
  String get dictationNoSpeechTitle => 'Non ti ho sentito.';

  @override
  String get dictationNoSpeechAction =>
      'Avvicinati al microfono e detta di nuovo.';

  @override
  String get dictationNetworkTitle => 'Il servizio vocale non ha risposto.';

  @override
  String get dictationNetworkAction =>
      'Controlla la connessione e detta di nuovo.';

  @override
  String get dictationAudioTitle => 'Il microfono non è disponibile.';

  @override
  String get dictationAudioAction =>
      'Forse lo sta usando un\'altra app: chiudila e detta di nuovo.';

  @override
  String get dictationBusyTitle => 'Il servizio vocale è occupato.';

  @override
  String get dictationBusyAction => 'Aspetta un istante e detta di nuovo.';

  @override
  String get dictationLanguageTitle =>
      'La lingua non è disponibile per la dettatura.';

  @override
  String get dictationLanguageAction =>
      'Aggiungi la lingua nelle impostazioni del telefono, oppure scrivi con la tastiera.';

  @override
  String get dictationDisabledTitle => 'Il riconoscimento vocale è spento.';

  @override
  String get dictationDisabledAction =>
      'Attivalo nelle impostazioni del telefono, oppure scrivi con la tastiera.';

  @override
  String get dictationListenFailedTitle => 'L\'ascolto non è partito.';

  @override
  String get dictationListenFailedAction =>
      'Detta di nuovo; se non parte, chiudi e riapri l\'app.';

  @override
  String get dictationInterruptedTitle => 'La dettatura si è interrotta.';

  @override
  String get dictationInterruptedAction =>
      'Detta di nuovo; se succede ancora, scrivi con la tastiera.';

  @override
  String get voicePreparingMicrophone => 'Preparo il microfono…';

  @override
  String get voiceListeningPrompt => 'Ti ascolto: parla pure.';

  @override
  String get voiceListeningOrAsk =>
      'Ti ascolto: dimmi cosa ti serve, o chiedi «cosa fa Codex?»';

  @override
  String get voiceSettingsFailed =>
      'Non riesco ad aprire le impostazioni: aprile dal telefono.';

  @override
  String get permissionCamera =>
      'La fotocamera serve a leggere il codice QR del pairing.';

  @override
  String get permissionFaceId =>
      'Face ID serve a sbloccare Totum sul dispositivo.';

  @override
  String get permissionLocalNetwork =>
      'Totum usa la rete locale per collegarsi al computer che esegue il daemon.';

  @override
  String get permissionMicrophone =>
      'Il microfono serve a dettare a Totum le risposte per gli agenti e le istruzioni delle nuove attività.';

  @override
  String get permissionSpeechRecognition =>
      'Il riconoscimento vocale del telefono trasforma in testo ciò che detti per gli agenti. Quando il telefono lo consente, la voce non lascia il dispositivo.';

  @override
  String get requestChanged =>
      'La richiesta è cambiata: rileggila prima di decidere.';

  @override
  String get actionCopy => 'Copia';

  @override
  String get copied => 'Copiato';

  @override
  String get timelineTitle => 'Cronologia';

  @override
  String failureUnknown(String agent) {
    return '$agent non ha detto il motivo: guardalo sul computer.';
  }

  @override
  String get fullMessageLoading => 'Carico la risposta intera…';

  @override
  String get fullMessageMissing =>
      'Qui manca la parte centrale: la risposta intera è sul computer.';

  @override
  String get conversationLoading => 'Carico i messaggi di prima…';

  @override
  String get conversationMissing =>
      'Adesso non riesco a leggere i messaggi di prima.';

  @override
  String get conversationPartial =>
      'L\'agente ha riassunto ciò che viene prima: quei messaggi non si leggono più da qui.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent chiede un\'autorizzazione';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent aspetta una risposta';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent ha finito';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent si è fermato per un errore';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Novità da $count sessioni',
      one: 'Novità da $count sessione',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return 'Selezionata. $row';
  }

  @override
  String get actionInterrupt => 'Ferma';

  @override
  String get verbInterrupt => 'interrompere';

  @override
  String get verbSendInstruction => 'inviare l\'istruzione';

  @override
  String interruptTitle(String agent) {
    return 'Interrompere $agent?';
  }

  @override
  String get interruptDetail =>
      'Il lavoro in corso si ferma dov\'è arrivato. Quello già fatto resta.';

  @override
  String get answerAllFirst => 'Rispondi prima a tutte le domande.';

  @override
  String get answerOther => 'Scrivi un\'altra risposta…';

  @override
  String get decideFirst => 'Prima approva o rifiuta la richiesta aperta.';

  @override
  String get abilityInstruct => 'Puoi dargli un\'istruzione.';

  @override
  String get abilityInterrupt => 'Puoi interromperlo.';

  @override
  String suggestToAgent(String agent) {
    return 'Suggerisci a $agent';
  }

  @override
  String suggestWhenFinished(String agent) {
    return 'Disponibile quando $agent finisce la prossima risposta.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return 'Il suggerimento è partito: aspetto che $agent lo riprenda.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent lo legge come un tuo suggerimento, non come un permesso. Può fare subito ciò che gli è già consentito sul computer.';
  }

  @override
  String autonomyEdits(String agent) {
    return 'All\'ultimo segnale $agent modificava i file senza chiederti.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return 'All\'ultimo segnale $agent era in modalità automatica: può agire senza chiederti.';
  }

  @override
  String autonomyEverything(String agent) {
    return 'All\'ultimo segnale $agent non chiedeva alcun permesso: può fare tutto senza chiederti.';
  }

  @override
  String get suggestionSentTitle => 'Suggerimento inviato';

  @override
  String suggestionResumedTitle(String agent) {
    return 'Ripreso da $agent';
  }

  @override
  String get suggestionNotDeliveredTitle => 'Suggerimento non consegnato';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent non lo ha ricevuto e nulla resta in coda. Il testo puoi scriverlo di nuovo.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return 'Inviato, ma non so se $agent l\'ha ripreso';
  }

  @override
  String get suggestionUnsureAction =>
      'Guarda la sessione prima di mandarlo di nuovo.';

  @override
  String get verbSendSuggestion => 'inviare il suggerimento';

  @override
  String get abilitySuggest =>
      'Puoi mandargli un suggerimento quando ha finito di rispondere.';

  @override
  String get reasonSessionGone =>
      'Totum non vede più questa sessione. Riaprila sul computer per continuare.';

  @override
  String get nothingToInterrupt =>
      'Ha già finito: non c\'è più nulla da interrompere.';

  @override
  String get sessionMissing =>
      'Totum non vede più questa sessione. Se sul computer è ancora aperta, la ritrovi nell\'elenco.';

  @override
  String get backToList => 'Torna all\'elenco';

  @override
  String get pairingWrongCode =>
      'Il codice non corrisponde. Mostrane uno nuovo sul computer e scrivi quello.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent sta ancora lavorando: il messaggio non è partito.';
  }

  @override
  String get messageAgentBusyAction =>
      'Rimandalo quando ha finito, oppure interrompilo.';

  @override
  String agentWaits(String agent) {
    return '$agent ti aspetta';
  }

  @override
  String get actionHandOff => 'Affida';

  @override
  String get readWhole => 'Leggi tutto';

  @override
  String get onlyRefuse =>
      'Non riesco a mostrarti tutto questo comando con certezza: è troppo lungo o contiene caratteri che non si vedono. Da qui puoi solo rifiutarlo; per approvarlo usa il computer.';

  @override
  String get secretsCovered => 'Al posto dei segreti leggi •••.';

  @override
  String get wantsPermission => 'Vuole il permesso per questo';

  @override
  String get actionShowAll => 'Mostra tutto';

  @override
  String writeWhenFinished(String agent) {
    return '$agent sta lavorando: potrai scrivergli quando ha finito.';
  }

  @override
  String get handOffTitle => 'Cosa ti serve?';

  @override
  String get handOffHint =>
      'Dillo a parole tue. Per esempio: un\'app per prenotare i tavoli del mio ristorante';

  @override
  String get handOffWho => 'A chi lo affido?';

  @override
  String get handOffWhere => 'Dove lavora?';

  @override
  String handOffTo(String agent) {
    return 'Affida a $agent';
  }

  @override
  String othersCount(int count) {
    return 'Altri $count';
  }

  @override
  String allCount(int count) {
    return 'Tutti ($count)';
  }

  @override
  String get searchHint => 'Cerca';

  @override
  String get searchNothing => 'Nessun risultato.';

  @override
  String get searchWorks => 'Cerca un lavoro';

  @override
  String get searchRecent => 'Recenti';

  @override
  String searchNoWorks(String words) {
    return 'Nessun lavoro con «$words»';
  }

  @override
  String get passOn => 'Passa a un altro agente';

  @override
  String passOnIntro(String agent) {
    return 'Parti da questa risposta di $agent:';
  }

  @override
  String get interruptedWork =>
      'Si è fermato a metà: il programma si è chiuso mentre lavorava.';

  @override
  String get interruptedResume =>
      'Si è fermato a metà: il programma si è chiuso mentre lavorava. Scrivi per riprendere da qui.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent non può prendere il messaggio adesso: non è partito.';
  }

  @override
  String get messageNotTakenAction =>
      'Se la chat è aperta sul computer, chiudila lì e riprova.';

  @override
  String queuedWaiting(String agent) {
    return 'In attesa: parte da solo appena $agent ha finito.';
  }

  @override
  String get mayNeedYou => 'Forse aspetta una tua risposta sul computer';

  @override
  String get queuedWithdraw => 'Annulla il messaggio';

  @override
  String get queuedLost =>
      'Il tuo messaggio non è partito: il lavoro si è fermato prima.';

  @override
  String queuedTooLate(String agent) {
    return 'Troppo tardi: $agent lo ha già preso.';
  }

  @override
  String get queuedWithdrawn => 'Messaggio annullato.';

  @override
  String get filterAgent => 'Agente';

  @override
  String get filterStage => 'A che punto è';

  @override
  String get filterProject => 'Progetto';

  @override
  String get filterOrder => 'Ordine';

  @override
  String get orderRecent => 'Più recenti';

  @override
  String get orderWaiting => 'Chi ti aspetta';

  @override
  String get phaseWaiting => 'Ti aspettano';

  @override
  String get phaseWorking => 'Al lavoro';

  @override
  String get phaseDone => 'Finiti';

  @override
  String get phaseStopped => 'Fermi';

  @override
  String get filterClear => 'Azzera';

  @override
  String get filterNothing => 'Nessun lavoro con questi filtri.';

  @override
  String get filterApprovals => 'Da approvare';

  @override
  String get filterQuestions => 'Domande';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lavori',
      one: '$count lavoro',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $count lavori',
      one: 'Mostra $count lavoro',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altri lavori ti aspettano',
      one: '$count altro lavoro ti aspetta',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'Agenti';

  @override
  String get sectionSecurity => 'Sicurezza';

  @override
  String get sectionVoice => 'Voce';

  @override
  String get sectionLook => 'Aspetto';

  @override
  String get sectionInfo => 'Informazioni';

  @override
  String get forgetComputerHint => 'Cancella collegamento e chiavi';

  @override
  String get tellAuthorization => 'Chiede un permesso';

  @override
  String get tellAnswer => 'Ti fa una domanda';

  @override
  String get tellFinished => 'Ha finito';

  @override
  String get tellFailed => 'Si ferma per un errore';

  @override
  String get quietNights => 'Silenzio dalle 22 alle 8';

  @override
  String get quietNightsHint => 'Arrivano solo i permessi';

  @override
  String get confirmPermissions => 'Approvare un permesso';

  @override
  String get confirmIfRisky => 'Impronta se rischioso';

  @override
  String get confirmAlways => 'Sempre impronta';

  @override
  String get confirmSends => 'Rispondere e affidare';

  @override
  String get sendsStart => 'Un tocco, impronta per Affida';

  @override
  String get sendsNone => 'Un tocco per tutto';

  @override
  String get sendsAll => 'Impronta per tutto';

  @override
  String get lockApp => 'Blocca l\'app';

  @override
  String get lockAppHint => 'Impronta o volto a ogni apertura';

  @override
  String get proofUnavailable =>
      'Per questa scelta configura prima impronta o volto sul telefono.';

  @override
  String get dictationLanguage => 'Lingua della dettatura';

  @override
  String get likeTheApp => 'Come l\'app';

  @override
  String get appLanguageLabel => 'Lingua dell\'app';

  @override
  String get accentLabel => 'Colore dei pulsanti';

  @override
  String get accentLime => 'Verde Totum';

  @override
  String get accentBlue => 'Blu';

  @override
  String get accentViolet => 'Viola';

  @override
  String get accentMint => 'Menta';

  @override
  String get accentCoral => 'Corallo';

  @override
  String get accentPink => 'Rosa';

  @override
  String get accentNeutral => 'Neutro';

  @override
  String get agentShowWorks => 'Vedi i suoi lavori';

  @override
  String get agentSymbol => 'Simbolo';

  @override
  String get agentColor => 'Colore';

  @override
  String get agentOwnLogo => 'Il suo logo';

  @override
  String get agentLookNote =>
      'Valgono ovunque compare l\'agente, anche sullo schermo esterno.';

  @override
  String get signTerminal => 'Terminale';

  @override
  String get signCode => 'Codice';

  @override
  String get signBinary => 'Zero e uno';

  @override
  String get signCursor => 'Cursore';

  @override
  String get signBranch => 'Ramo';

  @override
  String get signCircuits => 'Circuiti';

  @override
  String get signBraces => 'Parentesi graffe';

  @override
  String get signLaptop => 'Portatile';

  @override
  String get signRobot => 'Robot';

  @override
  String get signChip => 'Chip';

  @override
  String get signAt => 'Chiocciola';

  @override
  String get signNetwork => 'Rete';

  @override
  String get signDialog => 'Dialogo';

  @override
  String get signFile => 'File';

  @override
  String get signFolder => 'Cartella';

  @override
  String get signWindow => 'Finestra';

  @override
  String get signColumns => 'Due riquadri';

  @override
  String get signPullRequest => 'Proposta';

  @override
  String get signMerge => 'Unione';

  @override
  String get signSearch => 'Ricerca';

  @override
  String get signBrackets => 'Parentesi quadre';

  @override
  String get signRegex => 'Asterisco e punto';

  @override
  String get signHash => 'Cancelletto';

  @override
  String get signBug => 'Bug';

  @override
  String get signPackage => 'Pacchetto';

  @override
  String get signWorkflow => 'Processo';

  @override
  String get signBlocks => 'Moduli';

  @override
  String get signKeyboard => 'Tastiera';

  @override
  String get signMouse => 'Mouse';

  @override
  String get signDatabase => 'Database';

  @override
  String get signServer => 'Server';

  @override
  String get signCloud => 'Cloud';

  @override
  String get signWifi => 'Wi-Fi';

  @override
  String get signPlug => 'Spina';

  @override
  String get signKey => 'Chiave';

  @override
  String get signMonitor => 'Schermo';

  @override
  String get signPhone => 'Telefono';

  @override
  String get signDisk => 'Disco';

  @override
  String get signRouter => 'Router';

  @override
  String get signGamepad => 'Gamepad';

  @override
  String get signBolt => 'Fulmine';

  @override
  String get signCompare => 'Coppia';

  @override
  String get agentLookReset => 'Torna all\'inizio';

  @override
  String get tintOrange => 'Arancione';

  @override
  String get tintBrown => 'Marrone';

  @override
  String get tintOlive => 'Oliva';

  @override
  String get tintGreen => 'Verde';

  @override
  String get tintTeal => 'Verde acqua';

  @override
  String get tintSky => 'Celeste';

  @override
  String get tintIndigo => 'Indaco';

  @override
  String get agentPicture => 'Una tua immagine';

  @override
  String get agentPictureNote =>
      'Usala al posto del simbolo. Resta su questo telefono.';

  @override
  String get agentPicturePick => 'Scegli';

  @override
  String get agentPictureChange => 'Cambia';

  @override
  String get agentPictureFailed =>
      'Non sono riuscito a usare questa immagine. Provane un\'altra.';

  @override
  String get textSizeLabel => 'Grandezza del testo';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeLargest => 'Massima';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyNote =>
      'Le conversazioni restano sul computer. Qui restano solo i messaggi in attesa di partire, cifrati, per 12 ore al massimo. Le notifiche dicono solo quale agente.';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get privacyRead => 'Leggi';

  @override
  String get licenseTitle => 'Licenza';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. Software libero secondo la GNU Affero General Public License, versione 3, senza alcuna garanzia. Codice: $source';
  }

  @override
  String get lockedTitle => 'Totum è bloccato';

  @override
  String get actionUnlock => 'Sblocca';

  @override
  String get lockedHelp =>
      'Serve l\'impronta o il volto configurato sul telefono.';

  @override
  String get actionLater => 'Più tardi';

  @override
  String get laterHint => 'Tieni premuto per un promemoria';

  @override
  String get actionLeave => 'Non rispondere';

  @override
  String get actionAwait => 'Rimetti fra chi aspetta';

  @override
  String get statusUnanswered => 'Senza risposta';

  @override
  String get leftUnanswered => 'Non ti aspetta più';

  @override
  String get leaveHint =>
      'All\'agente non arriva niente. Torna solo se scrive qualcosa di nuovo.';

  @override
  String get leftHint =>
      'Torna solo se scrive qualcosa di nuovo. Puoi ancora rispondere.';

  @override
  String get actionUndo => 'Annulla';

  @override
  String get actionBackToList => 'Rimetti in lista';

  @override
  String get statusSetAside => 'Messo da parte';

  @override
  String statusReminder(String time) {
    return 'Promemoria alle $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'Promemoria domani alle $time';
  }

  @override
  String get backWaiting => 'Rimesso tra quelli che ti aspettano';

  @override
  String get actionRemindMe => 'Ricordamelo';

  @override
  String reminderSet(String time) {
    return 'Te lo ricordo alle $time';
  }

  @override
  String reminderSetTomorrow(String time) {
    return 'Te lo ricordo domani alle $time';
  }

  @override
  String get remindTitle => 'Quando te lo ricordo?';

  @override
  String get remindQuarter => 'Tra 15 minuti';

  @override
  String get remindHour => 'Tra un\'ora';

  @override
  String get remindTonight => 'Stasera';

  @override
  String get remindThreeHours => 'Tra 3 ore';

  @override
  String get remindMorning => 'Stamattina';

  @override
  String get remindTomorrow => 'Domani mattina';

  @override
  String remindAt(String time) {
    return 'alle $time';
  }

  @override
  String get remindNoNotices =>
      'Le notifiche del telefono sono spente: il promemoria si vedrà solo dentro Totum.';

  @override
  String reminderBody(String agent) {
    return 'Promemoria: riprendi il lavoro con $agent';
  }

  @override
  String get newProject => 'Progetto nuovo';

  @override
  String get newProjectName => 'Nome del progetto';

  @override
  String get newProjectHint => 'Es. Lista della spesa';

  @override
  String get newProjectNotApproved => 'Manca la cartella dei progetti nuovi.';

  @override
  String get newProjectCreating => 'Creo il progetto sul computer…';

  @override
  String get newProjectOnComputerAction =>
      'Sceglila una volta sul computer: Totum → Progetti.';

  @override
  String get newProjectDenied => 'Questo telefono non può creare progetti.';

  @override
  String get newProjectFolderMissing =>
      'La cartella dei progetti nuovi non c\'è più.';

  @override
  String get newProjectInvalidName =>
      'Questo nome non va bene per una cartella.';

  @override
  String get newProjectInvalidNameAction =>
      'Prova con lettere, numeri e spazi.';

  @override
  String get newProjectNameTaken => 'C\'è già una cartella con questo nome.';

  @override
  String get newProjectNameTakenAction =>
      'Scegli un altro nome, o quel progetto dall\'elenco.';

  @override
  String get newProjectTooMany => 'L\'elenco dei progetti è pieno.';

  @override
  String get newProjectTooManyAction =>
      'Togline qualcuno sul computer: Totum → Progetti.';

  @override
  String get newProjectFailed =>
      'Il computer non è riuscito a creare la cartella.';

  @override
  String get newProjectFailedAction => 'Riprova, o scegli un altro nome.';

  @override
  String get newProjectUnknown =>
      'Il computer non ha risposto: non so se il progetto è nato.';

  @override
  String get newProjectUnknownAction =>
      'Nessun lavoro è partito. Guarda se è nell\'elenco prima di riprovare.';

  @override
  String get messageFolderNotSeenTitle =>
      'Questo agente non può lavorare in quella cartella.';

  @override
  String get messageFolderNotSeenAction =>
      'Scegli un altro agente o un altro progetto.';

  @override
  String get reopenToSee =>
      'Se questa chat è aperta sul computer, riaprila lì per vedere ciò che scrivi da qui.';

  @override
  String get statusBackground => 'Al lavoro in background';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Restano $count lavori in corso: quando finiscono, riparte da solo. Intanto puoi scrivere.',
      one:
          'Resta un lavoro in corso: quando finisce, riparte da solo. Intanto puoi scrivere.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay =>
      'Se è un programma lasciato acceso apposta, come un server, il lavoro è già finito.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmi, come i server, sono rimasti accesi.',
      one: 'Un programma, come un server, è rimasto acceso.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent ripartirà da solo all\'ora che ha stabilito.';
  }

  @override
  String passageStays(String agent) {
    return 'Resta anche nell\'app $agent. Al computer, prima di scriverci aspetta che abbia finito.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent non la mostra anche nella sua app: continua solo in Totum.';
  }

  @override
  String modeFullAccess(String agent) {
    return 'Sul computer $agent ha l\'accesso completo: questa modalità non passa in Totum.';
  }

  @override
  String get interruptThereDetail =>
      'Il lavoro in corso si ferma dov\'è arrivato, anche nella finestra sul computer. Quello già fatto resta.';

  @override
  String passageLeaves(String agent) {
    return 'Dall\'app $agent sul telefono non la userai più: per riaverla lì, riaprila nell\'app sul computer e riaccendi il controllo remoto.';
  }

  @override
  String get modeOnComputer => 'Modalità: quella del computer';

  @override
  String modeTitle(String agent) {
    return 'Quanto può fare $agent senza chiederti?';
  }

  @override
  String get queuedHeld => 'Un messaggio è già in attesa';

  @override
  String modeNow(String mode) {
    return 'Modalità: $mode';
  }

  @override
  String get modePlans => 'Solo piani';

  @override
  String get modePlansDetail => 'Prepara un piano e non cambia nulla.';

  @override
  String get modeAsks => 'Chiede prima';

  @override
  String get modeAsksDetail => 'Chiede i permessi come sempre.';

  @override
  String get modeEdits => 'Modifica i file';

  @override
  String get modeEditsDetail =>
      'Modifica i file senza chiederti; per il resto chiede.';

  @override
  String get modeAutomatic => 'Automatica';

  @override
  String get modeAutomaticDetail =>
      'Va avanti da sola, e chiede ciò che le sembra rischioso.';

  @override
  String get modeOther => 'Un\'altra';

  @override
  String get modeCodexEdits => 'Chiedi approvazione';

  @override
  String get modeCodexEditsDetail =>
      'Scrive nella cartella del lavoro senza chiederti; per il resto chiede.';

  @override
  String get modeCodexAsks => 'Chiede per ogni modifica';

  @override
  String get modeCodexAsksDetail =>
      'Legge da solo; prima di modificare i file ti chiede.';

  @override
  String get modeUnknown => 'Modalità: non riconosciuta';

  @override
  String get queuedTakeBack => 'Riprendi il testo';

  @override
  String get modeFull => 'Accesso completo';

  @override
  String get modeUncertain =>
      'Non so con certezza che modalità avesse sul computer: per prudenza uso la più stretta.';

  @override
  String get modeUnreadable => 'Non riconosco la modalità scelta sul computer.';

  @override
  String get modeUnreadableChoose =>
      'Scegline una qui, oppure scrivi dal computer.';

  @override
  String get modeUnreadableElsewhere => 'Scrivi dal computer.';

  @override
  String modeLowered(String agent) {
    return 'Sul computer $agent non chiedeva alcun permesso. Quella modalità non passa in Totum: adesso chiede.';
  }

  @override
  String get modeWider => 'Per lasciarle fare di più serve l\'impronta.';

  @override
  String get passageGo => 'Continua in Totum';

  @override
  String get passageWait => 'Metti in attesa';

  @override
  String get passageReady =>
      'Aperta sul computer. Se scrivi, lì si chiude e continua qui: è la stessa chat.';

  @override
  String get passageFirstTime =>
      'Mentre la usi da qui, non scrivere anche lì. Quando la riapri sul computer, Totum la lascia.';

  @override
  String passageBusy(String agent) {
    return 'Parte appena $agent finisce sul computer.';
  }

  @override
  String get passageOpen =>
      'Aperta sul computer: il messaggio parte da solo appena può. Finché resta aperta lì, permessi e stop possono servire sul computer.';

  @override
  String get passageWaiting =>
      'In attesa: parte da solo appena chiudi questa chat sul computer.';

  @override
  String passageFollowed(String agent) {
    return 'Aperta nell\'app $agent: per scrivere usa quella. Da qui la segui e rispondi ai permessi.';
  }

  @override
  String openOtherApp(String agent) {
    return 'Apri $agent';
  }

  @override
  String get passageLost =>
      'Il tuo messaggio non è partito. Se serve ancora, rimandalo.';

  @override
  String get passageFailedTitle => 'Non è passata in Totum';

  @override
  String get passageFailedAction =>
      'La chat è ancora aperta sul computer, com\'era. Il messaggio è di nuovo nel campo: riprova, o chiudi la chat lì.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent lo leggerà come un suggerimento: non vale come un tuo sì.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent propone come proseguire';
  }

  @override
  String get nextStepPick =>
      'Toccane una per scriverla nel messaggio: la rileggi prima di inviare.';

  @override
  String get nextStepElsewhere => 'Per ora si sceglie solo sul computer.';

  @override
  String get messageProgramMissingTitle =>
      'Il programma di questo agente non c\'è più sul computer.';

  @override
  String get messageProgramMissingAction =>
      'Installalo di nuovo sul computer, o scegli un altro agente.';

  @override
  String signInNeededTitle(String agent) {
    return '$agent, sul computer, non è collegato al tuo account.';
  }

  @override
  String signInWithCommand(String command) {
    return 'Sul computer apri il Terminale, scrivi $command e segui i passi, poi riprova. L\'accesso fatto nella sua app non vale qui.';
  }

  @override
  String get someAgent => 'L\'agente';

  @override
  String signInAgain(String agent) {
    return 'Sembra un problema di accesso: entra di nuovo in $agent sul computer, poi riprova.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'Se $agent è chiuso sul computer, si avvia da solo.';
  }

  @override
  String get hintComputerAsleep =>
      'Se il computer è in stop o spento, da qui non si può svegliare. Ciò che hai scritto resta.';

  @override
  String get hintUpdatesItself =>
      'Appena lo fai, questa pagina si aggiorna da sola. Ciò che hai scritto resta.';

  @override
  String get newDeviceTitle =>
      'Un nuovo dispositivo può comandare i tuoi agenti';

  @override
  String newDeviceBody(String names) {
    return '$names è ora associato al tuo computer. Se non sei stato tu, apri Totum sul computer e revocalo.';
  }

  @override
  String get newDeviceKnown => 'Sono stato io';

  @override
  String outboxAsleep(String computer) {
    return '$computer dorme o non è collegato: il messaggio parte appena torna, con Totum aperto.';
  }

  @override
  String outboxNext(String agent) {
    return 'Parte appena $agent può leggerlo.';
  }

  @override
  String outboxUnsure(String computer) {
    return 'Mandato, ma non si sa se è arrivato: Totum lo chiede a $computer appena torna.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer non risponde: ciò che scrivi attende qui, e parte appena torna.';
  }

  @override
  String get outboxExpiredTitle =>
      'Un messaggio ha atteso troppo e non è partito.';

  @override
  String get outboxExpiredAction =>
      'Il testo è di nuovo nel campo: rileggilo, e mandalo se serve ancora.';

  @override
  String get outboxFullTitle => 'Ci sono già troppi messaggi in attesa.';

  @override
  String get outboxFullAction =>
      'Annullane uno, o aspetta che il computer torni.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messaggi attendono $computer',
      one: 'Un messaggio attende $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'Aspetta te: $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'Aspetta te: $count, forse $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'Forse aspetta te: $maybe';
  }

  @override
  String get nothingWaits => 'Niente ti aspetta';

  @override
  String get nothingWaitsDetail =>
      'Quando un agente ha bisogno di te, lo trovi qui.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lavori sono messi da parte.',
      one: 'Un lavoro è messo da parte.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => 'Al lavoro e finiti';

  @override
  String get actionWriteOther => 'Scrivi altro';

  @override
  String actionSeeAnswers(int count) {
    return 'Vedi tutte ($count)';
  }

  @override
  String answerSent(String answer) {
    return 'Inviata: $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Codice, $count righe',
      one: 'Codice, $count riga',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'Prova senza computer';

  @override
  String get demoStrip => 'Dati di esempio';

  @override
  String get demoExit => 'Esci';

  @override
  String get demoNote =>
      'Qui niente è vero e niente viene salvato. Per usare i tuoi agenti, esci e associa il tuo computer.';

  @override
  String get demoComputer => 'Computer di esempio';

  @override
  String get demoDeployTitle => 'Pubblicare i nuovi orari';

  @override
  String get demoDeployAsk =>
      'Il sabato adesso chiudiamo alle 13. Aggiorna il sito.';

  @override
  String get demoDeploySaid =>
      'Ho cambiato gli orari nella pagina dei contatti e in fondo al sito. Manca solo la pubblicazione.';

  @override
  String get demoDeployWhy =>
      'Mette online la pagina aggiornata, dove la vedono tutti.';

  @override
  String get demoDeployDone =>
      'Fatto: i nuovi orari sono online. Ho controllato la pagina anche da un telefono.';

  @override
  String get demoDeployRefused =>
      'Va bene, non pubblico. La modifica è pronta per quando vuoi.';

  @override
  String get demoSearchTitle => 'Cercare le ricette per ingrediente';

  @override
  String get demoSearchAsk =>
      'Fai cercare le ricette in base a ciò che si ha in frigo.';

  @override
  String get demoSearchQuestion =>
      'Mostro anche le ricette a cui manca un ingrediente?';

  @override
  String get demoSearchYes => 'Sì, in fondo all\'elenco';

  @override
  String get demoSearchNo => 'No, solo quelle complete';

  @override
  String get demoSearchDone =>
      'La ricerca è pronta e segue la tua scelta. L\'ho provata con 12 ricette e trova quelle giuste.';

  @override
  String get demoTestsTitle => 'Provare i promemoria per annaffiare';

  @override
  String get demoTestsAsk =>
      'Scrivi le prove per i promemoria delle piante da annaffiare.';

  @override
  String get demoTestsSaid =>
      'Comincio dalle piante da annaffiare ogni giorno, poi passo a quelle settimanali.';

  @override
  String get demoPhotosTitle => 'Velocizzare la pagina delle foto';

  @override
  String get demoPhotosAsk =>
      'La pagina delle foto si apre lentamente. La sistemi?';

  @override
  String get demoPhotosDone =>
      'Ora la pagina si apre in meno di un secondo; prima ne servivano quattro. Le foto erano molto più grandi del necessario e le ho ridotte. A vederle sono uguali.';

  @override
  String get demoReply =>
      'Questa è una risposta di esempio. Con il tuo computer, qui leggeresti quella del tuo agente.';
}
