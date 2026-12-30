// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => '취소';

  @override
  String get actionClose => '닫기';

  @override
  String get actionRetry => '다시 시도';

  @override
  String get actionDone => '완료';

  @override
  String get actionApprove => '승인';

  @override
  String get actionReject => '거부';

  @override
  String get actionReply => '응답';

  @override
  String get actionSend => '보내기';

  @override
  String get actionDetails => '세부정보';

  @override
  String get actionOpen => '열기';

  @override
  String get actionBack => '뒤로';

  @override
  String get actionPairComputer => '컴퓨터 페어링';

  @override
  String get actionPairAgain => '다시 페어링';

  @override
  String get actionForgetComputer => '이 컴퓨터 지우기';

  @override
  String get actionForget => '지우기';

  @override
  String get actionRemoveAndPairAgain => '지우고 다시 페어링';

  @override
  String get actionOpenSession => '세션 열기';

  @override
  String get actionCheckAgain => '다시 조회';

  @override
  String get actionOpenSettings => '설정 열기';

  @override
  String get actionTypeWithKeyboard => '키보드로 입력';

  @override
  String get actionEnableNotifications => '알림 켜기';

  @override
  String get actionOpenSystemSettings => '시스템 설정 열기';

  @override
  String get statusWorking => '작업 중';

  @override
  String get statusApproval => '권한 요청';

  @override
  String get statusInput => '응답 대기';

  @override
  String get statusCompleted => '완료';

  @override
  String get statusAsks => '질문 있음';

  @override
  String get statusFinished => '완료';

  @override
  String get statusError => '멈춤';

  @override
  String get statusPaused => '일시 중지';

  @override
  String get statusOffline => '알 수 없음';

  @override
  String get stateUnknown => '상태를 알 수 없음';

  @override
  String get filtersTitle => '필터';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '내 응답 필요 $count건',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => '현재 세션이 없어요.';

  @override
  String get emptySessionsWillAppear => '에이전트의 세션이 여기에 표시돼요.';

  @override
  String get replyToSession => '세션에 응답';

  @override
  String updatedWithTimeState(String time, String state) {
    return '$time 업데이트 · $state';
  }

  @override
  String updatedState(String state) {
    return '업데이트됨 · $state';
  }

  @override
  String get reconnectingLower => '다시 연결하는 중…';

  @override
  String get connectionClosedLower => '연결 종료됨';

  @override
  String get loadingSessions => '세션을 불러오는 중…';

  @override
  String get semanticBrandSettings => 'Totum: 설정';

  @override
  String get semanticSettings => '설정';

  @override
  String get semanticNewTask => '새 작업';

  @override
  String get semanticRetryConnection => '연결 다시 시도';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
    );
    return '설정. 내 응답이 필요한 요청 $_temp0';
  }

  @override
  String get semanticNext => '다음';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. $updated 업데이트';
  }

  @override
  String get semanticCloseSheet => '닫기';

  @override
  String get semanticCloseDetails => '세부정보 닫기';

  @override
  String get semanticBackToCover => 'Cover로 돌아가기';

  @override
  String get semanticDictateReply => '응답 받아쓰기';

  @override
  String get semanticSendReply => '응답 보내기';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => '기술 세부정보 숨기기';

  @override
  String get semanticShowTechnicalDetails => '기술 세부정보 표시';

  @override
  String get semanticCloseStartNotice => '시작 알림 닫기';

  @override
  String semanticMode(String mode) {
    return '$mode 모드';
  }

  @override
  String get semanticEndListening => '듣기 종료';

  @override
  String get semanticCancelConfirmation => '확인 취소';

  @override
  String get connectionLive => '연결됨';

  @override
  String get connectionReconnecting => '다시 연결하는 중…';

  @override
  String get connectionConnecting => '연결하는 중…';

  @override
  String get connectionUpdating => '업데이트하는 중…';

  @override
  String get connectionSyncing => '동기화하는 중…';

  @override
  String get connectionClosedLabel => '연결 종료됨';

  @override
  String get accessRevokedLabel => '접근이 취소됨';

  @override
  String get computerChangedLabel => '컴퓨터 변경됨';

  @override
  String get outdatedLabel => '업데이트 필요';

  @override
  String get phoneKeysLostLabel => '휴대전화 키 분실';

  @override
  String get noComputerPaired => '페어링된 컴퓨터 없음';

  @override
  String get computerGeneric => '컴퓨터';

  @override
  String get computerFallbackName => '컴퓨터';

  @override
  String get computerShortGeneric => '컴퓨터';

  @override
  String unreachableTitle(String computer) {
    return '$computer에 연결할 수 없어요.';
  }

  @override
  String get unreachableDetail =>
      '컴퓨터가 켜져 있는지, Totum이 실행 중인지, 휴대전화와 컴퓨터가 같은 네트워크에 있는지 확인하세요.';

  @override
  String get unreachableCompactDetail =>
      '컴퓨터가 켜져 있고, Totum이 실행 중이고, 같은 네트워크에 있는지 확인하세요.';

  @override
  String get unreachableTipOn => '컴퓨터가 켜져 있어요';

  @override
  String get unreachableTipRunning => 'Totum이 실행 중이에요';

  @override
  String get unreachableTipNetwork => '휴대전화와 컴퓨터가 같은 네트워크에 있어요';

  @override
  String get unreachableAwayDetail => '외출 중인가요? VPN을 켜세요.';

  @override
  String get unreachableTipVpn => '휴대전화가 같은 네트워크에 있거나 VPN이 켜져 있어요';

  @override
  String get connectionLiveAway => '연결됨 · 브리지 경유';

  @override
  String get connectionSearchingAway => '외출 중에 컴퓨터를 찾는 중…';

  @override
  String get awayUnreachableDetail =>
      '브리지가 응답하지 않습니다. 인터넷 연결이나 서버가 켜져 있는지 확인하세요.';

  @override
  String get awayRefusedDetail =>
      '브리지가 이 휴대폰을 더 이상 인식하지 못합니다. 집에서 Totum을 한 번 열면 자동으로 갱신됩니다.';

  @override
  String get awayMissingDetail =>
      '외출 중에는 응답이 없어요. 컴퓨터가 꺼져 있거나 잠자기 상태이거나 오프라인이에요.';

  @override
  String get unreachableTipAwake => '컴퓨터가 깨어 있고 온라인 상태예요';

  @override
  String get unreachableTipAway => '외출 중: 컴퓨터의 Totum에서 방법을 선택한 다음 집에서 앱을 여세요';

  @override
  String get awayTitle => '외출 중';

  @override
  String awayDetail(String bridge) {
    return '휴대전화가 컴퓨터와 같은 네트워크에 없으면 컴퓨터에서 선택한 $bridge을(를) 거칩니다. 같은 네트워크에서는 직접 연결됩니다.';
  }

  @override
  String get awayNeedsComputer =>
      '밖에서 사용하려면 컴퓨터의 Totum 설정 ‘외출 중’에서 방법을 선택한 다음, 집에서 이 앱을 여세요.';

  @override
  String get awayTest => '외출 중 연결 테스트';

  @override
  String get awayTry => '테스트';

  @override
  String get awayTestHint => '집 네트워크를 쓰지 않고 컴퓨터를 찾아요.';

  @override
  String get awayTesting => '컴퓨터를 찾는 중… 1분 정도 걸릴 수 있어요.';

  @override
  String awayTestWorks(int seconds) {
    return '작동해요: $seconds초 만에 연결됐어요.';
  }

  @override
  String get awayTestMissing =>
      '컴퓨터가 응답하지 않아요. 깨어 있고 온라인이며 ‘외출 중’이 켜져 있는지 확인하세요.';

  @override
  String connectionClosedWithComputer(String computer) {
    return '$computer와의 연결이 종료됐어요.';
  }

  @override
  String get connectionClosedGeneric => '컴퓨터와의 연결이 종료됐어요.';

  @override
  String get connectionClosedDetail =>
      '컴퓨터가 이 버전의 앱에서 읽을 수 없는 데이터를 보냈어요. 앱이나 컴퓨터의 Totum을 업데이트한 다음 다시 시도하세요.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer에서 더 이상 이 휴대전화를 허용하지 않아요.';
  }

  @override
  String get noLongerAuthorizesGeneric => '컴퓨터에서 더 이상 이 휴대전화를 허용하지 않아요.';

  @override
  String get pairAgainToContinue => '계속 사용하려면 휴대전화를 다시 페어링하세요.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer의 신원이 변경됐어요.';
  }

  @override
  String get computerChangedIdentityGeneric => '페어링된 컴퓨터의 신원이 변경됐어요.';

  @override
  String get computerChangedDetail =>
      'Totum을 다시 설치한 후에 생길 수 있어요. 휴대전화를 다시 페어링하세요.';

  @override
  String get versionIncompatibleTitle => '버전이 호환되지 않아요.';

  @override
  String get updateAndRetryDetail => '휴대전화의 앱이나 컴퓨터의 Totum을 업데이트한 다음 다시 시도하세요.';

  @override
  String get outdatedTipApp => '휴대전화의 앱 업데이트';

  @override
  String get outdatedTipTotum => '컴퓨터의 Totum 업데이트';

  @override
  String get identityLostTitle => '이 휴대전화의 키가 분실했어요.';

  @override
  String get identityLostDetail =>
      '복원하거나 데이터를 지운 후에 생길 수 있어요. 컴퓨터를 다시 페어링하세요. 이전 페어링은 삭제돼요.';

  @override
  String get resyncComputerRestarted => '컴퓨터가 다시 시작됨: 목록을 다시 불러왔어요.';

  @override
  String get resyncPermissionsUpdated => '이 휴대전화의 권한이 업데이트됐어요.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer이(가) $time에 잠자기 상태가 되었어요';
  }

  @override
  String get computerAsleepDetail => '깨어날 때까지 에이전트가 멈춰 있어요. 여기서는 깨울 수 없어요.';

  @override
  String get computerDataNotSavedNoSpace =>
      '컴퓨터의 Totum이 업데이트되어 작동하지만, 디스크 공간이 부족해 데이터를 복사하지 못했어요. 공간을 확보하세요. 다음에 시작할 때 다시 시도해요.';

  @override
  String get computerDataNotSaved =>
      '컴퓨터의 Totum이 업데이트되어 작동하지만, 데이터를 복사하지 못했어요. 다음에 시작할 때 다시 시도해요.';

  @override
  String get computerLowBattery =>
      '컴퓨터의 배터리가 부족해요. 잠자기 상태가 되어 에이전트가 멈출 수 있어요. 전원에 연결하세요.';

  @override
  String get computerAsleepWhileWorking =>
      '에이전트가 작업하는 동안 컴퓨터가 잠자기 상태가 되었어요. 깨우면 이어서 진행돼요.';

  @override
  String get accessNotGranted =>
      '컴퓨터가 아직 이 휴대전화에 접근을 허용하지 않았어요. 컴퓨터에서 Totum → 연결 → 권한 편집을 열어 주세요.';

  @override
  String get resyncHistoryReset => '기록이 초기화됨: 목록을 다시 불러왔어요.';

  @override
  String get resyncIdleTooLong => '연결이 너무 오래 멈춰 있었음: 목록을 다시 불러왔어요.';

  @override
  String get timeNow => '방금';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 전',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 전',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 전',
    );
    return '$_temp0';
  }

  @override
  String get timeOverAWeekAgo => '일주일 넘게 전';

  @override
  String get riskHigh => '높은 위험';

  @override
  String get riskMedium => '중간 위험';

  @override
  String get riskLow => '낮은 위험';

  @override
  String get riskHighLower => '높은 위험';

  @override
  String get riskMediumLower => '중간 위험';

  @override
  String get riskLowLower => '낮은 위험';

  @override
  String get cannotDecideHere => '여기서는 더 이상 결정할 수 없어요. 컴퓨터에서 계속하세요.';

  @override
  String get agentNotAwaitingReply => '에이전트가 지금은 응답을 기다리지 않아요.';

  @override
  String get workingIndicator => '작업 중…';

  @override
  String get timelineYou => '나';

  @override
  String get timelineRequestKind => '요청';

  @override
  String get timelineResultKind => '결과';

  @override
  String get timelineWarningKind => '안내';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => '상태를 확인할 수 없어요';

  @override
  String get taskSessionUnreachable => '더 이상 접근할 수 없는 세션';

  @override
  String get taskSessionCancelled => '취소된 세션';

  @override
  String get taskSessionFailed => '오류로 종료된 세션';

  @override
  String get taskSessionEnded => '종료된 세션';

  @override
  String get taskAgentReportedError => '오류로 중지됨';

  @override
  String get taskSessionPaused => '일시 중지된 세션';

  @override
  String get taskRunning => '실행 중';

  @override
  String get taskAwaitingApproval => '승인 대기 중';

  @override
  String get taskAwaitingReply => '응답 대기 중';

  @override
  String get timelineStateUnverifiable => '에이전트가 상태를 확인할 수 없어요';

  @override
  String get timelineSessionRunning => '세션 실행 중';

  @override
  String get timelineAwaitingDecision => '세션이 내 결정을 기다리고 있어요';

  @override
  String get timelineAwaitingReply => '세션이 내 응답을 기다리고 있어요';

  @override
  String timelineRequestEntry(String risk, String action) {
    return '요청 · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return '결정이 기록됨: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return '결정이 적용됨: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return '결정이 전달되지 않음: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return '결과 미확인: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return '결정 없이 만료된 요청: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'Totum이 아직 이 세션에 연결되지 않았어요: 컴퓨터에서 계속하거나 다시 열어 주세요';

  @override
  String get capabilityRuntimeUnsupported =>
      '이 에이전트 버전은 이 작업을 지원하지 않아요: 컴퓨터에서 업데이트해 주세요';

  @override
  String get capabilityPreviewOff =>
      '이 에이전트는 휴대폰에서 이 작업이 켜져 있지 않아요: 컴퓨터에서 해 주세요';

  @override
  String get capabilityNotImplemented =>
      '에이전트가 아직 휴대폰에서 이 작업을 허용하지 않아요: 컴퓨터에서 해 주세요';

  @override
  String get reasonSessionNotGranted => '이 휴대전화에는 이 세션의 권한이 없어요.';

  @override
  String get reasonCannotReply => '이 휴대전화는 에이전트의 질문에 응답할 수 없어요.';

  @override
  String get reasonCannotAuthorize => '이 휴대전화는 에이전트의 동작을 승인할 수 없어요.';

  @override
  String get reasonRiskTooHigh => '이 휴대전화의 권한으로는 위험이 너무 높아요.';

  @override
  String get reasonAgentNoReplies => '에이전트가 여기서 보내는 응답을 받지 않아요.';

  @override
  String get reasonAgentNoDecisions => '에이전트가 여기서 내리는 결정을 받지 않아요.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return '$computer에 연결되지 않았어요: 연결을 다시 여는 중이에요. 그다음에 결정할 수 있어요.';
  }

  @override
  String reasonNotConnected(String computer) {
    return '$computer에 연결되지 않았어요: 결정하려면 연결을 복구하세요.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => '컴퓨터에서 열림, Totum이 추적 중';

  @override
  String get originPrepared => 'Totum이 준비함';

  @override
  String get originManaged => 'Totum이 시작함';

  @override
  String get originEnded => 'Totum이 시작했고 지금은 종료됨';

  @override
  String get abilityApprove => '승인하고 거부할 수 있어요.';

  @override
  String get abilityReply => '질문에 응답할 수 있어요.';

  @override
  String get abilityOnlyObserve => '볼 수만 있어요.';

  @override
  String get abilityOnlyObserveUntilConnected => '연결이 돌아올 때까지 볼 수만 있어요.';

  @override
  String get answerOnComputer => '컴퓨터에서 답해 주세요. 지금은 여기서 질문을 읽을 수만 있어요.';

  @override
  String get abilityNothingAsked => '지금은 요청하는 것이 없어요. 여기서 진행 상황을 볼 수 있어요.';

  @override
  String get sectionResting => '다른 작업';

  @override
  String get groupNoProject => '프로젝트 없음';

  @override
  String activityRead(String target) {
    return '$target 읽는 중';
  }

  @override
  String activityEdit(String target) {
    return '$target 편집 중';
  }

  @override
  String activityExecute(String target) {
    return '$target 실행 중';
  }

  @override
  String activitySearch(String target) {
    return '$target 검색 중';
  }

  @override
  String activityFetch(String target) {
    return '$target 조회 중';
  }

  @override
  String activityDelegate(String target) {
    return '다른 에이전트에 맡기는 중: $target';
  }

  @override
  String get activityRetry => '모델이 응답하지 않아 다시 시도 중';

  @override
  String activityOther(String target) {
    return '$target 사용 중';
  }

  @override
  String get questionMultiSelect => '답을 여러 개 고를 수 있어요.';

  @override
  String get abilityFollow => '에이전트의 활동을 따라갈 수 있어요.';

  @override
  String get infoAgent => '에이전트';

  @override
  String get infoComputer => '컴퓨터';

  @override
  String get infoProject => '프로젝트';

  @override
  String get infoStatus => '상태';

  @override
  String get infoOrigin => '출처';

  @override
  String get abilitiesHeader => '여기서 할 수 있는 일';

  @override
  String get technicalDetailsTitle => '기술 세부정보';

  @override
  String get capabilitiesPresent => '사용 가능한 기능';

  @override
  String get capabilitiesMissing => '사용할 수 없는 기능';

  @override
  String get techSession => '세션';

  @override
  String get techProduct => '제품';

  @override
  String get techProject => '프로젝트';

  @override
  String get techMode => '모드';

  @override
  String get techState => '상태';

  @override
  String get techRevision => '리비전';

  @override
  String get techConversation => '대화';

  @override
  String get techExecution => '실행';

  @override
  String get techRequest => '요청';

  @override
  String get techRequestRevision => '요청 리비전';

  @override
  String get techActionDigest => '동작 다이제스트';

  @override
  String get techRiskBasis => '위험 판정 기준';

  @override
  String get techNotPresent => '없음';

  @override
  String holdToVerb(String verb) {
    return '길게 눌러 $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return '다시 탭하여 $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return '두 번 탭하여 $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return '$verb 명시적 확인';
  }

  @override
  String get semanticActivateAgainToConfirm => '확인하려면 다시 활성화하세요.';

  @override
  String get semanticTwoActivationsHint =>
      '확인에는 두 번의 활성화가 필요해요: 첫 번째는 준비하고, 두 번째는 보내요.';

  @override
  String semanticHoldHint(String verb) {
    return '길게 눌러 $verb. 스크린 리더에서는 두 번 활성화하세요. 첫 번째는 확인을 준비하고, 두 번째는 보내요.';
  }

  @override
  String get alwaysAllow => '이 채팅에서 항상 허용';

  @override
  String alwaysAllowFor(String agent) {
    return '이 요청을 승인하고, 이 채팅이 이어지는 동안 $agent은(는) 다음에 대해 더 이상 묻지 않아요:';
  }

  @override
  String get verbAlways => '항상 허용';

  @override
  String get verbApprove => '승인';

  @override
  String get verbReject => '거부';

  @override
  String get verbSendReply => '응답 보내기';

  @override
  String get sensitiveOperation => '민감한 작업';

  @override
  String get startConfirmDetail =>
      '에이전트는 프로젝트 폴더에서 기본 권한으로 작업해요. 세션이 만들어지면 바로 휴대전화에서 열려요.';

  @override
  String hintNotConnectedToHub(String computer) {
    return '$computer에 연결되지 않았어요: 연결을 다시 여는 중이에요. 그다음에 시작할 수 있어요.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer가 프로젝트 요청에 응답하지 않았어요.';
  }

  @override
  String get hintLoadingProjects => '세션을 시작할 수 있는 프로젝트를 불러오는 중…';

  @override
  String get hintEmptyProjectList =>
      '에이전트가 작업할 수 있는 프로젝트가 아직 없어요. 컴퓨터에서 Totum → Projects를 열고 제안된 것을 추가하세요.';

  @override
  String get hintTruncatedProjectList => '컴퓨터가 목록을 줄였어요: 일부 프로젝트가 표시되지 않아요.';

  @override
  String hintNoProjectForAgent(String agent) {
    return '$agent를 시작할 수 있는 프로젝트가 없어요.';
  }

  @override
  String get semanticDictateInstruction => '지시 받아쓰기';

  @override
  String get cannotStartNoAction =>
      '이 휴대전화는 세션을 시작할 수 없어요. 컴퓨터에서 Totum → 연결 → 권한 편집을 열어 주세요.';

  @override
  String get cannotStartClassTooLow =>
      '이 휴대전화는 위험이 높은 세션을 시작할 수 없고, 세션 시작은 모두 위험이 높아요. 컴퓨터에서 Totum → 연결 → 권한 편집을 열어 주세요.';

  @override
  String get grantPermissionsFromComputer =>
      '컴퓨터에서 Totum → 연결 → 권한 편집을 열어 주세요.';

  @override
  String get welcomeSentence => '휴대전화에서 컴퓨터의 에이전트를 승인하고, 응답하고, 시작하세요.';

  @override
  String get welcomeStepInstall => '컴퓨터에 Totum 설치';

  @override
  String get welcomeStepPair => '이 휴대전화 페어링';

  @override
  String get settingsTitle => '설정';

  @override
  String get sectionComputer => '컴퓨터';

  @override
  String get sectionTheme => '테마';

  @override
  String get sectionNotifications => '알림';

  @override
  String get sectionVersion => '버전';

  @override
  String get versionNoAway => '외부 연결 기능이 없습니다. 컴퓨터와 같은 네트워크에서만 작동합니다.';

  @override
  String get sectionDevelopment => '개발';

  @override
  String fingerprintLabel(String fingerprint) {
    return '지문 $fingerprint';
  }

  @override
  String get techChannelState => '채널 상태';

  @override
  String get techNone => '없음';

  @override
  String get techComputerFingerprint => '컴퓨터 지문';

  @override
  String get techNotAvailable => '사용할 수 없음';

  @override
  String get techPhoneId => '휴대전화 ID';

  @override
  String get techUnknownValue => '알 수 없음';

  @override
  String get techPermissions => '권한';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return '대상 $destinations · 최고 등급 $maxClass · 종류 $kinds · 동작 $actions';
  }

  @override
  String get techCustody => '저장소';

  @override
  String get techCustodyUnreadable => '읽을 수 없음';

  @override
  String get techCustodyPaired => '컴퓨터 페어링됨, 휴대전화 신원 있음';

  @override
  String get techCustodyIdentityLost => '휴대전화 신원 분실';

  @override
  String get techCustodyReading => '읽는 중';

  @override
  String get techChannel => '채널';

  @override
  String get techChannelValue => 'TLS 1.3, 컴퓨터 인증서 검증(고정)';

  @override
  String get devOnlyInDebug => '디버그 빌드에서만 사용돼요. 릴리스 빌드에는 없어요.';

  @override
  String get devModeNormal => '일반';

  @override
  String get devSimulateRequest => '새 요청 시뮬레이션';

  @override
  String get devTestUnlock => '생체 인증 잠금 해제 테스트';

  @override
  String get devUnlockTestReason => '생체 인증 잠금 해제 테스트';

  @override
  String get devUnlockSuccess => '잠금 해제 성공';

  @override
  String get devUnlockCancelled => '잠금 해제 취소됨';

  @override
  String get devUnlockUnavailable => '생체 인증을 사용할 수 없음';

  @override
  String get devUnlockFailed => '잠금 해제 실패';

  @override
  String get forgetComputerTitle => '이 컴퓨터를 지울까요?';

  @override
  String forgetComputerDetail(Object computer) {
    return '휴대전화가 더 이상 $computer의 세션을 받지 않고 자기 키를 지워요. 다음 페어링에서는 새 휴대전화로 표시돼요. 컴퓨터에서도 없애려면 Totum → 연결에서 이 휴대전화를 해지해 주세요.';
  }

  @override
  String get themeSystem => '시스템';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get languageSystem => '시스템';

  @override
  String languageSystemInUse(String name) {
    return '시스템 언어: $name';
  }

  @override
  String get languageSystemMissing => 'Totum이 아직 이 시스템 언어를 지원하지 않아요. 영어를 사용해요.';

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
  String get notificationUnsupportedHere => '이 휴대전화에서는 알림을 사용할 수 없어요.';

  @override
  String get notificationPermissionUnknown => '권한을 확인하지 않았어요.';

  @override
  String get notificationNotAskedYet => '아직 권한을 요청하지 않았어요.';

  @override
  String get notificationAskedAtFirstPairing => '권한은 첫 컴퓨터를 페어링할 때 요청해요.';

  @override
  String get notificationDeniedForTotum => '휴대전화 설정에서 Totum 알림이 꺼져 있어요.';

  @override
  String get notificationAskedWhenPairing => '권한은 컴퓨터를 페어링할 때 요청해요.';

  @override
  String get notificationAndroidNote =>
      '페어링된 컴퓨터가 있으면 “Totum이 컴퓨터에 연결됨”이라는 고정 알림이 남아요. 앱이 백그라운드에 있는 동안 연결을 유지해 주는 알림이에요.';

  @override
  String get notificationIosNote =>
      'iPhone에서는 앱이 백그라운드에서 아직 활성 상태일 때만 알림이 와요. 잠시 후 iOS가 앱을 일시 중지하고, 다시 열기 전까지는 Totum이 알려줄 수 없어요.';

  @override
  String get notificationIosClosedNote =>
      '앱이 닫혀 있을 때 알림은 Totum의 서비스와 Apple을 거쳐 오며 새 소식이 있다는 것만 알려요. 어떤 에이전트인지, 무슨 내용인지는 담지 않아요. 알림을 끄면 이 서비스를 쓰지 않아요.';

  @override
  String get notificationSettingsFailed => '휴대전화 설정을 열 수 없어요.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '세션 $count개가 나를 기다리고 있어요',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => '요청';

  @override
  String get channelRequestsDescription => '내 결정을 기다리는 세션.';

  @override
  String get channelConnectionName => '연결';

  @override
  String get channelConnectionDescription => '백그라운드에서 컴퓨터와의 연결을 유지하는 고정 알림.';

  @override
  String get connectionNotificationBody => 'Totum이 컴퓨터에 연결됐어요';

  @override
  String get pairingIntro => '컴퓨터에서 Totum을 열고 페어링을 시작하세요. 스캔하거나 입력할 코드가 표시돼요.';

  @override
  String get pairingScanQr => 'QR 코드 스캔';

  @override
  String get pairingEnterShortCode => '짧은 코드 입력';

  @override
  String get pairingScanPrompt => '카메라를 컴퓨터에 표시된 QR 코드에 맞추세요.';

  @override
  String get pairingManualIntro => '컴퓨터에 주소와 6자리 코드가 표시돼요.';

  @override
  String get pairingAddressLabel => '컴퓨터 주소';

  @override
  String get pairingCodeLabel => '짧은 코드';

  @override
  String get pairingStart => '페어링 시작';

  @override
  String get pairingVerificationCode => '확인 코드';

  @override
  String get pairingCompareCode => '이 코드를 컴퓨터에 표시된 코드와 비교하세요.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return '사용한 시도: $total회 중 $used회.';
  }

  @override
  String get pairingAwaitingComputer => '컴퓨터를 기다리는 중…';

  @override
  String get pairingSendingRequest => '컴퓨터에 요청을 보내는 중…';

  @override
  String get pairingVerifyingComputer => '컴퓨터를 확인하는 중…';

  @override
  String get pairingConfirmOnComputer => '컴퓨터에서 확인하세요. 결과를 기다리는 중이에요.';

  @override
  String get pairingInterrupted => '페어링이 중단됐어요.';

  @override
  String get pairingConfirmedNotSaved => '컴퓨터가 확인했지만 페어링이 저장되지 않았어요. 다시 시도하세요.';

  @override
  String get pairingWaitingForComputer => '페어링됨. 컴퓨터의 확인을 기다리고 있어요…';

  @override
  String pairingConnectedTo(String computer) {
    return '$computer에 연결됐어요.';
  }

  @override
  String get pairingFirstContactFailedTitle => '컴퓨터가 아직 응답하지 않았어요.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return '페어링은 저장됐어요. $computer가 켜져 있고 같은 네트워크에 있는지 확인한 뒤 다시 시도해 주세요.';
  }

  @override
  String get removePreviousPairingTitle => '이전 페어링을 지울까요?';

  @override
  String get pairingIdentityLostDetail =>
      '컴퓨터를 다시 페어링하려면 이전 페어링을 지워야 해요. 해당 키는 더 이상 필요하지 않아요.';

  @override
  String get pairingInvalidCode => '코드가 올바르지 않아요. 컴퓨터에서 확인하세요.';

  @override
  String get pairingInvalidQr => 'QR 코드가 올바르지 않거나 다른 컴퓨터의 코드예요.';

  @override
  String get pairingInvalidAddress => '컴퓨터 주소가 올바르지 않아요.';

  @override
  String get pairingAskNewCode => '코드가 올바르지 않아요. 컴퓨터에서 새 코드를 요청하세요.';

  @override
  String get pairingExpired => '코드가 만료됐어요. 컴퓨터에서 새 코드를 요청한 다음 다시 시도하세요.';

  @override
  String get pairingCancelled =>
      '컴퓨터가 페어링을 취소했어요. 페어링된 컴퓨터가 없어요. 다시 시도할 수 있어요.';

  @override
  String get pairingAttemptsExhausted => '시도 횟수를 모두 사용했어요. 컴퓨터에서 새 코드를 요청하세요.';

  @override
  String get pairingInvalidMessage => '컴퓨터가 올바르지 않은 메시지를 보냈어요. 페어링을 다시 시도하세요.';

  @override
  String get pairingUnexpectedMessage =>
      '컴퓨터가 예상치 못한 메시지를 보냈어요. 페어링을 다시 시도하세요.';

  @override
  String get pairingUnsupportedSchema =>
      '버전이 호환되지 않아요. 앱이나 컴퓨터의 Totum을 업데이트하세요.';

  @override
  String get pairingConfirmationFailed => '컴퓨터의 확인이 올바르지 않아요. 페어링을 다시 시도하세요.';

  @override
  String get pairingChannelRejected => '보안 채널이 메시지를 거부했어요. 페어링을 다시 시도하세요.';

  @override
  String get pairingInvalidData => '컴퓨터에서 받은 데이터가 올바르지 않아요. 페어링을 다시 시도하세요.';

  @override
  String get pairingVerificationMismatch =>
      '확인 코드가 일치하지 않아요. 컴퓨터에 표시된 코드와 비교하세요.';

  @override
  String get pairingOutcomeMismatch => '페어링 결과를 확인할 수 없어요. 다시 시도하세요.';

  @override
  String get pairingInvalidState => '페어링이 예상치 못한 상태예요. 다시 시도하세요.';

  @override
  String get pairingChannelUnavailable =>
      '컴퓨터에서 연결 방법을 받지 못했어요. 컴퓨터에서 Totum을 업데이트하고 다시 연 다음 새 코드를 표시하세요.';

  @override
  String get pairingConnectionLost => '컴퓨터와의 연결이 끊어졌어요. 페어링을 다시 시도하세요.';

  @override
  String get pairingMessageTooLarge => '컴퓨터가 너무 큰 메시지를 보냈어요. 페어링을 다시 시도하세요.';

  @override
  String get pairingUnreachable =>
      '컴퓨터에 연결할 수 없어요. 휴대전화와 컴퓨터가 같은 Wi-Fi 등 같은 네트워크에 있는지 확인한 다음 다시 시도하세요.';

  @override
  String get pairingIdentityNewerApp =>
      '저장된 데이터가 이 앱보다 최신 버전을 사용해요. 앱을 업데이트하세요.';

  @override
  String get pairingIdentityUnreadable => '이 휴대전화에 저장된 데이터를 읽을 수 없어요.';

  @override
  String get pairingFailed => '페어링에 실패했어요. 다시 시도하세요.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return '이 휴대전화는 이미 $computer와 페어링되어 있어요. Totum → 연결에서 해지한 뒤 다시 시도해 주세요.';
  }

  @override
  String get messageStartNeedsConfirmationTitle => '이 시작에는 명시적 확인이 필요해요.';

  @override
  String get messageActionNeedsConfirmationTitle => '이 동작에는 명시적 확인이 필요해요.';

  @override
  String get messageHoldConfirmAction => '확인 버튼을 끝까지 길게 누르세요.';

  @override
  String get messageRequestChangedTitle => '요청이 그 사이에 변경됐어요.';

  @override
  String get messageRequestChangedAction => '업데이트된 내용을 다시 읽고 다시 결정하세요.';

  @override
  String get messageRequestUpdatedTitle => '요청이 업데이트됐어요.';

  @override
  String get messageRequestUpdatedAction => '업데이트를 기다렸다가 다시 결정하세요.';

  @override
  String get messageAlreadyResolvedTitle => '이미 처리된 요청이에요.';

  @override
  String get messageAlreadyResolvedAction =>
      '다른 곳(예: 컴퓨터)에서 이미 결정됐어요. 할 일이 없어요.';

  @override
  String get messageRequestExpiredTitle => '요청이 만료됐어요.';

  @override
  String get messageRequestExpiredAction =>
      '여기서 더는 결정할 수 없어요. 컴퓨터에서 아직 필요한지 확인하세요.';

  @override
  String get messageStartUnsupportedTitle => '에이전트가 원격으로 세션을 시작할 수 없어요.';

  @override
  String get messageActionUnsupportedTitle => '이 동작은 이 세션에서 사용할 수 없어요.';

  @override
  String get messageStartFromComputerAction => '컴퓨터에서 세션을 시작하세요.';

  @override
  String get messageContinueFromComputerAction => '컴퓨터에서 계속하세요.';

  @override
  String get messageNoAgentReadyTitle => '시작할 준비가 된 에이전트가 없어요.';

  @override
  String get messageNoAgentReadyAction => '나중에 다시 시도하거나 컴퓨터에서 에이전트를 확인하세요.';

  @override
  String get messageTargetUnavailableTitle => '지금은 세션이나 요청에 접근할 수 없어요.';

  @override
  String get messageTargetUnavailableAction =>
      '잠시 후 다시 시도하세요. 복구되지 않으면 컴퓨터에서 확인하세요.';

  @override
  String get messageProjectNotListedTitle => '프로젝트가 더 이상 컴퓨터의 목록에 없어요.';

  @override
  String get messageProjectNotListedAction =>
      '“새 작업”을 다시 열어 목록을 새로 고치거나 컴퓨터에서 확인하세요.';

  @override
  String get messageProductAmbiguousTitle => '여기서는 어떤 에이전트를 시작할지 선택할 수 없어요.';

  @override
  String get messageOperationRejectedTitle => '에이전트가 폴더나 지시를 받아들이지 않았어요.';

  @override
  String get messageCheckProjectAction => '컴퓨터에서 프로젝트를 확인한 다음 다시 시도하세요.';

  @override
  String get messageStartRejectedTitle => '시작이 받아들여지지 않았어요.';

  @override
  String get messageStartRejectedAction => '컴퓨터에서 에이전트와 프로젝트를 확인한 다음 다시 시도하세요.';

  @override
  String get messageCommandInvalidTitle => '명령이 이 요청에 유효하지 않아요.';

  @override
  String get messageCommandInvalidAction => '요청을 다시 읽고 다시 시도하세요.';

  @override
  String get messageAnotherStartTitle => '다른 시작이 아직 진행 중이에요.';

  @override
  String get messageAnotherStartAction => '결과를 기다렸다가 다시 시도하세요.';

  @override
  String get messageTooManyCommandsTitle => '명령이 너무 짧은 시간에 많이 전송됐어요.';

  @override
  String get messageWaitAndRetryAction => '잠시 기다렸다가 다시 시도하세요.';

  @override
  String get messageAgentStartFailedTitle => '에이전트가 세션을 시작하지 못했어요.';

  @override
  String get messageAgentRejectedTitle => '에이전트가 명령을 받아들이지 않았어요.';

  @override
  String get messageCheckAgentAction => '컴퓨터에서 에이전트를 확인한 다음 다시 시도하세요.';

  @override
  String get messageProtocolTitle => '프로토콜 버전이 호환되지 않아요.';

  @override
  String get messageUpdateAction => '앱이나 컴퓨터의 Totum을 업데이트하세요.';

  @override
  String get messageCannotStartTitle => '이 휴대전화는 세션을 시작할 수 없어요.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      '이 휴대전화는 이렇게 높은 위험의 동작을 결정할 수 없어요.';

  @override
  String get messageAllowStartAction =>
      '컴퓨터에서 Totum → 연결 → 권한 편집을 열거나 컴퓨터에서 시작해 주세요.';

  @override
  String get messageRaiseClassAction =>
      '컴퓨터에서 Totum → 연결 → 권한 편집을 열거나 컴퓨터에서 결정해 주세요.';

  @override
  String get messageNoSessionPermissionTitle => '이 휴대전화에는 이 세션의 권한이 없어요.';

  @override
  String get messageNoProjectPermissionTitle => '이 휴대전화에는 이 프로젝트의 권한이 없어요.';

  @override
  String get messageNoKindPermissionTitle => '이 휴대전화는 이 종류의 요청을 처리할 수 없어요.';

  @override
  String get messageDecisionsSuspendedTitle => '이 에이전트의 원격 결정이 일시 중지됐어요.';

  @override
  String get messageDecideFromComputerAction => '컴퓨터에서 결정하세요.';

  @override
  String get messageNoPermissionTitle => '이 휴대전화에는 이 작업을 할 권한이 없어요.';

  @override
  String get messageDecisionAppliedTitle => '결정이 적용됐어요.';

  @override
  String get messageCommandCancelledTitle => '명령이 취소됐어요.';

  @override
  String get messageNoEffectDecideAgainAction => '효과가 없었어요. 필요하면 다시 결정하세요.';

  @override
  String get messageOutcomeUnknownTitle => '결과가 확인되지 않았어요.';

  @override
  String get messageCommandExpiredTitle => '명령이 만료됐어요.';

  @override
  String get messageAgentCouldNotApplyTitle => '에이전트가 결정을 적용하지 못했어요.';

  @override
  String get messageComputerRejectedTitle => '컴퓨터가 명령을 거부했어요.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      '다시 시도하세요. 계속 거부되면 컴퓨터에서 권한을 확인하세요.';

  @override
  String get messageStartSentTitle => '시작을 보냈어요…';

  @override
  String get messageCommandSentTitle => '명령을 보냈어요…';

  @override
  String get messageStartRegisteredTitle => '컴퓨터가 시작을 기록했어요…';

  @override
  String get messageCommandRegisteredTitle => '컴퓨터가 명령을 기록했어요…';

  @override
  String get messageAgentCreatingSessionTitle => '에이전트가 세션을 만들고 있어요…';

  @override
  String get messageDecisionDeliveredTitle => '에이전트에게 전달됐어요.';

  @override
  String get messageCommandDeliveredTitle => '명령을 에이전트에게 전달했어요…';

  @override
  String get messageSessionStartedTitle => '세션을 시작했어요.';

  @override
  String get messageStartCancelledTitle => '시작이 취소됐어요.';

  @override
  String get messageStartExpiredTitle => '시작이 만료됐어요.';

  @override
  String get messageAgentFailedTitle => '에이전트에서 작업이 실패했어요.';

  @override
  String get messageStartRejectedByComputerTitle => '컴퓨터가 시작을 거부했어요.';

  @override
  String get messageCommandRejectedByComputerTitle => '컴퓨터가 명령을 거부했어요.';

  @override
  String get outcomeAgentNoAckCap => '에이전트가 결과를 확인하지 않았어요';

  @override
  String get outcomeConnectionLostCap => '에이전트와의 연결이 끊어졌어요';

  @override
  String get outcomeNoSignCap => '에이전트가 기한 안에 응답이 없었어요';

  @override
  String get outcomeUnverifiableCap => '결과를 확인할 수 없어요';

  @override
  String get outcomeAgentNoAck => '에이전트가 결과를 확인하지 않음';

  @override
  String get outcomeConnectionLost => '에이전트와의 연결이 끊어짐';

  @override
  String get outcomeNoSign => '에이전트가 기한 안에 응답이 없었음';

  @override
  String get outcomeUnverifiable => '결과를 확인할 수 없음';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause. 하지만 세션이 만들어진 것으로 표시돼요. 다시 시도하기 전에 컴퓨터에서 확인하세요. 이미 작업 중일 수 있어요.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return '성공도 실패도 가정하지 마세요. $reason. 다시 시도하기 전에 컴퓨터에서 확인하세요.';
  }

  @override
  String get messageSessionWillAppearAction => '곧 목록에 표시돼요. 보이지 않으면 앱을 다시 여세요.';

  @override
  String get messageStartFailedWithSessionTitle => '시작 실패: 세션은 있지만 시작되지 않았어요.';

  @override
  String get messageCheckSessionAction => '다시 시도하기 전에 컴퓨터에서 확인하세요.';

  @override
  String get messageStartFailedNoSessionTitle => '시작 실패: 세션이 만들어지지 않았어요.';

  @override
  String get messageStartOutcomeUnknownTitle => '시작 결과가 확인되지 않았어요.';

  @override
  String get messageComputerRestartedAction =>
      '컴퓨터의 Totum이 전달하기 전에 다시 시작됐어요. 세션이 만들어지지 않았어요. 다시 시도하세요.';

  @override
  String get messageNotTakenInChargeAction =>
      '컴퓨터가 제때 접수하지 않았어요. 세션이 만들어지지 않았어요. 다시 시도하세요.';

  @override
  String get messageComputerRejectedStartTitle => '컴퓨터가 시작을 거부했어요.';

  @override
  String get messageNoConnectionTitle => '컴퓨터에 연결되지 않았어요.';

  @override
  String get messageCommandNotSentAction => '명령이 전송되지 않았어요. 연결이 돌아오면 다시 시도하세요.';

  @override
  String get messageSendFailedTitle => '전송에 실패했어요.';

  @override
  String get messageSendFailedAction =>
      '결과를 알 수 없어요. 다시 연결하면 앱이 다시 보내기 전에 컴퓨터에 물어봐요.';

  @override
  String get messageStartNotSentAction => '시작이 전송되지 않았어요. 연결이 돌아오면 다시 시도하세요.';

  @override
  String get messageExpiredInQueueTitle => '명령이 전송되기 전에 만료됐어요.';

  @override
  String get messageNeverSentAction => '전송된 적이 없어요. 필요하면 다시 결정하세요.';

  @override
  String get messageDiscardedTitle => '앱이 명령을 버렸어요.';

  @override
  String get messageDiscardedAction =>
      '명령에 올바르지 않은 부분이 있어요. 다시 시도하세요. 다시 발생하면 앱을 업데이트하세요.';

  @override
  String get messageUnlockUnavailableTitle => '생체 인증 잠금 해제를 사용할 수 없어요.';

  @override
  String get messageUnlockDecideAction =>
      '휴대전화에서 지문이나 얼굴 인식를 설정하거나 컴퓨터에서 결정하세요. 결정이 전송되지 않았어요.';

  @override
  String get messageUnlockStartAction =>
      '휴대전화에서 지문이나 얼굴 인식를 설정하거나 컴퓨터에서 세션을 시작하세요. 시작이 전송되지 않았어요.';

  @override
  String get messageRequestClosedTitle => '이 요청은 더 이상 열려 있지 않아요.';

  @override
  String get messageNothingToDecideAction => '결정할 것이 없어요. 컴퓨터에서 아직 필요한지 확인하세요.';

  @override
  String get messageAgentNotWaitingTitle => '에이전트가 더 이상 응답을 기다리지 않아요.';

  @override
  String get messageNothingToSendAction => '보낼 것이 없어요.';

  @override
  String get messageReplyFromComputerAction => '컴퓨터에서 응답하세요.';

  @override
  String get messageStartInProgressTitle => '시작이 이미 진행 중이에요.';

  @override
  String get messageWaitOutcomeAction => '다른 시작을 하기 전에 결과를 기다리세요.';

  @override
  String get messageStartExpiredNoReceiptTitle => '영수증 없이 시작이 만료됐어요.';

  @override
  String get messageStoppedFollowingAction =>
      '클라이언트가 더 이상 따라가지 않아요. 재전송도, 확인된 세션도 없어요. 컴퓨터에서 확인하세요.';

  @override
  String get messageStartNotRegisteredTitle => '시작이 만료됐고 컴퓨터에 등록되지 않았어요.';

  @override
  String get messageNoSessionRetryAction => '세션이 만들어지지 않았어요. 다시 시도하세요.';

  @override
  String get messageStartLateTitle => '시작이 확인되지 않았어요.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds초',
    );
    return '$_temp0 안에 결과가 없었어요. 시작이 확인되지 않았어요. 다시 조회하거나 컴퓨터에서 확인하세요.';
  }

  @override
  String get sessionStartedToast => '세션이 시작됐어요. 여기를 탭하여 여세요.';

  @override
  String get biometricConfirmReason => '본인인지 확인해 주세요';

  @override
  String get dictationOnDeviceNotice =>
      '받아쓰기는 이 휴대전화에서 이뤄져요. 오디오는 기기를 벗어나지 않아요.';

  @override
  String get dictationServiceNotice =>
      '받아쓰기는 휴대전화의 음성 서비스를 사용해요. 오디오가 Apple이나 Google로 전송될 수 있어요.';

  @override
  String get dictationAskServiceTitle => '이 휴대전화는 자체적으로 받아쓰기를 할 수 없어요';

  @override
  String get dictationAskServiceAction =>
      '휴대전화의 음성 서비스를 쓸 수 있어요. 오디오가 Apple이나 Google로 전송될 수 있어요.';

  @override
  String get dictationUseService => '음성 서비스 사용';

  @override
  String get dictationServiceSettingNote =>
      '휴대전화가 자체적으로 받아쓰기를 할 수 없을 때만 필요해요. 오디오가 Apple이나 Google로 전송될 수 있어요.';

  @override
  String get dictationNoMicrophoneTitle => 'Totum이 마이크를 사용할 수 없어요.';

  @override
  String get dictationNoMicrophoneAction =>
      '받아쓰기를 하려면 휴대전화 설정에서 Totum에 마이크를 허용하고(iPhone에서는 음성 인식도 함께) 다시 시도하세요.';

  @override
  String get dictationNoServiceTitle => '휴대전화의 음성 인식을 사용할 수 없어요.';

  @override
  String get dictationNoServiceAction =>
      '지금은 이 휴대전화에서 받아쓰기를 할 수 없어요. 키보드로 입력하세요.';

  @override
  String get dictationNoSpeechTitle => '목소리를 듣지 못했어요.';

  @override
  String get dictationNoSpeechAction => '마이크에 가까이 가서 다시 말하세요.';

  @override
  String get dictationNetworkTitle => '음성 서비스가 응답하지 않았어요.';

  @override
  String get dictationNetworkAction => '연결을 확인하고 다시 말하세요.';

  @override
  String get dictationAudioTitle => '마이크를 사용할 수 없어요.';

  @override
  String get dictationAudioAction => '다른 앱이 사용 중일 수 있어요. 그 앱을 닫고 다시 말하세요.';

  @override
  String get dictationBusyTitle => '음성 서비스를 사용 중이에요.';

  @override
  String get dictationBusyAction => '잠시 기다렸다가 다시 말하세요.';

  @override
  String get dictationLanguageTitle => '이 언어는 받아쓰기를 사용할 수 없어요.';

  @override
  String get dictationLanguageAction => '휴대전화 설정에 언어를 추가하거나 키보드로 입력하세요.';

  @override
  String get dictationDisabledTitle => '음성 인식이 꺼져 있어요.';

  @override
  String get dictationDisabledAction => '휴대전화 설정에서 켜거나 키보드로 입력하세요.';

  @override
  String get dictationListenFailedTitle => '듣기를 시작하지 못했어요.';

  @override
  String get dictationListenFailedAction => '다시 말하세요. 시작되지 않으면 앱을 닫고 다시 여세요.';

  @override
  String get dictationInterruptedTitle => '받아쓰기가 중단됐어요.';

  @override
  String get dictationInterruptedAction => '다시 말하세요. 계속되면 키보드로 입력하세요.';

  @override
  String get voicePreparingMicrophone => '마이크를 준비하는 중…';

  @override
  String get voiceListeningPrompt => '듣고 있어요. 말씀하세요.';

  @override
  String get voiceListeningOrAsk =>
      '듣고 있어요. 필요한 것을 말하거나 “Codex는 뭐 하고 있어?”라고 물어보세요.';

  @override
  String get voiceSettingsFailed => '설정을 열 수 없어요. 휴대전화에서 열어 주세요.';

  @override
  String get permissionCamera => '카메라는 페어링 QR 코드를 읽는 데 사용해요.';

  @override
  String get permissionFaceId => 'Face ID는 이 기기에서 Totum 잠금을 해제하는 데 사용해요.';

  @override
  String get permissionLocalNetwork =>
      'Totum은 데몬이 실행 중인 컴퓨터에 연결할 때 로컬 네트워크를 사용해요.';

  @override
  String get permissionMicrophone =>
      '마이크는 에이전트에 보낼 응답과 새 작업의 지시를 Totum에 받아쓰기하는 데 사용해요.';

  @override
  String get permissionSpeechRecognition =>
      '휴대전화의 음성 인식이 에이전트에게 말한 내용을 텍스트로 바꿔요. 휴대전화가 지원하면 목소리는 기기를 벗어나지 않아요.';

  @override
  String get requestChanged => '요청이 바뀌었어요. 결정하기 전에 다시 읽어 주세요.';

  @override
  String get actionCopy => '복사';

  @override
  String get copied => '복사됨';

  @override
  String get timelineTitle => '기록';

  @override
  String failureUnknown(String agent) {
    return '$agent이(가) 이유를 알려 주지 않았어요. 컴퓨터에서 확인하세요.';
  }

  @override
  String get fullMessageLoading => '전체 답변을 불러오는 중…';

  @override
  String get fullMessageMissing => '여기에는 가운데 부분이 빠져 있어요. 전체 답변은 컴퓨터에 있어요.';

  @override
  String get conversationLoading => '이전 메시지를 불러오는 중…';

  @override
  String get conversationMissing => '지금은 이전 메시지를 읽을 수 없습니다.';

  @override
  String get conversationPartial => '이전 내용은 에이전트가 요약하여 여기에서는 더 이상 읽을 수 없습니다.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent이(가) 권한을 요청해요';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent이(가) 답변을 기다려요';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent이(가) 끝났어요';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent이(가) 오류로 멈췄어요';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '세션 $count개에 새 소식이 있어요',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return '선택됨. $row';
  }

  @override
  String get actionInterrupt => '중지';

  @override
  String get verbInterrupt => '중단';

  @override
  String get verbSendInstruction => '지시 보내기';

  @override
  String interruptTitle(String agent) {
    return '$agent을(를) 중단할까요?';
  }

  @override
  String get interruptDetail => '진행 중인 작업이 그 자리에서 멈춰요. 이미 한 작업은 남아 있어요.';

  @override
  String get answerAllFirst => '먼저 모든 질문에 답해 주세요.';

  @override
  String get answerOther => '다른 답을 입력…';

  @override
  String get decideFirst => '먼저 열린 요청을 승인하거나 거부해 주세요.';

  @override
  String get abilityInstruct => '지시를 보낼 수 있어요.';

  @override
  String get abilityInterrupt => '중단할 수 있어요.';

  @override
  String suggestToAgent(String agent) {
    return '$agent에게 제안하기';
  }

  @override
  String suggestWhenFinished(String agent) {
    return '$agent의 다음 답변이 끝나면 사용할 수 있어요.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return '제안을 보내는 중이에요. $agent의 확인을 기다리고 있어요.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent에게는 허가가 아니라 내 제안으로 전달돼요. 컴퓨터에서 이미 허용된 작업은 바로 할 수 있어요.';
  }

  @override
  String autonomyEdits(String agent) {
    return '마지막 확인 때 $agent에서 묻지 않고 파일을 수정하고 있었어요.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return '마지막 확인 때 $agent의 자동 모드가 켜져 있었어요. 묻지 않고 작업할 수 있어요.';
  }

  @override
  String autonomyEverything(String agent) {
    return '마지막 확인 때 $agent에서 어떤 허가도 요청하지 않았어요. 묻지 않고 무엇이든 할 수 있어요.';
  }

  @override
  String get suggestionSentTitle => '제안을 보냈어요';

  @override
  String suggestionResumedTitle(String agent) {
    return '$agent에서 확인했어요';
  }

  @override
  String get suggestionNotDeliveredTitle => '제안이 전달되지 않았어요';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent에 전달되지 않았고 대기 중인 내용도 없어요. 다시 입력할 수 있어요.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return '보냈지만 $agent에서 확인했는지는 알 수 없어요';
  }

  @override
  String get suggestionUnsureAction => '다시 보내기 전에 세션을 확인해 주세요.';

  @override
  String get verbSendSuggestion => '제안 보내기';

  @override
  String get abilitySuggest => '답변이 끝났을 때 제안을 보낼 수 있어요.';

  @override
  String get reasonSessionGone =>
      'Totum에서 이 세션이 더 이상 보이지 않아요. 계속하려면 컴퓨터에서 다시 열어 주세요.';

  @override
  String get nothingToInterrupt => '이미 끝났어요. 중단할 작업이 없어요.';

  @override
  String get sessionMissing =>
      'Totum에서 이 세션이 더 이상 보이지 않아요. 컴퓨터에 아직 열려 있다면 목록에서 찾을 수 있어요.';

  @override
  String get backToList => '목록으로 돌아가기';

  @override
  String get pairingWrongCode => '코드가 일치하지 않아요. 컴퓨터에 새 코드를 표시하고 그 코드를 입력하세요.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent이(가) 아직 작업 중이라 메시지를 보내지 않았어요.';
  }

  @override
  String get messageAgentBusyAction => '작업이 끝나면 다시 보내거나 작업을 중단하세요.';

  @override
  String agentWaits(String agent) {
    return '$agent이(가) 기다리고 있어요';
  }

  @override
  String get actionHandOff => '맡기기';

  @override
  String get readWhole => '전체 읽기';

  @override
  String get onlyRefuse =>
      '이 명령은 전체를 확실하게 보여줄 수 없어요. 너무 길거나 보이지 않는 문자가 들어 있어요. 여기서는 거부만 할 수 있어요. 승인하려면 컴퓨터를 사용하세요.';

  @override
  String get secretsCovered => '비밀 값은 •••로 표시돼요.';

  @override
  String get wantsPermission => '이 작업의 권한을 요청해요';

  @override
  String get actionShowAll => '모두 보기';

  @override
  String writeWhenFinished(String agent) {
    return '$agent이(가) 작업 중이에요. 끝나면 쓸 수 있어요.';
  }

  @override
  String get handOffTitle => '무엇이 필요한가요?';

  @override
  String get handOffHint => '편하게 말해 주세요. 예: 내 식당 테이블을 예약하는 앱';

  @override
  String get handOffWho => '누구에게 맡길까요?';

  @override
  String get handOffWhere => '어디서 작업할까요?';

  @override
  String handOffTo(String agent) {
    return '$agent에게 맡기기';
  }

  @override
  String othersCount(int count) {
    return '$count개 더';
  }

  @override
  String allCount(int count) {
    return '전체 ($count)';
  }

  @override
  String get searchHint => '검색';

  @override
  String get searchNothing => '결과가 없어요.';

  @override
  String get searchWorks => '작업 검색';

  @override
  String get searchRecent => '최근';

  @override
  String searchNoWorks(String words) {
    return '“$words”에 맞는 작업이 없습니다';
  }

  @override
  String get passOn => '다른 에이전트에게 넘기기';

  @override
  String passOnIntro(String agent) {
    return '$agent의 이 답변에서 시작하세요:';
  }

  @override
  String get interruptedWork => '작업 중에 프로그램이 닫혀 중간에 멈췄어요.';

  @override
  String get interruptedResume => '작업 중에 프로그램이 닫혀 중간에 멈췄어요. 메시지를 보내면 이어서 진행해요.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent이(가) 지금은 메시지를 받을 수 없어 보내지 않았어요.';
  }

  @override
  String get messageNotTakenAction => '컴퓨터에서 채팅이 열려 있다면 닫고 다시 시도하세요.';

  @override
  String queuedWaiting(String agent) {
    return '대기 중: $agent이(가) 작업을 마치면 저절로 전달돼요.';
  }

  @override
  String get mayNeedYou => '컴퓨터에서 답변을 기다리고 있을 수 있어요';

  @override
  String get queuedWithdraw => '메시지 취소';

  @override
  String get queuedLost => '메시지가 전달되지 않았어요. 작업이 먼저 멈췄어요.';

  @override
  String queuedTooLate(String agent) {
    return '이미 늦었어요. $agent이(가) 벌써 받았어요.';
  }

  @override
  String get queuedWithdrawn => '메시지를 취소했어요.';

  @override
  String get filterAgent => '에이전트';

  @override
  String get filterStage => '진행 상황';

  @override
  String get filterProject => '프로젝트';

  @override
  String get filterOrder => '순서';

  @override
  String get orderRecent => '최신순';

  @override
  String get orderWaiting => '나를 기다리는 순';

  @override
  String get phaseWaiting => '나를 기다림';

  @override
  String get phaseWorking => '작업 중';

  @override
  String get phaseDone => '완료';

  @override
  String get phaseStopped => '중단됨';

  @override
  String get filterClear => '초기화';

  @override
  String get filterNothing => '이 필터에 맞는 작업이 없습니다.';

  @override
  String get filterApprovals => '승인 대기';

  @override
  String get filterQuestions => '질문';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개 보기',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다른 작업 $count개가 기다리고 있습니다',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => '에이전트';

  @override
  String get sectionSecurity => '보안';

  @override
  String get sectionVoice => '음성';

  @override
  String get sectionLook => '모양';

  @override
  String get sectionInfo => '정보';

  @override
  String get forgetComputerHint => '연결과 키를 삭제합니다';

  @override
  String get tellAuthorization => '권한을 요청할 때';

  @override
  String get tellAnswer => '질문이 있을 때';

  @override
  String get tellFinished => '끝났을 때';

  @override
  String get tellFailed => '오류로 멈췄을 때';

  @override
  String get quietNights => '22시부터 8시까지 조용히';

  @override
  String get quietNightsHint => '권한 요청만 옵니다';

  @override
  String get confirmPermissions => '권한 승인';

  @override
  String get confirmIfRisky => '위험하면 지문';

  @override
  String get confirmAlways => '항상 지문';

  @override
  String get confirmSends => '답장과 맡기기';

  @override
  String get sendsStart => '한 번 탭, 맡길 때 지문';

  @override
  String get sendsNone => '모두 한 번 탭';

  @override
  String get sendsAll => '모두 지문';

  @override
  String get lockApp => '앱 잠금';

  @override
  String get lockAppHint => '열 때마다 지문 또는 얼굴';

  @override
  String get proofUnavailable => '이 설정을 쓰려면 먼저 휴대폰에 지문이나 얼굴을 등록하세요.';

  @override
  String get dictationLanguage => '받아쓰기 언어';

  @override
  String get likeTheApp => '앱과 같게';

  @override
  String get appLanguageLabel => '앱 언어';

  @override
  String get accentLabel => '버튼 색상';

  @override
  String get accentLime => 'Totum 그린';

  @override
  String get accentBlue => '파랑';

  @override
  String get accentViolet => '보라';

  @override
  String get accentMint => '민트';

  @override
  String get accentCoral => '코랄';

  @override
  String get accentPink => '분홍';

  @override
  String get accentNeutral => '중립';

  @override
  String get agentShowWorks => '작업 보기';

  @override
  String get agentSymbol => '기호';

  @override
  String get agentColor => '색상';

  @override
  String get agentOwnLogo => '자체 로고';

  @override
  String get agentLookNote => '에이전트가 표시되는 모든 곳에 적용되며, 커버 화면도 포함됩니다.';

  @override
  String get signTerminal => '터미널';

  @override
  String get signCode => '코드';

  @override
  String get signBinary => '0과 1';

  @override
  String get signCursor => '텍스트 커서';

  @override
  String get signBranch => '브랜치';

  @override
  String get signCircuits => '회로';

  @override
  String get signBraces => '중괄호';

  @override
  String get signLaptop => '노트북';

  @override
  String get signRobot => '로봇';

  @override
  String get signChip => '칩';

  @override
  String get signAt => '골뱅이';

  @override
  String get signNetwork => '네트워크';

  @override
  String get signDialog => '대화';

  @override
  String get signFile => '파일';

  @override
  String get signFolder => '폴더';

  @override
  String get signWindow => '창';

  @override
  String get signColumns => '두 칸';

  @override
  String get signPullRequest => '풀 리퀘스트';

  @override
  String get signMerge => '병합';

  @override
  String get signSearch => '검색';

  @override
  String get signBrackets => '대괄호';

  @override
  String get signRegex => '점과 별표';

  @override
  String get signHash => '해시 기호';

  @override
  String get signBug => '버그';

  @override
  String get signPackage => '패키지';

  @override
  String get signWorkflow => '워크플로';

  @override
  String get signBlocks => '블록';

  @override
  String get signKeyboard => '키보드';

  @override
  String get signMouse => '마우스';

  @override
  String get signDatabase => '데이터베이스';

  @override
  String get signServer => '서버';

  @override
  String get signCloud => '클라우드';

  @override
  String get signWifi => 'Wi-Fi';

  @override
  String get signPlug => '플러그';

  @override
  String get signKey => '열쇠';

  @override
  String get signMonitor => '모니터';

  @override
  String get signPhone => '휴대폰';

  @override
  String get signDisk => '드라이브';

  @override
  String get signRouter => '공유기';

  @override
  String get signGamepad => '게임패드';

  @override
  String get signBolt => '번개';

  @override
  String get signCompare => '한 쌍';

  @override
  String get agentLookReset => '처음으로 되돌리기';

  @override
  String get tintOrange => '주황';

  @override
  String get tintBrown => '갈색';

  @override
  String get tintOlive => '올리브';

  @override
  String get tintGreen => '초록';

  @override
  String get tintTeal => '청록';

  @override
  String get tintSky => '하늘색';

  @override
  String get tintIndigo => '남색';

  @override
  String get agentPicture => '내 이미지';

  @override
  String get agentPictureNote => '기호 대신 사용할 수 있습니다. 이 휴대폰에만 저장됩니다.';

  @override
  String get agentPicturePick => '선택';

  @override
  String get agentPictureChange => '변경';

  @override
  String get agentPictureFailed => '이 이미지를 사용할 수 없습니다. 다른 이미지를 선택해 보세요.';

  @override
  String get textSizeLabel => '글자 크기';

  @override
  String get textSizeNormal => '보통';

  @override
  String get textSizeLarge => '크게';

  @override
  String get textSizeLargest => '최대';

  @override
  String get privacyTitle => '개인정보 보호';

  @override
  String get privacyNote =>
      '대화는 컴퓨터에 남습니다. 여기에는 전송 대기 중인 메시지만 암호화되어 최대 12시간 동안 남습니다. 알림에는 에이전트 이름만 나옵니다.';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get privacyRead => '읽기';

  @override
  String get licenseTitle => '라이선스';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. GNU Affero General Public License 버전 3에 따른 자유 소프트웨어이며 어떠한 보증도 없습니다. 소스 코드: $source';
  }

  @override
  String get lockedTitle => 'Totum이 잠겨 있습니다';

  @override
  String get actionUnlock => '잠금 해제';

  @override
  String get lockedHelp => '휴대폰에 등록한 지문이나 얼굴을 사용하세요.';

  @override
  String get actionLater => '나중에';

  @override
  String get laterHint => '길게 눌러 알림 설정';

  @override
  String get actionLeave => '답하지 않기';

  @override
  String get actionAwait => '기다리는 목록으로 되돌리기';

  @override
  String get statusUnanswered => '답하지 않음';

  @override
  String get leftUnanswered => '더 이상 기다리지 않습니다';

  @override
  String get leaveHint => '에이전트에게는 아무것도 전달되지 않습니다. 새 내용을 쓸 때만 다시 나타납니다.';

  @override
  String get leftHint => '새 내용을 쓸 때만 다시 나타납니다. 지금도 답할 수 있습니다.';

  @override
  String get actionUndo => '실행 취소';

  @override
  String get actionBackToList => '목록으로 되돌리기';

  @override
  String get statusSetAside => '보류됨';

  @override
  String statusReminder(String time) {
    return '$time에 알림';
  }

  @override
  String statusReminderTomorrow(String time) {
    return '내일 $time에 알림';
  }

  @override
  String get backWaiting => '기다리는 목록으로 되돌렸습니다';

  @override
  String get actionRemindMe => '알려 줘';

  @override
  String reminderSet(String time) {
    return '$time에 알려 드릴게요';
  }

  @override
  String reminderSetTomorrow(String time) {
    return '내일 $time에 알려 드릴게요';
  }

  @override
  String get remindTitle => '언제 알려 드릴까요?';

  @override
  String get remindQuarter => '15분 후';

  @override
  String get remindHour => '1시간 후';

  @override
  String get remindTonight => '오늘 저녁';

  @override
  String get remindThreeHours => '3시간 후';

  @override
  String get remindMorning => '오늘 아침';

  @override
  String get remindTomorrow => '내일 아침';

  @override
  String remindAt(String time) {
    return '$time';
  }

  @override
  String get remindNoNotices => '휴대폰 알림이 꺼져 있어 Totum 안에서만 알림이 보입니다.';

  @override
  String reminderBody(String agent) {
    return '알림: $agent 작업을 이어서 하세요';
  }

  @override
  String get newProject => '새 프로젝트';

  @override
  String get newProjectName => '프로젝트 이름';

  @override
  String get newProjectHint => '예: 장보기 목록';

  @override
  String get newProjectNotApproved => '새 프로젝트용 폴더가 아직 없습니다.';

  @override
  String get newProjectCreating => '컴퓨터에서 프로젝트를 만드는 중…';

  @override
  String get newProjectOnComputerAction =>
      '컴퓨터에서 한 번만 선택하세요: Totum → Projects.';

  @override
  String get newProjectDenied => '이 휴대폰에서는 프로젝트를 만들 수 없습니다.';

  @override
  String get newProjectFolderMissing => '새 프로젝트용 폴더가 더 이상 없습니다.';

  @override
  String get newProjectInvalidName => '폴더에 쓸 수 없는 이름입니다.';

  @override
  String get newProjectInvalidNameAction => '문자, 숫자, 공백으로 시도해 보세요.';

  @override
  String get newProjectNameTaken => '같은 이름의 폴더가 이미 있습니다.';

  @override
  String get newProjectNameTakenAction => '다른 이름을 쓰거나 목록에서 그 프로젝트를 선택하세요.';

  @override
  String get newProjectTooMany => '프로젝트 목록이 가득 찼습니다.';

  @override
  String get newProjectTooManyAction => '컴퓨터에서 몇 개를 제거하세요: Totum → Projects.';

  @override
  String get newProjectFailed => '컴퓨터가 폴더를 만들지 못했습니다.';

  @override
  String get newProjectFailedAction => '다시 시도하거나 다른 이름을 선택하세요.';

  @override
  String get newProjectUnknown => '컴퓨터가 응답하지 않아 프로젝트가 만들어졌는지 알 수 없습니다.';

  @override
  String get newProjectUnknownAction => '시작된 작업은 없습니다. 다시 시도하기 전에 목록을 확인하세요.';

  @override
  String get messageFolderNotSeenTitle => '이 에이전트는 그 폴더에서 작업할 수 없습니다.';

  @override
  String get messageFolderNotSeenAction => '다른 에이전트나 다른 프로젝트를 선택하세요.';

  @override
  String get reopenToSee => '이 채팅이 컴퓨터에서 열려 있다면, 다시 열어야 여기서 쓴 내용이 보여요.';

  @override
  String get statusBackground => '백그라운드에서 작업 중';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개가 아직 진행 중이에요. 끝나면 스스로 다시 시작해요. 그동안 글을 쓸 수 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay => '서버처럼 일부러 켜 둔 프로그램이라면 작업은 이미 끝난 거예요.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '서버 같은 프로그램 $count개가 켜진 채로 있어요.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent이(가) 정해 둔 시간에 스스로 다시 시작해요.';
  }

  @override
  String passageStays(String agent) {
    return '$agent 앱에도 남아 있어요. 컴퓨터에서는 끝날 때까지 기다렸다가 쓰세요.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent가 자체 앱에는 표시하지 않아요. Totum에서만 이어져요.';
  }

  @override
  String modeFullAccess(String agent) {
    return '컴퓨터에서 $agent에 전체 접근 권한이 있어요. 이 모드는 Totum으로 넘어오지 않아요.';
  }

  @override
  String get interruptThereDetail =>
      '진행 중인 작업이 컴퓨터 창에서도 그 자리에서 멈춰요. 이미 한 작업은 남아 있어요.';

  @override
  String passageLeaves(String agent) {
    return '휴대폰의 $agent 앱에서는 더 이상 쓸 수 없어요. 거기서 다시 쓰려면 컴퓨터의 앱에서 다시 열고 원격 제어를 다시 켜세요.';
  }

  @override
  String get modeOnComputer => '모드: 컴퓨터의 모드';

  @override
  String modeTitle(String agent) {
    return '$agent이(가) 묻지 않고 어디까지 할 수 있나요?';
  }

  @override
  String get queuedHeld => '이미 대기 중인 메시지가 있어요';

  @override
  String modeNow(String mode) {
    return '모드: $mode';
  }

  @override
  String get modePlans => '계획만';

  @override
  String get modePlansDetail => '계획만 세우고 아무것도 바꾸지 않아요.';

  @override
  String get modeAsks => '먼저 물어보기';

  @override
  String get modeAsksDetail => '평소처럼 권한을 물어봐요.';

  @override
  String get modeEdits => '파일 수정';

  @override
  String get modeEditsDetail => '파일은 묻지 않고 수정하고, 나머지는 물어봐요.';

  @override
  String get modeAutomatic => '자동';

  @override
  String get modeAutomaticDetail => '스스로 진행하고, 위험해 보이는 것은 물어봐요.';

  @override
  String get modeOther => '다른 모드';

  @override
  String get modeCodexEdits => '승인 요청';

  @override
  String get modeCodexEditsDetail => '작업 폴더에는 묻지 않고 쓰고, 나머지는 물어봅니다.';

  @override
  String get modeCodexAsks => '변경할 때마다 확인';

  @override
  String get modeCodexAsksDetail => '읽기는 스스로 하고, 파일을 바꾸기 전에 물어봅니다.';

  @override
  String get modeUnknown => '모드: 인식할 수 없음';

  @override
  String get queuedTakeBack => '텍스트 되찾기';

  @override
  String get modeFull => '전체 접근';

  @override
  String get modeUncertain => '컴퓨터에서 어떤 모드였는지 확실하지 않아, 안전을 위해 가장 엄격한 모드를 사용해요.';

  @override
  String get modeUnreadable => '컴퓨터에서 선택한 모드를 알 수 없어요.';

  @override
  String get modeUnreadableChoose => '여기서 하나를 고르거나 컴퓨터에서 작성하세요.';

  @override
  String get modeUnreadableElsewhere => '컴퓨터에서 작성하세요.';

  @override
  String modeLowered(String agent) {
    return '컴퓨터에서는 $agent이(가) 권한을 전혀 묻지 않았어요. 그 모드는 Totum으로 넘어오지 않아요. 이제는 물어봐요.';
  }

  @override
  String get modeWider => '더 많이 맡기려면 지문이나 얼굴 인증이 필요해요.';

  @override
  String get passageGo => 'Totum에서 계속하기';

  @override
  String get passageWait => '대기시키기';

  @override
  String get passageReady => '컴퓨터에 열려 있어요. 쓰면 거기서는 닫히고 여기서 이어져요. 같은 채팅이에요.';

  @override
  String get passageFirstTime =>
      '여기서 쓰는 동안에는 거기서 쓰지 마세요. 컴퓨터에서 다시 열면 Totum이 채팅을 놓아줘요.';

  @override
  String passageBusy(String agent) {
    return '$agent이(가) 컴퓨터 작업을 끝내면 전달돼요.';
  }

  @override
  String get passageOpen =>
      '컴퓨터에 열려 있어요. 메시지는 가능해지면 저절로 전달돼요. 거기 열려 있는 동안에는 권한 허용이나 중지를 컴퓨터에서 해야 할 수 있어요.';

  @override
  String get passageWaiting => '대기 중: 컴퓨터에서 이 채팅을 닫으면 저절로 전달돼요.';

  @override
  String passageFollowed(String agent) {
    return '$agent 앱에서 열려 있어요. 글은 그 앱에서 쓰세요. 여기서는 지켜보고 권한에 답할 수 있어요.';
  }

  @override
  String openOtherApp(String agent) {
    return '$agent 열기';
  }

  @override
  String get passageLost => '메시지가 전달되지 않았어요. 아직 필요하면 다시 보내세요.';

  @override
  String get passageFailedTitle => 'Totum으로 넘어오지 않았어요';

  @override
  String get passageFailedAction =>
      '채팅은 컴퓨터에 그대로 열려 있어요. 메시지는 입력란에 다시 있어요. 다시 시도하거나 거기서 채팅을 닫으세요.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent은(는) 제안으로 읽어요. 내 동의로 인정되지 않아요.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent의 다음 단계 제안';
  }

  @override
  String get nextStepPick => '하나를 누르면 메시지에 들어가요. 보내기 전에 다시 읽을 수 있어요.';

  @override
  String get nextStepElsewhere => '지금은 컴퓨터에서만 고를 수 있어요.';

  @override
  String get messageProgramMissingTitle => '이 에이전트의 프로그램이 컴퓨터에 더 이상 없어요.';

  @override
  String get messageProgramMissingAction => '컴퓨터에 다시 설치하거나 다른 에이전트를 고르세요.';

  @override
  String signInNeededTitle(String agent) {
    return '컴퓨터의 $agent에 계정이 로그인되어 있지 않아요.';
  }

  @override
  String signInWithCommand(String command) {
    return '컴퓨터에서 터미널을 열고 $command 를 입력해 안내를 따른 뒤 다시 시도하세요. 앱에서 한 로그인은 여기에 적용되지 않아요.';
  }

  @override
  String get someAgent => '에이전트';

  @override
  String signInAgain(String agent) {
    return '로그인 문제인 것 같아요. 컴퓨터에서 $agent에 다시 로그인한 뒤 다시 시도하세요.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return '컴퓨터에서 $agent이(가) 닫혀 있어도 스스로 시작돼요.';
  }

  @override
  String get hintComputerAsleep =>
      '컴퓨터가 잠자기 상태이거나 꺼져 있으면 여기서 깨울 수 없어요. 쓴 내용은 그대로 남아요.';

  @override
  String get hintUpdatesItself => '그렇게 하면 이 페이지가 스스로 업데이트돼요. 쓴 내용은 그대로 남아요.';

  @override
  String get newDeviceTitle => '새 기기가 에이전트를 제어할 수 있어요';

  @override
  String newDeviceBody(String names) {
    return '$names이(가) 컴퓨터에 연결됐어요. 본인이 아니라면 컴퓨터에서 Totum을 열어 해지하세요.';
  }

  @override
  String get newDeviceKnown => '제가 했어요';

  @override
  String outboxAsleep(String computer) {
    return '$computer이(가) 잠자기 상태이거나 연결되어 있지 않습니다. 돌아오면 Totum이 열려 있을 때 메시지가 전송됩니다.';
  }

  @override
  String outboxNext(String agent) {
    return '$agent이(가) 읽을 수 있게 되면 전송됩니다.';
  }

  @override
  String outboxUnsure(String computer) {
    return '보냈지만 도착했는지 알 수 없습니다. $computer이(가) 돌아오면 Totum이 확인합니다.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer이(가) 응답하지 않습니다. 작성한 내용은 여기서 기다렸다가 돌아오면 전송됩니다.';
  }

  @override
  String get outboxExpiredTitle => '메시지가 너무 오래 기다려 전송되지 않았습니다.';

  @override
  String get outboxExpiredAction => '텍스트가 입력란으로 돌아왔습니다. 다시 읽고 필요하면 보내세요.';

  @override
  String get outboxFullTitle => '대기 중인 메시지가 이미 너무 많습니다.';

  @override
  String get outboxFullAction => '하나를 취소하거나 컴퓨터가 돌아올 때까지 기다리세요.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '메시지 $count개가 $computer을(를) 기다리고 있습니다',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return '나를 기다림: $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return '나를 기다림: $count, 아마도 $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return '아마도 나를 기다림: $maybe';
  }

  @override
  String get nothingWaits => '기다리는 작업이 없어요';

  @override
  String get nothingWaitsDetail => '에이전트가 나를 필요로 하면 여기에 표시돼요.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개를 보류했어요.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => '작업 중 및 완료';

  @override
  String get actionWriteOther => '다른 내용 쓰기';

  @override
  String actionSeeAnswers(int count) {
    return '모두 보기 ($count)';
  }

  @override
  String answerSent(String answer) {
    return '보냄: $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '코드 $count줄',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => '컴퓨터 없이 체험하기';

  @override
  String get demoStrip => '예시 데이터';

  @override
  String get demoExit => '나가기';

  @override
  String get demoNote =>
      '여기 있는 내용은 모두 가상이며 저장되지 않습니다. 내 에이전트를 사용하려면 나가서 컴퓨터를 페어링하세요.';

  @override
  String get demoComputer => '예시 컴퓨터';

  @override
  String get demoDeployTitle => '새 영업시간 게시하기';

  @override
  String get demoDeployAsk => '이제 토요일에는 오후 1시에 문을 닫아요. 사이트를 업데이트해 주세요.';

  @override
  String get demoDeploySaid => '연락처 페이지와 바닥글의 영업시간을 바꿨습니다. 이제 게시만 남았습니다.';

  @override
  String get demoDeployWhy => '업데이트한 페이지를 모두가 볼 수 있게 게시합니다.';

  @override
  String get demoDeployDone => '완료했습니다. 새 영업시간이 게시되었습니다. 휴대전화에서도 페이지를 확인했습니다.';

  @override
  String get demoDeployRefused =>
      '알겠습니다. 게시하지 않겠습니다. 변경 사항은 언제든 게시할 수 있게 준비되어 있습니다.';

  @override
  String get demoSearchTitle => '재료로 레시피 검색하기';

  @override
  String get demoSearchAsk => '냉장고에 있는 재료로 레시피를 검색할 수 있게 해 주세요.';

  @override
  String get demoSearchQuestion => '재료가 하나 부족한 레시피도 보여 줄까요?';

  @override
  String get demoSearchYes => '네, 목록 끝에';

  @override
  String get demoSearchNo => '아니요, 재료가 모두 있는 것만';

  @override
  String get demoSearchDone =>
      '검색이 준비되었고 선택하신 대로 작동합니다. 레시피 12개로 시험해 보니 올바른 결과를 찾습니다.';

  @override
  String get demoTestsTitle => '물 주기 알림 테스트하기';

  @override
  String get demoTestsAsk => '물 주기 알림 테스트를 작성해 주세요.';

  @override
  String get demoTestsSaid => '매일 물을 줘야 하는 식물부터 시작하고, 그다음 매주 주는 식물로 넘어가겠습니다.';

  @override
  String get demoPhotosTitle => '사진 페이지 속도 높이기';

  @override
  String get demoPhotosAsk => '사진 페이지가 느리게 열려요. 고칠 수 있나요?';

  @override
  String get demoPhotosDone =>
      '이제 페이지가 1초 안에 열립니다. 전에는 4초가 걸렸습니다. 사진이 필요 이상으로 커서 크기를 줄였습니다. 보기에는 똑같습니다.';

  @override
  String get demoReply => '예시 답변입니다. 내 컴퓨터를 연결하면 여기에 에이전트의 답변이 표시됩니다.';
}
