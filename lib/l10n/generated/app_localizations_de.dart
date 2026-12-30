// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get actionClose => 'Schließen';

  @override
  String get actionRetry => 'Erneut versuchen';

  @override
  String get actionDone => 'Fertig';

  @override
  String get actionApprove => 'Erlauben';

  @override
  String get actionReject => 'Ablehnen';

  @override
  String get actionReply => 'Antworten';

  @override
  String get actionSend => 'Senden';

  @override
  String get actionDetails => 'Details';

  @override
  String get actionOpen => 'Öffnen';

  @override
  String get actionBack => 'Zurück';

  @override
  String get actionPairComputer => 'Computer koppeln';

  @override
  String get actionPairAgain => 'Erneut koppeln';

  @override
  String get actionForgetComputer => 'Diesen Computer vergessen';

  @override
  String get actionForget => 'Vergessen';

  @override
  String get actionRemoveAndPairAgain => 'Entfernen und erneut koppeln';

  @override
  String get actionOpenSession => 'Sitzung öffnen';

  @override
  String get actionCheckAgain => 'Erneut prüfen';

  @override
  String get actionOpenSettings => 'Einstellungen öffnen';

  @override
  String get actionTypeWithKeyboard => 'Mit Tastatur schreiben';

  @override
  String get actionEnableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get actionOpenSystemSettings => 'Systemeinstellungen öffnen';

  @override
  String get statusWorking => 'Arbeitet';

  @override
  String get statusApproval => 'Bittet um Freigabe';

  @override
  String get statusInput => 'Antwort';

  @override
  String get statusCompleted => 'Fertig';

  @override
  String get statusAsks => 'Fragt dich';

  @override
  String get statusFinished => 'Fertig';

  @override
  String get statusError => 'Angehalten';

  @override
  String get statusPaused => 'Pausiert';

  @override
  String get statusOffline => 'Unbekannt';

  @override
  String get stateUnknown => 'Unbekannter Status';

  @override
  String get filtersTitle => 'Filter';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten auf dich',
      one: '$count wartet auf dich',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'Derzeit keine Sitzungen.';

  @override
  String get emptySessionsWillAppear =>
      'Die Sitzungen deiner Agenten erscheinen hier.';

  @override
  String get replyToSession => 'Einer Sitzung antworten';

  @override
  String updatedWithTimeState(String time, String state) {
    return 'Aktualisiert $time · $state';
  }

  @override
  String updatedState(String state) {
    return 'Aktualisiert · $state';
  }

  @override
  String get reconnectingLower => 'Verbindung wird wiederhergestellt…';

  @override
  String get connectionClosedLower => 'Verbindung getrennt';

  @override
  String get loadingSessions => 'Sitzungen werden geladen…';

  @override
  String get semanticBrandSettings => 'Totum: Einstellungen';

  @override
  String get semanticSettings => 'Einstellungen';

  @override
  String get semanticNewTask => 'Neue Aufgabe';

  @override
  String get semanticRetryConnection => 'Verbindung erneut versuchen';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Anfragen warten auf dich',
      one: '$count Anfrage wartet auf dich',
    );
    return 'Einstellungen. $_temp0';
  }

  @override
  String get semanticNext => 'Nächste';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. Aktualisiert $updated';
  }

  @override
  String get semanticCloseSheet => 'Schließen';

  @override
  String get semanticCloseDetails => 'Details schließen';

  @override
  String get semanticBackToCover => 'Zurück zur Cover';

  @override
  String get semanticDictateReply => 'Antwort diktieren';

  @override
  String get semanticSendReply => 'Antwort senden';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => 'Technische Details ausblenden';

  @override
  String get semanticShowTechnicalDetails => 'Technische Details anzeigen';

  @override
  String get semanticCloseStartNotice => 'Hinweis zum Start schließen';

  @override
  String semanticMode(String mode) {
    return 'Modus $mode';
  }

  @override
  String get semanticEndListening => 'Zuhören beenden';

  @override
  String get semanticCancelConfirmation => 'Bestätigung abbrechen';

  @override
  String get connectionLive => 'Verbunden';

  @override
  String get connectionReconnecting => 'Verbindung wird wiederhergestellt…';

  @override
  String get connectionConnecting => 'Verbinden…';

  @override
  String get connectionUpdating => 'Aktualisieren…';

  @override
  String get connectionSyncing => 'Synchronisieren…';

  @override
  String get connectionClosedLabel => 'Verbindung getrennt';

  @override
  String get accessRevokedLabel => 'Zugriff entzogen';

  @override
  String get computerChangedLabel => 'Computer geändert';

  @override
  String get outdatedLabel => 'Aktualisierung nötig';

  @override
  String get phoneKeysLostLabel => 'Telefonschlüssel verloren';

  @override
  String get noComputerPaired => 'Kein Computer gekoppelt';

  @override
  String get computerGeneric => 'der Computer';

  @override
  String get computerFallbackName => 'Computer';

  @override
  String get computerShortGeneric => 'Computer';

  @override
  String unreachableTitle(String computer) {
    return '$computer ist nicht erreichbar.';
  }

  @override
  String get unreachableDetail =>
      'Prüfe, dass der Computer eingeschaltet ist, Totum ausgeführt wird und Telefon und Computer im selben Netzwerk sind.';

  @override
  String get unreachableCompactDetail =>
      'Prüfe, dass er eingeschaltet ist, Totum ausführt und im selben Netzwerk ist.';

  @override
  String get unreachableTipOn => 'Der Computer ist eingeschaltet';

  @override
  String get unreachableTipRunning => 'Totum wird ausgeführt';

  @override
  String get unreachableTipNetwork =>
      'Telefon und Computer sind im selben Netzwerk';

  @override
  String get unreachableAwayDetail => 'Unterwegs? Schalte das VPN ein.';

  @override
  String get unreachableTipVpn =>
      'Das Telefon ist im selben Netzwerk oder hat das VPN eingeschaltet';

  @override
  String get connectionLiveAway => 'Verbunden · über Brücke';

  @override
  String get connectionSearchingAway => 'Computer wird unterwegs gesucht…';

  @override
  String get awayUnreachableDetail =>
      'Die Brücke antwortet nicht: Prüfe dein Internet oder ob dein Server läuft.';

  @override
  String get awayRefusedDetail =>
      'Die Brücke erkennt dieses Telefon nicht mehr: Öffne Totum einmal zuhause, dann erneuert es sich von selbst.';

  @override
  String get awayMissingDetail =>
      'Unterwegs keine Antwort: Der Computer ist aus, im Ruhezustand oder offline.';

  @override
  String get unreachableTipAwake => 'Der Computer ist wach und online';

  @override
  String get unreachableTipAway =>
      'Unterwegs: Wähle in Totum auf dem Computer, wie, und öffne die App dann zuhause';

  @override
  String get awayTitle => 'Unterwegs';

  @override
  String awayDetail(String bridge) {
    return 'Ist das Telefon nicht im selben Netzwerk wie der Computer, geht es über $bridge, auf dem Computer ausgewählt. Im selben Netzwerk ist die Verbindung direkt.';
  }

  @override
  String get awayNeedsComputer =>
      'Für unterwegs: Wähle in Totum auf dem Computer unter Einstellungen, „Unterwegs“, wie. Öffne dann die App hier zuhause.';

  @override
  String get awayTest => 'Verbindung unterwegs testen';

  @override
  String get awayTry => 'Testen';

  @override
  String get awayTestHint => 'Sucht den Computer ohne dein Heimnetzwerk.';

  @override
  String get awayTesting =>
      'Computer wird gesucht… das kann eine Minute dauern.';

  @override
  String awayTestWorks(int seconds) {
    return 'Es funktioniert: verbunden in $seconds s.';
  }

  @override
  String get awayTestMissing =>
      'Der Computer antwortet nicht: Prüfe, ob er wach und online ist und „Unterwegs“ eingeschaltet ist.';

  @override
  String connectionClosedWithComputer(String computer) {
    return 'Die Verbindung zu $computer ist getrennt.';
  }

  @override
  String get connectionClosedGeneric =>
      'Die Verbindung zum Computer ist getrennt.';

  @override
  String get connectionClosedDetail =>
      'Der Computer hat Daten gesendet, die diese Version der App nicht lesen kann. Aktualisiere die App oder Totum auf dem Computer und versuche es dann erneut.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer autorisiert dieses Telefon nicht mehr.';
  }

  @override
  String get noLongerAuthorizesGeneric =>
      'Der Computer autorisiert dieses Telefon nicht mehr.';

  @override
  String get pairAgainToContinue =>
      'Kopple das Telefon erneut, um es weiter zu nutzen.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer hat eine neue Identität.';
  }

  @override
  String get computerChangedIdentityGeneric =>
      'Der gekoppelte Computer hat eine neue Identität.';

  @override
  String get computerChangedDetail =>
      'Das kann nach einer Neuinstallation von Totum passieren. Kopple das Telefon erneut.';

  @override
  String get versionIncompatibleTitle => 'Version nicht kompatibel.';

  @override
  String get updateAndRetryDetail =>
      'Aktualisiere die App auf dem Telefon oder Totum auf dem Computer und versuche es dann erneut.';

  @override
  String get outdatedTipApp => 'Die App auf dem Telefon aktualisieren';

  @override
  String get outdatedTipTotum => 'Totum auf dem Computer aktualisieren';

  @override
  String get identityLostTitle =>
      'Die Schlüssel dieses Telefons sind verloren.';

  @override
  String get identityLostDetail =>
      'Das kann nach einer Wiederherstellung oder dem Löschen der Daten passieren. Kopple den Computer erneut: Die alte Kopplung wird dabei entfernt.';

  @override
  String get resyncComputerRestarted =>
      'Computer neu gestartet: Liste neu geladen.';

  @override
  String get resyncPermissionsUpdated =>
      'Die Berechtigungen dieses Telefons wurden aktualisiert.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer ist um $time in den Ruhezustand gegangen';
  }

  @override
  String get computerAsleepDetail =>
      'Die Agenten stehen still, bis er wieder aufwacht. Von hier aus lässt er sich nicht wecken.';

  @override
  String get computerDataNotSavedNoSpace =>
      'Totum auf dem Computer wurde aktualisiert und läuft, aber für die Datensicherung fehlte Speicherplatz. Schaff Platz: Beim nächsten Start versucht es Totum erneut.';

  @override
  String get computerDataNotSaved =>
      'Totum auf dem Computer wurde aktualisiert und läuft, aber die Datensicherung ist fehlgeschlagen. Beim nächsten Start versucht es Totum erneut.';

  @override
  String get computerLowBattery =>
      'Der Computer hat wenig Akku: Er kann in den Ruhezustand gehen und die Agenten anhalten. Schließ ihn ans Stromnetz an.';

  @override
  String get computerAsleepWhileWorking =>
      'Der Computer ist in den Ruhezustand gegangen, während ein Agent arbeitete. Es geht weiter, wenn du ihn weckst.';

  @override
  String get accessNotGranted =>
      'Der Computer hat diesem Telefon noch keinen Zugriff gegeben. Am Computer: Totum → Verbindungen → Berechtigungen bearbeiten.';

  @override
  String get resyncHistoryReset => 'Verlauf zurückgesetzt: Liste neu geladen.';

  @override
  String get resyncIdleTooLong =>
      'Verbindung zu lange inaktiv: Liste neu geladen.';

  @override
  String get timeNow => 'gerade eben';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Min.',
    );
    return 'vor $_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Std.',
    );
    return 'vor $_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count T.',
    );
    return 'vor $_temp0';
  }

  @override
  String get timeOverAWeekAgo => 'vor mehr als einer Woche';

  @override
  String get riskHigh => 'Hohes Risiko';

  @override
  String get riskMedium => 'Mittleres Risiko';

  @override
  String get riskLow => 'Geringes Risiko';

  @override
  String get riskHighLower => 'hohes Risiko';

  @override
  String get riskMediumLower => 'mittleres Risiko';

  @override
  String get riskLowLower => 'geringes Risiko';

  @override
  String get cannotDecideHere =>
      'Hier kannst du nicht mehr entscheiden: Mach am Computer weiter.';

  @override
  String get agentNotAwaitingReply =>
      'Der Agent wartet gerade nicht auf eine Antwort.';

  @override
  String get workingIndicator => 'Arbeitet…';

  @override
  String get timelineYou => 'Du';

  @override
  String get timelineRequestKind => 'Anfrage';

  @override
  String get timelineResultKind => 'Ergebnis';

  @override
  String get timelineWarningKind => 'Hinweis';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => 'Status nicht überprüfbar';

  @override
  String get taskSessionUnreachable => 'Sitzung nicht mehr erreichbar';

  @override
  String get taskSessionCancelled => 'Sitzung abgebrochen';

  @override
  String get taskSessionFailed => 'Sitzung mit Fehlern beendet';

  @override
  String get taskSessionEnded => 'Sitzung beendet';

  @override
  String get taskAgentReportedError => 'Wegen eines Fehlers angehalten';

  @override
  String get taskSessionPaused => 'Sitzung pausiert';

  @override
  String get taskRunning => 'Wird ausgeführt';

  @override
  String get taskAwaitingApproval => 'Wartet auf Freigabe';

  @override
  String get taskAwaitingReply => 'Wartet auf eine Antwort';

  @override
  String get timelineStateUnverifiable =>
      'Status vom Agenten nicht überprüfbar';

  @override
  String get timelineSessionRunning => 'Sitzung wird ausgeführt';

  @override
  String get timelineAwaitingDecision =>
      'Sitzung wartet auf deine Entscheidung';

  @override
  String get timelineAwaitingReply => 'Sitzung wartet auf deine Antwort';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'Anfrage · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return 'Entscheidung erfasst: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return 'Entscheidung angewendet: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return 'Entscheidung nicht zugestellt: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return 'Ergebnis unbestätigt: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'Anfrage ohne Entscheidung abgelaufen: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'Totum ist noch nicht mit dieser Sitzung verbunden: Setze sie am Computer fort oder öffne sie dort neu';

  @override
  String get capabilityRuntimeUnsupported =>
      'Diese Agentenversion unterstützt die Aktion nicht: Aktualisiere ihn am Computer';

  @override
  String get capabilityPreviewOff =>
      'Für diesen Agenten ist die Aktion am Telefon nicht aktiviert: Führe sie am Computer aus';

  @override
  String get capabilityNotImplemented =>
      'Der Agent erlaubt diese Aktion am Telefon noch nicht: Führe sie am Computer aus';

  @override
  String get reasonSessionNotGranted =>
      'Dieses Telefon hat keine Berechtigung für diese Sitzung.';

  @override
  String get reasonCannotReply =>
      'Dieses Telefon kann die Fragen der Agenten nicht beantworten.';

  @override
  String get reasonCannotAuthorize =>
      'Dieses Telefon kann die Aktionen der Agenten nicht genehmigen.';

  @override
  String get reasonRiskTooHigh =>
      'Risiko zu hoch für die Berechtigungen dieses Telefons.';

  @override
  String get reasonAgentNoReplies =>
      'Der Agent akzeptiert von hier keine Antworten.';

  @override
  String get reasonAgentNoDecisions =>
      'Der Agent akzeptiert von hier keine Entscheidungen.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return 'Nicht mit $computer verbunden: Die Verbindung wird wiederhergestellt, dann kannst du entscheiden.';
  }

  @override
  String reasonNotConnected(String computer) {
    return 'Nicht mit $computer verbunden: Stelle die Verbindung wieder her, um zu entscheiden.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'Am Computer geöffnet, von Totum verfolgt';

  @override
  String get originPrepared => 'Von Totum vorbereitet';

  @override
  String get originManaged => 'Von Totum gestartet';

  @override
  String get originEnded => 'Von Totum gestartet, inzwischen beendet';

  @override
  String get abilityApprove => 'Du kannst genehmigen und ablehnen.';

  @override
  String get abilityReply => 'Du kannst Fragen beantworten.';

  @override
  String get abilityOnlyObserve => 'Du kannst nur zusehen.';

  @override
  String get abilityOnlyObserveUntilConnected =>
      'Du kannst nur zusehen, bis die Verbindung wieder da ist.';

  @override
  String get answerOnComputer =>
      'Antworte am Computer: Hier kannst du die Frage vorerst nur lesen.';

  @override
  String get abilityNothingAsked =>
      'Gerade wird nichts gefragt: Hier siehst du den aktuellen Stand.';

  @override
  String get sectionResting => 'Weitere Arbeiten';

  @override
  String get groupNoProject => 'Ohne Projekt';

  @override
  String activityRead(String target) {
    return 'Liest $target';
  }

  @override
  String activityEdit(String target) {
    return 'Bearbeitet $target';
  }

  @override
  String activityExecute(String target) {
    return 'Führt $target aus';
  }

  @override
  String activitySearch(String target) {
    return 'Sucht $target';
  }

  @override
  String activityFetch(String target) {
    return 'Ruft $target ab';
  }

  @override
  String activityDelegate(String target) {
    return 'Übergibt an einen anderen Agenten: $target';
  }

  @override
  String get activityRetry => 'Das Modell antwortet nicht, neuer Versuch';

  @override
  String activityOther(String target) {
    return 'Verwendet $target';
  }

  @override
  String get questionMultiSelect => 'Mehrere Antworten sind möglich.';

  @override
  String get abilityFollow => 'Du kannst der Aktivität des Agenten folgen.';

  @override
  String get infoAgent => 'Agent';

  @override
  String get infoComputer => 'Computer';

  @override
  String get infoProject => 'Projekt';

  @override
  String get infoStatus => 'Status';

  @override
  String get infoOrigin => 'Ursprung';

  @override
  String get abilitiesHeader => 'Was du von hier aus tun kannst';

  @override
  String get technicalDetailsTitle => 'Technische Details';

  @override
  String get capabilitiesPresent => 'Vorhandene Fähigkeiten';

  @override
  String get capabilitiesMissing => 'Fehlende Fähigkeiten';

  @override
  String get techSession => 'Sitzung';

  @override
  String get techProduct => 'Produkt';

  @override
  String get techProject => 'Projekt';

  @override
  String get techMode => 'Modus';

  @override
  String get techState => 'Status';

  @override
  String get techRevision => 'Revision';

  @override
  String get techConversation => 'Unterhaltung';

  @override
  String get techExecution => 'Ausführung';

  @override
  String get techRequest => 'Anfrage';

  @override
  String get techRequestRevision => 'Revision der Anfrage';

  @override
  String get techActionDigest => 'Fingerabdruck der Aktion';

  @override
  String get techRiskBasis => 'Grundlage des Risikos';

  @override
  String get techNotPresent => 'nicht vorhanden';

  @override
  String holdToVerb(String verb) {
    return 'Halten, um $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'Erneut tippen, um $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return 'Zweimal tippen, um $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return 'Ausdrückliche Bestätigung: $verb';
  }

  @override
  String get semanticActivateAgainToConfirm =>
      'Zum Bestätigen erneut aktivieren.';

  @override
  String get semanticTwoActivationsHint =>
      'Zwei Aktivierungen zum Bestätigen: Die erste bereitet vor, die zweite sendet.';

  @override
  String semanticHoldHint(String verb) {
    return 'Halten, um $verb. Mit einem Screenreader zweimal aktivieren: Das erste Mal bereitet die Bestätigung vor, das zweite Mal sendet sie.';
  }

  @override
  String get alwaysAllow => 'In diesem Chat immer erlauben';

  @override
  String alwaysAllowFor(String agent) {
    return 'Du genehmigst diese Anfrage, und solange dieser Chat besteht, fragt $agent dich nicht mehr bei:';
  }

  @override
  String get verbAlways => 'immer zu erlauben';

  @override
  String get verbApprove => 'zu genehmigen';

  @override
  String get verbReject => 'abzulehnen';

  @override
  String get verbSendReply => 'die Antwort zu senden';

  @override
  String get sensitiveOperation => 'Sensible Operation';

  @override
  String get startConfirmDetail =>
      'Der Agent arbeitet im Ordner des Projekts mit den Standardberechtigungen. Die Sitzung öffnet sich auf dem Telefon, sobald sie erstellt ist.';

  @override
  String hintNotConnectedToHub(String computer) {
    return 'Keine Verbindung zu $computer: Die Verbindung wird wiederhergestellt, dann kannst du starten.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer hat auf die Anfrage nach den Projekten nicht geantwortet.';
  }

  @override
  String get hintLoadingProjects =>
      'Projekte, in denen du eine Sitzung starten kannst, werden geladen…';

  @override
  String get hintEmptyProjectList =>
      'Totum hat noch kein Projekt, in dem ein Agent arbeiten kann. Öffne am Computer Totum → Projects und füge die vorgeschlagenen hinzu.';

  @override
  String get hintTruncatedProjectList =>
      'Der Computer hat die Liste gekürzt: Einige Projekte fehlen.';

  @override
  String hintNoProjectForAgent(String agent) {
    return 'Kein Projekt hat $agent startbereit.';
  }

  @override
  String get semanticDictateInstruction => 'Anweisung diktieren';

  @override
  String get cannotStartNoAction =>
      'Dieses Telefon kann keine Sitzungen starten. Am Computer: Totum → Verbindungen → Berechtigungen bearbeiten.';

  @override
  String get cannotStartClassTooLow =>
      'Dieses Telefon kann keine Sitzungen mit hohem Risiko starten, und jeder Start ist einer. Am Computer: Totum → Verbindungen → Berechtigungen bearbeiten.';

  @override
  String get grantPermissionsFromComputer =>
      'Am Computer: Totum → Verbindungen → Berechtigungen bearbeiten.';

  @override
  String get welcomeSentence =>
      'Genehmige, beantworte und starte die Agenten deiner Computer vom Telefon aus.';

  @override
  String get welcomeStepInstall => 'Totum auf dem Computer installieren';

  @override
  String get welcomeStepPair => 'Dieses Telefon koppeln';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get sectionComputer => 'Computer';

  @override
  String get sectionTheme => 'Design';

  @override
  String get sectionNotifications => 'Benachrichtigungen';

  @override
  String get sectionVersion => 'Version';

  @override
  String get versionNoAway =>
      'Die Verbindung von unterwegs fehlt: funktioniert nur im Netz des Computers.';

  @override
  String get sectionDevelopment => 'Entwicklung';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'Fingerabdruck $fingerprint';
  }

  @override
  String get techChannelState => 'Kanalstatus';

  @override
  String get techNone => 'keine';

  @override
  String get techComputerFingerprint => 'Fingerabdruck des Computers';

  @override
  String get techNotAvailable => 'nicht verfügbar';

  @override
  String get techPhoneId => 'Telefon-ID';

  @override
  String get techUnknownValue => 'unbekannt';

  @override
  String get techPermissions => 'Berechtigungen';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return 'Ziele $destinations · höchste Klasse $maxClass · Arten $kinds · Aktionen $actions';
  }

  @override
  String get techCustody => 'Speicher';

  @override
  String get techCustodyUnreadable => 'nicht lesbar';

  @override
  String get techCustodyPaired =>
      'Computer gekoppelt, Telefonidentität vorhanden';

  @override
  String get techCustodyIdentityLost => 'Telefonidentität verloren';

  @override
  String get techCustodyReading => 'wird gelesen';

  @override
  String get techChannel => 'Kanal';

  @override
  String get techChannelValue =>
      'TLS 1.3 mit verifiziertem Zertifikat des Computers (Pinning)';

  @override
  String get devOnlyInDebug => 'Nur in Debug-Builds: nie in Release-Builds.';

  @override
  String get devModeNormal => 'Normal';

  @override
  String get devSimulateRequest => 'Neue Anfrage simulieren';

  @override
  String get devTestUnlock => 'Biometrisches Entsperren testen';

  @override
  String get devUnlockTestReason => 'Test des biometrischen Entsperrens';

  @override
  String get devUnlockSuccess => 'Entsperren erfolgreich';

  @override
  String get devUnlockCancelled => 'Entsperren abgebrochen';

  @override
  String get devUnlockUnavailable => 'Biometrie nicht verfügbar';

  @override
  String get devUnlockFailed => 'Entsperren fehlgeschlagen';

  @override
  String get forgetComputerTitle => 'Diesen Computer vergessen?';

  @override
  String forgetComputerDetail(Object computer) {
    return 'Das Telefon empfängt die Sitzungen von $computer nicht mehr und vergisst seine eigenen Schlüssel: Bei der nächsten Kopplung meldet es sich als neues Telefon an. Um es auch vom Computer zu entfernen, widerrufe das Telefon in Totum → Verbindungen.';
  }

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get languageSystem => 'System';

  @override
  String languageSystemInUse(String name) {
    return 'Systemsprache: $name';
  }

  @override
  String get languageSystemMissing =>
      'Totum ist in deiner Systemsprache noch nicht verfügbar: Englisch wird verwendet.';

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
      'Benachrichtigungen sind auf diesem Telefon nicht verfügbar.';

  @override
  String get notificationPermissionUnknown => 'Berechtigung nicht geprüft.';

  @override
  String get notificationNotAskedYet =>
      'Die Berechtigung wurde noch nicht angefragt.';

  @override
  String get notificationAskedAtFirstPairing =>
      'Die Berechtigung wird angefragt, wenn du deinen ersten Computer koppelst.';

  @override
  String get notificationDeniedForTotum =>
      'Benachrichtigungen für Totum sind in den Telefoneinstellungen deaktiviert.';

  @override
  String get notificationAskedWhenPairing =>
      'Die Berechtigung wird angefragt, wenn du einen Computer koppelst.';

  @override
  String get notificationAndroidNote =>
      'Bei gekoppeltem Computer bleibt eine dauerhafte Benachrichtigung stehen, „Totum ist mit dem Computer verbunden“: Sie hält die Verbindung offen, während die App im Hintergrund ist.';

  @override
  String get notificationIosNote =>
      'Auf dem iPhone kommt der Hinweis nur an, solange die App im Hintergrund noch aktiv ist: Nach einer Weile setzt iOS sie aus, und ab dann kann Totum dich nicht mehr warnen, bis du sie wieder öffnest.';

  @override
  String get notificationIosClosedNote =>
      'Bei geschlossener App kommt der Hinweis über den Dienst von Totum und Apple und sagt nur, dass es Neues gibt: nicht von welchem Agenten und nicht worüber. Wenn du die Hinweise ausschaltest, wird der Dienst nicht genutzt.';

  @override
  String get notificationSettingsFailed =>
      'Die Telefoneinstellungen lassen sich nicht öffnen.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sitzungen warten auf dich',
      one: '$count Sitzung wartet auf dich',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'Anfragen';

  @override
  String get channelRequestsDescription =>
      'Sitzungen, die auf deine Entscheidung warten.';

  @override
  String get channelConnectionName => 'Verbindung';

  @override
  String get channelConnectionDescription =>
      'Die dauerhafte Benachrichtigung, die die Verbindung zum Computer im Hintergrund offen hält.';

  @override
  String get connectionNotificationBody =>
      'Totum ist mit dem Computer verbunden';

  @override
  String get pairingIntro =>
      'Öffne Totum auf dem Computer und starte das Koppeln: Du bekommst einen Code zum Scannen oder Eintippen.';

  @override
  String get pairingScanQr => 'QR-Code scannen';

  @override
  String get pairingEnterShortCode => 'Kurzcode eingeben';

  @override
  String get pairingScanPrompt =>
      'Richte die Kamera auf den QR-Code, den der Computer anzeigt.';

  @override
  String get pairingManualIntro =>
      'Der Computer zeigt eine Adresse und einen sechsstelligen Code.';

  @override
  String get pairingAddressLabel => 'Adresse des Computers';

  @override
  String get pairingCodeLabel => 'Kurzcode';

  @override
  String get pairingStart => 'Koppeln starten';

  @override
  String get pairingVerificationCode => 'Bestätigungscode';

  @override
  String get pairingCompareCode =>
      'Vergleiche diesen Code mit dem, den der Computer anzeigt.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return 'Versuche verwendet: $used von $total.';
  }

  @override
  String get pairingAwaitingComputer => 'Warten auf den Computer…';

  @override
  String get pairingSendingRequest => 'Anfrage wird an den Computer gesendet…';

  @override
  String get pairingVerifyingComputer => 'Computer wird überprüft…';

  @override
  String get pairingConfirmOnComputer =>
      'Bestätige auf dem Computer und warte auf das Ergebnis.';

  @override
  String get pairingInterrupted => 'Koppeln unterbrochen.';

  @override
  String get pairingConfirmedNotSaved =>
      'Der Computer hat bestätigt, aber die Kopplung wurde nicht gespeichert: Versuche es erneut.';

  @override
  String get pairingWaitingForComputer =>
      'Gekoppelt, warten auf die Bestätigung durch den Computer…';

  @override
  String pairingConnectedTo(String computer) {
    return 'Mit $computer verbunden.';
  }

  @override
  String get pairingFirstContactFailedTitle =>
      'Der Computer hat noch nicht geantwortet.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'Die Kopplung ist gespeichert. Prüfe, dass $computer eingeschaltet und im selben Netzwerk ist, und versuche es erneut.';
  }

  @override
  String get removePreviousPairingTitle => 'Alte Kopplung entfernen?';

  @override
  String get pairingIdentityLostDetail =>
      'Um den Computer erneut zu koppeln, musst du die alte Kopplung entfernen: Ihre Schlüssel werden nicht mehr gebraucht.';

  @override
  String get pairingInvalidCode =>
      'Der Code ist ungültig: Prüfe ihn auf dem Computer.';

  @override
  String get pairingInvalidQr =>
      'Der QR-Code ist ungültig oder gehört zu einem anderen Computer.';

  @override
  String get pairingInvalidAddress => 'Die Adresse des Computers ist ungültig.';

  @override
  String get pairingAskNewCode =>
      'Der Code ist ungültig: Fordere auf dem Computer einen neuen an.';

  @override
  String get pairingExpired =>
      'Der Code ist abgelaufen: Fordere auf dem Computer einen neuen an und versuche es erneut.';

  @override
  String get pairingCancelled =>
      'Der Computer hat das Koppeln abgebrochen. Es wurde kein Computer gekoppelt: Du kannst es erneut versuchen.';

  @override
  String get pairingAttemptsExhausted =>
      'Keine Versuche mehr: Fordere auf dem Computer einen neuen Code an.';

  @override
  String get pairingInvalidMessage =>
      'Der Computer hat eine ungültige Nachricht gesendet: Versuche das Koppeln erneut.';

  @override
  String get pairingUnexpectedMessage =>
      'Der Computer hat eine unerwartete Nachricht gesendet: Versuche das Koppeln erneut.';

  @override
  String get pairingUnsupportedSchema =>
      'Version nicht kompatibel: Aktualisiere die App oder Totum auf dem Computer.';

  @override
  String get pairingConfirmationFailed =>
      'Die Bestätigung des Computers ist ungültig: Versuche das Koppeln erneut.';

  @override
  String get pairingChannelRejected =>
      'Der sichere Kanal hat eine Nachricht abgelehnt: Versuche das Koppeln erneut.';

  @override
  String get pairingInvalidData =>
      'Die vom Computer empfangenen Daten sind ungültig: Versuche das Koppeln erneut.';

  @override
  String get pairingVerificationMismatch =>
      'Der Bestätigungscode stimmt nicht überein: Vergleiche ihn mit dem, den der Computer anzeigt.';

  @override
  String get pairingOutcomeMismatch =>
      'Das Ergebnis des Kopplens lässt sich nicht überprüfen: Versuche es erneut.';

  @override
  String get pairingInvalidState =>
      'Das Koppeln ist in einem unerwarteten Zustand: Versuche es erneut.';

  @override
  String get pairingChannelUnavailable =>
      'Der Computer hat dem Telefon nicht mitgeteilt, wie es sich verbindet. Aktualisiere und öffne Totum auf dem Computer neu und zeige dann einen neuen Code an.';

  @override
  String get pairingConnectionLost =>
      'Die Verbindung zum Computer ist abgebrochen: Versuche das Koppeln erneut.';

  @override
  String get pairingMessageTooLarge =>
      'Der Computer hat eine zu große Nachricht gesendet: Versuche das Koppeln erneut.';

  @override
  String get pairingUnreachable =>
      'Der Computer ist nicht erreichbar. Prüfe, dass Telefon und Computer im selben Netzwerk sind, zum Beispiel im selben WLAN, und versuche es erneut.';

  @override
  String get pairingIdentityNewerApp =>
      'Die gespeicherten Daten stammen von einer neueren Version als diese App: Aktualisiere sie.';

  @override
  String get pairingIdentityUnreadable =>
      'Die auf diesem Telefon gespeicherten Daten lassen sich nicht lesen.';

  @override
  String get pairingFailed => 'Koppeln fehlgeschlagen: Versuche es erneut.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'Dieses Telefon ist bereits mit $computer gekoppelt. Widerrufe es in Totum → Verbindungen und versuche es erneut.';
  }

  @override
  String get messageStartNeedsConfirmationTitle =>
      'Dieser Start erfordert eine ausdrückliche Bestätigung.';

  @override
  String get messageActionNeedsConfirmationTitle =>
      'Diese Aktion erfordert eine ausdrückliche Bestätigung.';

  @override
  String get messageHoldConfirmAction =>
      'Halte die Bestätigen-Taste ganz bis zum Ende gedrückt.';

  @override
  String get messageRequestChangedTitle =>
      'Die Anfrage hat sich inzwischen geändert.';

  @override
  String get messageRequestChangedAction =>
      'Lies die aktualisierte Fassung und entscheide erneut.';

  @override
  String get messageRequestUpdatedTitle => 'Die Anfrage wurde aktualisiert.';

  @override
  String get messageRequestUpdatedAction =>
      'Warte die Aktualisierung ab und entscheide erneut.';

  @override
  String get messageAlreadyResolvedTitle => 'Anfrage bereits abgeschlossen.';

  @override
  String get messageAlreadyResolvedAction =>
      'Sie wurde anderweitig entschieden, zum Beispiel am Computer. Es ist nichts zu tun.';

  @override
  String get messageRequestExpiredTitle => 'Anfrage abgelaufen.';

  @override
  String get messageRequestExpiredAction =>
      'Sie lässt sich von hier nicht mehr entscheiden: Prüfe am Computer, ob sie noch nötig ist.';

  @override
  String get messageStartUnsupportedTitle =>
      'Der Agent kann keine Sitzungen aus der Ferne starten.';

  @override
  String get messageActionUnsupportedTitle =>
      'Diese Aktion ist für diese Sitzung nicht verfügbar.';

  @override
  String get messageStartFromComputerAction =>
      'Starte die Sitzung am Computer.';

  @override
  String get messageContinueFromComputerAction => 'Fahre am Computer fort.';

  @override
  String get messageNoAgentReadyTitle => 'Kein Agent ist startbereit.';

  @override
  String get messageNoAgentReadyAction =>
      'Versuche es später erneut oder prüfe den Agenten am Computer.';

  @override
  String get messageTargetUnavailableTitle =>
      'Sitzung oder Anfrage sind gerade nicht erreichbar.';

  @override
  String get messageTargetUnavailableAction =>
      'Versuche es gleich erneut; wenn es nicht zurückkommt, prüfe es am Computer.';

  @override
  String get messageProjectNotListedTitle =>
      'Das Projekt steht nicht mehr in der Liste des Computers.';

  @override
  String get messageProjectNotListedAction =>
      'Öffne „Neue Aufgabe“ erneut, um die Liste zu aktualisieren, oder prüfe es am Computer.';

  @override
  String get messageProductAmbiguousTitle =>
      'Welcher Agent gestartet wird, lässt sich von hier nicht wählen.';

  @override
  String get messageOperationRejectedTitle =>
      'Der Agent hat den Ordner oder die Anweisung nicht akzeptiert.';

  @override
  String get messageCheckProjectAction =>
      'Prüfe das Projekt am Computer und versuche es erneut.';

  @override
  String get messageStartRejectedTitle => 'Der Start wurde nicht angenommen.';

  @override
  String get messageStartRejectedAction =>
      'Prüfe Agent und Projekt am Computer und versuche es erneut.';

  @override
  String get messageCommandInvalidTitle =>
      'Der Befehl ist für diese Anfrage ungültig.';

  @override
  String get messageCommandInvalidAction =>
      'Lies die Anfrage erneut und versuche es noch einmal.';

  @override
  String get messageAnotherStartTitle => 'Ein anderer Start läuft noch.';

  @override
  String get messageAnotherStartAction =>
      'Warte sein Ergebnis ab und versuche es erneut.';

  @override
  String get messageTooManyCommandsTitle => 'Zu viele Befehle in kurzer Zeit.';

  @override
  String get messageWaitAndRetryAction =>
      'Warte einen Moment und versuche es erneut.';

  @override
  String get messageAgentStartFailedTitle =>
      'Der Agent konnte die Sitzung nicht starten.';

  @override
  String get messageAgentRejectedTitle =>
      'Der Agent hat den Befehl nicht akzeptiert.';

  @override
  String get messageCheckAgentAction =>
      'Prüfe den Agenten am Computer und versuche es erneut.';

  @override
  String get messageProtocolTitle => 'Protokollversion nicht kompatibel.';

  @override
  String get messageUpdateAction =>
      'Aktualisiere die App oder Totum auf dem Computer.';

  @override
  String get messageCannotStartTitle =>
      'Dieses Telefon kann keine Sitzungen starten.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      'Dieses Telefon kann Aktionen mit so hohem Risiko nicht entscheiden.';

  @override
  String get messageAllowStartAction =>
      'Am Computer: Totum → Verbindungen → Berechtigungen bearbeiten, oder starte ihn dort.';

  @override
  String get messageRaiseClassAction =>
      'Am Computer: Totum → Verbindungen → Berechtigungen bearbeiten, oder entscheide dort.';

  @override
  String get messageNoSessionPermissionTitle =>
      'Dieses Telefon hat keine Berechtigung für diese Sitzung.';

  @override
  String get messageNoProjectPermissionTitle =>
      'Dieses Telefon hat keine Berechtigung für dieses Projekt.';

  @override
  String get messageNoKindPermissionTitle =>
      'Dieses Telefon kann diese Art von Anfrage nicht bearbeiten.';

  @override
  String get messageDecisionsSuspendedTitle =>
      'Fernentscheidungen sind für diesen Agenten ausgesetzt.';

  @override
  String get messageDecideFromComputerAction => 'Entscheide am Computer.';

  @override
  String get messageNoPermissionTitle =>
      'Dieses Telefon hat keine Berechtigung dafür.';

  @override
  String get messageDecisionAppliedTitle => 'Entscheidung angewendet.';

  @override
  String get messageCommandCancelledTitle => 'Befehl abgebrochen.';

  @override
  String get messageNoEffectDecideAgainAction =>
      'Er hatte keine Wirkung: Bei Bedarf entscheide erneut.';

  @override
  String get messageOutcomeUnknownTitle => 'Ergebnis unbestätigt.';

  @override
  String get messageCommandExpiredTitle => 'Befehl abgelaufen.';

  @override
  String get messageAgentCouldNotApplyTitle =>
      'Der Agent konnte die Entscheidung nicht anwenden.';

  @override
  String get messageComputerRejectedTitle =>
      'Der Computer hat den Befehl abgelehnt.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'Versuche es erneut; wird er weiter abgelehnt, prüfe die Berechtigungen am Computer.';

  @override
  String get messageStartSentTitle => 'Start gesendet…';

  @override
  String get messageCommandSentTitle => 'Befehl gesendet…';

  @override
  String get messageStartRegisteredTitle => 'Start vom Computer erfasst…';

  @override
  String get messageCommandRegisteredTitle => 'Befehl vom Computer erfasst…';

  @override
  String get messageAgentCreatingSessionTitle =>
      'Der Agent erstellt die Sitzung…';

  @override
  String get messageDecisionDeliveredTitle => 'An den Agenten übergeben.';

  @override
  String get messageCommandDeliveredTitle => 'Befehl an den Agenten übergeben…';

  @override
  String get messageSessionStartedTitle => 'Sitzung gestartet.';

  @override
  String get messageStartCancelledTitle => 'Start abgebrochen.';

  @override
  String get messageStartExpiredTitle => 'Start abgelaufen.';

  @override
  String get messageAgentFailedTitle =>
      'Vom Agenten fehlgeschlagene Operation.';

  @override
  String get messageStartRejectedByComputerTitle =>
      'Start vom Computer abgelehnt.';

  @override
  String get messageCommandRejectedByComputerTitle =>
      'Befehl vom Computer abgelehnt.';

  @override
  String get outcomeAgentNoAckCap =>
      'Der Agent hat das Ergebnis nicht bestätigt';

  @override
  String get outcomeConnectionLostCap =>
      'Die Verbindung zum Agenten ist abgebrochen';

  @override
  String get outcomeNoSignCap =>
      'Der Agent hat sich vor Ablauf der Frist nicht gemeldet';

  @override
  String get outcomeUnverifiableCap =>
      'Das Ergebnis lässt sich nicht überprüfen';

  @override
  String get outcomeAgentNoAck => 'der Agent hat das Ergebnis nicht bestätigt';

  @override
  String get outcomeConnectionLost =>
      'die Verbindung zum Agenten ist abgebrochen';

  @override
  String get outcomeNoSign =>
      'der Agent hat sich vor Ablauf der Frist nicht gemeldet';

  @override
  String get outcomeUnverifiable => 'das Ergebnis lässt sich nicht überprüfen';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause, aber eine Sitzung gilt als erstellt: Prüfe sie am Computer, bevor du es erneut versuchst – möglicherweise arbeitet sie schon.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return 'Gehe von weder Erfolg noch Fehler aus: $reason, prüfe es am Computer, bevor du es erneut versuchst.';
  }

  @override
  String get messageSessionWillAppearAction =>
      'Sie erscheint gleich in der Liste: Wenn du sie nicht siehst, öffne die App erneut.';

  @override
  String get messageStartFailedWithSessionTitle =>
      'Start fehlgeschlagen: Die Sitzung existiert, ist aber nicht angelaufen.';

  @override
  String get messageCheckSessionAction =>
      'Prüfe sie am Computer, bevor du es erneut versuchst.';

  @override
  String get messageStartFailedNoSessionTitle =>
      'Start fehlgeschlagen: Es wurde keine Sitzung erstellt.';

  @override
  String get messageStartOutcomeUnknownTitle =>
      'Ergebnis des Starts unbestätigt.';

  @override
  String get messageComputerRestartedAction =>
      'Totum auf dem Computer wurde neu gestartet, bevor der Start übergeben wurde. Es wurde keine Sitzung erstellt: Versuche es erneut.';

  @override
  String get messageNotTakenInChargeAction =>
      'Der Computer hat ihn nicht rechtzeitig übernommen. Es wurde keine Sitzung erstellt: Versuche es erneut.';

  @override
  String get messageComputerRejectedStartTitle =>
      'Der Computer hat den Start abgelehnt.';

  @override
  String get messageNoConnectionTitle => 'Keine Verbindung zum Computer.';

  @override
  String get messageCommandNotSentAction =>
      'Der Befehl ist nicht raus: Versuche es erneut, wenn die Verbindung wieder da ist.';

  @override
  String get messageSendFailedTitle => 'Senden fehlgeschlagen.';

  @override
  String get messageSendFailedAction =>
      'Das Ergebnis ist unbekannt: Beim Wiederverbinden fragt die App den Computer, bevor sie erneut sendet.';

  @override
  String get messageStartNotSentAction =>
      'Der Start ist nicht raus: Versuche es erneut, wenn die Verbindung wieder da ist.';

  @override
  String get messageExpiredInQueueTitle => 'Befehl vor dem Senden abgelaufen.';

  @override
  String get messageNeverSentAction =>
      'Er wurde nie gesendet: Bei Bedarf entscheide erneut.';

  @override
  String get messageDiscardedTitle => 'Die App hat den Befehl verworfen.';

  @override
  String get messageDiscardedAction =>
      'Etwas am Befehl ist ungültig. Versuche es erneut; passiert es wieder, aktualisiere die App.';

  @override
  String get messageUnlockUnavailableTitle =>
      'Biometrisches Entsperren nicht verfügbar.';

  @override
  String get messageUnlockDecideAction =>
      'Richte Fingerabdruck oder Gesichtserkennung auf dem Telefon ein oder entscheide am Computer. Die Entscheidung ist nicht raus.';

  @override
  String get messageUnlockStartAction =>
      'Richte Fingerabdruck oder Gesichtserkennung auf dem Telefon ein oder starte die Sitzung am Computer. Der Start ist nicht raus.';

  @override
  String get messageRequestClosedTitle => 'Diese Anfrage ist nicht mehr offen.';

  @override
  String get messageNothingToDecideAction =>
      'Es gibt nichts zu entscheiden: Prüfe am Computer, ob sie noch nötig ist.';

  @override
  String get messageAgentNotWaitingTitle =>
      'Der Agent wartet nicht mehr auf eine Antwort.';

  @override
  String get messageNothingToSendAction => 'Es gibt nichts zu senden.';

  @override
  String get messageReplyFromComputerAction => 'Antworte am Computer.';

  @override
  String get messageStartInProgressTitle => 'Ein Start läuft bereits.';

  @override
  String get messageWaitOutcomeAction =>
      'Warte sein Ergebnis ab, bevor du einen weiteren startest.';

  @override
  String get messageStartExpiredNoReceiptTitle =>
      'Start ohne Beleg abgelaufen.';

  @override
  String get messageStoppedFollowingAction =>
      'Der Client folgt ihm nicht mehr. Kein erneutes Senden, keine bestätigte Sitzung: Prüfe es am Computer.';

  @override
  String get messageStartNotRegisteredTitle =>
      'Start abgelaufen und vom Computer nicht erfasst.';

  @override
  String get messageNoSessionRetryAction =>
      'Es wurde keine Sitzung erstellt: Versuche es erneut.';

  @override
  String get messageStartLateTitle => 'Start unbestätigt.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds Sekunden',
      one: '1 Sekunde',
    );
    return 'Kein Ergebnis innerhalb von $_temp0: Der Start ist nicht bestätigt. Prüfe ihn erneut oder sieh am Computer nach.';
  }

  @override
  String get sessionStartedToast =>
      'Sitzung gestartet: Tippe hier, um sie zu öffnen.';

  @override
  String get biometricConfirmReason => 'Bestätige, dass du es bist';

  @override
  String get dictationOnDeviceNotice =>
      'Das Diktat läuft auf diesem Telefon: Die Audio verlässt das Gerät nicht.';

  @override
  String get dictationServiceNotice =>
      'Das Diktat nutzt den Sprachdienst des Telefons, der die Audio an Apple oder Google senden kann.';

  @override
  String get dictationAskServiceTitle =>
      'Dieses Telefon kann nicht selbst diktieren';

  @override
  String get dictationAskServiceAction =>
      'Du kannst seinen Sprachdienst nutzen: Die Audio kann an Apple oder Google gehen.';

  @override
  String get dictationUseService => 'Sprachdienst nutzen';

  @override
  String get dictationServiceSettingNote =>
      'Nur nötig, wo das Telefon nicht selbst diktieren kann. Die Audio kann an Apple oder Google gehen.';

  @override
  String get dictationNoMicrophoneTitle =>
      'Totum kann das Mikrofon nicht verwenden.';

  @override
  String get dictationNoMicrophoneAction =>
      'Erlaube Totum in den Telefoneinstellungen den Zugriff auf das Mikrofon (auf dem iPhone auch die Spracherkennung) und versuche es dann erneut.';

  @override
  String get dictationNoServiceTitle =>
      'Die Spracherkennung des Telefons ist nicht verfügbar.';

  @override
  String get dictationNoServiceAction =>
      'Von diesem Telefon lässt sich gerade nicht diktieren: Schreibe, was du sagen möchtest, mit der Tastatur.';

  @override
  String get dictationNoSpeechTitle => 'Ich habe dich nicht gehört.';

  @override
  String get dictationNoSpeechAction =>
      'Geh näher ans Mikrofon und diktiere erneut.';

  @override
  String get dictationNetworkTitle => 'Der Sprachdienst hat nicht geantwortet.';

  @override
  String get dictationNetworkAction =>
      'Prüfe die Verbindung und diktiere erneut.';

  @override
  String get dictationAudioTitle => 'Das Mikrofon ist nicht verfügbar.';

  @override
  String get dictationAudioAction =>
      'Vielleicht benutzt es eine andere App: Schließe sie und diktiere erneut.';

  @override
  String get dictationBusyTitle => 'Der Sprachdienst ist beschäftigt.';

  @override
  String get dictationBusyAction => 'Warte einen Moment und diktiere erneut.';

  @override
  String get dictationLanguageTitle =>
      'Die Sprache ist für das Diktat nicht verfügbar.';

  @override
  String get dictationLanguageAction =>
      'Füge die Sprache in den Telefoneinstellungen hinzu oder schreibe mit der Tastatur.';

  @override
  String get dictationDisabledTitle => 'Die Spracherkennung ist ausgeschaltet.';

  @override
  String get dictationDisabledAction =>
      'Schalte sie in den Telefoneinstellungen ein oder schreibe mit der Tastatur.';

  @override
  String get dictationListenFailedTitle => 'Das Zuhören ist nicht gestartet.';

  @override
  String get dictationListenFailedAction =>
      'Diktiere erneut; startet es nicht, schließe die App und öffne sie wieder.';

  @override
  String get dictationInterruptedTitle => 'Das Diktat wurde unterbrochen.';

  @override
  String get dictationInterruptedAction =>
      'Diktiere erneut; passiert es weiter, schreibe mit der Tastatur.';

  @override
  String get voicePreparingMicrophone => 'Mikrofon wird vorbereitet…';

  @override
  String get voiceListeningPrompt => 'Ich höre zu: sprich los.';

  @override
  String get voiceListeningOrAsk =>
      'Ich höre zu: sag, was du brauchst, oder frag „was macht Codex?“';

  @override
  String get voiceSettingsFailed =>
      'Die Einstellungen lassen sich nicht öffnen: Öffne sie auf dem Telefon.';

  @override
  String get permissionCamera =>
      'Die Kamera dient zum Lesen des Kopplungs-QR-Codes.';

  @override
  String get permissionFaceId =>
      'Face ID dient zum Entsperren von Totum auf diesem Gerät.';

  @override
  String get permissionLocalNetwork =>
      'Totum nutzt das lokale Netzwerk, um sich mit dem Computer zu verbinden, auf dem der Daemon läuft.';

  @override
  String get permissionMicrophone =>
      'Das Mikrofon dient dazu, Totum deine Antworten an die Agenten und die Anweisungen für neue Aufgaben zu diktieren.';

  @override
  String get permissionSpeechRecognition =>
      'Die Spracherkennung des Telefons macht aus dem, was du für die Agenten diktierst, Text. Wenn das Telefon es zulässt, verlässt deine Stimme das Gerät nicht.';

  @override
  String get requestChanged =>
      'Die Anfrage hat sich geändert: Lies sie erneut, bevor du entscheidest.';

  @override
  String get actionCopy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get timelineTitle => 'Verlauf';

  @override
  String failureUnknown(String agent) {
    return '$agent hat keinen Grund genannt: Sieh am Computer nach.';
  }

  @override
  String get fullMessageLoading => 'Vollständige Antwort wird geladen…';

  @override
  String get fullMessageMissing =>
      'Hier fehlt der mittlere Teil: Die vollständige Antwort ist auf dem Computer.';

  @override
  String get conversationLoading => 'Frühere Nachrichten werden geladen…';

  @override
  String get conversationMissing =>
      'Die früheren Nachrichten lassen sich gerade nicht lesen.';

  @override
  String get conversationPartial =>
      'Der Agent hat das Vorherige zusammengefasst: Diese Nachrichten sind von hier aus nicht mehr lesbar.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent bittet um Freigabe';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent wartet auf eine Antwort';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent ist fertig';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent wurde durch einen Fehler angehalten';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Neues aus $count Sitzungen',
      one: 'Neues aus $count Sitzung',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return 'Ausgewählt. $row';
  }

  @override
  String get actionInterrupt => 'Stoppen';

  @override
  String get verbInterrupt => 'unterbrechen';

  @override
  String get verbSendInstruction => 'die Anweisung zu senden';

  @override
  String interruptTitle(String agent) {
    return '$agent unterbrechen?';
  }

  @override
  String get interruptDetail =>
      'Die laufende Arbeit hält an. Was schon erledigt ist, bleibt.';

  @override
  String get answerAllFirst => 'Beantworte zuerst alle Fragen.';

  @override
  String get answerOther => 'Eine andere Antwort schreiben…';

  @override
  String get decideFirst =>
      'Genehmige oder lehne zuerst die offene Anfrage ab.';

  @override
  String get abilityInstruct => 'Du kannst ihm eine Anweisung geben.';

  @override
  String get abilityInterrupt => 'Du kannst ihn unterbrechen.';

  @override
  String suggestToAgent(String agent) {
    return '$agent etwas vorschlagen';
  }

  @override
  String suggestWhenFinished(String agent) {
    return 'Verfügbar, wenn $agent die nächste Antwort beendet hat.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return 'Der Vorschlag ist unterwegs: Ich warte, bis $agent ihn aufgreift.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent liest das als Vorschlag von dir, nicht als Genehmigung. Alles, was auf dem Computer bereits erlaubt ist, kann sofort ausgeführt werden.';
  }

  @override
  String autonomyEdits(String agent) {
    return 'Zuletzt hat $agent Dateien geändert, ohne dich zu fragen.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return 'Zuletzt war $agent im automatischen Modus: Aktionen sind ohne Rückfrage möglich.';
  }

  @override
  String autonomyEverything(String agent) {
    return 'Zuletzt hat $agent keinerlei Genehmigung eingeholt: Alles ist ohne Rückfrage möglich.';
  }

  @override
  String get suggestionSentTitle => 'Vorschlag gesendet';

  @override
  String suggestionResumedTitle(String agent) {
    return 'Von $agent aufgegriffen';
  }

  @override
  String get suggestionNotDeliveredTitle => 'Vorschlag nicht zugestellt';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent hat ihn nicht erhalten, und nichts bleibt in der Warteschlange. Du kannst ihn noch einmal schreiben.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return 'Gesendet, aber unklar, ob $agent ihn aufgegriffen hat';
  }

  @override
  String get suggestionUnsureAction =>
      'Sieh dir die Sitzung an, bevor du ihn erneut sendest.';

  @override
  String get verbSendSuggestion => 'den Vorschlag zu senden';

  @override
  String get abilitySuggest =>
      'Du kannst ihm einen Vorschlag senden, wenn er fertig geantwortet hat.';

  @override
  String get reasonSessionGone =>
      'Totum sieht diese Sitzung nicht mehr. Öffne sie auf dem Computer erneut, um fortzufahren.';

  @override
  String get nothingToInterrupt =>
      'Schon fertig: Es gibt nichts mehr zu unterbrechen.';

  @override
  String get sessionMissing =>
      'Totum sieht diese Sitzung nicht mehr. Wenn sie auf dem Computer noch offen ist, findest du sie in der Liste.';

  @override
  String get backToList => 'Zurück zur Liste';

  @override
  String get pairingWrongCode =>
      'Der Code stimmt nicht. Zeige auf dem Computer einen neuen an und gib diesen ein.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent arbeitet noch: Die Nachricht wurde nicht gesendet.';
  }

  @override
  String get messageAgentBusyAction =>
      'Sende sie erneut, wenn die Arbeit fertig ist, oder unterbrich sie.';

  @override
  String agentWaits(String agent) {
    return '$agent wartet auf dich';
  }

  @override
  String get actionHandOff => 'Beauftragen';

  @override
  String get readWhole => 'Alles lesen';

  @override
  String get onlyRefuse =>
      'Dieser Befehl lässt sich nicht sicher vollständig anzeigen: Er ist zu lang oder enthält unsichtbare Zeichen. Hier kannst du ihn nur ablehnen; zum Genehmigen nutze den Computer.';

  @override
  String get secretsCovered => 'Geheimnisse sind durch ••• ersetzt.';

  @override
  String get wantsPermission => 'Bittet dafür um Freigabe';

  @override
  String get actionShowAll => 'Alle anzeigen';

  @override
  String writeWhenFinished(String agent) {
    return '$agent arbeitet: Du kannst schreiben, wenn es fertig ist.';
  }

  @override
  String get handOffTitle => 'Was brauchst du?';

  @override
  String get handOffHint =>
      'Sag es mit deinen Worten. Zum Beispiel: eine App, um Tische in meinem Restaurant zu reservieren';

  @override
  String get handOffWho => 'Wer soll es machen?';

  @override
  String get handOffWhere => 'Wo wird gearbeitet?';

  @override
  String handOffTo(String agent) {
    return 'An $agent geben';
  }

  @override
  String othersCount(int count) {
    return '$count weitere';
  }

  @override
  String allCount(int count) {
    return 'Alle ($count)';
  }

  @override
  String get searchHint => 'Suchen';

  @override
  String get searchNothing => 'Keine Ergebnisse.';

  @override
  String get searchWorks => 'Arbeit suchen';

  @override
  String get searchRecent => 'Zuletzt';

  @override
  String searchNoWorks(String words) {
    return 'Keine Arbeit mit „$words“';
  }

  @override
  String get passOn => 'An anderen Agenten geben';

  @override
  String passOnIntro(String agent) {
    return 'Geh von dieser Antwort von $agent aus:';
  }

  @override
  String get interruptedWork =>
      'Mittendrin angehalten: Das Programm wurde während der Arbeit geschlossen.';

  @override
  String get interruptedResume =>
      'Mittendrin angehalten: Das Programm wurde während der Arbeit geschlossen. Schreib, um hier weiterzumachen.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent kann die Nachricht gerade nicht annehmen: Sie wurde nicht gesendet.';
  }

  @override
  String get messageNotTakenAction =>
      'Wenn der Chat am Computer offen ist, schließe ihn dort und versuche es erneut.';

  @override
  String queuedWaiting(String agent) {
    return 'Wartet: Die Nachricht geht von selbst los, sobald $agent fertig ist.';
  }

  @override
  String get mayNeedYou =>
      'Wartet vielleicht am Computer auf eine Antwort von dir';

  @override
  String get queuedWithdraw => 'Nachricht zurückziehen';

  @override
  String get queuedLost =>
      'Deine Nachricht wurde nicht gesendet: Die Arbeit hat vorher angehalten.';

  @override
  String queuedTooLate(String agent) {
    return 'Zu spät: $agent hat sie schon übernommen.';
  }

  @override
  String get queuedWithdrawn => 'Nachricht zurückgezogen.';

  @override
  String get filterAgent => 'Agent';

  @override
  String get filterStage => 'Stand';

  @override
  String get filterProject => 'Projekt';

  @override
  String get filterOrder => 'Reihenfolge';

  @override
  String get orderRecent => 'Neueste zuerst';

  @override
  String get orderWaiting => 'Wer auf dich wartet';

  @override
  String get phaseWaiting => 'Warten auf dich';

  @override
  String get phaseWorking => 'Arbeiten';

  @override
  String get phaseDone => 'Fertig';

  @override
  String get phaseStopped => 'Angehalten';

  @override
  String get filterClear => 'Zurücksetzen';

  @override
  String get filterNothing => 'Keine Aufträge mit diesen Filtern.';

  @override
  String get filterApprovals => 'Zu genehmigen';

  @override
  String get filterQuestions => 'Fragen';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufträge',
      one: '$count Auftrag',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufträge anzeigen',
      one: '$count Auftrag anzeigen',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Aufträge warten auf dich',
      one: '$count weiterer Auftrag wartet auf dich',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'Agenten';

  @override
  String get sectionSecurity => 'Sicherheit';

  @override
  String get sectionVoice => 'Sprache';

  @override
  String get sectionLook => 'Darstellung';

  @override
  String get sectionInfo => 'Info';

  @override
  String get forgetComputerHint => 'Löscht Verbindung und Schlüssel';

  @override
  String get tellAuthorization => 'Bittet um Erlaubnis';

  @override
  String get tellAnswer => 'Stellt dir eine Frage';

  @override
  String get tellFinished => 'Ist fertig';

  @override
  String get tellFailed => 'Hält wegen eines Fehlers an';

  @override
  String get quietNights => 'Ruhe von 22 bis 8 Uhr';

  @override
  String get quietNightsHint => 'Nur Erlaubnisanfragen kommen an';

  @override
  String get confirmPermissions => 'Erlaubnis erteilen';

  @override
  String get confirmIfRisky => 'Fingerabdruck bei Risiko';

  @override
  String get confirmAlways => 'Immer Fingerabdruck';

  @override
  String get confirmSends => 'Antworten und beauftragen';

  @override
  String get sendsStart => 'Ein Tippen, Fingerabdruck beim Beauftragen';

  @override
  String get sendsNone => 'Ein Tippen für alles';

  @override
  String get sendsAll => 'Fingerabdruck für alles';

  @override
  String get lockApp => 'App sperren';

  @override
  String get lockAppHint => 'Fingerabdruck oder Gesicht bei jedem Öffnen';

  @override
  String get proofUnavailable =>
      'Richte dafür zuerst Fingerabdruck oder Gesicht auf dem Telefon ein.';

  @override
  String get dictationLanguage => 'Diktiersprache';

  @override
  String get likeTheApp => 'Wie die App';

  @override
  String get appLanguageLabel => 'Sprache der App';

  @override
  String get accentLabel => 'Farbe der Tasten';

  @override
  String get accentLime => 'Totum-Grün';

  @override
  String get accentBlue => 'Blau';

  @override
  String get accentViolet => 'Violett';

  @override
  String get accentMint => 'Minze';

  @override
  String get accentCoral => 'Koralle';

  @override
  String get accentPink => 'Rosa';

  @override
  String get accentNeutral => 'Neutral';

  @override
  String get agentShowWorks => 'Aufgaben ansehen';

  @override
  String get agentSymbol => 'Symbol';

  @override
  String get agentColor => 'Farbe';

  @override
  String get agentOwnLogo => 'Eigenes Logo';

  @override
  String get agentLookNote =>
      'Sie gelten überall, wo der Agent erscheint, auch auf dem Außendisplay.';

  @override
  String get signTerminal => 'Terminal';

  @override
  String get signCode => 'Code';

  @override
  String get signBinary => 'Nullen und Einsen';

  @override
  String get signCursor => 'Textcursor';

  @override
  String get signBranch => 'Branch';

  @override
  String get signCircuits => 'Schaltkreise';

  @override
  String get signBraces => 'Geschweifte Klammern';

  @override
  String get signLaptop => 'Laptop';

  @override
  String get signRobot => 'Roboter';

  @override
  String get signChip => 'Chip';

  @override
  String get signAt => 'At-Zeichen';

  @override
  String get signNetwork => 'Netzwerk';

  @override
  String get signDialog => 'Dialog';

  @override
  String get signFile => 'Datei';

  @override
  String get signFolder => 'Ordner';

  @override
  String get signWindow => 'Fenster';

  @override
  String get signColumns => 'Zwei Bereiche';

  @override
  String get signPullRequest => 'Pull-Request';

  @override
  String get signMerge => 'Zusammenführung';

  @override
  String get signSearch => 'Suche';

  @override
  String get signBrackets => 'Eckige Klammern';

  @override
  String get signRegex => 'Punkt und Sternchen';

  @override
  String get signHash => 'Raute';

  @override
  String get signBug => 'Bug';

  @override
  String get signPackage => 'Paket';

  @override
  String get signWorkflow => 'Ablauf';

  @override
  String get signBlocks => 'Bausteine';

  @override
  String get signKeyboard => 'Tastatur';

  @override
  String get signMouse => 'Maus';

  @override
  String get signDatabase => 'Datenbank';

  @override
  String get signServer => 'Server';

  @override
  String get signCloud => 'Cloud';

  @override
  String get signWifi => 'WLAN';

  @override
  String get signPlug => 'Stecker';

  @override
  String get signKey => 'Schlüssel';

  @override
  String get signMonitor => 'Bildschirm';

  @override
  String get signPhone => 'Telefon';

  @override
  String get signDisk => 'Laufwerk';

  @override
  String get signRouter => 'Router';

  @override
  String get signGamepad => 'Gamepad';

  @override
  String get signBolt => 'Blitz';

  @override
  String get signCompare => 'Paar';

  @override
  String get agentLookReset => 'Zurücksetzen';

  @override
  String get tintOrange => 'Orange';

  @override
  String get tintBrown => 'Braun';

  @override
  String get tintOlive => 'Oliv';

  @override
  String get tintGreen => 'Grün';

  @override
  String get tintTeal => 'Blaugrün';

  @override
  String get tintSky => 'Himmelblau';

  @override
  String get tintIndigo => 'Indigo';

  @override
  String get agentPicture => 'Eigenes Bild';

  @override
  String get agentPictureNote =>
      'Statt des Symbols. Es bleibt auf diesem Telefon.';

  @override
  String get agentPicturePick => 'Auswählen';

  @override
  String get agentPictureChange => 'Ändern';

  @override
  String get agentPictureFailed =>
      'Dieses Bild lässt sich nicht verwenden. Versuche ein anderes.';

  @override
  String get textSizeLabel => 'Textgröße';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Groß';

  @override
  String get textSizeLargest => 'Maximal';

  @override
  String get privacyTitle => 'Datenschutz';

  @override
  String get privacyNote =>
      'Gespräche bleiben auf dem Computer. Hier bleiben nur Nachrichten, die auf das Senden warten, verschlüsselt und höchstens 12 Stunden. Mitteilungen nennen nur den Agenten.';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyRead => 'Lesen';

  @override
  String get licenseTitle => 'Lizenz';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. Freie Software unter der GNU Affero General Public License, Version 3, ohne jede Gewährleistung. Quellcode: $source';
  }

  @override
  String get lockedTitle => 'Totum ist gesperrt';

  @override
  String get actionUnlock => 'Entsperren';

  @override
  String get lockedHelp =>
      'Nutze den auf dem Telefon eingerichteten Fingerabdruck oder dein Gesicht.';

  @override
  String get actionLater => 'Später';

  @override
  String get laterHint => 'Für eine Erinnerung gedrückt halten';

  @override
  String get actionLeave => 'Nicht antworten';

  @override
  String get actionAwait => 'Wieder warten lassen';

  @override
  String get statusUnanswered => 'Ohne Antwort';

  @override
  String get leftUnanswered => 'Wartet nicht mehr auf dich';

  @override
  String get leaveHint =>
      'Der Agent bekommt nichts. Er meldet sich nur zurück, wenn er etwas Neues schreibt.';

  @override
  String get leftHint =>
      'Meldet sich nur zurück, wenn er etwas Neues schreibt. Du kannst weiterhin antworten.';

  @override
  String get actionUndo => 'Rückgängig';

  @override
  String get actionBackToList => 'Zurück in die Liste';

  @override
  String get statusSetAside => 'Beiseitegelegt';

  @override
  String statusReminder(String time) {
    return 'Erinnerung um $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'Erinnerung morgen um $time';
  }

  @override
  String get backWaiting => 'Wartet wieder auf dich';

  @override
  String get actionRemindMe => 'Erinnere mich';

  @override
  String reminderSet(String time) {
    return 'Ich erinnere dich um $time';
  }

  @override
  String reminderSetTomorrow(String time) {
    return 'Ich erinnere dich morgen um $time';
  }

  @override
  String get remindTitle => 'Wann soll ich dich erinnern?';

  @override
  String get remindQuarter => 'In 15 Minuten';

  @override
  String get remindHour => 'In einer Stunde';

  @override
  String get remindTonight => 'Heute Abend';

  @override
  String get remindThreeHours => 'In 3 Stunden';

  @override
  String get remindMorning => 'Heute Morgen';

  @override
  String get remindTomorrow => 'Morgen früh';

  @override
  String remindAt(String time) {
    return 'um $time';
  }

  @override
  String get remindNoNotices =>
      'Mitteilungen sind auf dem Telefon aus: Die Erinnerung siehst du nur in Totum.';

  @override
  String reminderBody(String agent) {
    return 'Erinnerung: Mach mit $agent weiter';
  }

  @override
  String get newProject => 'Neues Projekt';

  @override
  String get newProjectName => 'Name des Projekts';

  @override
  String get newProjectHint => 'Z. B. Einkaufsliste';

  @override
  String get newProjectNotApproved =>
      'Es gibt noch keinen Ordner für neue Projekte.';

  @override
  String get newProjectCreating => 'Projekt wird auf dem Computer erstellt…';

  @override
  String get newProjectOnComputerAction =>
      'Wähle ihn einmal auf dem Computer: Totum → Projects.';

  @override
  String get newProjectDenied =>
      'Dieses Telefon kann keine Projekte erstellen.';

  @override
  String get newProjectFolderMissing =>
      'Der Ordner für neue Projekte ist nicht mehr da.';

  @override
  String get newProjectInvalidName =>
      'Dieser Name eignet sich nicht für einen Ordner.';

  @override
  String get newProjectInvalidNameAction =>
      'Versuche es mit Buchstaben, Zahlen und Leerzeichen.';

  @override
  String get newProjectNameTaken =>
      'Es gibt schon einen Ordner mit diesem Namen.';

  @override
  String get newProjectNameTakenAction =>
      'Wähle einen anderen Namen oder das Projekt aus der Liste.';

  @override
  String get newProjectTooMany => 'Die Projektliste ist voll.';

  @override
  String get newProjectTooManyAction =>
      'Entferne einige auf dem Computer: Totum → Projects.';

  @override
  String get newProjectFailed =>
      'Der Computer konnte den Ordner nicht erstellen.';

  @override
  String get newProjectFailedAction =>
      'Versuche es erneut oder wähle einen anderen Namen.';

  @override
  String get newProjectUnknown =>
      'Der Computer hat nicht geantwortet: Vielleicht gibt es das Projekt, vielleicht nicht.';

  @override
  String get newProjectUnknownAction =>
      'Es wurde keine Arbeit gestartet. Sieh in der Liste nach, bevor du es erneut versuchst.';

  @override
  String get messageFolderNotSeenTitle =>
      'Dieser Agent kann in diesem Ordner nicht arbeiten.';

  @override
  String get messageFolderNotSeenAction =>
      'Wähle einen anderen Agenten oder ein anderes Projekt.';

  @override
  String get reopenToSee =>
      'Wenn dieser Chat auf deinem Computer geöffnet ist, öffne ihn dort neu, um zu sehen, was du hier schreibst.';

  @override
  String get statusBackground => 'Arbeitet im Hintergrund';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Aufgaben laufen noch: Danach geht es von selbst weiter. Du kannst inzwischen schreiben.',
      one:
          'Eine Aufgabe läuft noch: Danach geht es von selbst weiter. Du kannst inzwischen schreiben.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay =>
      'Wenn es ein absichtlich laufendes Programm ist, etwa ein Server, ist die Arbeit schon fertig.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Programme, etwa Server, laufen noch.',
      one: 'Ein Programm, etwa ein Server, läuft noch.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent macht zur festgelegten Zeit von selbst weiter.';
  }

  @override
  String passageStays(String agent) {
    return 'Er bleibt auch in der App $agent. Warte am Computer mit dem Schreiben, bis er fertig ist.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent zeigt ihn nicht auch in der eigenen App an: Er läuft nur in Totum weiter.';
  }

  @override
  String modeFullAccess(String agent) {
    return 'Am Computer hat $agent vollen Zugriff: Dieser Modus wird nicht in Totum übernommen.';
  }

  @override
  String get interruptThereDetail =>
      'Die laufende Arbeit hält an, auch im Fenster auf dem Computer. Was schon erledigt ist, bleibt.';

  @override
  String passageLeaves(String agent) {
    return 'In der App $agent auf deinem Handy kannst du ihn dann nicht mehr nutzen: Damit er dort wieder da ist, öffne ihn in der App auf dem Computer und schalte die Fernsteuerung wieder ein.';
  }

  @override
  String get modeOnComputer => 'Modus: der vom Computer';

  @override
  String modeTitle(String agent) {
    return 'Wie viel darf $agent tun, ohne dich zu fragen?';
  }

  @override
  String get queuedHeld => 'Eine Nachricht wartet schon';

  @override
  String modeNow(String mode) {
    return 'Modus: $mode';
  }

  @override
  String get modePlans => 'Nur Pläne';

  @override
  String get modePlansDetail => 'Bereitet einen Plan vor und ändert nichts.';

  @override
  String get modeAsks => 'Fragt zuerst';

  @override
  String get modeAsksDetail => 'Fragt wie gewohnt nach Berechtigungen.';

  @override
  String get modeEdits => 'Bearbeitet Dateien';

  @override
  String get modeEditsDetail =>
      'Bearbeitet Dateien ohne Rückfrage; fragt bei allem anderen.';

  @override
  String get modeAutomatic => 'Automatisch';

  @override
  String get modeAutomaticDetail =>
      'Macht allein weiter und fragt, wenn etwas riskant wirkt.';

  @override
  String get modeOther => 'Ein anderer';

  @override
  String get modeCodexEdits => 'Genehmigung anfordern';

  @override
  String get modeCodexEditsDetail =>
      'Schreibt im Arbeitsordner, ohne dich zu fragen; für alles andere fragt er.';

  @override
  String get modeCodexAsks => 'Fragt vor jeder Änderung';

  @override
  String get modeCodexAsksDetail =>
      'Liest selbstständig; fragt dich, bevor er Dateien ändert.';

  @override
  String get modeUnknown => 'Modus: nicht erkannt';

  @override
  String get queuedTakeBack => 'Text zurückholen';

  @override
  String get modeFull => 'Voller Zugriff';

  @override
  String get modeUncertain =>
      'Ich weiß nicht sicher, welcher Modus am Computer galt: Zur Vorsicht nutze ich den strengsten.';

  @override
  String get modeUnreadable =>
      'Ich erkenne den am Computer gewählten Modus nicht.';

  @override
  String get modeUnreadableChoose =>
      'Wähle hier einen aus oder schreib am Computer.';

  @override
  String get modeUnreadableElsewhere => 'Schreib am Computer.';

  @override
  String modeLowered(String agent) {
    return 'Auf dem Computer hat $agent nach keiner Berechtigung gefragt. Dieser Modus geht nicht nach Totum über: Jetzt wird gefragt.';
  }

  @override
  String get modeWider =>
      'Um mehr zu erlauben, brauchst du Fingerabdruck oder Gesicht.';

  @override
  String get passageGo => 'In Totum weitermachen';

  @override
  String get passageWait => 'Warten lassen';

  @override
  String get passageReady =>
      'Auf deinem Computer geöffnet. Wenn du schreibst, wird er dort geschlossen und geht hier weiter: Es ist derselbe Chat.';

  @override
  String get passageFirstTime =>
      'Solange du ihn von hier nutzt, schreib nicht auch dort. Wenn du ihn auf dem Computer wieder öffnest, gibt Totum ihn frei.';

  @override
  String passageBusy(String agent) {
    return 'Geht los, sobald $agent am Computer fertig ist.';
  }

  @override
  String get passageOpen =>
      'Auf deinem Computer geöffnet: Die Nachricht geht von selbst los, sobald es möglich ist. Solange der Chat dort offen ist, musst du Freigaben und Stopp eventuell am Computer geben.';

  @override
  String get passageWaiting =>
      'Wartet: Die Nachricht geht von selbst los, sobald du diesen Chat auf dem Computer schließt.';

  @override
  String passageFollowed(String agent) {
    return 'In der $agent-App geöffnet: Schreib dort. Hier verfolgst du sie und beantwortest Berechtigungen.';
  }

  @override
  String openOtherApp(String agent) {
    return '$agent öffnen';
  }

  @override
  String get passageLost =>
      'Deine Nachricht wurde nicht gesendet. Wenn du sie noch brauchst, sende sie erneut.';

  @override
  String get passageFailedTitle => 'Nicht zu Totum gewechselt';

  @override
  String get passageFailedAction =>
      'Der Chat ist auf deinem Computer noch geöffnet, wie vorher. Die Nachricht steht wieder im Feld: Versuche es erneut oder schließe den Chat dort.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent liest das als Vorschlag: Es zählt nicht als dein Ja.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent schlägt vor, wie es weitergeht';
  }

  @override
  String get nextStepPick =>
      'Tippe auf eine, um sie in die Nachricht zu setzen: Du liest sie vor dem Senden noch einmal.';

  @override
  String get nextStepElsewhere => 'Im Moment kannst du nur am Computer wählen.';

  @override
  String get messageProgramMissingTitle =>
      'Das Programm dieses Agenten ist nicht mehr auf dem Computer.';

  @override
  String get messageProgramMissingAction =>
      'Installiere es erneut auf dem Computer oder wähle einen anderen Agenten.';

  @override
  String signInNeededTitle(String agent) {
    return '$agent ist auf dem Computer nicht mit deinem Konto verbunden.';
  }

  @override
  String signInWithCommand(String command) {
    return 'Öffne am Computer das Terminal, gib $command ein und folge den Schritten, dann versuche es erneut. Die Anmeldung in der App des Agenten zählt hier nicht.';
  }

  @override
  String get someAgent => 'Der Agent';

  @override
  String signInAgain(String agent) {
    return 'Das sieht nach einem Anmeldeproblem aus: Melde dich am Computer erneut bei $agent an und versuche es noch einmal.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'Wenn $agent auf dem Computer geschlossen ist, startet es von selbst.';
  }

  @override
  String get hintComputerAsleep =>
      'Wenn der Computer im Ruhezustand oder aus ist, lässt er sich von hier nicht wecken. Dein Text bleibt erhalten.';

  @override
  String get hintUpdatesItself =>
      'Sobald das erledigt ist, aktualisiert sich diese Seite von selbst. Dein Text bleibt erhalten.';

  @override
  String get newDeviceTitle => 'Ein neues Gerät kann deine Agenten steuern';

  @override
  String newDeviceBody(String names) {
    return '$names ist jetzt mit deinem Computer gekoppelt. Warst du das nicht? Öffne Totum am Computer und widerrufe es.';
  }

  @override
  String get newDeviceKnown => 'Das war ich';

  @override
  String outboxAsleep(String computer) {
    return '$computer schläft oder ist offline: Die Nachricht geht raus, sobald er zurück ist und Totum geöffnet ist.';
  }

  @override
  String outboxNext(String agent) {
    return 'Sie geht raus, sobald $agent sie lesen kann.';
  }

  @override
  String outboxUnsure(String computer) {
    return 'Gesendet, aber vielleicht nicht angekommen: Totum fragt $computer, sobald er zurück ist.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer antwortet nicht: Was du schreibst, wartet hier und geht raus, sobald er zurück ist.';
  }

  @override
  String get outboxExpiredTitle =>
      'Eine Nachricht hat zu lange gewartet und wurde nicht gesendet.';

  @override
  String get outboxExpiredAction =>
      'Der Text steht wieder im Feld: Lies ihn noch einmal und sende ihn, wenn du ihn noch brauchst.';

  @override
  String get outboxFullTitle => 'Es warten schon zu viele Nachrichten.';

  @override
  String get outboxFullAction =>
      'Brich eine ab oder warte, bis der Computer zurück ist.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nachrichten warten auf $computer',
      one: 'Eine Nachricht wartet auf $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'Wartet auf dich: $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'Wartet auf dich: $count, vielleicht $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'Wartet vielleicht auf dich: $maybe';
  }

  @override
  String get nothingWaits => 'Nichts wartet auf dich';

  @override
  String get nothingWaitsDetail =>
      'Wenn ein Agent dich braucht, findest du es hier.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufträge sind beiseitegelegt.',
      one: 'Ein Auftrag ist beiseitegelegt.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => 'In Arbeit und fertig';

  @override
  String get actionWriteOther => 'Etwas anderes schreiben';

  @override
  String actionSeeAnswers(int count) {
    return 'Alle ansehen ($count)';
  }

  @override
  String answerSent(String answer) {
    return 'Gesendet: $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code, $count Zeilen',
      one: 'Code, $count Zeile',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'Ohne Computer ausprobieren';

  @override
  String get demoStrip => 'Beispieldaten';

  @override
  String get demoExit => 'Beenden';

  @override
  String get demoNote =>
      'Hier ist nichts echt und nichts wird gespeichert. Um deine Agenten zu nutzen, beende den Test und kopple deinen Computer.';

  @override
  String get demoComputer => 'Beispielcomputer';

  @override
  String get demoDeployTitle => 'Neue Öffnungszeiten veröffentlichen';

  @override
  String get demoDeployAsk =>
      'Samstags schließen wir jetzt um 13 Uhr. Aktualisiere die Website.';

  @override
  String get demoDeploySaid =>
      'Ich habe die Zeiten auf der Kontaktseite und in der Fußzeile geändert. Jetzt fehlt nur noch das Veröffentlichen.';

  @override
  String get demoDeployWhy =>
      'Stellt die aktualisierte Seite online, wo alle sie sehen.';

  @override
  String get demoDeployDone =>
      'Erledigt: Die neuen Zeiten sind online. Ich habe die Seite auch auf einem Telefon geprüft.';

  @override
  String get demoDeployRefused =>
      'In Ordnung, ich veröffentliche nichts. Die Änderung ist bereit, wann immer du willst.';

  @override
  String get demoSearchTitle => 'Rezepte nach Zutaten suchen';

  @override
  String get demoSearchAsk =>
      'Lass die Leute Rezepte nach dem suchen, was sie im Kühlschrank haben.';

  @override
  String get demoSearchQuestion =>
      'Soll ich auch Rezepte zeigen, bei denen eine Zutat fehlt?';

  @override
  String get demoSearchYes => 'Ja, am Ende der Liste';

  @override
  String get demoSearchNo => 'Nein, nur vollständige';

  @override
  String get demoSearchDone =>
      'Die Suche ist fertig und folgt deiner Wahl. Ich habe sie mit 12 Rezepten getestet und sie findet die richtigen.';

  @override
  String get demoTestsTitle => 'Gieß-Erinnerungen testen';

  @override
  String get demoTestsAsk => 'Schreib Tests für die Gieß-Erinnerungen.';

  @override
  String get demoTestsSaid =>
      'Ich beginne mit den Pflanzen, die täglich Wasser brauchen, dann kommen die wöchentlichen.';

  @override
  String get demoPhotosTitle => 'Die Fotoseite beschleunigen';

  @override
  String get demoPhotosAsk =>
      'Die Fotoseite öffnet sich langsam. Kannst du das beheben?';

  @override
  String get demoPhotosDone =>
      'Die Seite öffnet sich jetzt in weniger als einer Sekunde, vorher waren es vier. Die Fotos waren viel größer als nötig, ich habe sie verkleinert. Sie sehen genauso aus.';

  @override
  String get demoReply =>
      'Das ist eine Beispielantwort. Mit deinem Computer würdest du hier die deines Agenten lesen.';
}
