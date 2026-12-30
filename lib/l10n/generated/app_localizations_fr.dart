// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionClose => 'Fermer';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionDone => 'Terminé';

  @override
  String get actionApprove => 'Autoriser';

  @override
  String get actionReject => 'Refuser';

  @override
  String get actionReply => 'Répondre';

  @override
  String get actionSend => 'Envoyer';

  @override
  String get actionDetails => 'Détails';

  @override
  String get actionOpen => 'Ouvrir';

  @override
  String get actionBack => 'Retour';

  @override
  String get actionPairComputer => 'Associer un ordinateur';

  @override
  String get actionPairAgain => 'Réassocier';

  @override
  String get actionForgetComputer => 'Oublier cet ordinateur';

  @override
  String get actionForget => 'Oublier';

  @override
  String get actionRemoveAndPairAgain => 'Supprimer et réassocier';

  @override
  String get actionOpenSession => 'Ouvrir la session';

  @override
  String get actionCheckAgain => 'Consulter';

  @override
  String get actionOpenSettings => 'Ouvrir les réglages';

  @override
  String get actionTypeWithKeyboard => 'Saisir au clavier';

  @override
  String get actionEnableNotifications => 'Activer les notifications';

  @override
  String get actionOpenSystemSettings => 'Ouvrir les réglages du système';

  @override
  String get statusWorking => 'Au travail';

  @override
  String get statusApproval => 'Demande la permission';

  @override
  String get statusInput => 'Réponse';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get statusAsks => 'Vous demande';

  @override
  String get statusFinished => 'Terminé';

  @override
  String get statusError => 'S\'est arrêté';

  @override
  String get statusPaused => 'En pause';

  @override
  String get statusOffline => 'Inconnu';

  @override
  String get stateUnknown => 'État inconnu';

  @override
  String get filtersTitle => 'Filtres';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count t’attendent',
      one: '$count t’attend',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'Aucune session pour le moment.';

  @override
  String get emptySessionsWillAppear =>
      'Les sessions de tes agents apparaîtront ici.';

  @override
  String get replyToSession => 'Répondre à une session';

  @override
  String updatedWithTimeState(String time, String state) {
    return 'Actualisé $time · $state';
  }

  @override
  String updatedState(String state) {
    return 'Actualisé · $state';
  }

  @override
  String get reconnectingLower => 'reconnexion…';

  @override
  String get connectionClosedLower => 'connexion fermée';

  @override
  String get loadingSessions => 'Chargement des sessions…';

  @override
  String get semanticBrandSettings => 'Totum : réglages';

  @override
  String get semanticSettings => 'Réglages';

  @override
  String get semanticNewTask => 'Nouvelle tâche';

  @override
  String get semanticRetryConnection => 'Réessayer la connexion';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes t’attendent',
      one: '$count demande t’attend',
    );
    return 'Réglages. $_temp0';
  }

  @override
  String get semanticNext => 'Suivante';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. Actualisé $updated';
  }

  @override
  String get semanticCloseSheet => 'Fermer';

  @override
  String get semanticCloseDetails => 'Fermer les détails';

  @override
  String get semanticBackToCover => 'Retour à la Cover';

  @override
  String get semanticDictateReply => 'Dicter la réponse';

  @override
  String get semanticSendReply => 'Envoyer la réponse';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind : $text';
  }

  @override
  String get semanticHideTechnicalDetails => 'Masquer les détails techniques';

  @override
  String get semanticShowTechnicalDetails => 'Afficher les détails techniques';

  @override
  String get semanticCloseStartNotice => 'Fermer l’avis de démarrage';

  @override
  String semanticMode(String mode) {
    return 'Mode $mode';
  }

  @override
  String get semanticEndListening => 'Arrêter l’écoute';

  @override
  String get semanticCancelConfirmation => 'Annuler la confirmation';

  @override
  String get connectionLive => 'Connecté';

  @override
  String get connectionReconnecting => 'Reconnexion…';

  @override
  String get connectionConnecting => 'Connexion…';

  @override
  String get connectionUpdating => 'Actualisation…';

  @override
  String get connectionSyncing => 'Synchronisation…';

  @override
  String get connectionClosedLabel => 'Connexion fermée';

  @override
  String get accessRevokedLabel => 'Accès révoqué';

  @override
  String get computerChangedLabel => 'Ordinateur changé';

  @override
  String get outdatedLabel => 'À mettre à jour';

  @override
  String get phoneKeysLostLabel => 'Clés du téléphone perdues';

  @override
  String get noComputerPaired => 'Aucun ordinateur associé';

  @override
  String get computerGeneric => 'l’ordinateur';

  @override
  String get computerFallbackName => 'Ordinateur';

  @override
  String get computerShortGeneric => 'ordinateur';

  @override
  String unreachableTitle(String computer) {
    return 'Impossible de joindre $computer.';
  }

  @override
  String get unreachableDetail =>
      'Vérifie que l’ordinateur est allumé, que Totum est en cours d’exécution et que le téléphone et l’ordinateur sont sur le même réseau.';

  @override
  String get unreachableCompactDetail =>
      'Vérifie qu’il est allumé, que Totum tourne et qu’il est sur le même réseau.';

  @override
  String get unreachableTipOn => 'L’ordinateur est allumé';

  @override
  String get unreachableTipRunning => 'Totum est en cours d’exécution';

  @override
  String get unreachableTipNetwork =>
      'Le téléphone et l’ordinateur sont sur le même réseau';

  @override
  String get unreachableAwayDetail => 'Tu n’es pas chez toi ? Active le VPN.';

  @override
  String get unreachableTipVpn =>
      'Le téléphone est sur le même réseau, ou avec le VPN activé';

  @override
  String get connectionLiveAway => 'Connecté · via le pont';

  @override
  String get connectionSearchingAway =>
      'Recherche de l’ordinateur hors de chez toi…';

  @override
  String get awayUnreachableDetail =>
      'Le pont ne répond pas : vérifie ta connexion, ou que ton serveur est allumé.';

  @override
  String get awayRefusedDetail =>
      'Le pont ne reconnaît plus ce téléphone : ouvre Totum une fois à la maison, il se renouvelle tout seul.';

  @override
  String get awayMissingDetail =>
      'Pas de réponse hors de chez toi : l’ordinateur est éteint, en veille ou hors ligne.';

  @override
  String get unreachableTipAwake => 'L’ordinateur est réveillé et en ligne';

  @override
  String get unreachableTipAway =>
      'Hors de chez toi : choisis comment dans Totum sur l\'ordinateur, puis ouvre l\'app à la maison';

  @override
  String get awayTitle => 'Hors de chez toi';

  @override
  String awayDetail(String bridge) {
    return 'Si le téléphone n\'est pas sur le même réseau que l\'ordinateur, ça passe par $bridge, choisi sur l\'ordinateur. Sur le même réseau, la connexion est directe.';
  }

  @override
  String get awayNeedsComputer =>
      'Pour l\'utiliser hors de chez toi, choisis comment dans Totum sur l\'ordinateur : Réglages, « Hors de chez toi ». Puis ouvre l\'app ici, à la maison.';

  @override
  String get awayTest => 'Tester la connexion hors de chez toi';

  @override
  String get awayTry => 'Tester';

  @override
  String get awayTestHint => 'Cherche l’ordinateur sans passer par ton réseau.';

  @override
  String get awayTesting =>
      'Recherche de l’ordinateur… cela peut prendre une minute.';

  @override
  String awayTestWorks(int seconds) {
    return 'Ça marche : connecté en $seconds s.';
  }

  @override
  String get awayTestMissing =>
      'L’ordinateur ne répond pas : vérifie qu’il est réveillé, en ligne et que « Hors de chez toi » est activé.';

  @override
  String connectionClosedWithComputer(String computer) {
    return 'La connexion avec $computer est fermée.';
  }

  @override
  String get connectionClosedGeneric =>
      'La connexion avec l’ordinateur est fermée.';

  @override
  String get connectionClosedDetail =>
      'L’ordinateur a envoyé des données que cette version de l’app ne sait pas lire. Mets à jour l’app ou Totum sur l’ordinateur, puis réessaie.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer n’autorise plus ce téléphone.';
  }

  @override
  String get noLongerAuthorizesGeneric =>
      'L’ordinateur n’autorise plus ce téléphone.';

  @override
  String get pairAgainToContinue =>
      'Réassocie le téléphone pour continuer à l’utiliser.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer a changé d’identité.';
  }

  @override
  String get computerChangedIdentityGeneric =>
      'L’ordinateur associé a changé d’identité.';

  @override
  String get computerChangedDetail =>
      'Cela peut arriver après une réinstallation de Totum. Réassocie le téléphone.';

  @override
  String get versionIncompatibleTitle => 'Version incompatible.';

  @override
  String get updateAndRetryDetail =>
      'Mets à jour l’app sur le téléphone ou Totum sur l’ordinateur, puis réessaie.';

  @override
  String get outdatedTipApp => 'Mettre à jour l’app sur le téléphone';

  @override
  String get outdatedTipTotum => 'Mettre à jour Totum sur l’ordinateur';

  @override
  String get identityLostTitle => 'Les clés de ce téléphone ont été perdues.';

  @override
  String get identityLostDetail =>
      'Cela peut arriver après une restauration ou un effacement des données. Réassocie l’ordinateur : l’association précédente sera supprimée.';

  @override
  String get resyncComputerRestarted =>
      'Ordinateur redémarré : liste rechargée.';

  @override
  String get resyncPermissionsUpdated =>
      'Les autorisations de ce téléphone ont été mises à jour.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer s’est mis en veille à $time';
  }

  @override
  String get computerAsleepDetail =>
      'Les agents sont à l’arrêt jusqu’à son réveil. On ne peut pas le réveiller d’ici.';

  @override
  String get computerDataNotSavedNoSpace =>
      'Totum s’est mis à jour sur l’ordinateur et fonctionne, mais le disque n’avait pas assez de place pour copier les données. Libère de l’espace : il réessaiera au prochain démarrage.';

  @override
  String get computerDataNotSaved =>
      'Totum s’est mis à jour sur l’ordinateur et fonctionne, mais la copie des données a échoué. Il réessaiera au prochain démarrage.';

  @override
  String get computerLowBattery =>
      'L’ordinateur a peu de batterie : il peut se mettre en veille et arrêter les agents. Branche-le sur secteur.';

  @override
  String get computerAsleepWhileWorking =>
      'L’ordinateur s’est mis en veille pendant qu’un agent travaillait. Il reprend quand tu le réveilles.';

  @override
  String get accessNotGranted =>
      'L’ordinateur n’a pas encore donné accès à ce téléphone. Sur l’ordinateur : Totum → Connexions → Modifier les permissions.';

  @override
  String get resyncHistoryReset => 'Historique réinitialisé : liste rechargée.';

  @override
  String get resyncIdleTooLong =>
      'Connexion inactive trop longtemps : liste rechargée.';

  @override
  String get timeNow => 'à l’instant';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
    );
    return 'il y a $_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h',
    );
    return 'il y a $_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count j',
    );
    return 'il y a $_temp0';
  }

  @override
  String get timeOverAWeekAgo => 'il y a plus d’une semaine';

  @override
  String get riskHigh => 'Risque élevé';

  @override
  String get riskMedium => 'Risque moyen';

  @override
  String get riskLow => 'Risque faible';

  @override
  String get riskHighLower => 'risque élevé';

  @override
  String get riskMediumLower => 'risque moyen';

  @override
  String get riskLowLower => 'risque faible';

  @override
  String get cannotDecideHere =>
      'Tu ne peux plus décider d’ici : continue sur l’ordinateur.';

  @override
  String get agentNotAwaitingReply =>
      'L’agent n’attend pas de réponse pour le moment.';

  @override
  String get workingIndicator => 'En train de travailler…';

  @override
  String get timelineYou => 'Toi';

  @override
  String get timelineRequestKind => 'Demande';

  @override
  String get timelineResultKind => 'Résultat';

  @override
  String get timelineWarningKind => 'Avis';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => 'État invérifiable';

  @override
  String get taskSessionUnreachable => 'Session plus accessible';

  @override
  String get taskSessionCancelled => 'Session annulée';

  @override
  String get taskSessionFailed => 'Session terminée avec des erreurs';

  @override
  String get taskSessionEnded => 'Session terminée';

  @override
  String get taskAgentReportedError => 'Arrêtée par une erreur';

  @override
  String get taskSessionPaused => 'Session en pause';

  @override
  String get taskRunning => 'En cours d’exécution';

  @override
  String get taskAwaitingApproval => 'En attente d’autorisation';

  @override
  String get taskAwaitingReply => 'En attente d’une réponse';

  @override
  String get timelineStateUnverifiable => 'État invérifiable par l’agent';

  @override
  String get timelineSessionRunning => 'Session en cours d’exécution';

  @override
  String get timelineAwaitingDecision => 'Session en attente de ta décision';

  @override
  String get timelineAwaitingReply => 'Session en attente de ta réponse';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'Demande · $risk : $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return 'Décision enregistrée : $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return 'Décision appliquée : $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return 'Décision non transmise : $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return 'Résultat non confirmé : $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'Demande expirée sans décision : $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'Totum n’est pas encore connecté à cette session : continue-la sur l’ordinateur ou rouvre-la là-bas';

  @override
  String get capabilityRuntimeUnsupported =>
      'La version de l’agent ne prend pas en charge cette action : mets-le à jour sur l’ordinateur';

  @override
  String get capabilityPreviewOff =>
      'Cette action n’est pas activée depuis le téléphone pour cet agent : fais-la sur l’ordinateur';

  @override
  String get capabilityNotImplemented =>
      'L’agent ne permet pas encore cette action depuis le téléphone : fais-la sur l’ordinateur';

  @override
  String get reasonSessionNotGranted =>
      'Ce téléphone n’a pas l’autorisation pour cette session.';

  @override
  String get reasonCannotReply =>
      'Ce téléphone ne peut pas répondre aux questions des agents.';

  @override
  String get reasonCannotAuthorize =>
      'Ce téléphone ne peut pas autoriser les actions des agents.';

  @override
  String get reasonRiskTooHigh =>
      'Risque trop élevé pour les autorisations de ce téléphone.';

  @override
  String get reasonAgentNoReplies =>
      'L’agent n’accepte pas les réponses d’ici.';

  @override
  String get reasonAgentNoDecisions =>
      'L’agent n’accepte pas les décisions d’ici.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return 'Non connecté à $computer : réouverture de la connexion, tu pourras ensuite décider.';
  }

  @override
  String reasonNotConnected(String computer) {
    return 'Non connecté à $computer : rétablis la connexion pour décider.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'Ouverte sur l’ordinateur, suivie par Totum';

  @override
  String get originPrepared => 'Préparée par Totum';

  @override
  String get originManaged => 'Démarrée par Totum';

  @override
  String get originEnded => 'Démarrée par Totum, désormais terminée';

  @override
  String get abilityApprove => 'Tu peux autoriser et refuser.';

  @override
  String get abilityReply => 'Tu peux répondre aux questions.';

  @override
  String get abilityOnlyObserve => 'Tu ne peux que regarder.';

  @override
  String get abilityOnlyObserveUntilConnected =>
      'Tu ne peux que regarder jusqu’au retour de la connexion.';

  @override
  String get answerOnComputer =>
      'Réponds sur l’ordinateur : d’ici, pour l’instant, tu peux seulement lire la question.';

  @override
  String get abilityNothingAsked =>
      'Elle ne demande rien pour le moment : tu vois ici où elle en est.';

  @override
  String get sectionResting => 'Autres travaux';

  @override
  String get groupNoProject => 'Sans projet';

  @override
  String activityRead(String target) {
    return 'Lit $target';
  }

  @override
  String activityEdit(String target) {
    return 'Modifie $target';
  }

  @override
  String activityExecute(String target) {
    return 'Exécute $target';
  }

  @override
  String activitySearch(String target) {
    return 'Cherche $target';
  }

  @override
  String activityFetch(String target) {
    return 'Consulte $target';
  }

  @override
  String activityDelegate(String target) {
    return 'Confie à un autre agent : $target';
  }

  @override
  String get activityRetry => 'Le modèle ne répond pas, nouvel essai';

  @override
  String activityOther(String target) {
    return 'Utilise $target';
  }

  @override
  String get questionMultiSelect => 'Plusieurs réponses possibles.';

  @override
  String get abilityFollow => 'Tu peux suivre l’activité de l’agent.';

  @override
  String get infoAgent => 'Agent';

  @override
  String get infoComputer => 'Ordinateur';

  @override
  String get infoProject => 'Projet';

  @override
  String get infoStatus => 'État';

  @override
  String get infoOrigin => 'Origine';

  @override
  String get abilitiesHeader => 'Ce que tu peux faire d’ici';

  @override
  String get technicalDetailsTitle => 'Détails techniques';

  @override
  String get capabilitiesPresent => 'Capacités disponibles';

  @override
  String get capabilitiesMissing => 'Capacités absentes';

  @override
  String get techSession => 'Session';

  @override
  String get techProduct => 'Produit';

  @override
  String get techProject => 'Projet';

  @override
  String get techMode => 'Mode';

  @override
  String get techState => 'État';

  @override
  String get techRevision => 'Révision';

  @override
  String get techConversation => 'Conversation';

  @override
  String get techExecution => 'Exécution';

  @override
  String get techRequest => 'Demande';

  @override
  String get techRequestRevision => 'Révision de la demande';

  @override
  String get techActionDigest => 'Empreinte de l’action';

  @override
  String get techRiskBasis => 'Base du risque';

  @override
  String get techNotPresent => 'absent';

  @override
  String holdToVerb(String verb) {
    return 'Maintiens pour $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'Touche encore pour $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return 'Touche deux fois pour $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return 'Confirmation explicite pour $verb';
  }

  @override
  String get semanticActivateAgainToConfirm => 'Active encore pour confirmer.';

  @override
  String get semanticTwoActivationsHint =>
      'Deux activations pour confirmer : la première prépare, la seconde envoie.';

  @override
  String semanticHoldHint(String verb) {
    return 'Maintiens pour $verb. Avec un lecteur d’écran, active deux fois : la première prépare la confirmation, la seconde l’envoie.';
  }

  @override
  String get alwaysAllow => 'Toujours autoriser dans cette discussion';

  @override
  String alwaysAllowFor(String agent) {
    return 'Vous autorisez cette demande et, tant que dure cette discussion, $agent ne vous demandera plus pour :';
  }

  @override
  String get verbAlways => 'toujours autoriser';

  @override
  String get verbApprove => 'autoriser';

  @override
  String get verbReject => 'refuser';

  @override
  String get verbSendReply => 'envoyer la réponse';

  @override
  String get sensitiveOperation => 'Opération sensible';

  @override
  String get startConfirmDetail =>
      'L’agent travaille dans le dossier du projet avec les autorisations par défaut. La session s’ouvre sur le téléphone dès qu’elle est créée.';

  @override
  String hintNotConnectedToHub(String computer) {
    return 'Pas de connexion à $computer : réouverture de la connexion, tu pourras ensuite démarrer.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer n’a pas répondu à la demande des projets.';
  }

  @override
  String get hintLoadingProjects =>
      'Chargement des projets où tu peux démarrer une session…';

  @override
  String get hintEmptyProjectList =>
      'Totum n\'a pas encore de projet où un agent puisse travailler. Sur l\'ordinateur, ouvre Totum → Projects et ajoute ceux qu\'il propose.';

  @override
  String get hintTruncatedProjectList =>
      'L’ordinateur a raccourci la liste : certains projets manquent.';

  @override
  String hintNoProjectForAgent(String agent) {
    return 'Aucun projet n’a $agent prêt à démarrer.';
  }

  @override
  String get semanticDictateInstruction => 'Dicter l’instruction';

  @override
  String get cannotStartNoAction =>
      'Ce téléphone ne peut pas démarrer de sessions. Sur l’ordinateur : Totum → Connexions → Modifier les permissions.';

  @override
  String get cannotStartClassTooLow =>
      'Ce téléphone ne peut pas démarrer de sessions à risque élevé, et chaque démarrage l’est. Sur l’ordinateur : Totum → Connexions → Modifier les permissions.';

  @override
  String get grantPermissionsFromComputer =>
      'Sur l’ordinateur : Totum → Connexions → Modifier les permissions.';

  @override
  String get welcomeSentence =>
      'Autorise, réponds aux agents de tes ordinateurs et démarre des sessions depuis ton téléphone.';

  @override
  String get welcomeStepInstall => 'Installe Totum sur l’ordinateur';

  @override
  String get welcomeStepPair => 'Associe ce téléphone';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get sectionComputer => 'Ordinateur';

  @override
  String get sectionTheme => 'Thème';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get sectionVersion => 'Version';

  @override
  String get versionNoAway =>
      'La connexion hors de la maison manque : fonctionne seulement sur le réseau de l\'ordinateur.';

  @override
  String get sectionDevelopment => 'Développement';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'Empreinte $fingerprint';
  }

  @override
  String get techChannelState => 'État du canal';

  @override
  String get techNone => 'aucun';

  @override
  String get techComputerFingerprint => 'Empreinte de l’ordinateur';

  @override
  String get techNotAvailable => 'indisponible';

  @override
  String get techPhoneId => 'ID du téléphone';

  @override
  String get techUnknownValue => 'inconnu';

  @override
  String get techPermissions => 'Autorisations';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return 'destinations $destinations · classe max $maxClass · types $kinds · actions $actions';
  }

  @override
  String get techCustody => 'Stockage';

  @override
  String get techCustodyUnreadable => 'illisible';

  @override
  String get techCustodyPaired =>
      'ordinateur associé, identité du téléphone présente';

  @override
  String get techCustodyIdentityLost => 'identité du téléphone perdue';

  @override
  String get techCustodyReading => 'lecture en cours';

  @override
  String get techChannel => 'Canal';

  @override
  String get techChannelValue =>
      'TLS 1.3 avec le certificat de l’ordinateur vérifié (pinning)';

  @override
  String get devOnlyInDebug =>
      'Compilation de débogage uniquement : jamais dans les versions release.';

  @override
  String get devModeNormal => 'Normal';

  @override
  String get devSimulateRequest => 'Simuler une nouvelle demande';

  @override
  String get devTestUnlock => 'Tester le déverrouillage biométrique';

  @override
  String get devUnlockTestReason => 'Test du déverrouillage biométrique';

  @override
  String get devUnlockSuccess => 'Déverrouillage réussi';

  @override
  String get devUnlockCancelled => 'Déverrouillage annulé';

  @override
  String get devUnlockUnavailable => 'Biométrie indisponible';

  @override
  String get devUnlockFailed => 'Échec du déverrouillage';

  @override
  String get forgetComputerTitle => 'Oublier cet ordinateur ?';

  @override
  String forgetComputerDetail(Object computer) {
    return 'Le téléphone cesse de recevoir les sessions de $computer et oublie ses propres clés : à la prochaine association, il se présentera comme un nouveau téléphone. Pour le retirer aussi de l’ordinateur, révoque le téléphone dans Totum → Connexions.';
  }

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get languageSystem => 'Système';

  @override
  String languageSystemInUse(String name) {
    return 'Langue du système : $name';
  }

  @override
  String get languageSystemMissing =>
      'Totum n’est pas encore disponible dans la langue de ce système : l’anglais est utilisé.';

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
      'Les notifications ne sont pas disponibles sur ce téléphone.';

  @override
  String get notificationPermissionUnknown => 'Autorisation non vérifiée.';

  @override
  String get notificationNotAskedYet =>
      'L’autorisation n’a pas encore été demandée.';

  @override
  String get notificationAskedAtFirstPairing =>
      'L’autorisation est demandée quand tu associes ton premier ordinateur.';

  @override
  String get notificationDeniedForTotum =>
      'Les notifications de Totum sont désactivées dans les réglages du téléphone.';

  @override
  String get notificationAskedWhenPairing =>
      'L’autorisation est demandée quand tu associes un ordinateur.';

  @override
  String get notificationAndroidNote =>
      'Avec un ordinateur associé, une notification permanente reste affichée, « Totum est connecté à l’ordinateur » : elle garde la connexion ouverte quand l’app est en arrière-plan.';

  @override
  String get notificationIosNote =>
      'Sur iPhone, l’avis n’arrive que tant que l’app reste active en arrière-plan : au bout d’un moment iOS la suspend et Totum ne peut plus te prévenir jusqu’à ce que tu la rouvres.';

  @override
  String get notificationIosClosedNote =>
      'Quand l’app est fermée, l’avis passe par le service de Totum et par Apple, et dit seulement qu’il y a du nouveau : ni de quel agent, ni à quel sujet. Si vous désactivez les avis, le service n’est pas utilisé.';

  @override
  String get notificationSettingsFailed =>
      'Les réglages du téléphone ne s’ouvrent pas.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions t’attendent',
      one: '$count session t’attend',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'Demandes';

  @override
  String get channelRequestsDescription =>
      'Les sessions qui attendent ta décision.';

  @override
  String get channelConnectionName => 'Connexion';

  @override
  String get channelConnectionDescription =>
      'La notification permanente qui garde ouverte la connexion à l’ordinateur en arrière-plan.';

  @override
  String get connectionNotificationBody => 'Totum est connecté à l’ordinateur';

  @override
  String get pairingIntro =>
      'Ouvre Totum sur l’ordinateur et lance l’association : il te montrera un code à scanner ou à saisir.';

  @override
  String get pairingScanQr => 'Scanner le code QR';

  @override
  String get pairingEnterShortCode => 'Saisir le code court';

  @override
  String get pairingScanPrompt =>
      'Pointe la caméra vers le code QR affiché par l’ordinateur.';

  @override
  String get pairingManualIntro =>
      'L’ordinateur affiche une adresse et un code à six chiffres.';

  @override
  String get pairingAddressLabel => 'Adresse de l’ordinateur';

  @override
  String get pairingCodeLabel => 'Code court';

  @override
  String get pairingStart => 'Lancer l’association';

  @override
  String get pairingVerificationCode => 'Code de vérification';

  @override
  String get pairingCompareCode =>
      'Compare ce code avec celui affiché par l’ordinateur.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return 'Tentatives utilisées : $used sur $total.';
  }

  @override
  String get pairingAwaitingComputer => 'En attente de l’ordinateur…';

  @override
  String get pairingSendingRequest => 'Envoi de la demande à l’ordinateur…';

  @override
  String get pairingVerifyingComputer => 'Vérification de l’ordinateur…';

  @override
  String get pairingConfirmOnComputer =>
      'Confirme sur l’ordinateur : attende le résultat.';

  @override
  String get pairingInterrupted => 'Association interrompue.';

  @override
  String get pairingConfirmedNotSaved =>
      'L’ordinateur a confirmé, mais l’association n’a pas été enregistrée : réessaie.';

  @override
  String get pairingWaitingForComputer =>
      'Associé, en attente de la confirmation de l’ordinateur…';

  @override
  String pairingConnectedTo(String computer) {
    return 'Connecté à $computer.';
  }

  @override
  String get pairingFirstContactFailedTitle =>
      'L’ordinateur n’a pas encore répondu.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'L’association est enregistrée. Vérifie que $computer est allumé et sur le même réseau, puis réessaie.';
  }

  @override
  String get removePreviousPairingTitle =>
      'Supprimer l’association précédente ?';

  @override
  String get pairingIdentityLostDetail =>
      'Pour réassocier l’ordinateur, il faut supprimer l’association précédente : ses clés ne servent plus.';

  @override
  String get pairingInvalidCode =>
      'Le code n’est pas valide : vérifie-le sur l’ordinateur.';

  @override
  String get pairingInvalidQr =>
      'Le code QR n’est pas valide ou appartient à un autre ordinateur.';

  @override
  String get pairingInvalidAddress =>
      'L’adresse de l’ordinateur n’est pas valide.';

  @override
  String get pairingAskNewCode =>
      'Le code n’est pas valide : demande-en un nouveau à l’ordinateur.';

  @override
  String get pairingExpired =>
      'Le code a expiré : demande-en un nouveau à l’ordinateur et réessaie.';

  @override
  String get pairingCancelled =>
      'L’ordinateur a annulé l’association. Aucun ordinateur n’a été associé : tu peux réessayer.';

  @override
  String get pairingAttemptsExhausted =>
      'Tentatives épuisées : demande un nouveau code à l’ordinateur.';

  @override
  String get pairingInvalidMessage =>
      'L’ordinateur a envoyé un message non valide : réessaie l’association.';

  @override
  String get pairingUnexpectedMessage =>
      'L’ordinateur a envoyé un message inattendu : réessaie l’association.';

  @override
  String get pairingUnsupportedSchema =>
      'Version incompatible : mets à jour l’app ou Totum sur l’ordinateur.';

  @override
  String get pairingConfirmationFailed =>
      'La confirmation de l’ordinateur n’est pas valide : réessaie l’association.';

  @override
  String get pairingChannelRejected =>
      'Le canal sécurisé a rejeté un message : réessaie l’association.';

  @override
  String get pairingInvalidData =>
      'Les données reçues de l’ordinateur ne sont pas valides : réessaie l’association.';

  @override
  String get pairingVerificationMismatch =>
      'Le code de vérification ne correspond pas : compare-le avec celui affiché par l’ordinateur.';

  @override
  String get pairingOutcomeMismatch =>
      'Le résultat de l’association n’est pas vérifiable : réessaie.';

  @override
  String get pairingInvalidState =>
      'L’association est dans un état inattendu : réessaie.';

  @override
  String get pairingChannelUnavailable =>
      'L’ordinateur n’a pas indiqué au téléphone comment se connecter. Mets à jour et rouvre Totum sur l’ordinateur, puis affiche un nouveau code.';

  @override
  String get pairingConnectionLost =>
      'La connexion avec l’ordinateur a été interrompue : réessaie l’association.';

  @override
  String get pairingMessageTooLarge =>
      'L’ordinateur a envoyé un message trop volumineux : réessaie l’association.';

  @override
  String get pairingUnreachable =>
      'L’ordinateur est injoignable. Vérifie que le téléphone et l’ordinateur sont sur le même réseau, par exemple le même Wi-Fi, et réessaie.';

  @override
  String get pairingIdentityNewerApp =>
      'Les données enregistrées utilisent une version plus récente que cette app : mets-la à jour.';

  @override
  String get pairingIdentityUnreadable =>
      'Les données enregistrées sur ce téléphone sont illisibles.';

  @override
  String get pairingFailed => 'L’association a échoué : réessaie.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'Ce téléphone est déjà associé à $computer. Révoque-le dans Totum → Connexions et réessaie.';
  }

  @override
  String get messageStartNeedsConfirmationTitle =>
      'Ce démarrage demande une confirmation explicite.';

  @override
  String get messageActionNeedsConfirmationTitle =>
      'Cette action demande une confirmation explicite.';

  @override
  String get messageHoldConfirmAction =>
      'Maintiens le bouton de confirmation jusqu’au bout.';

  @override
  String get messageRequestChangedTitle => 'La demande a changé entre-temps.';

  @override
  String get messageRequestChangedAction =>
      'Relis la version à jour et décide à nouveau.';

  @override
  String get messageRequestUpdatedTitle => 'La demande a été mise à jour.';

  @override
  String get messageRequestUpdatedAction =>
      'Attends la mise à jour et décide à nouveau.';

  @override
  String get messageAlreadyResolvedTitle => 'Demande déjà close.';

  @override
  String get messageAlreadyResolvedAction =>
      'Elle a été décidée ailleurs, par exemple depuis l’ordinateur. Il n’y a rien à faire.';

  @override
  String get messageRequestExpiredTitle => 'Demande expirée.';

  @override
  String get messageRequestExpiredAction =>
      'Elle ne peut plus être décidée d’ici : vérifie sur l’ordinateur si elle est toujours nécessaire.';

  @override
  String get messageStartUnsupportedTitle =>
      'L’agent ne peut pas démarrer de sessions à distance.';

  @override
  String get messageActionUnsupportedTitle =>
      'Cette action n’est pas disponible pour cette session.';

  @override
  String get messageStartFromComputerAction =>
      'Démarre la session depuis l’ordinateur.';

  @override
  String get messageContinueFromComputerAction =>
      'Continue depuis l’ordinateur.';

  @override
  String get messageNoAgentReadyTitle => 'Aucun agent n’est prêt à démarrer.';

  @override
  String get messageNoAgentReadyAction =>
      'Réessaie plus tard ou vérifie l’agent sur l’ordinateur.';

  @override
  String get messageTargetUnavailableTitle =>
      'Session ou demande injoignable pour le moment.';

  @override
  String get messageTargetUnavailableAction =>
      'Réessaie dans un instant ; si ça ne revient pas, vérifie sur l’ordinateur.';

  @override
  String get messageProjectNotListedTitle =>
      'Le projet n’est plus dans la liste de l’ordinateur.';

  @override
  String get messageProjectNotListedAction =>
      'Rouvre « Nouvelle tâche » pour actualiser la liste, ou vérifie sur l’ordinateur.';

  @override
  String get messageProductAmbiguousTitle =>
      'Impossible de choisir quel agent démarrer d’ici.';

  @override
  String get messageOperationRejectedTitle =>
      'L’agent n’a accepté ni le dossier ni l’instruction.';

  @override
  String get messageCheckProjectAction =>
      'Vérifie le projet sur l’ordinateur et réessaie.';

  @override
  String get messageStartRejectedTitle => 'Le démarrage n’a pas été accepté.';

  @override
  String get messageStartRejectedAction =>
      'Vérifie l’agent et le projet sur l’ordinateur et réessaie.';

  @override
  String get messageCommandInvalidTitle =>
      'La commande n’est pas valide pour cette demande.';

  @override
  String get messageCommandInvalidAction => 'Relis la demande et réessaie.';

  @override
  String get messageAnotherStartTitle =>
      'Un autre démarrage est encore en cours.';

  @override
  String get messageAnotherStartAction => 'Attends son résultat et réessaie.';

  @override
  String get messageTooManyCommandsTitle => 'Trop de commandes rapprochées.';

  @override
  String get messageWaitAndRetryAction => 'Attends un instant et réessaie.';

  @override
  String get messageAgentStartFailedTitle =>
      'L’agent n’a pas réussi à démarrer la session.';

  @override
  String get messageAgentRejectedTitle =>
      'L’agent n’a pas accepté la commande.';

  @override
  String get messageCheckAgentAction =>
      'Vérifie l’agent sur l’ordinateur et réessaie.';

  @override
  String get messageProtocolTitle => 'Version du protocole incompatible.';

  @override
  String get messageUpdateAction =>
      'Mets à jour l’app ou Totum sur l’ordinateur.';

  @override
  String get messageCannotStartTitle =>
      'Ce téléphone ne peut pas démarrer de sessions.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      'Ce téléphone ne peut pas décider d’actions à risque aussi élevé.';

  @override
  String get messageAllowStartAction =>
      'Sur l’ordinateur : Totum → Connexions → Modifier les permissions, ou démarre-le depuis là-bas.';

  @override
  String get messageRaiseClassAction =>
      'Sur l’ordinateur : Totum → Connexions → Modifier les permissions, ou décide depuis là-bas.';

  @override
  String get messageNoSessionPermissionTitle =>
      'Ce téléphone n’a pas l’autorisation pour cette session.';

  @override
  String get messageNoProjectPermissionTitle =>
      'Ce téléphone n’a pas l’autorisation pour ce projet.';

  @override
  String get messageNoKindPermissionTitle =>
      'Ce téléphone ne peut pas traiter ce type de demande.';

  @override
  String get messageDecisionsSuspendedTitle =>
      'Les décisions à distance sont suspendues pour cet agent.';

  @override
  String get messageDecideFromComputerAction => 'Décide depuis l’ordinateur.';

  @override
  String get messageNoPermissionTitle =>
      'Ce téléphone n’a pas l’autorisation pour le faire.';

  @override
  String get messageDecisionAppliedTitle => 'Décision appliquée.';

  @override
  String get messageCommandCancelledTitle => 'Commande annulée.';

  @override
  String get messageNoEffectDecideAgainAction =>
      'Elle n’a eu aucun effet : si besoin, décide à nouveau.';

  @override
  String get messageOutcomeUnknownTitle => 'Résultat non confirmé.';

  @override
  String get messageCommandExpiredTitle => 'Commande expirée.';

  @override
  String get messageAgentCouldNotApplyTitle =>
      'L’agent n’a pas réussi à appliquer la décision.';

  @override
  String get messageComputerRejectedTitle =>
      'L’ordinateur a rejeté la commande.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'Réessaie ; si c’est toujours rejeté, vérifie les autorisations sur l’ordinateur.';

  @override
  String get messageStartSentTitle => 'Démarrage envoyé…';

  @override
  String get messageCommandSentTitle => 'Commande envoyée…';

  @override
  String get messageStartRegisteredTitle =>
      'Démarrage enregistré par l’ordinateur…';

  @override
  String get messageCommandRegisteredTitle =>
      'Commande enregistrée par l’ordinateur…';

  @override
  String get messageAgentCreatingSessionTitle => 'L’agent crée la session…';

  @override
  String get messageDecisionDeliveredTitle => 'Transmise à l’agent.';

  @override
  String get messageCommandDeliveredTitle => 'Commande transmise à l’agent…';

  @override
  String get messageSessionStartedTitle => 'Session démarrée.';

  @override
  String get messageStartCancelledTitle => 'Démarrage annulé.';

  @override
  String get messageStartExpiredTitle => 'Démarrage expiré.';

  @override
  String get messageAgentFailedTitle => 'Opération échouée côté agent.';

  @override
  String get messageStartRejectedByComputerTitle =>
      'Démarrage rejeté par l’ordinateur.';

  @override
  String get messageCommandRejectedByComputerTitle =>
      'Commande rejetée par l’ordinateur.';

  @override
  String get outcomeAgentNoAckCap => 'L’agent n’a pas confirmé le résultat';

  @override
  String get outcomeConnectionLostCap =>
      'La connexion avec l’agent a été interrompue';

  @override
  String get outcomeNoSignCap =>
      'L’agent n’a pas donné signe de vie avant l’échéance';

  @override
  String get outcomeUnverifiableCap => 'Le résultat n’est pas vérifiable';

  @override
  String get outcomeAgentNoAck => 'l’agent n’a pas confirmé le résultat';

  @override
  String get outcomeConnectionLost =>
      'la connexion avec l’agent a été interrompue';

  @override
  String get outcomeNoSign =>
      'l’agent n’a pas donné signe de vie avant l’échéance';

  @override
  String get outcomeUnverifiable => 'le résultat n’est pas vérifiable';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause, mais une session apparaît comme créée : vérifie-la sur l’ordinateur avant de réessayer, elle travaille peut-être déjà.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return 'Ne suppose ni succès ni échec : $reason, vérifie sur l’ordinateur avant de réessayer.';
  }

  @override
  String get messageSessionWillAppearAction =>
      'Elle apparaît dans la liste dans un instant : si tu ne la vois pas, rouvre l’app.';

  @override
  String get messageStartFailedWithSessionTitle =>
      'Échec du démarrage : la session existe mais n’a pas démarré.';

  @override
  String get messageCheckSessionAction =>
      'Vérifie-la sur l’ordinateur avant de réessayer.';

  @override
  String get messageStartFailedNoSessionTitle =>
      'Échec du démarrage : aucune session n’a été créée.';

  @override
  String get messageStartOutcomeUnknownTitle =>
      'Résultat du démarrage non confirmé.';

  @override
  String get messageComputerRestartedAction =>
      'Totum sur l’ordinateur a redémarré avant de le transmettre. Aucune session n’a été créée : réessaie.';

  @override
  String get messageNotTakenInChargeAction =>
      'L’ordinateur ne l’a pas pris en charge à temps. Aucune session n’a été créée : réessaie.';

  @override
  String get messageComputerRejectedStartTitle =>
      'L’ordinateur a rejeté le démarrage.';

  @override
  String get messageNoConnectionTitle => 'Pas de connexion à l’ordinateur.';

  @override
  String get messageCommandNotSentAction =>
      'La commande n’est pas partie : réessaie quand la connexion est revenue.';

  @override
  String get messageSendFailedTitle => 'Échec de l’envoi.';

  @override
  String get messageSendFailedAction =>
      'Le résultat est inconnu : à la reconnexion, l’app demande à l’ordinateur avant de renvoyer.';

  @override
  String get messageStartNotSentAction =>
      'Le démarrage n’est pas parti : réessaie quand la connexion est revenue.';

  @override
  String get messageExpiredInQueueTitle =>
      'Commande expirée avant d’être envoyée.';

  @override
  String get messageNeverSentAction =>
      'Elle n’a jamais été envoyée : si besoin, décide à nouveau.';

  @override
  String get messageDiscardedTitle => 'L’app a écarté la commande.';

  @override
  String get messageDiscardedAction =>
      'Quelque chose dans la commande n’est pas valide. Réessaie ; si ça se reproduit, mets l’app à jour.';

  @override
  String get messageUnlockUnavailableTitle =>
      'Déverrouillage biométrique indisponible.';

  @override
  String get messageUnlockDecideAction =>
      'Configure l’empreinte ou le visage sur le téléphone, ou décide depuis l’ordinateur. La décision n’est pas partie.';

  @override
  String get messageUnlockStartAction =>
      'Configure l’empreinte ou le visage sur le téléphone, ou démarre la session depuis l’ordinateur. Le démarrage n’est pas parti.';

  @override
  String get messageRequestClosedTitle => 'Cette demande n’est plus ouverte.';

  @override
  String get messageNothingToDecideAction =>
      'Il n’y a rien à décider : vérifie sur l’ordinateur si c’est toujours nécessaire.';

  @override
  String get messageAgentNotWaitingTitle => 'L’agent n’attend plus de réponse.';

  @override
  String get messageNothingToSendAction => 'Il n’y a rien à envoyer.';

  @override
  String get messageReplyFromComputerAction => 'Réponds depuis l’ordinateur.';

  @override
  String get messageStartInProgressTitle => 'Un démarrage est déjà en cours.';

  @override
  String get messageWaitOutcomeAction =>
      'Attends son résultat avant d’en lancer un autre.';

  @override
  String get messageStartExpiredNoReceiptTitle => 'Démarrage expiré sans reçu.';

  @override
  String get messageStoppedFollowingAction =>
      'Le client a cessé de le suivre. Pas de renvoi, pas de session confirmée : vérifie sur l’ordinateur.';

  @override
  String get messageStartNotRegisteredTitle =>
      'Démarrage expiré et non enregistré par l’ordinateur.';

  @override
  String get messageNoSessionRetryAction =>
      'Aucune session n’a été créée : réessaie.';

  @override
  String get messageStartLateTitle => 'Démarrage non confirmé.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '$seconds seconde',
    );
    return 'Aucun résultat en $_temp0 : le démarrage n’est pas confirmé. Consulte-le à nouveau ou vérifie sur l’ordinateur.';
  }

  @override
  String get sessionStartedToast =>
      'Session démarrée : touche ici pour l’ouvrir.';

  @override
  String get biometricConfirmReason => 'Confirme que c’est bien toi';

  @override
  String get dictationOnDeviceNotice =>
      'La dictée se fait sur ce téléphone : l’audio ne quitte pas l’appareil.';

  @override
  String get dictationServiceNotice =>
      'La dictée utilise le service vocal du téléphone, qui peut envoyer l’audio à Apple ou à Google.';

  @override
  String get dictationAskServiceTitle =>
      'Ce téléphone ne sait pas dicter tout seul';

  @override
  String get dictationAskServiceAction =>
      'Tu peux utiliser son service vocal : l’audio peut parvenir à Apple ou à Google.';

  @override
  String get dictationUseService => 'Utiliser le service vocal';

  @override
  String get dictationServiceSettingNote =>
      'Utile seulement si le téléphone ne sait pas dicter tout seul. L’audio peut parvenir à Apple ou à Google.';

  @override
  String get dictationNoMicrophoneTitle =>
      'Totum ne peut pas utiliser le micro.';

  @override
  String get dictationNoMicrophoneAction =>
      'Pour dicter, accorde à Totum l’accès au micro dans les réglages du téléphone (sur iPhone aussi la reconnaissance vocale), puis réessaie.';

  @override
  String get dictationNoServiceTitle =>
      'La reconnaissance vocale du téléphone n’est pas disponible.';

  @override
  String get dictationNoServiceAction =>
      'Impossible de dicter depuis ce téléphone pour le moment : écris ce que tu veux dire au clavier.';

  @override
  String get dictationNoSpeechTitle => 'Je ne t’ai pas entendu.';

  @override
  String get dictationNoSpeechAction =>
      'Rapproche-toi du micro et dicte à nouveau.';

  @override
  String get dictationNetworkTitle => 'Le service vocal n’a pas répondu.';

  @override
  String get dictationNetworkAction =>
      'Vérifie la connexion et dicte à nouveau.';

  @override
  String get dictationAudioTitle => 'Le micro n’est pas disponible.';

  @override
  String get dictationAudioAction =>
      'Une autre app l’utilise peut-être : ferme-la et dicte à nouveau.';

  @override
  String get dictationBusyTitle => 'Le service vocal est occupé.';

  @override
  String get dictationBusyAction => 'Attends un instant et dicte à nouveau.';

  @override
  String get dictationLanguageTitle =>
      'La langue n’est pas disponible pour la dictée.';

  @override
  String get dictationLanguageAction =>
      'Ajoute la langue dans les réglages du téléphone, ou écris au clavier.';

  @override
  String get dictationDisabledTitle =>
      'La reconnaissance vocale est désactivée.';

  @override
  String get dictationDisabledAction =>
      'Active-la dans les réglages du téléphone, ou écris au clavier.';

  @override
  String get dictationListenFailedTitle => 'L’écoute n’a pas démarré.';

  @override
  String get dictationListenFailedAction =>
      'Dicte à nouveau ; si ça ne démarre pas, ferme et rouvre l’app.';

  @override
  String get dictationInterruptedTitle => 'La dictée a été interrompue.';

  @override
  String get dictationInterruptedAction =>
      'Dicte à nouveau ; si ça continue, écris au clavier.';

  @override
  String get voicePreparingMicrophone => 'Préparation du micro…';

  @override
  String get voiceListeningPrompt => 'Je t’écoute : vas-y.';

  @override
  String get voiceListeningOrAsk =>
      'Je t’écoute : dis-moi ce qu’il te faut, ou demande « que fait Codex ? »';

  @override
  String get voiceSettingsFailed =>
      'Impossible d’ouvrir les réglages : ouvre-les depuis le téléphone.';

  @override
  String get permissionCamera =>
      'La caméra sert à lire le code QR d’association.';

  @override
  String get permissionFaceId =>
      'Face ID sert à déverrouiller Totum sur cet appareil.';

  @override
  String get permissionLocalNetwork =>
      'Totum utilise le réseau local pour se connecter à l’ordinateur qui exécute le daemon.';

  @override
  String get permissionMicrophone =>
      'Le micro sert à dicter à Totum tes réponses aux agents et les instructions des nouvelles tâches.';

  @override
  String get permissionSpeechRecognition =>
      'La reconnaissance vocale du téléphone transforme en texte ce que tu dictes pour les agents. Quand le téléphone le permet, ta voix ne quitte pas l’appareil.';

  @override
  String get requestChanged =>
      'La demande a changé : relis-la avant de décider.';

  @override
  String get actionCopy => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get timelineTitle => 'Historique';

  @override
  String failureUnknown(String agent) {
    return '$agent n’a pas donné la raison : regarde sur l’ordinateur.';
  }

  @override
  String get fullMessageLoading => 'Chargement de la réponse complète…';

  @override
  String get fullMessageMissing =>
      'Il manque ici la partie centrale : la réponse complète est sur l’ordinateur.';

  @override
  String get conversationLoading => 'Chargement des messages précédents…';

  @override
  String get conversationMissing =>
      'Impossible de lire les messages précédents pour le moment.';

  @override
  String get conversationPartial =>
      'L\'agent a résumé ce qui précède : ces messages ne sont plus lisibles d\'ici.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent demande une autorisation';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent attend une réponse';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent a terminé';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent s’est arrêté à cause d’une erreur';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du nouveau dans $count sessions',
      one: 'Du nouveau dans $count session',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return 'Sélectionnée. $row';
  }

  @override
  String get actionInterrupt => 'Arrêter';

  @override
  String get verbInterrupt => 'interrompre';

  @override
  String get verbSendInstruction => 'envoyer l’instruction';

  @override
  String interruptTitle(String agent) {
    return 'Interrompre $agent ?';
  }

  @override
  String get interruptDetail =>
      'Le travail en cours s’arrête là où il en est. Ce qui est fait reste.';

  @override
  String get answerAllFirst => 'Réponds d’abord à toutes les questions.';

  @override
  String get answerOther => 'Écris une autre réponse…';

  @override
  String get decideFirst => 'Approuve ou refuse d’abord la demande ouverte.';

  @override
  String get abilityInstruct => 'Tu peux lui donner une instruction.';

  @override
  String get abilityInterrupt => 'Tu peux l’interrompre.';

  @override
  String suggestToAgent(String agent) {
    return 'Suggérer à $agent';
  }

  @override
  String suggestWhenFinished(String agent) {
    return 'Disponible quand $agent aura fini sa prochaine réponse.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return 'La suggestion est partie : j’attends que $agent la reprenne.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent la lit comme une suggestion de ta part, pas comme une autorisation. Tout ce qui est déjà permis sur l’ordinateur peut être fait aussitôt.';
  }

  @override
  String autonomyEdits(String agent) {
    return 'Au dernier signal, $agent modifiait des fichiers sans te demander.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return 'Au dernier signal, $agent était en mode automatique : il peut agir sans te demander.';
  }

  @override
  String autonomyEverything(String agent) {
    return 'Au dernier signal, $agent ne demandait aucune autorisation : il peut tout faire sans te demander.';
  }

  @override
  String get suggestionSentTitle => 'Suggestion envoyée';

  @override
  String suggestionResumedTitle(String agent) {
    return 'Reprise par $agent';
  }

  @override
  String get suggestionNotDeliveredTitle => 'Suggestion non remise';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent ne l’a pas reçue et rien ne reste en attente. Tu peux l’écrire de nouveau.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return 'Envoyée, mais je ne sais pas si $agent l’a reprise';
  }

  @override
  String get suggestionUnsureAction =>
      'Regarde la session avant de la renvoyer.';

  @override
  String get verbSendSuggestion => 'envoyer la suggestion';

  @override
  String get abilitySuggest =>
      'Tu peux lui envoyer une suggestion quand il a fini de répondre.';

  @override
  String get reasonSessionGone =>
      'Totum ne voit plus cette session. Rouvre-la sur l’ordinateur pour continuer.';

  @override
  String get nothingToInterrupt =>
      'C’est déjà fini : il n’y a plus rien à interrompre.';

  @override
  String get sessionMissing =>
      'Totum ne voit plus cette session. Si elle est encore ouverte sur l’ordinateur, tu la retrouveras dans la liste.';

  @override
  String get backToList => 'Retour à la liste';

  @override
  String get pairingWrongCode =>
      'Le code ne correspond pas. Affiches-en un nouveau sur l’ordinateur et saisis-le.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent travaille encore : le message n\'est pas parti.';
  }

  @override
  String get messageAgentBusyAction =>
      'Renvoie-le quand il aura fini, ou interromps-le.';

  @override
  String agentWaits(String agent) {
    return '$agent vous attend';
  }

  @override
  String get actionHandOff => 'Confier';

  @override
  String get readWhole => 'Tout lire';

  @override
  String get onlyRefuse =>
      'Cette commande ne peut pas être affichée en entier avec certitude : elle est trop longue ou contient des caractères invisibles. D\'ici, vous pouvez seulement la refuser ; pour l\'autoriser, utilisez l\'ordinateur.';

  @override
  String get secretsCovered => 'Les secrets sont remplacés par •••.';

  @override
  String get wantsPermission => 'Demande la permission pour ceci';

  @override
  String get actionShowAll => 'Tout afficher';

  @override
  String writeWhenFinished(String agent) {
    return '$agent travaille : tu pourras lui écrire quand il aura fini.';
  }

  @override
  String get handOffTitle => 'De quoi as-tu besoin ?';

  @override
  String get handOffHint =>
      'Dis-le avec tes mots. Par exemple : une appli pour réserver les tables de mon restaurant';

  @override
  String get handOffWho => 'À qui le confier ?';

  @override
  String get handOffWhere => 'Où travaille-t-il ?';

  @override
  String handOffTo(String agent) {
    return 'Confier à $agent';
  }

  @override
  String othersCount(int count) {
    return '$count autres';
  }

  @override
  String allCount(int count) {
    return 'Tous ($count)';
  }

  @override
  String get searchHint => 'Rechercher';

  @override
  String get searchNothing => 'Aucun résultat.';

  @override
  String get searchWorks => 'Chercher un travail';

  @override
  String get searchRecent => 'Récents';

  @override
  String searchNoWorks(String words) {
    return 'Aucun travail avec « $words »';
  }

  @override
  String get passOn => 'Passer à un autre agent';

  @override
  String passOnIntro(String agent) {
    return 'Pars de cette réponse de $agent :';
  }

  @override
  String get interruptedWork =>
      'Arrêté en cours de route : le programme s\'est fermé pendant le travail.';

  @override
  String get interruptedResume =>
      'Arrêté en cours de route : le programme s\'est fermé pendant le travail. Écris pour reprendre d\'ici.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent ne peut pas prendre le message maintenant : il n\'est pas parti.';
  }

  @override
  String get messageNotTakenAction =>
      'Si la conversation est ouverte sur l\'ordinateur, ferme-la là-bas et réessaie.';

  @override
  String queuedWaiting(String agent) {
    return 'En attente : il part tout seul dès que $agent a fini.';
  }

  @override
  String get mayNeedYou =>
      'Attend peut-être une réponse de votre part sur l\'ordinateur';

  @override
  String get queuedWithdraw => 'Annuler le message';

  @override
  String get queuedLost =>
      'Votre message n’est pas parti : le travail s’est arrêté avant.';

  @override
  String queuedTooLate(String agent) {
    return 'Trop tard : $agent l’a déjà pris.';
  }

  @override
  String get queuedWithdrawn => 'Message annulé.';

  @override
  String get filterAgent => 'Agent';

  @override
  String get filterStage => 'Où ça en est';

  @override
  String get filterProject => 'Projet';

  @override
  String get filterOrder => 'Ordre';

  @override
  String get orderRecent => 'Plus récents';

  @override
  String get orderWaiting => 'Qui vous attend';

  @override
  String get phaseWaiting => 'Vous attendent';

  @override
  String get phaseWorking => 'Au travail';

  @override
  String get phaseDone => 'Terminés';

  @override
  String get phaseStopped => 'Arrêtés';

  @override
  String get filterClear => 'Effacer';

  @override
  String get filterNothing => 'Aucun travail avec ces filtres.';

  @override
  String get filterApprovals => 'À approuver';

  @override
  String get filterQuestions => 'Questions';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count travaux',
      one: '$count travail',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count travaux',
      one: 'Afficher $count travail',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres travaux vous attendent',
      one: '$count autre travail vous attend',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'Agents';

  @override
  String get sectionSecurity => 'Sécurité';

  @override
  String get sectionVoice => 'Voix';

  @override
  String get sectionLook => 'Apparence';

  @override
  String get sectionInfo => 'Informations';

  @override
  String get forgetComputerHint => 'Efface la connexion et les clés';

  @override
  String get tellAuthorization => 'Demande une autorisation';

  @override
  String get tellAnswer => 'Vous pose une question';

  @override
  String get tellFinished => 'A terminé';

  @override
  String get tellFailed => 'S\'arrête sur une erreur';

  @override
  String get quietNights => 'Silence de 22 h à 8 h';

  @override
  String get quietNightsHint => 'Seules les autorisations arrivent';

  @override
  String get confirmPermissions => 'Approuver une autorisation';

  @override
  String get confirmIfRisky => 'Empreinte si risqué';

  @override
  String get confirmAlways => 'Toujours l\'empreinte';

  @override
  String get confirmSends => 'Répondre et confier';

  @override
  String get sendsStart => 'Un toucher, empreinte pour confier';

  @override
  String get sendsNone => 'Un toucher pour tout';

  @override
  String get sendsAll => 'Empreinte pour tout';

  @override
  String get lockApp => 'Verrouiller l\'app';

  @override
  String get lockAppHint => 'Empreinte ou visage à chaque ouverture';

  @override
  String get proofUnavailable =>
      'Pour ce choix, configurez d\'abord l\'empreinte ou le visage sur le téléphone.';

  @override
  String get dictationLanguage => 'Langue de la dictée';

  @override
  String get likeTheApp => 'Comme l\'app';

  @override
  String get appLanguageLabel => 'Langue de l\'app';

  @override
  String get accentLabel => 'Couleur des boutons';

  @override
  String get accentLime => 'Vert Totum';

  @override
  String get accentBlue => 'Bleu';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentMint => 'Menthe';

  @override
  String get accentCoral => 'Corail';

  @override
  String get accentPink => 'Rose';

  @override
  String get accentNeutral => 'Neutre';

  @override
  String get agentShowWorks => 'Voir ses tâches';

  @override
  String get agentSymbol => 'Symbole';

  @override
  String get agentColor => 'Couleur';

  @override
  String get agentOwnLogo => 'Son logo';

  @override
  String get agentLookNote =>
      'Ils s\'appliquent partout où l\'agent apparaît, y compris sur l\'écran externe.';

  @override
  String get signTerminal => 'Terminal';

  @override
  String get signCode => 'Code';

  @override
  String get signBinary => 'Zéros et uns';

  @override
  String get signCursor => 'Curseur de texte';

  @override
  String get signBranch => 'Branche';

  @override
  String get signCircuits => 'Circuits';

  @override
  String get signBraces => 'Accolades';

  @override
  String get signLaptop => 'Ordinateur portable';

  @override
  String get signRobot => 'Robot';

  @override
  String get signChip => 'Puce';

  @override
  String get signAt => 'Arobase';

  @override
  String get signNetwork => 'Réseau';

  @override
  String get signDialog => 'Dialogue';

  @override
  String get signFile => 'Fichier';

  @override
  String get signFolder => 'Dossier';

  @override
  String get signWindow => 'Fenêtre';

  @override
  String get signColumns => 'Deux volets';

  @override
  String get signPullRequest => 'Proposition';

  @override
  String get signMerge => 'Fusion';

  @override
  String get signSearch => 'Recherche';

  @override
  String get signBrackets => 'Crochets';

  @override
  String get signRegex => 'Point et astérisque';

  @override
  String get signHash => 'Dièse';

  @override
  String get signBug => 'Bug';

  @override
  String get signPackage => 'Paquet';

  @override
  String get signWorkflow => 'Processus';

  @override
  String get signBlocks => 'Modules';

  @override
  String get signKeyboard => 'Clavier';

  @override
  String get signMouse => 'Souris';

  @override
  String get signDatabase => 'Base de données';

  @override
  String get signServer => 'Serveur';

  @override
  String get signCloud => 'Cloud';

  @override
  String get signWifi => 'Wi-Fi';

  @override
  String get signPlug => 'Prise';

  @override
  String get signKey => 'Clé';

  @override
  String get signMonitor => 'Écran';

  @override
  String get signPhone => 'Téléphone';

  @override
  String get signDisk => 'Disque';

  @override
  String get signRouter => 'Routeur';

  @override
  String get signGamepad => 'Manette';

  @override
  String get signBolt => 'Éclair';

  @override
  String get signCompare => 'Paire';

  @override
  String get agentLookReset => 'Rétablir';

  @override
  String get tintOrange => 'Orange';

  @override
  String get tintBrown => 'Marron';

  @override
  String get tintOlive => 'Olive';

  @override
  String get tintGreen => 'Vert';

  @override
  String get tintTeal => 'Bleu canard';

  @override
  String get tintSky => 'Bleu ciel';

  @override
  String get tintIndigo => 'Indigo';

  @override
  String get agentPicture => 'Votre image';

  @override
  String get agentPictureNote =>
      'À utiliser à la place du symbole. Elle reste sur ce téléphone.';

  @override
  String get agentPicturePick => 'Choisir';

  @override
  String get agentPictureChange => 'Changer';

  @override
  String get agentPictureFailed =>
      'Impossible d\'utiliser cette image. Essayez-en une autre.';

  @override
  String get textSizeLabel => 'Taille du texte';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeLargest => 'Maximale';

  @override
  String get privacyTitle => 'Confidentialité';

  @override
  String get privacyNote =>
      'Les conversations restent sur l’ordinateur. Seuls les messages en attente d’envoi restent ici, chiffrés, pendant 12 heures au maximum. Les notifications ne disent que quel agent.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get privacyRead => 'Lire';

  @override
  String get licenseTitle => 'Licence';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. Logiciel libre sous GNU Affero General Public License, version 3, sans aucune garantie. Code source : $source';
  }

  @override
  String get lockedTitle => 'Totum est verrouillé';

  @override
  String get actionUnlock => 'Déverrouiller';

  @override
  String get lockedHelp =>
      'Utilisez l\'empreinte ou le visage configuré sur le téléphone.';

  @override
  String get actionLater => 'Plus tard';

  @override
  String get laterHint => 'Appui long pour un rappel';

  @override
  String get actionLeave => 'Ne pas répondre';

  @override
  String get actionAwait => 'Remettre en attente';

  @override
  String get statusUnanswered => 'Sans réponse';

  @override
  String get leftUnanswered => 'Ne vous attend plus';

  @override
  String get leaveHint =>
      'Rien n\'est envoyé à l\'agent. Il revient seulement s\'il écrit du nouveau.';

  @override
  String get leftHint =>
      'Revient seulement s\'il écrit du nouveau. Vous pouvez encore répondre.';

  @override
  String get actionUndo => 'Annuler';

  @override
  String get actionBackToList => 'Remettre dans la liste';

  @override
  String get statusSetAside => 'Mis de côté';

  @override
  String statusReminder(String time) {
    return 'Rappel à $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'Rappel demain à $time';
  }

  @override
  String get backWaiting => 'De nouveau parmi ceux qui vous attendent';

  @override
  String get actionRemindMe => 'Me le rappeler';

  @override
  String reminderSet(String time) {
    return 'Je vous le rappelle à $time';
  }

  @override
  String reminderSetTomorrow(String time) {
    return 'Je vous le rappelle demain à $time';
  }

  @override
  String get remindTitle => 'Quand vous le rappeler ?';

  @override
  String get remindQuarter => 'Dans 15 minutes';

  @override
  String get remindHour => 'Dans une heure';

  @override
  String get remindTonight => 'Ce soir';

  @override
  String get remindThreeHours => 'Dans 3 heures';

  @override
  String get remindMorning => 'Ce matin';

  @override
  String get remindTomorrow => 'Demain matin';

  @override
  String remindAt(String time) {
    return 'à $time';
  }

  @override
  String get remindNoNotices =>
      'Les notifications du téléphone sont désactivées : le rappel ne se verra que dans Totum.';

  @override
  String reminderBody(String agent) {
    return 'Rappel : reprenez le travail avec $agent';
  }

  @override
  String get newProject => 'Nouveau projet';

  @override
  String get newProjectName => 'Nom du projet';

  @override
  String get newProjectHint => 'Ex. Liste de courses';

  @override
  String get newProjectNotApproved =>
      'Il n\'y a pas encore de dossier pour les nouveaux projets.';

  @override
  String get newProjectCreating => 'Création du projet sur l\'ordinateur…';

  @override
  String get newProjectOnComputerAction =>
      'Choisissez-le une fois sur l\'ordinateur : Totum → Projects.';

  @override
  String get newProjectDenied => 'Ce téléphone ne peut pas créer de projets.';

  @override
  String get newProjectFolderMissing =>
      'Le dossier des nouveaux projets n\'est plus là.';

  @override
  String get newProjectInvalidName => 'Ce nom ne convient pas pour un dossier.';

  @override
  String get newProjectInvalidNameAction =>
      'Essayez avec des lettres, des chiffres et des espaces.';

  @override
  String get newProjectNameTaken => 'Il y a déjà un dossier avec ce nom.';

  @override
  String get newProjectNameTakenAction =>
      'Choisissez un autre nom, ou ce projet dans la liste.';

  @override
  String get newProjectTooMany => 'La liste des projets est pleine.';

  @override
  String get newProjectTooManyAction =>
      'Retirez-en sur l\'ordinateur : Totum → Projects.';

  @override
  String get newProjectFailed => 'L\'ordinateur n\'a pas pu créer le dossier.';

  @override
  String get newProjectFailedAction => 'Réessayez ou choisissez un autre nom.';

  @override
  String get newProjectUnknown =>
      'L\'ordinateur n\'a pas répondu : le projet existe peut-être.';

  @override
  String get newProjectUnknownAction =>
      'Aucun travail n\'a démarré. Regardez dans la liste avant de réessayer.';

  @override
  String get messageFolderNotSeenTitle =>
      'Cet agent ne peut pas travailler dans ce dossier.';

  @override
  String get messageFolderNotSeenAction =>
      'Choisissez un autre agent ou un autre projet.';

  @override
  String get reopenToSee =>
      'Si cette discussion est ouverte sur ton ordinateur, rouvre-la là-bas pour voir ce que tu écris ici.';

  @override
  String get statusBackground => 'Au travail en arrière-plan';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tâches sont encore en cours : à la fin, le travail reprend tout seul. Tu peux écrire en attendant.',
      one:
          'Une tâche est encore en cours : à la fin, le travail reprend tout seul. Tu peux écrire en attendant.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay =>
      'Si c\'est un programme laissé allumé exprès, comme un serveur, le travail est déjà terminé.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes, comme des serveurs, sont restés allumés.',
      one: 'Un programme, comme un serveur, est resté allumé.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent reprendra tout seul à l\'heure prévue.';
  }

  @override
  String passageStays(String agent) {
    return 'Elle reste aussi dans l\'app $agent. Sur l\'ordinateur, attendez qu\'elle ait fini avant d\'y écrire.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent ne l\'affiche pas aussi dans son app : elle continue seulement dans Totum.';
  }

  @override
  String modeFullAccess(String agent) {
    return 'Sur l\'ordinateur, $agent a un accès complet : ce mode ne passe pas dans Totum.';
  }

  @override
  String get interruptThereDetail =>
      'Le travail en cours s’arrête là où il en est, y compris dans la fenêtre sur l’ordinateur. Ce qui est fait reste.';

  @override
  String passageLeaves(String agent) {
    return 'Vous ne pourrez plus l\'utiliser depuis l\'app $agent du téléphone : pour l\'y retrouver, rouvrez-la dans l\'app de l\'ordinateur et réactivez le contrôle à distance.';
  }

  @override
  String get modeOnComputer => 'Mode : celui de l\'ordinateur';

  @override
  String modeTitle(String agent) {
    return 'Que peut faire $agent sans vous demander ?';
  }

  @override
  String get queuedHeld => 'Un message est déjà en attente';

  @override
  String modeNow(String mode) {
    return 'Mode : $mode';
  }

  @override
  String get modePlans => 'Plans seulement';

  @override
  String get modePlansDetail => 'Prépare un plan et ne change rien.';

  @override
  String get modeAsks => 'Demande d\'abord';

  @override
  String get modeAsksDetail => 'Demande les autorisations comme d\'habitude.';

  @override
  String get modeEdits => 'Modifie les fichiers';

  @override
  String get modeEditsDetail =>
      'Modifie les fichiers sans vous demander ; demande pour le reste.';

  @override
  String get modeAutomatic => 'Automatique';

  @override
  String get modeAutomaticDetail =>
      'Avance seul et demande ce qui lui semble risqué.';

  @override
  String get modeOther => 'Un autre';

  @override
  String get modeCodexEdits => 'Demander l\'approbation';

  @override
  String get modeCodexEditsDetail =>
      'Écrit dans le dossier du travail sans te demander ; pour le reste, il demande.';

  @override
  String get modeCodexAsks => 'Demande avant chaque modification';

  @override
  String get modeCodexAsksDetail =>
      'Lit tout seul ; te demande avant de modifier des fichiers.';

  @override
  String get modeUnknown => 'Mode : non reconnu';

  @override
  String get queuedTakeBack => 'Reprendre le texte';

  @override
  String get modeFull => 'Accès complet';

  @override
  String get modeUncertain =>
      'Je ne sais pas avec certitude quel mode elle avait sur l\'ordinateur : par prudence, j\'utilise le plus strict.';

  @override
  String get modeUnreadable =>
      'Je ne reconnais pas le mode choisi sur l\'ordinateur.';

  @override
  String get modeUnreadableChoose =>
      'Choisissez-en un ici, ou écrivez depuis l\'ordinateur.';

  @override
  String get modeUnreadableElsewhere => 'Écrivez depuis l\'ordinateur.';

  @override
  String modeLowered(String agent) {
    return 'Sur l\'ordinateur, $agent ne demandait aucune autorisation. Ce mode ne passe pas dans Totum : maintenant il demande.';
  }

  @override
  String get modeWider =>
      'Pour lui laisser faire plus, il faut votre empreinte ou votre visage.';

  @override
  String get passageGo => 'Continuer dans Totum';

  @override
  String get passageWait => 'Mettre en attente';

  @override
  String get passageReady =>
      'Ouverte sur votre ordinateur. Si vous écrivez, elle s\'y ferme et continue ici : c\'est la même discussion.';

  @override
  String get passageFirstTime =>
      'Tant que vous l\'utilisez d\'ici, n\'écrivez pas aussi là-bas. Quand vous la rouvrez sur l\'ordinateur, Totum la libère.';

  @override
  String passageBusy(String agent) {
    return 'Part dès que $agent a fini sur l\'ordinateur.';
  }

  @override
  String get passageOpen =>
      'Ouverte sur votre ordinateur : le message part tout seul dès que possible. Tant qu\'elle reste ouverte là-bas, il faudra peut-être donner les autorisations ou l\'arrêter sur l\'ordinateur.';

  @override
  String get passageWaiting =>
      'En attente : il part tout seul dès que vous fermez cette discussion sur l\'ordinateur.';

  @override
  String passageFollowed(String agent) {
    return 'Ouverte dans l\'app $agent : écris là-bas. D\'ici, tu la suis et tu réponds aux autorisations.';
  }

  @override
  String openOtherApp(String agent) {
    return 'Ouvrir $agent';
  }

  @override
  String get passageLost =>
      'Votre message n\'est pas parti. S\'il est encore utile, renvoyez-le.';

  @override
  String get passageFailedTitle => 'Pas passée dans Totum';

  @override
  String get passageFailedAction =>
      'La discussion est toujours ouverte sur votre ordinateur, comme avant. Le message est revenu dans le champ : réessayez, ou fermez la discussion là-bas.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent le lira comme une suggestion : cela ne vaut pas ton oui.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent propose comment continuer';
  }

  @override
  String get nextStepPick =>
      'Touche-en une pour la mettre dans le message : tu la relis avant d\'envoyer.';

  @override
  String get nextStepElsewhere =>
      'Pour l\'instant, le choix se fait seulement sur l\'ordinateur.';

  @override
  String get messageProgramMissingTitle =>
      'Le programme de cet agent n\'est plus sur l\'ordinateur.';

  @override
  String get messageProgramMissingAction =>
      'Réinstalle-le sur l\'ordinateur, ou choisis un autre agent.';

  @override
  String signInNeededTitle(String agent) {
    return '$agent n\'est pas connecté à ton compte sur l\'ordinateur.';
  }

  @override
  String signInWithCommand(String command) {
    return 'Sur l\'ordinateur, ouvre le Terminal, tape $command et suis les étapes, puis réessaie. La connexion faite dans son app ne compte pas ici.';
  }

  @override
  String get someAgent => 'L\'agent';

  @override
  String signInAgain(String agent) {
    return 'Cela ressemble à un problème de connexion : reconnecte-toi à $agent sur l\'ordinateur, puis réessaie.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'Si $agent est fermé sur l\'ordinateur, il démarre tout seul.';
  }

  @override
  String get hintComputerAsleep =>
      'Si l\'ordinateur est en veille ou éteint, on ne peut pas le réveiller d\'ici. Ce que tu as écrit reste.';

  @override
  String get hintUpdatesItself =>
      'Dès que c\'est fait, cette page se met à jour toute seule. Ce que tu as écrit reste.';

  @override
  String get newDeviceTitle => 'Un nouvel appareil peut commander tes agents';

  @override
  String newDeviceBody(String names) {
    return '$names est maintenant associé à ton ordinateur. Ce n\'est pas toi ? Ouvre Totum sur l\'ordinateur et révoque-le.';
  }

  @override
  String get newDeviceKnown => 'C\'était moi';

  @override
  String outboxAsleep(String computer) {
    return '$computer est en veille ou hors ligne : le message part dès son retour, avec Totum ouvert.';
  }

  @override
  String outboxNext(String agent) {
    return 'Il part dès que $agent peut le lire.';
  }

  @override
  String outboxUnsure(String computer) {
    return 'Envoyé, mais peut-être pas arrivé : Totum le demande à $computer dès son retour.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer ne répond pas : ce que tu écris attend ici et part dès son retour.';
  }

  @override
  String get outboxExpiredTitle =>
      'Un message a attendu trop longtemps et n\'est pas parti.';

  @override
  String get outboxExpiredAction =>
      'Le texte est de nouveau dans le champ : relis-le et envoie-le s\'il est encore utile.';

  @override
  String get outboxFullTitle => 'Trop de messages attendent déjà.';

  @override
  String get outboxFullAction =>
      'Annules-en un, ou attends le retour de l\'ordinateur.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages attendent $computer',
      one: 'Un message attend $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'Vous attend : $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'Vous attend : $count, peut-être $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'Vous attend peut-être : $maybe';
  }

  @override
  String get nothingWaits => 'Rien ne vous attend';

  @override
  String get nothingWaitsDetail =>
      'Quand un agent a besoin de vous, vous le trouvez ici.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count travaux sont mis de côté.',
      one: 'Un travail est mis de côté.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => 'En cours et terminés';

  @override
  String get actionWriteOther => 'Écrire autre chose';

  @override
  String actionSeeAnswers(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String answerSent(String answer) {
    return 'Envoyée : $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code, $count lignes',
      one: 'Code, $count ligne',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'Essayer sans ordinateur';

  @override
  String get demoStrip => 'Données d\'exemple';

  @override
  String get demoExit => 'Quitter';

  @override
  String get demoNote =>
      'Ici, rien n\'est réel et rien n\'est enregistré. Pour utiliser tes agents, quitte l\'essai et associe ton ordinateur.';

  @override
  String get demoComputer => 'Ordinateur d\'exemple';

  @override
  String get demoDeployTitle => 'Publier les nouveaux horaires';

  @override
  String get demoDeployAsk =>
      'Le samedi, nous fermons maintenant à 13 h. Mets le site à jour.';

  @override
  String get demoDeploySaid =>
      'J\'ai changé les horaires sur la page de contact et en bas du site. Il ne reste qu\'à publier.';

  @override
  String get demoDeployWhy =>
      'Met en ligne la page à jour, visible par tout le monde.';

  @override
  String get demoDeployDone =>
      'C\'est fait : les nouveaux horaires sont en ligne. J\'ai aussi vérifié la page sur un téléphone.';

  @override
  String get demoDeployRefused =>
      'D\'accord, je ne publie pas. La modification est prête quand tu veux.';

  @override
  String get demoSearchTitle => 'Chercher des recettes par ingrédient';

  @override
  String get demoSearchAsk =>
      'Permets de chercher des recettes selon ce qu\'on a dans le frigo.';

  @override
  String get demoSearchQuestion =>
      'Dois-je aussi afficher les recettes auxquelles il manque un ingrédient ?';

  @override
  String get demoSearchYes => 'Oui, à la fin de la liste';

  @override
  String get demoSearchNo => 'Non, seulement les complètes';

  @override
  String get demoSearchDone =>
      'La recherche est prête et suit ton choix. Je l\'ai essayée avec 12 recettes et elle trouve les bonnes.';

  @override
  String get demoTestsTitle => 'Tester les rappels d\'arrosage';

  @override
  String get demoTestsAsk => 'Écris des tests pour les rappels d\'arrosage.';

  @override
  String get demoTestsSaid =>
      'Je commence par les plantes à arroser chaque jour, puis je passe à celles de la semaine.';

  @override
  String get demoPhotosTitle => 'Accélérer la page des photos';

  @override
  String get demoPhotosAsk =>
      'La page des photos est lente à s\'ouvrir. Tu peux arranger ça ?';

  @override
  String get demoPhotosDone =>
      'La page s\'ouvre maintenant en moins d\'une seconde, contre quatre avant. Les photos étaient bien plus grandes que nécessaire, je les ai réduites. À l\'œil, rien ne change.';

  @override
  String get demoReply =>
      'Ceci est une réponse d\'exemple. Avec ton ordinateur, tu lirais ici celle de ton agent.';
}
