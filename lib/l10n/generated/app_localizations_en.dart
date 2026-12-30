// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionDone => 'Done';

  @override
  String get actionApprove => 'Approve';

  @override
  String get actionReject => 'Reject';

  @override
  String get actionReply => 'Reply';

  @override
  String get actionSend => 'Send';

  @override
  String get actionDetails => 'Details';

  @override
  String get actionOpen => 'Open';

  @override
  String get actionBack => 'Back';

  @override
  String get actionPairComputer => 'Pair a computer';

  @override
  String get actionPairAgain => 'Pair again';

  @override
  String get actionForgetComputer => 'Forget this computer';

  @override
  String get actionForget => 'Forget';

  @override
  String get actionRemoveAndPairAgain => 'Remove and pair again';

  @override
  String get actionOpenSession => 'Open session';

  @override
  String get actionCheckAgain => 'Check again';

  @override
  String get actionOpenSettings => 'Open settings';

  @override
  String get actionTypeWithKeyboard => 'Type with the keyboard';

  @override
  String get actionEnableNotifications => 'Turn on notifications';

  @override
  String get actionOpenSystemSettings => 'Open system settings';

  @override
  String get statusWorking => 'Working';

  @override
  String get statusApproval => 'Asks permission';

  @override
  String get statusInput => 'Reply';

  @override
  String get statusCompleted => 'Finished';

  @override
  String get statusAsks => 'Asks you';

  @override
  String get statusFinished => 'Finished';

  @override
  String get statusError => 'Stopped';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusOffline => 'Unknown';

  @override
  String get stateUnknown => 'Unknown state';

  @override
  String get filtersTitle => 'Filters';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need you',
      one: '1 needs you',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'No sessions right now.';

  @override
  String get emptySessionsWillAppear =>
      'Your agents\' sessions will show up here.';

  @override
  String get replyToSession => 'Reply to a session';

  @override
  String updatedWithTimeState(String time, String state) {
    return 'Updated $time · $state';
  }

  @override
  String updatedState(String state) {
    return 'Updated · $state';
  }

  @override
  String get reconnectingLower => 'reconnecting…';

  @override
  String get connectionClosedLower => 'connection closed';

  @override
  String get loadingSessions => 'Loading sessions…';

  @override
  String get semanticBrandSettings => 'Totum: settings';

  @override
  String get semanticSettings => 'Settings';

  @override
  String get semanticNewTask => 'New task';

  @override
  String get semanticRetryConnection => 'Retry connection';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests need you',
      one: '1 request needs you',
    );
    return 'Settings. $_temp0';
  }

  @override
  String get semanticNext => 'Next';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. Updated $updated';
  }

  @override
  String get semanticCloseSheet => 'Close';

  @override
  String get semanticCloseDetails => 'Close details';

  @override
  String get semanticBackToCover => 'Back to Cover';

  @override
  String get semanticDictateReply => 'Dictate the reply';

  @override
  String get semanticSendReply => 'Send reply';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => 'Hide technical details';

  @override
  String get semanticShowTechnicalDetails => 'Show technical details';

  @override
  String get semanticCloseStartNotice => 'Dismiss the start notice';

  @override
  String semanticMode(String mode) {
    return '$mode mode';
  }

  @override
  String get semanticEndListening => 'End listening';

  @override
  String get semanticCancelConfirmation => 'Cancel confirmation';

  @override
  String get connectionLive => 'Connected';

  @override
  String get connectionReconnecting => 'Reconnecting…';

  @override
  String get connectionConnecting => 'Connecting…';

  @override
  String get connectionUpdating => 'Updating…';

  @override
  String get connectionSyncing => 'Syncing…';

  @override
  String get connectionClosedLabel => 'Connection closed';

  @override
  String get accessRevokedLabel => 'Access revoked';

  @override
  String get computerChangedLabel => 'Computer changed';

  @override
  String get outdatedLabel => 'Update needed';

  @override
  String get phoneKeysLostLabel => 'Phone keys lost';

  @override
  String get noComputerPaired => 'No computer paired';

  @override
  String get computerGeneric => 'the computer';

  @override
  String get computerFallbackName => 'Computer';

  @override
  String get computerShortGeneric => 'computer';

  @override
  String unreachableTitle(String computer) {
    return 'Can\'t reach $computer.';
  }

  @override
  String get unreachableDetail =>
      'Check that the computer is on, that Totum is running and that phone and computer are on the same network.';

  @override
  String get unreachableCompactDetail =>
      'Check that it\'s on, running Totum and on the same network.';

  @override
  String get unreachableTipOn => 'The computer is on';

  @override
  String get unreachableTipRunning => 'Totum is running';

  @override
  String get unreachableTipNetwork =>
      'Phone and computer are on the same network';

  @override
  String get unreachableAwayDetail => 'Away from home? Turn on the VPN.';

  @override
  String get unreachableTipVpn =>
      'The phone is on the same network, or has the VPN on';

  @override
  String get connectionLiveAway => 'Connected · via bridge';

  @override
  String get connectionSearchingAway =>
      'Looking for your computer away from home…';

  @override
  String get awayUnreachableDetail =>
      'The bridge doesn\'t answer: check your internet, or that your server is on.';

  @override
  String get awayRefusedDetail =>
      'The bridge no longer recognises this phone: open Totum at home once, and it renews by itself.';

  @override
  String get awayMissingDetail =>
      'No answer away from home: the computer is off, asleep or offline.';

  @override
  String get unreachableTipAwake => 'The computer is awake and online';

  @override
  String get unreachableTipAway =>
      'Away from home: choose how in Totum on the computer, then open the app at home';

  @override
  String get awayTitle => 'Away from home';

  @override
  String awayDetail(String bridge) {
    return 'When the phone isn\'t on the same network as the computer it goes through $bridge, chosen on the computer. On the same network the connection is direct.';
  }

  @override
  String get awayNeedsComputer =>
      'To use it away from home, choose how in Totum on the computer: Settings, “Away from home”. Then open the app here, at home.';

  @override
  String get awayTest => 'Test the connection away from home';

  @override
  String get awayTry => 'Test';

  @override
  String get awayTestHint =>
      'Looks for the computer without using your home network.';

  @override
  String get awayTesting => 'Looking for the computer… it can take a minute.';

  @override
  String awayTestWorks(int seconds) {
    return 'It works: connected in $seconds s.';
  }

  @override
  String get awayTestMissing =>
      'The computer doesn\'t answer: check that it\'s awake, online and has “Away from home” on.';

  @override
  String connectionClosedWithComputer(String computer) {
    return 'The connection with $computer is closed.';
  }

  @override
  String get connectionClosedGeneric =>
      'The connection with the computer is closed.';

  @override
  String get connectionClosedDetail =>
      'The computer sent data that this version of the app can\'t read. Update the app or Totum on the computer, then try again.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer no longer authorizes this phone.';
  }

  @override
  String get noLongerAuthorizesGeneric =>
      'The computer no longer authorizes this phone.';

  @override
  String get pairAgainToContinue => 'Pair the phone again to keep using it.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer has changed identity.';
  }

  @override
  String get computerChangedIdentityGeneric =>
      'The paired computer has changed identity.';

  @override
  String get computerChangedDetail =>
      'This can happen after reinstalling Totum. Pair the phone again.';

  @override
  String get versionIncompatibleTitle => 'Incompatible version.';

  @override
  String get updateAndRetryDetail =>
      'Update the app on the phone or Totum on the computer, then try again.';

  @override
  String get outdatedTipApp => 'Update the app on the phone';

  @override
  String get outdatedTipTotum => 'Update Totum on the computer';

  @override
  String get identityLostTitle => 'This phone\'s keys have been lost.';

  @override
  String get identityLostDetail =>
      'This can happen after a restore or erasing the data. Pair the computer again: the previous pairing will be removed.';

  @override
  String get resyncComputerRestarted => 'Computer restarted: list reloaded.';

  @override
  String get resyncPermissionsUpdated =>
      'This phone\'s permissions were updated.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer went to sleep at $time';
  }

  @override
  String get computerAsleepDetail =>
      'The agents are paused until it wakes up. It can\'t be woken from here.';

  @override
  String get computerDataNotSavedNoSpace =>
      'Totum on the computer updated and works, but the disk had no room to back up its data. Free some space: it tries again the next time it starts.';

  @override
  String get computerDataNotSaved =>
      'Totum on the computer updated and works, but backing up its data failed. It tries again the next time it starts.';

  @override
  String get computerLowBattery =>
      'The computer is low on battery: it may go to sleep and stop the agents. Plug it in.';

  @override
  String get computerAsleepWhileWorking =>
      'The computer went to sleep while an agent was working. It resumes when you wake it.';

  @override
  String get accessNotGranted =>
      'The computer hasn\'t given this phone access yet. On the computer: Totum → Connections → Edit permissions.';

  @override
  String get resyncHistoryReset => 'History reset: list reloaded.';

  @override
  String get resyncIdleTooLong =>
      'Connection idle for too long: list reloaded.';

  @override
  String get timeNow => 'now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d ago',
    );
    return '$_temp0';
  }

  @override
  String get timeOverAWeekAgo => 'more than a week ago';

  @override
  String get riskHigh => 'High risk';

  @override
  String get riskMedium => 'Medium risk';

  @override
  String get riskLow => 'Low risk';

  @override
  String get riskHighLower => 'high risk';

  @override
  String get riskMediumLower => 'medium risk';

  @override
  String get riskLowLower => 'low risk';

  @override
  String get cannotDecideHere =>
      'You can no longer decide from here: continue on the computer.';

  @override
  String get agentNotAwaitingReply =>
      'The agent isn\'t waiting for a reply right now.';

  @override
  String get workingIndicator => 'Working…';

  @override
  String get timelineYou => 'You';

  @override
  String get timelineRequestKind => 'Request';

  @override
  String get timelineResultKind => 'Result';

  @override
  String get timelineWarningKind => 'Notice';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => 'State can\'t be verified';

  @override
  String get taskSessionUnreachable => 'Session no longer reachable';

  @override
  String get taskSessionCancelled => 'Session cancelled';

  @override
  String get taskSessionFailed => 'Session ended with errors';

  @override
  String get taskSessionEnded => 'Session ended';

  @override
  String get taskAgentReportedError => 'Stopped by an error';

  @override
  String get taskSessionPaused => 'Session paused';

  @override
  String get taskRunning => 'Running';

  @override
  String get taskAwaitingApproval => 'Waiting for approval';

  @override
  String get taskAwaitingReply => 'Waiting for a reply';

  @override
  String get timelineStateUnverifiable => 'State not verifiable by the agent';

  @override
  String get timelineSessionRunning => 'Session running';

  @override
  String get timelineAwaitingDecision => 'Session waiting for your decision';

  @override
  String get timelineAwaitingReply => 'Session waiting for your reply';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'Request · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return 'Decision recorded: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return 'Decision applied: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return 'Decision not delivered: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return 'Outcome unconfirmed: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'Request expired without a decision: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'Totum isn\'t connected to this session yet: continue it on the computer, or reopen it there';

  @override
  String get capabilityRuntimeUnsupported =>
      'This agent version doesn\'t support this action: update it on the computer';

  @override
  String get capabilityPreviewOff =>
      'This action isn\'t enabled from the phone for this agent: do it on the computer';

  @override
  String get capabilityNotImplemented =>
      'This agent doesn\'t allow this action from the phone yet: do it on the computer';

  @override
  String get reasonSessionNotGranted =>
      'This phone doesn\'t have permission for this session.';

  @override
  String get reasonCannotReply =>
      'This phone can\'t answer agents\' questions.';

  @override
  String get reasonCannotAuthorize =>
      'This phone can\'t authorize agents\' actions.';

  @override
  String get reasonRiskTooHigh =>
      'Risk too high for this phone\'s permissions.';

  @override
  String get reasonAgentNoReplies =>
      'The agent doesn\'t accept replies from here.';

  @override
  String get reasonAgentNoDecisions =>
      'The agent doesn\'t accept decisions from here.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return 'Not connected to $computer: reopening the connection, then you can decide.';
  }

  @override
  String reasonNotConnected(String computer) {
    return 'Not connected to $computer: restore the connection to decide.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'Opened on the computer, followed by Totum';

  @override
  String get originPrepared => 'Prepared by Totum';

  @override
  String get originManaged => 'Started by Totum';

  @override
  String get originEnded => 'Started by Totum, now ended';

  @override
  String get abilityApprove => 'You can approve and reject.';

  @override
  String get abilityReply => 'You can reply to questions.';

  @override
  String get abilityOnlyObserve => 'You can only watch.';

  @override
  String get abilityOnlyObserveUntilConnected =>
      'You can only watch until the connection is back.';

  @override
  String get answerOnComputer =>
      'Answer on the computer: from here you can only read the question for now.';

  @override
  String get abilityNothingAsked =>
      'It isn\'t asking for anything right now: here you can see where it stands.';

  @override
  String get sectionResting => 'Other work';

  @override
  String get groupNoProject => 'No project';

  @override
  String activityRead(String target) {
    return 'Reading $target';
  }

  @override
  String activityEdit(String target) {
    return 'Editing $target';
  }

  @override
  String activityExecute(String target) {
    return 'Running $target';
  }

  @override
  String activitySearch(String target) {
    return 'Searching for $target';
  }

  @override
  String activityFetch(String target) {
    return 'Looking up $target';
  }

  @override
  String activityDelegate(String target) {
    return 'Handing off to another agent: $target';
  }

  @override
  String get activityRetry => 'The model isn’t responding, retrying';

  @override
  String activityOther(String target) {
    return 'Using $target';
  }

  @override
  String get questionMultiSelect => 'You can choose more than one answer.';

  @override
  String get abilityFollow => 'You can follow the agent\'s activity.';

  @override
  String get infoAgent => 'Agent';

  @override
  String get infoComputer => 'Computer';

  @override
  String get infoProject => 'Project';

  @override
  String get infoStatus => 'Status';

  @override
  String get infoOrigin => 'Origin';

  @override
  String get abilitiesHeader => 'What you can do from here';

  @override
  String get technicalDetailsTitle => 'Technical details';

  @override
  String get capabilitiesPresent => 'Available capabilities';

  @override
  String get capabilitiesMissing => 'Missing capabilities';

  @override
  String get techSession => 'Session';

  @override
  String get techProduct => 'Product';

  @override
  String get techProject => 'Project';

  @override
  String get techMode => 'Mode';

  @override
  String get techState => 'State';

  @override
  String get techRevision => 'Revision';

  @override
  String get techConversation => 'Conversation';

  @override
  String get techExecution => 'Execution';

  @override
  String get techRequest => 'Request';

  @override
  String get techRequestRevision => 'Request revision';

  @override
  String get techActionDigest => 'Action digest';

  @override
  String get techRiskBasis => 'Risk basis';

  @override
  String get techNotPresent => 'not present';

  @override
  String holdToVerb(String verb) {
    return 'Hold to $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'Tap again to $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return 'Tap twice to $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return 'Explicit confirmation for $verb';
  }

  @override
  String get semanticActivateAgainToConfirm => 'Activate again to confirm.';

  @override
  String get semanticTwoActivationsHint =>
      'Two activations to confirm: the first prepares, the second sends.';

  @override
  String semanticHoldHint(String verb) {
    return 'Hold to $verb. With a screen reader, activate twice: the first prepares the confirmation, the second sends it.';
  }

  @override
  String get alwaysAllow => 'Always allow in this chat';

  @override
  String alwaysAllowFor(String agent) {
    return 'You approve this request and, as long as this chat lasts, $agent will no longer ask you for:';
  }

  @override
  String get verbAlways => 'always allow';

  @override
  String get verbApprove => 'approve';

  @override
  String get verbReject => 'reject';

  @override
  String get verbSendReply => 'send the reply';

  @override
  String get sensitiveOperation => 'Sensitive operation';

  @override
  String get startConfirmDetail =>
      'The agent works in the project\'s folder with the default permissions. The session opens on the phone as soon as it\'s created.';

  @override
  String hintNotConnectedToHub(String computer) {
    return 'No connection to $computer: reopening the connection, then you can start.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer didn\'t answer the request for projects.';
  }

  @override
  String get hintLoadingProjects =>
      'Loading the projects where you can start a session…';

  @override
  String get hintEmptyProjectList =>
      'Totum has no project where an agent can work yet. On the computer, open Totum → Projects and add the ones it suggests.';

  @override
  String get hintTruncatedProjectList =>
      'The computer shortened the list: some projects are missing.';

  @override
  String hintNoProjectForAgent(String agent) {
    return 'No project has $agent ready to start.';
  }

  @override
  String get semanticDictateInstruction => 'Dictate the instruction';

  @override
  String get cannotStartNoAction =>
      'This phone can\'t start sessions. On the computer: Totum → Connections → Edit permissions.';

  @override
  String get cannotStartClassTooLow =>
      'This phone can\'t start high-risk sessions, and every start is one. On the computer: Totum → Connections → Edit permissions.';

  @override
  String get grantPermissionsFromComputer =>
      'On the computer: Totum → Connections → Edit permissions.';

  @override
  String get welcomeSentence =>
      'Approve, reply to and start your computers\' agents from your phone.';

  @override
  String get welcomeStepInstall => 'Install Totum on the computer';

  @override
  String get welcomeStepPair => 'Pair this phone';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionComputer => 'Computer';

  @override
  String get sectionTheme => 'Theme';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get sectionVersion => 'Version';

  @override
  String get versionNoAway =>
      'Away-from-home connection missing: works only on the computer\'s network.';

  @override
  String get sectionDevelopment => 'Development';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'Fingerprint $fingerprint';
  }

  @override
  String get techChannelState => 'Channel state';

  @override
  String get techNone => 'none';

  @override
  String get techComputerFingerprint => 'Computer fingerprint';

  @override
  String get techNotAvailable => 'not available';

  @override
  String get techPhoneId => 'Phone ID';

  @override
  String get techUnknownValue => 'unknown';

  @override
  String get techPermissions => 'Permissions';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return 'destinations $destinations · max class $maxClass · kinds $kinds · actions $actions';
  }

  @override
  String get techCustody => 'Storage';

  @override
  String get techCustodyUnreadable => 'unreadable';

  @override
  String get techCustodyPaired => 'computer paired, phone identity present';

  @override
  String get techCustodyIdentityLost => 'phone identity lost';

  @override
  String get techCustodyReading => 'reading';

  @override
  String get techChannel => 'Channel';

  @override
  String get techChannelValue =>
      'TLS 1.3 with the computer\'s certificate verified (pinning)';

  @override
  String get devOnlyInDebug => 'Debug builds only: never in release builds.';

  @override
  String get devModeNormal => 'Normal';

  @override
  String get devSimulateRequest => 'Simulate new request';

  @override
  String get devTestUnlock => 'Test biometric unlock';

  @override
  String get devUnlockTestReason => 'Biometric unlock test';

  @override
  String get devUnlockSuccess => 'Unlock successful';

  @override
  String get devUnlockCancelled => 'Unlock cancelled';

  @override
  String get devUnlockUnavailable => 'Biometrics unavailable';

  @override
  String get devUnlockFailed => 'Unlock failed';

  @override
  String get forgetComputerTitle => 'Forget this computer?';

  @override
  String forgetComputerDetail(Object computer) {
    return 'The phone stops receiving $computer\'s sessions and forgets its own keys: at the next pairing it will show up as a new phone. To remove it from the computer too, revoke the phone in Totum → Connections.';
  }

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSystem => 'System';

  @override
  String languageSystemInUse(String name) {
    return 'System language: $name';
  }

  @override
  String get languageSystemMissing =>
      'Totum isn\'t available in your system language yet: English is used.';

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
      'Notifications aren\'t available on this phone.';

  @override
  String get notificationPermissionUnknown => 'Permission not checked.';

  @override
  String get notificationNotAskedYet =>
      'The permission hasn\'t been asked yet.';

  @override
  String get notificationAskedAtFirstPairing =>
      'The permission is asked when you pair your first computer.';

  @override
  String get notificationDeniedForTotum =>
      'Notifications are off for Totum in the phone\'s settings.';

  @override
  String get notificationAskedWhenPairing =>
      'The permission is asked when you pair a computer.';

  @override
  String get notificationAndroidNote =>
      'With a paired computer a persistent notification stays, “Totum is connected to the computer”: it keeps the connection open while the app is in the background.';

  @override
  String get notificationIosNote =>
      'On iPhone the alert arrives only while the app is still active in the background: after a while iOS suspends it and from then on Totum can\'t alert you until you reopen it.';

  @override
  String get notificationIosClosedNote =>
      'With the app closed the alert goes through Totum\'s own service and Apple, and only says there\'s news: not which agent, nor about what. If you turn alerts off, the service isn\'t used.';

  @override
  String get notificationSettingsFailed => 'The phone\'s settings won\'t open.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions are waiting for you',
      one: '$count session is waiting for you',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'Requests';

  @override
  String get channelRequestsDescription =>
      'Sessions waiting for your decision.';

  @override
  String get channelConnectionName => 'Connection';

  @override
  String get channelConnectionDescription =>
      'The persistent notification that keeps the connection to the computer open in the background.';

  @override
  String get connectionNotificationBody => 'Totum is connected to the computer';

  @override
  String get pairingIntro =>
      'Open Totum on the computer and start pairing: it will show you a code to scan or type.';

  @override
  String get pairingScanQr => 'Scan the QR code';

  @override
  String get pairingEnterShortCode => 'Enter the short code';

  @override
  String get pairingScanPrompt =>
      'Point the camera at the QR code shown by the computer.';

  @override
  String get pairingManualIntro =>
      'The computer shows an address and a six-digit code.';

  @override
  String get pairingAddressLabel => 'Computer address';

  @override
  String get pairingCodeLabel => 'Short code';

  @override
  String get pairingStart => 'Start pairing';

  @override
  String get pairingVerificationCode => 'Verification code';

  @override
  String get pairingCompareCode =>
      'Compare this code with the one shown on the computer.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return 'Attempts used: $used of $total.';
  }

  @override
  String get pairingAwaitingComputer => 'Waiting for the computer…';

  @override
  String get pairingSendingRequest => 'Sending the request to the computer…';

  @override
  String get pairingVerifyingComputer => 'Verifying the computer…';

  @override
  String get pairingConfirmOnComputer =>
      'Confirm on the computer: wait for the outcome.';

  @override
  String get pairingInterrupted => 'Pairing interrupted.';

  @override
  String get pairingConfirmedNotSaved =>
      'The computer confirmed, but the pairing wasn\'t saved: try again.';

  @override
  String get pairingWaitingForComputer =>
      'Paired, waiting for the computer to confirm…';

  @override
  String pairingConnectedTo(String computer) {
    return 'Connected to $computer.';
  }

  @override
  String get pairingFirstContactFailedTitle =>
      'The computer hasn\'t answered yet.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'The pairing is saved. Check that $computer is on and on the same network, then try again.';
  }

  @override
  String get removePreviousPairingTitle => 'Remove the previous pairing?';

  @override
  String get pairingIdentityLostDetail =>
      'To pair the computer again you need to remove the previous pairing: its keys are no longer needed.';

  @override
  String get pairingInvalidCode =>
      'The code isn\'t valid: check it on the computer.';

  @override
  String get pairingInvalidQr =>
      'The QR code isn\'t valid or belongs to another computer.';

  @override
  String get pairingInvalidAddress => 'The computer\'s address isn\'t valid.';

  @override
  String get pairingAskNewCode =>
      'The code isn\'t valid: ask the computer for a new one.';

  @override
  String get pairingExpired =>
      'The code expired: ask the computer for a new one and try again.';

  @override
  String get pairingCancelled =>
      'The computer cancelled the pairing. No computer was paired: you can try again.';

  @override
  String get pairingAttemptsExhausted =>
      'Out of attempts: ask the computer for a new code.';

  @override
  String get pairingInvalidMessage =>
      'The computer sent an invalid message: try pairing again.';

  @override
  String get pairingUnexpectedMessage =>
      'The computer sent an unexpected message: try pairing again.';

  @override
  String get pairingUnsupportedSchema =>
      'Incompatible version: update the app or Totum on the computer.';

  @override
  String get pairingConfirmationFailed =>
      'The computer\'s confirmation isn\'t valid: try pairing again.';

  @override
  String get pairingChannelRejected =>
      'The secure channel rejected a message: try pairing again.';

  @override
  String get pairingInvalidData =>
      'The data received from the computer isn\'t valid: try pairing again.';

  @override
  String get pairingVerificationMismatch =>
      'The verification code doesn\'t match: compare it with the one shown on the computer.';

  @override
  String get pairingOutcomeMismatch =>
      'The pairing outcome can\'t be verified: try again.';

  @override
  String get pairingInvalidState =>
      'Pairing is in an unexpected state: try again.';

  @override
  String get pairingChannelUnavailable =>
      'The computer didn\'t tell the phone how to connect. Update and reopen Totum on the computer, then show a new code.';

  @override
  String get pairingConnectionLost =>
      'The connection with the computer dropped: try pairing again.';

  @override
  String get pairingMessageTooLarge =>
      'The computer sent a message that\'s too large: try pairing again.';

  @override
  String get pairingUnreachable =>
      'The computer can\'t be reached. Check that phone and computer are on the same network, such as the same Wi-Fi, and try again.';

  @override
  String get pairingIdentityNewerApp =>
      'The saved data uses a newer version than this app: update it.';

  @override
  String get pairingIdentityUnreadable =>
      'The data saved on this phone can\'t be read.';

  @override
  String get pairingFailed => 'Pairing failed: try again.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'This phone is already paired with $computer. Revoke it in Totum → Connections and try again.';
  }

  @override
  String get messageStartNeedsConfirmationTitle =>
      'This start requires an explicit confirmation.';

  @override
  String get messageActionNeedsConfirmationTitle =>
      'This action requires an explicit confirmation.';

  @override
  String get messageHoldConfirmAction =>
      'Hold the confirm button all the way to the end.';

  @override
  String get messageRequestChangedTitle =>
      'The request has changed in the meantime.';

  @override
  String get messageRequestChangedAction =>
      'Read the updated version and decide again.';

  @override
  String get messageRequestUpdatedTitle => 'The request was updated.';

  @override
  String get messageRequestUpdatedAction =>
      'Wait for the update and decide again.';

  @override
  String get messageAlreadyResolvedTitle => 'Request already closed.';

  @override
  String get messageAlreadyResolvedAction =>
      'It was decided elsewhere, for example from the computer. There\'s nothing to do.';

  @override
  String get messageRequestExpiredTitle => 'Request expired.';

  @override
  String get messageRequestExpiredAction =>
      'It can no longer be decided from here: check on the computer if it\'s still needed.';

  @override
  String get messageStartUnsupportedTitle =>
      'The agent can\'t start sessions remotely.';

  @override
  String get messageActionUnsupportedTitle =>
      'This action isn\'t available for this session.';

  @override
  String get messageStartFromComputerAction =>
      'Start the session from the computer.';

  @override
  String get messageContinueFromComputerAction => 'Continue from the computer.';

  @override
  String get messageNoAgentReadyTitle => 'No agent is ready to start.';

  @override
  String get messageNoAgentReadyAction =>
      'Try again later or check the agent on the computer.';

  @override
  String get messageTargetUnavailableTitle =>
      'Session or request can\'t be reached right now.';

  @override
  String get messageTargetUnavailableAction =>
      'Try again in a moment; if it doesn\'t come back, check on the computer.';

  @override
  String get messageProjectNotListedTitle =>
      'The project is no longer in the computer\'s list.';

  @override
  String get messageProjectNotListedAction =>
      'Reopen “New task” to refresh the list, or check on the computer.';

  @override
  String get messageProductAmbiguousTitle =>
      'Which agent to start can\'t be chosen from here.';

  @override
  String get messageOperationRejectedTitle =>
      'The agent didn\'t accept the folder or the instruction.';

  @override
  String get messageCheckProjectAction =>
      'Check the project on the computer and try again.';

  @override
  String get messageStartRejectedTitle => 'The start wasn\'t accepted.';

  @override
  String get messageStartRejectedAction =>
      'Check the agent and project on the computer and try again.';

  @override
  String get messageCommandInvalidTitle =>
      'The command isn\'t valid for this request.';

  @override
  String get messageCommandInvalidAction =>
      'Read the request again and try again.';

  @override
  String get messageAnotherStartTitle => 'Another start is still in progress.';

  @override
  String get messageAnotherStartAction => 'Wait for its outcome and try again.';

  @override
  String get messageTooManyCommandsTitle => 'Too many commands in a row.';

  @override
  String get messageWaitAndRetryAction => 'Wait a moment and try again.';

  @override
  String get messageAgentStartFailedTitle =>
      'The agent couldn\'t start the session.';

  @override
  String get messageAgentRejectedTitle =>
      'The agent didn\'t accept the command.';

  @override
  String get messageCheckAgentAction =>
      'Check the agent on the computer and try again.';

  @override
  String get messageProtocolTitle => 'Incompatible protocol version.';

  @override
  String get messageUpdateAction => 'Update the app or Totum on the computer.';

  @override
  String get messageCannotStartTitle => 'This phone can\'t start sessions.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      'This phone can\'t decide actions with such a high risk.';

  @override
  String get messageAllowStartAction =>
      'On the computer: Totum → Connections → Edit permissions, or start it there.';

  @override
  String get messageRaiseClassAction =>
      'On the computer: Totum → Connections → Edit permissions, or decide there.';

  @override
  String get messageNoSessionPermissionTitle =>
      'This phone doesn\'t have permission for this session.';

  @override
  String get messageNoProjectPermissionTitle =>
      'This phone doesn\'t have permission for this project.';

  @override
  String get messageNoKindPermissionTitle =>
      'This phone can\'t handle this kind of request.';

  @override
  String get messageDecisionsSuspendedTitle =>
      'Remote decisions are suspended for this agent.';

  @override
  String get messageDecideFromComputerAction => 'Decide from the computer.';

  @override
  String get messageNoPermissionTitle =>
      'This phone doesn\'t have permission to do this.';

  @override
  String get messageDecisionAppliedTitle => 'Decision applied.';

  @override
  String get messageCommandCancelledTitle => 'Command cancelled.';

  @override
  String get messageNoEffectDecideAgainAction =>
      'It had no effect: if needed, decide again.';

  @override
  String get messageOutcomeUnknownTitle => 'Outcome unconfirmed.';

  @override
  String get messageCommandExpiredTitle => 'Command expired.';

  @override
  String get messageAgentCouldNotApplyTitle =>
      'The agent couldn\'t apply the decision.';

  @override
  String get messageComputerRejectedTitle =>
      'The computer rejected the command.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'Try again; if it\'s still rejected, check the permissions on the computer.';

  @override
  String get messageStartSentTitle => 'Start sent…';

  @override
  String get messageCommandSentTitle => 'Command sent…';

  @override
  String get messageStartRegisteredTitle => 'Start registered by the computer…';

  @override
  String get messageCommandRegisteredTitle =>
      'Command registered by the computer…';

  @override
  String get messageAgentCreatingSessionTitle =>
      'The agent is creating the session…';

  @override
  String get messageDecisionDeliveredTitle => 'Delivered to the agent.';

  @override
  String get messageCommandDeliveredTitle => 'Command delivered to the agent…';

  @override
  String get messageSessionStartedTitle => 'Session started.';

  @override
  String get messageStartCancelledTitle => 'Start cancelled.';

  @override
  String get messageStartExpiredTitle => 'Start expired.';

  @override
  String get messageAgentFailedTitle => 'Operation failed by the agent.';

  @override
  String get messageStartRejectedByComputerTitle =>
      'Start rejected by the computer.';

  @override
  String get messageCommandRejectedByComputerTitle =>
      'Command rejected by the computer.';

  @override
  String get outcomeAgentNoAckCap => 'The agent didn\'t confirm the outcome';

  @override
  String get outcomeConnectionLostCap =>
      'The connection with the agent dropped';

  @override
  String get outcomeNoSignCap => 'The agent gave no sign before the deadline';

  @override
  String get outcomeUnverifiableCap => 'The outcome can\'t be verified';

  @override
  String get outcomeAgentNoAck => 'the agent didn\'t confirm the outcome';

  @override
  String get outcomeConnectionLost => 'the connection with the agent dropped';

  @override
  String get outcomeNoSign => 'the agent gave no sign before the deadline';

  @override
  String get outcomeUnverifiable => 'the outcome can\'t be verified';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause, but a session shows as created: check it on the computer before retrying, it may already be working.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return 'Assume neither success nor failure: $reason, check on the computer before retrying.';
  }

  @override
  String get messageSessionWillAppearAction =>
      'It shows up in the list in a moment: if you don\'t see it, reopen the app.';

  @override
  String get messageStartFailedWithSessionTitle =>
      'Start failed: the session exists but didn\'t get going.';

  @override
  String get messageCheckSessionAction =>
      'Check it on the computer before retrying.';

  @override
  String get messageStartFailedNoSessionTitle =>
      'Start failed: no session was created.';

  @override
  String get messageStartOutcomeUnknownTitle => 'Start outcome unconfirmed.';

  @override
  String get messageComputerRestartedAction =>
      'Totum on the computer restarted before delivering it. No session was created: try again.';

  @override
  String get messageNotTakenInChargeAction =>
      'The computer didn\'t pick it up in time. No session was created: try again.';

  @override
  String get messageComputerRejectedStartTitle =>
      'The computer rejected the start.';

  @override
  String get messageNoConnectionTitle => 'No connection to the computer.';

  @override
  String get messageCommandNotSentAction =>
      'The command didn\'t go out: try again when the connection is back.';

  @override
  String get messageSendFailedTitle => 'Send failed.';

  @override
  String get messageSendFailedAction =>
      'The outcome isn\'t known: on reconnection the app asks the computer before resending.';

  @override
  String get messageStartNotSentAction =>
      'The start didn\'t go out: try again when the connection is back.';

  @override
  String get messageExpiredInQueueTitle =>
      'Command expired before it was sent.';

  @override
  String get messageNeverSentAction =>
      'It was never sent: if needed, decide again.';

  @override
  String get messageDiscardedTitle => 'The app discarded the command.';

  @override
  String get messageDiscardedAction =>
      'Something in the command isn\'t valid. Try again; if it happens again, update the app.';

  @override
  String get messageUnlockUnavailableTitle => 'Biometric unlock unavailable.';

  @override
  String get messageUnlockDecideAction =>
      'Set up fingerprint or face unlock on the phone, or decide from the computer. The decision didn\'t go out.';

  @override
  String get messageUnlockStartAction =>
      'Set up fingerprint or face unlock on the phone, or start the session from the computer. The start didn\'t go out.';

  @override
  String get messageRequestClosedTitle => 'This request is no longer open.';

  @override
  String get messageNothingToDecideAction =>
      'There\'s nothing to decide: check on the computer if it\'s still needed.';

  @override
  String get messageAgentNotWaitingTitle =>
      'The agent is no longer waiting for a reply.';

  @override
  String get messageNothingToSendAction => 'There\'s nothing to send.';

  @override
  String get messageReplyFromComputerAction => 'Reply from the computer.';

  @override
  String get messageStartInProgressTitle => 'A start is already in progress.';

  @override
  String get messageWaitOutcomeAction =>
      'Wait for its outcome before starting another.';

  @override
  String get messageStartExpiredNoReceiptTitle =>
      'Start expired without a receipt.';

  @override
  String get messageStoppedFollowingAction =>
      'The client stopped following it. No resend, no session confirmed: check on the computer.';

  @override
  String get messageStartNotRegisteredTitle =>
      'Start expired and not registered by the computer.';

  @override
  String get messageNoSessionRetryAction =>
      'No session was created: try again.';

  @override
  String get messageStartLateTitle => 'Start unconfirmed.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'No outcome within $_temp0: the start isn\'t confirmed. Look it up again or check on the computer.';
  }

  @override
  String get sessionStartedToast => 'Session started: tap here to open it.';

  @override
  String get biometricConfirmReason => 'Confirm it\'s you';

  @override
  String get dictationOnDeviceNotice =>
      'Dictation happens on this phone: the audio never leaves the device.';

  @override
  String get dictationServiceNotice =>
      'Dictation uses the phone\'s speech service, which may send the audio to Apple or Google.';

  @override
  String get dictationAskServiceTitle =>
      'This phone can\'t take dictation on its own';

  @override
  String get dictationAskServiceAction =>
      'You can use its speech service: the audio may reach Apple or Google.';

  @override
  String get dictationUseService => 'Use the speech service';

  @override
  String get dictationServiceSettingNote =>
      'Only needed where the phone can\'t take dictation on its own. The audio may reach Apple or Google.';

  @override
  String get dictationNoMicrophoneTitle => 'Totum can\'t use the microphone.';

  @override
  String get dictationNoMicrophoneAction =>
      'To dictate, give Totum the microphone in the phone\'s settings (on iPhone also speech recognition), then try again.';

  @override
  String get dictationNoServiceTitle =>
      'The phone\'s speech recognition isn\'t available.';

  @override
  String get dictationNoServiceAction =>
      'You can\'t dictate from this phone right now: type what you want to say with the keyboard.';

  @override
  String get dictationNoSpeechTitle => 'I didn\'t hear you.';

  @override
  String get dictationNoSpeechAction =>
      'Move closer to the microphone and dictate again.';

  @override
  String get dictationNetworkTitle => 'The speech service didn\'t answer.';

  @override
  String get dictationNetworkAction =>
      'Check the connection and dictate again.';

  @override
  String get dictationAudioTitle => 'The microphone isn\'t available.';

  @override
  String get dictationAudioAction =>
      'Another app may be using it: close it and dictate again.';

  @override
  String get dictationBusyTitle => 'The speech service is busy.';

  @override
  String get dictationBusyAction => 'Wait a moment and dictate again.';

  @override
  String get dictationLanguageTitle =>
      'The language isn\'t available for dictation.';

  @override
  String get dictationLanguageAction =>
      'Add the language in the phone\'s settings, or type with the keyboard.';

  @override
  String get dictationDisabledTitle => 'Speech recognition is off.';

  @override
  String get dictationDisabledAction =>
      'Turn it on in the phone\'s settings, or type with the keyboard.';

  @override
  String get dictationListenFailedTitle => 'Listening didn\'t start.';

  @override
  String get dictationListenFailedAction =>
      'Dictate again; if it doesn\'t start, close and reopen the app.';

  @override
  String get dictationInterruptedTitle => 'Dictation was interrupted.';

  @override
  String get dictationInterruptedAction =>
      'Dictate again; if it keeps happening, type with the keyboard.';

  @override
  String get voicePreparingMicrophone => 'Preparing the microphone…';

  @override
  String get voiceListeningPrompt => 'Listening: go ahead.';

  @override
  String get voiceListeningOrAsk =>
      'Listening: tell me what you need, or ask “what is Codex doing?”';

  @override
  String get voiceSettingsFailed =>
      'Can\'t open the settings: open them from the phone.';

  @override
  String get permissionCamera =>
      'The camera is used to read the pairing QR code.';

  @override
  String get permissionFaceId =>
      'Face ID is used to unlock Totum on this device.';

  @override
  String get permissionLocalNetwork =>
      'Totum uses the local network to connect to the computer running the daemon.';

  @override
  String get permissionMicrophone =>
      'The microphone is used to dictate to Totum your replies to agents and the instructions for new tasks.';

  @override
  String get permissionSpeechRecognition =>
      'The phone\'s speech recognition turns what you dictate for the agents into text. When the phone allows it, your voice never leaves the device.';

  @override
  String get requestChanged =>
      'The request has changed: read it again before deciding.';

  @override
  String get actionCopy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get timelineTitle => 'History';

  @override
  String failureUnknown(String agent) {
    return '$agent didn\'t say why: check on the computer.';
  }

  @override
  String get fullMessageLoading => 'Loading the full answer…';

  @override
  String get fullMessageMissing =>
      'The middle part is missing here: the full answer is on the computer.';

  @override
  String get conversationLoading => 'Loading earlier messages…';

  @override
  String get conversationMissing =>
      'I can\'t read the earlier messages right now.';

  @override
  String get conversationPartial =>
      'The agent has summarised what came before: those messages can no longer be read from here.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent asks for permission';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent is waiting for an answer';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent has finished';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent stopped because of an error';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'News from $count sessions',
      one: 'News from $count session',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return 'Selected. $row';
  }

  @override
  String get actionInterrupt => 'Stop';

  @override
  String get verbInterrupt => 'interrupt';

  @override
  String get verbSendInstruction => 'send the instruction';

  @override
  String interruptTitle(String agent) {
    return 'Interrupt $agent?';
  }

  @override
  String get interruptDetail =>
      'The work in progress stops where it is. What is already done stays.';

  @override
  String get answerAllFirst => 'Answer every question first.';

  @override
  String get answerOther => 'Write another answer…';

  @override
  String get decideFirst => 'First approve or reject the open request.';

  @override
  String get abilityInstruct => 'You can give it an instruction.';

  @override
  String get abilityInterrupt => 'You can interrupt it.';

  @override
  String suggestToAgent(String agent) {
    return 'Suggest to $agent';
  }

  @override
  String suggestWhenFinished(String agent) {
    return 'Available when $agent finishes its next reply.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return 'The suggestion is on its way: waiting for $agent to pick it up.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent reads it as a suggestion from you, not as a permission. It can immediately do whatever is already allowed on the computer.';
  }

  @override
  String autonomyEdits(String agent) {
    return 'At last check, $agent was editing files without asking you.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return 'At last check, $agent was in automatic mode: it can act without asking you.';
  }

  @override
  String autonomyEverything(String agent) {
    return 'At last check, $agent asked for no permission at all: it can do anything without asking you.';
  }

  @override
  String get suggestionSentTitle => 'Suggestion sent';

  @override
  String suggestionResumedTitle(String agent) {
    return 'Picked up by $agent';
  }

  @override
  String get suggestionNotDeliveredTitle => 'Suggestion not delivered';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent didn\'t receive it and nothing is left in the queue. You can write it again.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return 'Sent, but I can\'t tell if $agent picked it up';
  }

  @override
  String get suggestionUnsureAction =>
      'Check the session before sending it again.';

  @override
  String get verbSendSuggestion => 'send the suggestion';

  @override
  String get abilitySuggest =>
      'You can send it a suggestion when it has finished replying.';

  @override
  String get reasonSessionGone =>
      'Totum can\'t see this session anymore. Reopen it on the computer to continue.';

  @override
  String get nothingToInterrupt =>
      'It has already finished: there\'s nothing left to interrupt.';

  @override
  String get sessionMissing =>
      'Totum can\'t see this session anymore. If it\'s still open on the computer, you\'ll find it in the list.';

  @override
  String get backToList => 'Back to the list';

  @override
  String get pairingWrongCode =>
      'The code doesn\'t match. Show a new one on the computer and type that.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent is still working: the message wasn\'t sent.';
  }

  @override
  String get messageAgentBusyAction =>
      'Send it again when it finishes, or interrupt it.';

  @override
  String agentWaits(String agent) {
    return '$agent is waiting for you';
  }

  @override
  String get actionHandOff => 'Assign';

  @override
  String get readWhole => 'Read it all';

  @override
  String get onlyRefuse =>
      'This command can\'t be shown to you in full with certainty: it is too long or contains characters you can\'t see. From here you can only reject it; to approve it, use the computer.';

  @override
  String get secretsCovered => 'Secrets are replaced with •••.';

  @override
  String get wantsPermission => 'Asks permission for this';

  @override
  String get actionShowAll => 'Show all';

  @override
  String writeWhenFinished(String agent) {
    return '$agent is working: you can write to it when it\'s done.';
  }

  @override
  String get handOffTitle => 'What do you need?';

  @override
  String get handOffHint =>
      'Say it in your own words. For example: an app to book tables at my restaurant';

  @override
  String get handOffWho => 'Who should do it?';

  @override
  String get handOffWhere => 'Where does it work?';

  @override
  String handOffTo(String agent) {
    return 'Hand off to $agent';
  }

  @override
  String othersCount(int count) {
    return '$count more';
  }

  @override
  String allCount(int count) {
    return 'All ($count)';
  }

  @override
  String get searchHint => 'Search';

  @override
  String get searchNothing => 'No results.';

  @override
  String get searchWorks => 'Search your work';

  @override
  String get searchRecent => 'Recent';

  @override
  String searchNoWorks(String words) {
    return 'No work with “$words”';
  }

  @override
  String get passOn => 'Pass to another agent';

  @override
  String passOnIntro(String agent) {
    return 'Start from this reply by $agent:';
  }

  @override
  String get interruptedWork =>
      'It stopped partway: the program closed while it was working.';

  @override
  String get interruptedResume =>
      'It stopped partway: the program closed while it was working. Write to pick up from here.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent can\'t take the message right now: it wasn\'t sent.';
  }

  @override
  String get messageNotTakenAction =>
      'If the chat is open on the computer, close it there and try again.';

  @override
  String queuedWaiting(String agent) {
    return 'Waiting: it goes by itself as soon as $agent finishes.';
  }

  @override
  String get mayNeedYou => 'It may be waiting for your answer on the computer';

  @override
  String get queuedWithdraw => 'Cancel the message';

  @override
  String get queuedLost => 'Your message was not sent: the work stopped first.';

  @override
  String queuedTooLate(String agent) {
    return 'Too late: $agent already took it.';
  }

  @override
  String get queuedWithdrawn => 'Message cancelled.';

  @override
  String get filterAgent => 'Agent';

  @override
  String get filterStage => 'Where it stands';

  @override
  String get filterProject => 'Project';

  @override
  String get filterOrder => 'Order';

  @override
  String get orderRecent => 'Most recent';

  @override
  String get orderWaiting => 'Waiting for you';

  @override
  String get phaseWaiting => 'Waiting for you';

  @override
  String get phaseWorking => 'Working';

  @override
  String get phaseDone => 'Finished';

  @override
  String get phaseStopped => 'Stopped';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterNothing => 'No jobs match these filters.';

  @override
  String get filterApprovals => 'To approve';

  @override
  String get filterQuestions => 'Questions';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs',
      one: '$count job',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count jobs',
      one: 'Show $count job',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other jobs are waiting for you',
      one: '$count other job is waiting for you',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'Agents';

  @override
  String get sectionSecurity => 'Security';

  @override
  String get sectionVoice => 'Voice';

  @override
  String get sectionLook => 'Appearance';

  @override
  String get sectionInfo => 'About';

  @override
  String get forgetComputerHint => 'Deletes the connection and the keys';

  @override
  String get tellAuthorization => 'Asks for permission';

  @override
  String get tellAnswer => 'Asks you a question';

  @override
  String get tellFinished => 'Has finished';

  @override
  String get tellFailed => 'Stops because of an error';

  @override
  String get quietNights => 'Quiet from 10 pm to 8 am';

  @override
  String get quietNightsHint => 'Only permission requests come through';

  @override
  String get confirmPermissions => 'Approving a permission';

  @override
  String get confirmIfRisky => 'Fingerprint if risky';

  @override
  String get confirmAlways => 'Always fingerprint';

  @override
  String get confirmSends => 'Replying and assigning';

  @override
  String get sendsStart => 'One tap, fingerprint for Assign';

  @override
  String get sendsNone => 'One tap for everything';

  @override
  String get sendsAll => 'Fingerprint for everything';

  @override
  String get lockApp => 'Lock the app';

  @override
  String get lockAppHint => 'Fingerprint or face every time you open it';

  @override
  String get proofUnavailable =>
      'To choose this, first set up a fingerprint or face on the phone.';

  @override
  String get dictationLanguage => 'Dictation language';

  @override
  String get likeTheApp => 'Same as the app';

  @override
  String get appLanguageLabel => 'App language';

  @override
  String get accentLabel => 'Button color';

  @override
  String get accentLime => 'Totum green';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentMint => 'Mint';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentPink => 'Pink';

  @override
  String get accentNeutral => 'Neutral';

  @override
  String get agentShowWorks => 'See its tasks';

  @override
  String get agentSymbol => 'Symbol';

  @override
  String get agentColor => 'Color';

  @override
  String get agentOwnLogo => 'Its logo';

  @override
  String get agentLookNote =>
      'They apply wherever the agent appears, including the cover screen.';

  @override
  String get signTerminal => 'Terminal';

  @override
  String get signCode => 'Code';

  @override
  String get signBinary => 'Zeros and ones';

  @override
  String get signCursor => 'Text cursor';

  @override
  String get signBranch => 'Branch';

  @override
  String get signCircuits => 'Circuits';

  @override
  String get signBraces => 'Braces';

  @override
  String get signLaptop => 'Laptop';

  @override
  String get signRobot => 'Robot';

  @override
  String get signChip => 'Chip';

  @override
  String get signAt => 'At sign';

  @override
  String get signNetwork => 'Network';

  @override
  String get signDialog => 'Dialogue';

  @override
  String get signFile => 'File';

  @override
  String get signFolder => 'Folder';

  @override
  String get signWindow => 'Window';

  @override
  String get signColumns => 'Two panes';

  @override
  String get signPullRequest => 'Pull request';

  @override
  String get signMerge => 'Merge';

  @override
  String get signSearch => 'Search';

  @override
  String get signBrackets => 'Square brackets';

  @override
  String get signRegex => 'Dot and asterisk';

  @override
  String get signHash => 'Hash';

  @override
  String get signBug => 'Bug';

  @override
  String get signPackage => 'Package';

  @override
  String get signWorkflow => 'Workflow';

  @override
  String get signBlocks => 'Blocks';

  @override
  String get signKeyboard => 'Keyboard';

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
  String get signPlug => 'Plug';

  @override
  String get signKey => 'Key';

  @override
  String get signMonitor => 'Monitor';

  @override
  String get signPhone => 'Phone';

  @override
  String get signDisk => 'Drive';

  @override
  String get signRouter => 'Router';

  @override
  String get signGamepad => 'Gamepad';

  @override
  String get signBolt => 'Lightning';

  @override
  String get signCompare => 'Pair';

  @override
  String get agentLookReset => 'Restore original';

  @override
  String get tintOrange => 'Orange';

  @override
  String get tintBrown => 'Brown';

  @override
  String get tintOlive => 'Olive';

  @override
  String get tintGreen => 'Green';

  @override
  String get tintTeal => 'Teal';

  @override
  String get tintSky => 'Sky blue';

  @override
  String get tintIndigo => 'Indigo';

  @override
  String get agentPicture => 'Your own picture';

  @override
  String get agentPictureNote =>
      'Use it instead of the symbol. It stays on this phone.';

  @override
  String get agentPicturePick => 'Choose';

  @override
  String get agentPictureChange => 'Change';

  @override
  String get agentPictureFailed =>
      'I couldn\'t use this picture. Try another one.';

  @override
  String get textSizeLabel => 'Text size';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeLargest => 'Largest';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyNote =>
      'Conversations stay on the computer. Only messages waiting to be sent stay here, encrypted, for 12 hours at most. Notifications only name the agent.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyRead => 'Read';

  @override
  String get licenseTitle => 'License';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. Free software under the GNU Affero General Public License, version 3, with absolutely no warranty. Source code: $source';
  }

  @override
  String get lockedTitle => 'Totum is locked';

  @override
  String get actionUnlock => 'Unlock';

  @override
  String get lockedHelp => 'Use the fingerprint or face set up on the phone.';

  @override
  String get actionLater => 'Later';

  @override
  String get laterHint => 'Press and hold for a reminder';

  @override
  String get actionLeave => 'Don\'t answer';

  @override
  String get actionAwait => 'Put it back to waiting';

  @override
  String get statusUnanswered => 'Left unanswered';

  @override
  String get leftUnanswered => 'No longer waiting for you';

  @override
  String get leaveHint =>
      'Nothing is sent to the agent. It comes back only if it writes something new.';

  @override
  String get leftHint =>
      'It comes back only if it writes something new. You can still answer.';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionBackToList => 'Back to the list';

  @override
  String get statusSetAside => 'Set aside';

  @override
  String statusReminder(String time) {
    return 'Reminder at $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'Reminder tomorrow at $time';
  }

  @override
  String get backWaiting => 'Back among those waiting for you';

  @override
  String get actionRemindMe => 'Remind me';

  @override
  String reminderSet(String time) {
    return 'I\'ll remind you at $time';
  }

  @override
  String reminderSetTomorrow(String time) {
    return 'I\'ll remind you tomorrow at $time';
  }

  @override
  String get remindTitle => 'When should I remind you?';

  @override
  String get remindQuarter => 'In 15 minutes';

  @override
  String get remindHour => 'In an hour';

  @override
  String get remindTonight => 'This evening';

  @override
  String get remindThreeHours => 'In 3 hours';

  @override
  String get remindMorning => 'This morning';

  @override
  String get remindTomorrow => 'Tomorrow morning';

  @override
  String remindAt(String time) {
    return 'at $time';
  }

  @override
  String get remindNoNotices =>
      'Phone notifications are off: you\'ll only see the reminder inside Totum.';

  @override
  String reminderBody(String agent) {
    return 'Reminder: get back to your work with $agent';
  }

  @override
  String get newProject => 'New project';

  @override
  String get newProjectName => 'Project name';

  @override
  String get newProjectHint => 'E.g. Shopping list';

  @override
  String get newProjectNotApproved =>
      'There\'s no folder for new projects yet.';

  @override
  String get newProjectCreating => 'Creating the project on the computer…';

  @override
  String get newProjectOnComputerAction =>
      'Choose it once on the computer: Totum → Projects.';

  @override
  String get newProjectDenied => 'This phone can\'t create projects.';

  @override
  String get newProjectFolderMissing => 'The folder for new projects is gone.';

  @override
  String get newProjectInvalidName => 'This name doesn\'t work for a folder.';

  @override
  String get newProjectInvalidNameAction => 'Try letters, numbers and spaces.';

  @override
  String get newProjectNameTaken => 'There\'s already a folder with this name.';

  @override
  String get newProjectNameTakenAction =>
      'Choose another name, or pick that project from the list.';

  @override
  String get newProjectTooMany => 'The project list is full.';

  @override
  String get newProjectTooManyAction =>
      'Remove some on the computer: Totum → Projects.';

  @override
  String get newProjectFailed => 'The computer couldn\'t create the folder.';

  @override
  String get newProjectFailedAction => 'Try again, or choose another name.';

  @override
  String get newProjectUnknown =>
      'The computer didn\'t answer: the project may or may not exist.';

  @override
  String get newProjectUnknownAction =>
      'No work was started. Check the list before trying again.';

  @override
  String get messageFolderNotSeenTitle =>
      'This agent can\'t work in that folder.';

  @override
  String get messageFolderNotSeenAction =>
      'Choose another agent or another project.';

  @override
  String get reopenToSee =>
      'If this chat is open on your computer, reopen it there to see what you write here.';

  @override
  String get statusBackground => 'Working in the background';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count jobs are still running: when they end, work resumes on its own. You can write in the meantime.',
      one:
          'One job is still running: when it ends, work resumes on its own. You can write in the meantime.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay =>
      'If it is a program left on deliberately, like a server, the work is already done.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programs, such as servers, were left running.',
      one: 'One program, such as a server, was left running.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent will resume on its own at the time it set.';
  }

  @override
  String passageStays(String agent) {
    return 'It stays in the $agent app too. On your computer, wait until it has finished before writing there.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent isn\'t showing it in its own app too: it continues only in Totum.';
  }

  @override
  String modeFullAccess(String agent) {
    return 'On your computer $agent has full access: that mode doesn\'t carry over to Totum.';
  }

  @override
  String get interruptThereDetail =>
      'The work in progress stops where it is, in the window on your computer too. What is already done stays.';

  @override
  String passageLeaves(String agent) {
    return 'You will no longer be able to use it from the $agent app on your phone: to get it back there, reopen it in the app on your computer and turn remote control on again.';
  }

  @override
  String get modeOnComputer => 'Mode: the computer\'s';

  @override
  String modeTitle(String agent) {
    return 'How much can $agent do without asking you?';
  }

  @override
  String get queuedHeld => 'A message is already waiting';

  @override
  String modeNow(String mode) {
    return 'Mode: $mode';
  }

  @override
  String get modePlans => 'Plans only';

  @override
  String get modePlansDetail => 'Prepares a plan and changes nothing.';

  @override
  String get modeAsks => 'Asks first';

  @override
  String get modeAsksDetail => 'Asks for permissions as usual.';

  @override
  String get modeEdits => 'Edits files';

  @override
  String get modeEditsDetail =>
      'Edits files without asking you; asks for the rest.';

  @override
  String get modeAutomatic => 'Automatic';

  @override
  String get modeAutomaticDetail =>
      'Goes on by itself, and asks about what looks risky.';

  @override
  String get modeOther => 'Another one';

  @override
  String get modeCodexEdits => 'Ask for approval';

  @override
  String get modeCodexEditsDetail =>
      'Writes in the work folder without asking you; asks for the rest.';

  @override
  String get modeCodexAsks => 'Asks before every change';

  @override
  String get modeCodexAsksDetail =>
      'Reads by itself; asks you before changing files.';

  @override
  String get modeUnknown => 'Mode: not recognized';

  @override
  String get queuedTakeBack => 'Take the text back';

  @override
  String get modeFull => 'Full access';

  @override
  String get modeUncertain =>
      'I can\'t tell for sure which mode it had on the computer, so I\'m using the strictest one.';

  @override
  String get modeUnreadable =>
      'I don\'t recognize the mode chosen on your computer.';

  @override
  String get modeUnreadableChoose =>
      'Choose one here, or write from your computer.';

  @override
  String get modeUnreadableElsewhere => 'Write from your computer.';

  @override
  String modeLowered(String agent) {
    return 'On your computer $agent was not asking for any permission. That mode does not carry over to Totum: now it asks.';
  }

  @override
  String get modeWider => 'Letting it do more needs your fingerprint or face.';

  @override
  String get passageGo => 'Continue in Totum';

  @override
  String get passageWait => 'Hold until free';

  @override
  String get passageReady =>
      'Open on your computer. If you write, it closes there and goes on here: it is the same chat.';

  @override
  String get passageFirstTime =>
      'While you use it from here, do not write there too. When you reopen it on your computer, Totum lets it go.';

  @override
  String passageBusy(String agent) {
    return 'Goes as soon as $agent finishes on your computer.';
  }

  @override
  String get passageOpen =>
      'Open on your computer: the message goes by itself as soon as it can. While it stays open there, you may need to give permissions or stop it on the computer.';

  @override
  String get passageWaiting =>
      'Waiting: it goes by itself as soon as you close this chat on your computer.';

  @override
  String passageFollowed(String agent) {
    return 'Open in the $agent app: write there. From here you follow it and answer permissions.';
  }

  @override
  String openOtherApp(String agent) {
    return 'Open $agent';
  }

  @override
  String get passageLost =>
      'Your message was not sent. If you still need it, send it again.';

  @override
  String get passageFailedTitle => 'It did not move to Totum';

  @override
  String get passageFailedAction =>
      'The chat is still open on your computer, as it was. The message is back in the field: try again, or close the chat there.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent will read it as a suggestion: it does not count as your yes.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent suggests how to go on';
  }

  @override
  String get nextStepPick =>
      'Tap one to put it in the message: you can read it again before sending.';

  @override
  String get nextStepElsewhere =>
      'For now you can only choose on the computer.';

  @override
  String get messageProgramMissingTitle =>
      'This agent\'s program is no longer on the computer.';

  @override
  String get messageProgramMissingAction =>
      'Install it again on the computer, or choose another agent.';

  @override
  String signInNeededTitle(String agent) {
    return '$agent is not signed in to your account on the computer.';
  }

  @override
  String signInWithCommand(String command) {
    return 'On the computer, open Terminal, type $command and follow the steps, then try again. Being signed in to its app does not count here.';
  }

  @override
  String get someAgent => 'The agent';

  @override
  String signInAgain(String agent) {
    return 'This looks like a sign-in problem: sign in to $agent again on the computer, then retry.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'If $agent is closed on the computer, it starts on its own.';
  }

  @override
  String get hintComputerAsleep =>
      'If the computer is asleep or off, it cannot be woken from here. What you wrote stays.';

  @override
  String get hintUpdatesItself =>
      'As soon as you do, this page updates on its own. What you wrote stays.';

  @override
  String get newDeviceTitle => 'A new device can control your agents';

  @override
  String newDeviceBody(String names) {
    return '$names is now paired with your computer. Not you? Open Totum on the computer and revoke it.';
  }

  @override
  String get newDeviceKnown => 'It was me';

  @override
  String outboxAsleep(String computer) {
    return '$computer is asleep or offline: the message leaves as soon as it\'s back, with Totum open.';
  }

  @override
  String outboxNext(String agent) {
    return 'It leaves as soon as $agent can read it.';
  }

  @override
  String outboxUnsure(String computer) {
    return 'Sent, but it may not have arrived: Totum asks $computer as soon as it\'s back.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer isn\'t answering: what you write waits here and leaves as soon as it\'s back.';
  }

  @override
  String get outboxExpiredTitle =>
      'A message waited too long and was not sent.';

  @override
  String get outboxExpiredAction =>
      'The text is back in the field: read it again, and send it if you still need to.';

  @override
  String get outboxFullTitle => 'Too many messages are already waiting.';

  @override
  String get outboxFullAction =>
      'Cancel one, or wait for the computer to come back.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages are waiting for $computer',
      one: 'One message is waiting for $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'Waiting for you: $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'Waiting for you: $count, maybe $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'Maybe waiting for you: $maybe';
  }

  @override
  String get nothingWaits => 'Nothing is waiting for you';

  @override
  String get nothingWaitsDetail =>
      'When an agent needs you, you will find it here.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs are set aside.',
      one: 'One job is set aside.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => 'Working and finished';

  @override
  String get actionWriteOther => 'Write something else';

  @override
  String actionSeeAnswers(int count) {
    return 'See all ($count)';
  }

  @override
  String answerSent(String answer) {
    return 'Sent: $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code, $count lines',
      one: 'Code, $count line',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'Try without a computer';

  @override
  String get demoStrip => 'Sample data';

  @override
  String get demoExit => 'Exit';

  @override
  String get demoNote =>
      'Nothing here is real, and nothing is saved. To use your own agents, exit and pair your computer.';

  @override
  String get demoComputer => 'Sample computer';

  @override
  String get demoDeployTitle => 'Publish the new opening hours';

  @override
  String get demoDeployAsk =>
      'On Saturdays we now close at 1 pm. Update the site.';

  @override
  String get demoDeploySaid =>
      'I changed the hours on the contact page and in the footer. All that\'s left is to publish.';

  @override
  String get demoDeployWhy =>
      'Puts the updated page online, where everyone can see it.';

  @override
  String get demoDeployDone =>
      'Done: the new hours are online. I checked the page from a phone too.';

  @override
  String get demoDeployRefused =>
      'All right, I won\'t publish. The change is ready whenever you want it.';

  @override
  String get demoSearchTitle => 'Search recipes by ingredient';

  @override
  String get demoSearchAsk =>
      'Let people search recipes by what they have in the fridge.';

  @override
  String get demoSearchQuestion =>
      'Should I also show recipes that are missing one ingredient?';

  @override
  String get demoSearchYes => 'Yes, at the end of the list';

  @override
  String get demoSearchNo => 'No, only complete ones';

  @override
  String get demoSearchDone =>
      'Search is ready and follows your choice. I tried it with 12 recipes and it finds the right ones.';

  @override
  String get demoTestsTitle => 'Test the watering reminders';

  @override
  String get demoTestsAsk => 'Write tests for the watering reminders.';

  @override
  String get demoTestsSaid =>
      'I\'m starting with the plants that need water every day, then the weekly ones.';

  @override
  String get demoPhotosTitle => 'Speed up the photo page';

  @override
  String get demoPhotosAsk => 'The photo page is slow to open. Can you fix it?';

  @override
  String get demoPhotosDone =>
      'The page now opens in under a second; it used to take four. The photos were much larger than needed, so I resized them. They look the same.';

  @override
  String get demoReply =>
      'This is a sample reply. With your own computer, you would read your agent\'s answer here.';
}
