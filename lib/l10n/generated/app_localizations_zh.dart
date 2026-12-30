// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => '取消';

  @override
  String get actionClose => '关闭';

  @override
  String get actionRetry => '重试';

  @override
  String get actionDone => '完成';

  @override
  String get actionApprove => '批准';

  @override
  String get actionReject => '拒绝';

  @override
  String get actionReply => '回复';

  @override
  String get actionSend => '发送';

  @override
  String get actionDetails => '详情';

  @override
  String get actionOpen => '打开';

  @override
  String get actionBack => '返回';

  @override
  String get actionPairComputer => '配对电脑';

  @override
  String get actionPairAgain => '重新配对';

  @override
  String get actionForgetComputer => '移除此电脑';

  @override
  String get actionForget => '移除';

  @override
  String get actionRemoveAndPairAgain => '移除并重新配对';

  @override
  String get actionOpenSession => '打开会话';

  @override
  String get actionCheckAgain => '重新查询';

  @override
  String get actionOpenSettings => '打开设置';

  @override
  String get actionTypeWithKeyboard => '用键盘输入';

  @override
  String get actionEnableNotifications => '开启通知';

  @override
  String get actionOpenSystemSettings => '打开系统设置';

  @override
  String get statusWorking => '工作中';

  @override
  String get statusApproval => '请求许可';

  @override
  String get statusInput => '待回复';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusAsks => '向你提问';

  @override
  String get statusFinished => '已完成';

  @override
  String get statusError => '已停止';

  @override
  String get statusPaused => '已暂停';

  @override
  String get statusOffline => '未知';

  @override
  String get stateUnknown => '状态未知';

  @override
  String get filtersTitle => '筛选';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项待你处理',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => '目前没有会话。';

  @override
  String get emptySessionsWillAppear => '智能体的会话会显示在这里。';

  @override
  String get replyToSession => '回复会话';

  @override
  String updatedWithTimeState(String time, String state) {
    return '更新于 $time · $state';
  }

  @override
  String updatedState(String state) {
    return '已更新 · $state';
  }

  @override
  String get reconnectingLower => '正在重新连接…';

  @override
  String get connectionClosedLower => '连接已断开';

  @override
  String get loadingSessions => '正在加载会话…';

  @override
  String get semanticBrandSettings => 'Totum：设置';

  @override
  String get semanticSettings => '设置';

  @override
  String get semanticNewTask => '新任务';

  @override
  String get semanticRetryConnection => '重试连接';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项请求等你处理',
    );
    return '设置。$_temp0';
  }

  @override
  String get semanticNext => '下一个';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent，$device，$project。$status。$task。更新于 $updated';
  }

  @override
  String get semanticCloseSheet => '关闭';

  @override
  String get semanticCloseDetails => '关闭详情';

  @override
  String get semanticBackToCover => '返回 Cover';

  @override
  String get semanticDictateReply => '口述回复';

  @override
  String get semanticSendReply => '发送回复';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time，$kind：$text';
  }

  @override
  String get semanticHideTechnicalDetails => '隐藏技术详情';

  @override
  String get semanticShowTechnicalDetails => '显示技术详情';

  @override
  String get semanticCloseStartNotice => '关闭启动提示';

  @override
  String semanticMode(String mode) {
    return '$mode模式';
  }

  @override
  String get semanticEndListening => '结束收听';

  @override
  String get semanticCancelConfirmation => '取消确认';

  @override
  String get connectionLive => '已连接';

  @override
  String get connectionReconnecting => '正在重新连接…';

  @override
  String get connectionConnecting => '正在连接…';

  @override
  String get connectionUpdating => '正在更新…';

  @override
  String get connectionSyncing => '正在同步…';

  @override
  String get connectionClosedLabel => '连接已断开';

  @override
  String get accessRevokedLabel => '访问已撤销';

  @override
  String get computerChangedLabel => '电脑已更换';

  @override
  String get outdatedLabel => '需要更新';

  @override
  String get phoneKeysLostLabel => '手机密钥丢失';

  @override
  String get noComputerPaired => '未配对电脑';

  @override
  String get computerGeneric => '电脑';

  @override
  String get computerFallbackName => '电脑';

  @override
  String get computerShortGeneric => '电脑';

  @override
  String unreachableTitle(String computer) {
    return '无法连接到 $computer。';
  }

  @override
  String get unreachableDetail => '请检查电脑是否已开机、Totum 是否在运行，以及手机和电脑是否在同一网络。';

  @override
  String get unreachableCompactDetail => '请检查电脑是否已开机、是否在运行 Totum、是否在同一网络。';

  @override
  String get unreachableTipOn => '电脑已开机';

  @override
  String get unreachableTipRunning => 'Totum 正在运行';

  @override
  String get unreachableTipNetwork => '手机和电脑在同一网络';

  @override
  String get unreachableAwayDetail => '不在家？请打开 VPN。';

  @override
  String get unreachableTipVpn => '手机在同一网络，或已打开 VPN';

  @override
  String get connectionLiveAway => '已连接 · 经由网桥';

  @override
  String get connectionSearchingAway => '正在外出时查找电脑…';

  @override
  String get awayUnreachableDetail => '网桥没有响应：请检查网络，或确认你的服务器已开启。';

  @override
  String get awayRefusedDetail => '网桥不再识别这部手机：在家打开一次 Totum，它会自动更新。';

  @override
  String get awayMissingDetail => '外出时没有响应：电脑已关机、休眠或离线。';

  @override
  String get unreachableTipAwake => '电脑处于唤醒状态且已联网';

  @override
  String get unreachableTipAway => '外出时：在电脑上的 Totum 中选择方式，然后在家打开应用';

  @override
  String get awayTitle => '外出时';

  @override
  String awayDetail(String bridge) {
    return '手机与电脑不在同一网络时，经由你在电脑上选择的 $bridge。在同一网络时直接连接。';
  }

  @override
  String get awayNeedsComputer => '要在外使用，请在电脑上的 Totum 设置“外出时”中选择方式，然后在家打开此应用。';

  @override
  String get awayTest => '测试外出连接';

  @override
  String get awayTry => '测试';

  @override
  String get awayTestHint => '不使用家中网络查找电脑。';

  @override
  String get awayTesting => '正在查找电脑… 可能需要一分钟。';

  @override
  String awayTestWorks(int seconds) {
    return '可用：$seconds 秒内已连接。';
  }

  @override
  String get awayTestMissing => '电脑没有响应：请确认它已唤醒、已联网，并已开启“外出时”。';

  @override
  String connectionClosedWithComputer(String computer) {
    return '与 $computer 的连接已断开。';
  }

  @override
  String get connectionClosedGeneric => '与电脑的连接已断开。';

  @override
  String get connectionClosedDetail =>
      '电脑发送了此版本应用无法读取的数据。请更新应用或电脑上的 Totum，然后重试。';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer 不再授权此手机。';
  }

  @override
  String get noLongerAuthorizesGeneric => '电脑不再授权此手机。';

  @override
  String get pairAgainToContinue => '重新配对手机后才能继续使用。';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer 的身份已变更。';
  }

  @override
  String get computerChangedIdentityGeneric => '已配对电脑的身份已变更。';

  @override
  String get computerChangedDetail => '重新安装 Totum 后可能出现这种情况。请重新配对手机。';

  @override
  String get versionIncompatibleTitle => '版本不兼容。';

  @override
  String get updateAndRetryDetail => '请更新手机上的应用或电脑上的 Totum，然后重试。';

  @override
  String get outdatedTipApp => '更新手机上的应用';

  @override
  String get outdatedTipTotum => '更新电脑上的 Totum';

  @override
  String get identityLostTitle => '此手机的密钥已丢失。';

  @override
  String get identityLostDetail => '恢复或抹掉数据后可能出现这种情况。请重新配对电脑，之前的配对将被移除。';

  @override
  String get resyncComputerRestarted => '电脑已重启：列表已重新加载。';

  @override
  String get resyncPermissionsUpdated => '此手机的权限已更新。';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer 已于 $time 进入睡眠';
  }

  @override
  String get computerAsleepDetail => '在它唤醒之前，智能体会暂停。无法从这里唤醒它。';

  @override
  String get computerDataNotSavedNoSpace =>
      '电脑上的 Totum 已更新并正常运行，但磁盘空间不足，未能备份数据。请腾出空间：下次启动时会自动重试。';

  @override
  String get computerDataNotSaved => '电脑上的 Totum 已更新并正常运行，但数据备份失败。下次启动时会自动重试。';

  @override
  String get computerLowBattery => '电脑电量不足：可能会进入睡眠并让智能体停下。请接上电源。';

  @override
  String get computerAsleepWhileWorking => '智能体工作时电脑进入了睡眠。唤醒后会继续。';

  @override
  String get accessNotGranted => '电脑还没有授权这台手机。请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get resyncHistoryReset => '历史已重置：列表已重新加载。';

  @override
  String get resyncIdleTooLong => '连接闲置时间过长：列表已重新加载。';

  @override
  String get timeNow => '刚刚';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String get timeOverAWeekAgo => '一周多前';

  @override
  String get riskHigh => '高风险';

  @override
  String get riskMedium => '中风险';

  @override
  String get riskLow => '低风险';

  @override
  String get riskHighLower => '高风险';

  @override
  String get riskMediumLower => '中风险';

  @override
  String get riskLowLower => '低风险';

  @override
  String get cannotDecideHere => '你已无法在此处做决定，请在电脑上继续。';

  @override
  String get agentNotAwaitingReply => '智能体目前没有在等待回复。';

  @override
  String get workingIndicator => '正在处理…';

  @override
  String get timelineYou => '你';

  @override
  String get timelineRequestKind => '请求';

  @override
  String get timelineResultKind => '结果';

  @override
  String get timelineWarningKind => '提示';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => '状态无法确认';

  @override
  String get taskSessionUnreachable => '会话已无法访问';

  @override
  String get taskSessionCancelled => '会话已取消';

  @override
  String get taskSessionFailed => '会话因错误结束';

  @override
  String get taskSessionEnded => '会话已结束';

  @override
  String get taskAgentReportedError => '因错误而停止';

  @override
  String get taskSessionPaused => '会话已暂停';

  @override
  String get taskRunning => '执行中';

  @override
  String get taskAwaitingApproval => '等待批准';

  @override
  String get taskAwaitingReply => '等待回复';

  @override
  String get timelineStateUnverifiable => '智能体无法确认状态';

  @override
  String get timelineSessionRunning => '会话执行中';

  @override
  String get timelineAwaitingDecision => '会话正在等待你的决定';

  @override
  String get timelineAwaitingReply => '会话正在等待你的回复';

  @override
  String timelineRequestEntry(String risk, String action) {
    return '请求 · $risk：$action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return '决定已记录：$action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return '决定已应用：$action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return '决定未送达：$action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return '结果未确认：$action';
  }

  @override
  String timelineRequestExpired(String action) {
    return '请求已过期，未做决定：$action';
  }

  @override
  String get capabilitySessionNotPrepared => 'Totum 尚未连接到此会话：请在电脑上继续，或在电脑上重新打开';

  @override
  String get capabilityRuntimeUnsupported => '此版本的智能体不支持该操作：请在电脑上更新';

  @override
  String get capabilityPreviewOff => '此智能体未启用从手机执行该操作：请在电脑上进行';

  @override
  String get capabilityNotImplemented => '此智能体暂不支持从手机执行该操作：请在电脑上进行';

  @override
  String get reasonSessionNotGranted => '此手机没有该会话的权限。';

  @override
  String get reasonCannotReply => '此手机无法回答智能体的问题。';

  @override
  String get reasonCannotAuthorize => '此手机无法批准智能体的操作。';

  @override
  String get reasonRiskTooHigh => '风险过高，超出此手机的权限。';

  @override
  String get reasonAgentNoReplies => '智能体不接受来自此处的回复。';

  @override
  String get reasonAgentNoDecisions => '智能体不接受来自此处的决定。';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return '未连接到 $computer：正在重新连接，之后即可决定。';
  }

  @override
  String reasonNotConnected(String computer) {
    return '未连接到 $computer：请恢复连接后再做决定。';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => '在电脑上打开，由 Totum 跟踪';

  @override
  String get originPrepared => '由 Totum 准备';

  @override
  String get originManaged => '由 Totum 启动';

  @override
  String get originEnded => '由 Totum 启动，现已结束';

  @override
  String get abilityApprove => '你可以批准和拒绝。';

  @override
  String get abilityReply => '你可以回答问题。';

  @override
  String get abilityOnlyObserve => '你只能查看。';

  @override
  String get abilityOnlyObserveUntilConnected => '连接恢复之前，你只能查看。';

  @override
  String get answerOnComputer => '请在电脑上回答：目前在这里只能查看问题。';

  @override
  String get abilityNothingAsked => '目前没有任何请求：你可以在这里查看进展。';

  @override
  String get sectionResting => '其他工作';

  @override
  String get groupNoProject => '无项目';

  @override
  String activityRead(String target) {
    return '正在读取 $target';
  }

  @override
  String activityEdit(String target) {
    return '正在编辑 $target';
  }

  @override
  String activityExecute(String target) {
    return '正在运行 $target';
  }

  @override
  String activitySearch(String target) {
    return '正在搜索 $target';
  }

  @override
  String activityFetch(String target) {
    return '正在查阅 $target';
  }

  @override
  String activityDelegate(String target) {
    return '正在交给另一个智能体：$target';
  }

  @override
  String get activityRetry => '模型没有响应，正在重试';

  @override
  String activityOther(String target) {
    return '正在使用 $target';
  }

  @override
  String get questionMultiSelect => '可以选择多个答案。';

  @override
  String get abilityFollow => '你可以关注智能体的动态。';

  @override
  String get infoAgent => '智能体';

  @override
  String get infoComputer => '电脑';

  @override
  String get infoProject => '项目';

  @override
  String get infoStatus => '状态';

  @override
  String get infoOrigin => '来源';

  @override
  String get abilitiesHeader => '在这里你可以做什么';

  @override
  String get technicalDetailsTitle => '技术详情';

  @override
  String get capabilitiesPresent => '可用能力';

  @override
  String get capabilitiesMissing => '不可用能力';

  @override
  String get techSession => '会话';

  @override
  String get techProduct => '产品';

  @override
  String get techProject => '项目';

  @override
  String get techMode => '模式';

  @override
  String get techState => '状态';

  @override
  String get techRevision => '修订';

  @override
  String get techConversation => '对话';

  @override
  String get techExecution => '执行';

  @override
  String get techRequest => '请求';

  @override
  String get techRequestRevision => '请求修订';

  @override
  String get techActionDigest => '操作摘要';

  @override
  String get techRiskBasis => '风险依据';

  @override
  String get techNotPresent => '不存在';

  @override
  String holdToVerb(String verb) {
    return '长按$verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return '再点一次$verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return '点两次$verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return '$verb的明确确认';
  }

  @override
  String get semanticActivateAgainToConfirm => '再次激活以确认。';

  @override
  String get semanticTwoActivationsHint => '需激活两次才能确认：第一次准备，第二次发送。';

  @override
  String semanticHoldHint(String verb) {
    return '长按$verb。使用屏幕阅读器时请激活两次：第一次准备确认，第二次发送。';
  }

  @override
  String get alwaysAllow => '在此对话中始终允许';

  @override
  String alwaysAllowFor(String agent) {
    return '你批准此请求，并且在此对话期间，$agent 不再就以下内容询问你：';
  }

  @override
  String get verbAlways => '始终允许';

  @override
  String get verbApprove => '批准';

  @override
  String get verbReject => '拒绝';

  @override
  String get verbSendReply => '发送回复';

  @override
  String get sensitiveOperation => '敏感操作';

  @override
  String get startConfirmDetail => '智能体将在项目文件夹中以默认权限工作。会话创建后会立即在手机上打开。';

  @override
  String hintNotConnectedToHub(String computer) {
    return '未连接到 $computer：正在重新连接，之后即可启动。';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer 未响应项目列表请求。';
  }

  @override
  String get hintLoadingProjects => '正在加载可启动会话的项目…';

  @override
  String get hintEmptyProjectList =>
      'Totum 还没有可供智能体工作的项目。请在电脑上打开 Totum → Projects，添加它建议的项目。';

  @override
  String get hintTruncatedProjectList => '电脑截断了列表：部分项目未显示。';

  @override
  String hintNoProjectForAgent(String agent) {
    return '没有项目可启动 $agent。';
  }

  @override
  String get semanticDictateInstruction => '口述指令';

  @override
  String get cannotStartNoAction => '这台手机无法启动会话。请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get cannotStartClassTooLow =>
      '这台手机无法启动高风险会话，而每次启动都是高风险。请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get grantPermissionsFromComputer => '请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get welcomeSentence => '在手机上批准、回复并启动你电脑上的智能体。';

  @override
  String get welcomeStepInstall => '在电脑上安装 Totum';

  @override
  String get welcomeStepPair => '配对此手机';

  @override
  String get settingsTitle => '设置';

  @override
  String get sectionComputer => '电脑';

  @override
  String get sectionTheme => '主题';

  @override
  String get sectionNotifications => '通知';

  @override
  String get sectionVersion => '版本';

  @override
  String get versionNoAway => '缺少外出连接组件：只能在电脑所在的网络中使用。';

  @override
  String get sectionDevelopment => '开发';

  @override
  String fingerprintLabel(String fingerprint) {
    return '指纹 $fingerprint';
  }

  @override
  String get techChannelState => '通道状态';

  @override
  String get techNone => '无';

  @override
  String get techComputerFingerprint => '电脑指纹';

  @override
  String get techNotAvailable => '不可用';

  @override
  String get techPhoneId => '手机 ID';

  @override
  String get techUnknownValue => '未知';

  @override
  String get techPermissions => '权限';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return '目标 $destinations · 最高等级 $maxClass · 类型 $kinds · 操作 $actions';
  }

  @override
  String get techCustody => '存储';

  @override
  String get techCustodyUnreadable => '无法读取';

  @override
  String get techCustodyPaired => '已配对电脑，手机身份存在';

  @override
  String get techCustodyIdentityLost => '手机身份已丢失';

  @override
  String get techCustodyReading => '读取中';

  @override
  String get techChannel => '通道';

  @override
  String get techChannelValue => 'TLS 1.3，已验证电脑证书（固定证书）';

  @override
  String get devOnlyInDebug => '仅限调试版本，正式版本中没有。';

  @override
  String get devModeNormal => '正常';

  @override
  String get devSimulateRequest => '模拟新请求';

  @override
  String get devTestUnlock => '测试生物识别解锁';

  @override
  String get devUnlockTestReason => '生物识别解锁测试';

  @override
  String get devUnlockSuccess => '解锁成功';

  @override
  String get devUnlockCancelled => '解锁已取消';

  @override
  String get devUnlockUnavailable => '生物识别不可用';

  @override
  String get devUnlockFailed => '解锁失败';

  @override
  String get forgetComputerTitle => '移除此电脑？';

  @override
  String forgetComputerDetail(Object computer) {
    return '手机将不再接收 $computer 的会话，并忘记自己的密钥：下次配对时它会显示为一台新手机。要从电脑上也移除它，请在 Totum → 连接 中撤销这台手机。';
  }

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get languageSystem => '跟随系统';

  @override
  String languageSystemInUse(String name) {
    return '系统语言：$name';
  }

  @override
  String get languageSystemMissing => 'Totum 暂不支持你的系统语言，将使用英语。';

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
  String get notificationUnsupportedHere => '此手机不支持通知。';

  @override
  String get notificationPermissionUnknown => '尚未检查授权。';

  @override
  String get notificationNotAskedYet => '尚未请求授权。';

  @override
  String get notificationAskedAtFirstPairing => '首次配对电脑时才会请求授权。';

  @override
  String get notificationDeniedForTotum => 'Totum 的通知已在手机设置中关闭。';

  @override
  String get notificationAskedWhenPairing => '配对电脑时才会请求授权。';

  @override
  String get notificationAndroidNote =>
      '配对电脑后会保留一条固定通知“Totum 已连接到电脑”，用于在应用处于后台时保持连接。';

  @override
  String get notificationIosNote =>
      '在 iPhone 上，只有应用仍在后台运行时才能收到提醒：一段时间后 iOS 会将其挂起，此后 Totum 无法再提醒你，直到你重新打开应用。';

  @override
  String get notificationIosClosedNote =>
      '应用关闭时，提醒经由 Totum 的服务和 Apple 发送，只说明有新动态，不包含是哪个智能体或具体内容。关闭提醒后，不会使用该服务。';

  @override
  String get notificationSettingsFailed => '无法打开手机设置。';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个会话在等你处理',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => '请求';

  @override
  String get channelRequestsDescription => '等待你决定的会话。';

  @override
  String get channelConnectionName => '连接';

  @override
  String get channelConnectionDescription => '在后台保持与电脑连接的固定通知。';

  @override
  String get connectionNotificationBody => 'Totum 已连接到电脑';

  @override
  String get pairingIntro => '在电脑上打开 Totum 并开始配对，它会显示一个供你扫描或输入的代码。';

  @override
  String get pairingScanQr => '扫描二维码';

  @override
  String get pairingEnterShortCode => '输入短码';

  @override
  String get pairingScanPrompt => '将摄像头对准电脑上显示的二维码。';

  @override
  String get pairingManualIntro => '电脑上会显示一个地址和一个六位数代码。';

  @override
  String get pairingAddressLabel => '电脑地址';

  @override
  String get pairingCodeLabel => '短码';

  @override
  String get pairingStart => '开始配对';

  @override
  String get pairingVerificationCode => '验证码';

  @override
  String get pairingCompareCode => '请将此代码与电脑上显示的代码核对。';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return '已用尝试次数：$used / $total。';
  }

  @override
  String get pairingAwaitingComputer => '正在等待电脑…';

  @override
  String get pairingSendingRequest => '正在向电脑发送请求…';

  @override
  String get pairingVerifyingComputer => '正在验证电脑…';

  @override
  String get pairingConfirmOnComputer => '请在电脑上确认，并等待结果。';

  @override
  String get pairingInterrupted => '配对已中断。';

  @override
  String get pairingConfirmedNotSaved => '电脑已确认，但配对未能保存：请重试。';

  @override
  String get pairingWaitingForComputer => '已配对，正在等待电脑确认…';

  @override
  String pairingConnectedTo(String computer) {
    return '已连接到 $computer。';
  }

  @override
  String get pairingFirstContactFailedTitle => '电脑还没有响应。';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return '配对已保存。请检查 $computer 是否已开机并在同一网络中，然后重试。';
  }

  @override
  String get removePreviousPairingTitle => '移除之前的配对？';

  @override
  String get pairingIdentityLostDetail => '要重新配对电脑，需要先移除之前的配对，其密钥已不再需要。';

  @override
  String get pairingInvalidCode => '代码无效：请在电脑上核对。';

  @override
  String get pairingInvalidQr => '二维码无效，或属于另一台电脑。';

  @override
  String get pairingInvalidAddress => '电脑地址无效。';

  @override
  String get pairingAskNewCode => '代码无效：请让电脑生成新代码。';

  @override
  String get pairingExpired => '代码已过期：请让电脑生成新代码后重试。';

  @override
  String get pairingCancelled => '电脑取消了配对。没有配对任何电脑：你可以重试。';

  @override
  String get pairingAttemptsExhausted => '尝试次数已用完：请让电脑生成新代码。';

  @override
  String get pairingInvalidMessage => '电脑发送了无效消息：请重新配对。';

  @override
  String get pairingUnexpectedMessage => '电脑发送了意外消息：请重新配对。';

  @override
  String get pairingUnsupportedSchema => '版本不兼容：请更新应用或电脑上的 Totum。';

  @override
  String get pairingConfirmationFailed => '电脑的确认无效：请重新配对。';

  @override
  String get pairingChannelRejected => '安全通道拒绝了某条消息：请重新配对。';

  @override
  String get pairingInvalidData => '从电脑收到的数据无效：请重新配对。';

  @override
  String get pairingVerificationMismatch => '验证码不一致：请与电脑上显示的代码核对。';

  @override
  String get pairingOutcomeMismatch => '无法验证配对结果：请重试。';

  @override
  String get pairingInvalidState => '配对处于意外状态：请重试。';

  @override
  String get pairingChannelUnavailable =>
      '电脑没有告诉手机如何连接。请在电脑上更新并重新打开 Totum，然后显示新的代码。';

  @override
  String get pairingConnectionLost => '与电脑的连接已断开：请重新配对。';

  @override
  String get pairingMessageTooLarge => '电脑发送的消息过大：请重新配对。';

  @override
  String get pairingUnreachable => '无法连接到电脑。请检查手机和电脑是否在同一网络，例如同一 Wi-Fi，然后重试。';

  @override
  String get pairingIdentityNewerApp => '已保存的数据来自比此应用更新的版本：请更新应用。';

  @override
  String get pairingIdentityUnreadable => '无法读取此手机上保存的数据。';

  @override
  String get pairingFailed => '配对失败：请重试。';

  @override
  String pairingAlreadyAssociated(String computer) {
    return '这台手机已经与$computer配对。请在 Totum → 连接 中撤销它，然后重试。';
  }

  @override
  String get messageStartNeedsConfirmationTitle => '此启动需要明确确认。';

  @override
  String get messageActionNeedsConfirmationTitle => '此操作需要明确确认。';

  @override
  String get messageHoldConfirmAction => '请长按确认按钮直到结束。';

  @override
  String get messageRequestChangedTitle => '请求在此期间已更改。';

  @override
  String get messageRequestChangedAction => '请阅读更新后的版本并重新决定。';

  @override
  String get messageRequestUpdatedTitle => '请求已更新。';

  @override
  String get messageRequestUpdatedAction => '请等待更新完成后重新决定。';

  @override
  String get messageAlreadyResolvedTitle => '请求已处理。';

  @override
  String get messageAlreadyResolvedAction => '它已在别处被决定，例如在电脑上。无需任何操作。';

  @override
  String get messageRequestExpiredTitle => '请求已过期。';

  @override
  String get messageRequestExpiredAction => '无法再在此处决定：请在电脑上查看是否仍然需要。';

  @override
  String get messageStartUnsupportedTitle => '智能体无法远程启动会话。';

  @override
  String get messageActionUnsupportedTitle => '此操作对此会话不可用。';

  @override
  String get messageStartFromComputerAction => '请在电脑上启动会话。';

  @override
  String get messageContinueFromComputerAction => '请在电脑上继续。';

  @override
  String get messageNoAgentReadyTitle => '没有可启动的智能体。';

  @override
  String get messageNoAgentReadyAction => '请稍后重试，或在电脑上检查智能体。';

  @override
  String get messageTargetUnavailableTitle => '目前无法访问会话或请求。';

  @override
  String get messageTargetUnavailableAction => '请稍后重试；如果仍未恢复，请在电脑上检查。';

  @override
  String get messageProjectNotListedTitle => '该项目已不在电脑的列表中。';

  @override
  String get messageProjectNotListedAction => '请重新打开“新任务”以刷新列表，或在电脑上检查。';

  @override
  String get messageProductAmbiguousTitle => '无法在此处选择要启动的智能体。';

  @override
  String get messageOperationRejectedTitle => '智能体未接受文件夹或指令。';

  @override
  String get messageCheckProjectAction => '请在电脑上检查项目后重试。';

  @override
  String get messageStartRejectedTitle => '启动未被接受。';

  @override
  String get messageStartRejectedAction => '请在电脑上检查智能体和项目后重试。';

  @override
  String get messageCommandInvalidTitle => '命令对此请求无效。';

  @override
  String get messageCommandInvalidAction => '请重新阅读请求后重试。';

  @override
  String get messageAnotherStartTitle => '另一个启动仍在进行中。';

  @override
  String get messageAnotherStartAction => '请等待其结果后重试。';

  @override
  String get messageTooManyCommandsTitle => '短时间内命令过多。';

  @override
  String get messageWaitAndRetryAction => '请稍等片刻后重试。';

  @override
  String get messageAgentStartFailedTitle => '智能体未能启动会话。';

  @override
  String get messageAgentRejectedTitle => '智能体未接受命令。';

  @override
  String get messageCheckAgentAction => '请在电脑上检查智能体后重试。';

  @override
  String get messageProtocolTitle => '协议版本不兼容。';

  @override
  String get messageUpdateAction => '请更新应用或电脑上的 Totum。';

  @override
  String get messageCannotStartTitle => '此手机无法启动会话。';

  @override
  String get messageCannotDecideHighRiskTitle => '此手机无法决定风险如此高的操作。';

  @override
  String get messageAllowStartAction => '请在电脑上打开 Totum → 连接 → 修改权限，或者直接在电脑上启动。';

  @override
  String get messageRaiseClassAction => '请在电脑上打开 Totum → 连接 → 修改权限，或者直接在电脑上决定。';

  @override
  String get messageNoSessionPermissionTitle => '此手机没有该会话的权限。';

  @override
  String get messageNoProjectPermissionTitle => '此手机没有该项目的权限。';

  @override
  String get messageNoKindPermissionTitle => '此手机无法处理此类请求。';

  @override
  String get messageDecisionsSuspendedTitle => '此智能体的远程决定已被暂停。';

  @override
  String get messageDecideFromComputerAction => '请在电脑上做决定。';

  @override
  String get messageNoPermissionTitle => '此手机没有执行此操作的权限。';

  @override
  String get messageDecisionAppliedTitle => '决定已应用。';

  @override
  String get messageCommandCancelledTitle => '命令已取消。';

  @override
  String get messageNoEffectDecideAgainAction => '它未生效：如有需要，请重新决定。';

  @override
  String get messageOutcomeUnknownTitle => '结果未确认。';

  @override
  String get messageCommandExpiredTitle => '命令已过期。';

  @override
  String get messageAgentCouldNotApplyTitle => '智能体未能应用该决定。';

  @override
  String get messageComputerRejectedTitle => '电脑拒绝了命令。';

  @override
  String get messageRetryOrCheckPermissionsAction => '请重试；如果仍被拒绝，请在电脑上检查权限。';

  @override
  String get messageStartSentTitle => '启动已发送…';

  @override
  String get messageCommandSentTitle => '命令已发送…';

  @override
  String get messageStartRegisteredTitle => '电脑已记录启动…';

  @override
  String get messageCommandRegisteredTitle => '电脑已记录命令…';

  @override
  String get messageAgentCreatingSessionTitle => '智能体正在创建会话…';

  @override
  String get messageDecisionDeliveredTitle => '已送达智能体。';

  @override
  String get messageCommandDeliveredTitle => '命令已送达智能体…';

  @override
  String get messageSessionStartedTitle => '会话已启动。';

  @override
  String get messageStartCancelledTitle => '启动已取消。';

  @override
  String get messageStartExpiredTitle => '启动已过期。';

  @override
  String get messageAgentFailedTitle => '智能体操作失败。';

  @override
  String get messageStartRejectedByComputerTitle => '电脑拒绝了启动。';

  @override
  String get messageCommandRejectedByComputerTitle => '电脑拒绝了命令。';

  @override
  String get outcomeAgentNoAckCap => '智能体未确认结果';

  @override
  String get outcomeConnectionLostCap => '与智能体的连接已断开';

  @override
  String get outcomeNoSignCap => '智能体在截止时间前没有响应';

  @override
  String get outcomeUnverifiableCap => '无法验证结果';

  @override
  String get outcomeAgentNoAck => '智能体未确认结果';

  @override
  String get outcomeConnectionLost => '与智能体的连接已断开';

  @override
  String get outcomeNoSign => '智能体在截止时间前没有响应';

  @override
  String get outcomeUnverifiable => '无法验证结果';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause，但有一个会话显示为已创建：重试前请在电脑上检查，它可能已经在工作。';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return '既不要假定成功，也不要假定失败：$reason，重试前请在电脑上检查。';
  }

  @override
  String get messageSessionWillAppearAction => '它会很快出现在列表中：如果没看到，请重新打开应用。';

  @override
  String get messageStartFailedWithSessionTitle => '启动失败：会话已存在，但没有开始运行。';

  @override
  String get messageCheckSessionAction => '重试前请在电脑上检查。';

  @override
  String get messageStartFailedNoSessionTitle => '启动失败：没有创建任何会话。';

  @override
  String get messageStartOutcomeUnknownTitle => '启动结果未确认。';

  @override
  String get messageComputerRestartedAction =>
      '电脑上的 Totum 在送达前重启了。没有创建任何会话：请重试。';

  @override
  String get messageNotTakenInChargeAction => '电脑未及时接手。没有创建任何会话：请重试。';

  @override
  String get messageComputerRejectedStartTitle => '电脑拒绝了启动。';

  @override
  String get messageNoConnectionTitle => '未连接到电脑。';

  @override
  String get messageCommandNotSentAction => '命令未发出：连接恢复后请重试。';

  @override
  String get messageSendFailedTitle => '发送失败。';

  @override
  String get messageSendFailedAction => '结果未知：重新连接时，应用会先询问电脑再重新发送。';

  @override
  String get messageStartNotSentAction => '启动未发出：连接恢复后请重试。';

  @override
  String get messageExpiredInQueueTitle => '命令在发出前已过期。';

  @override
  String get messageNeverSentAction => '它从未发出：如有需要，请重新决定。';

  @override
  String get messageDiscardedTitle => '应用已丢弃该命令。';

  @override
  String get messageDiscardedAction => '命令中的某些内容无效。请重试；如果再次发生，请更新应用。';

  @override
  String get messageUnlockUnavailableTitle => '生物识别解锁不可用。';

  @override
  String get messageUnlockDecideAction => '请在手机上设置指纹或面容识别，或在电脑上做决定。决定未发出。';

  @override
  String get messageUnlockStartAction => '请在手机上设置指纹或面容识别，或在电脑上启动会话。启动未发出。';

  @override
  String get messageRequestClosedTitle => '此请求已不再处于打开状态。';

  @override
  String get messageNothingToDecideAction => '没有需要决定的内容：请在电脑上查看是否仍然需要。';

  @override
  String get messageAgentNotWaitingTitle => '智能体不再等待回复。';

  @override
  String get messageNothingToSendAction => '没有可发送的内容。';

  @override
  String get messageReplyFromComputerAction => '请在电脑上回复。';

  @override
  String get messageStartInProgressTitle => '已有一个启动正在进行中。';

  @override
  String get messageWaitOutcomeAction => '请等待其结果后再启动另一个。';

  @override
  String get messageStartExpiredNoReceiptTitle => '启动已过期，且没有回执。';

  @override
  String get messageStoppedFollowingAction =>
      '客户端已停止跟踪它。没有重新发送，也没有确认的会话：请在电脑上检查。';

  @override
  String get messageStartNotRegisteredTitle => '启动已过期，且电脑未记录。';

  @override
  String get messageNoSessionRetryAction => '没有创建任何会话：请重试。';

  @override
  String get messageStartLateTitle => '启动未确认。';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds 秒',
    );
    return '$_temp0内没有结果：启动未确认。请重新查询，或在电脑上检查。';
  }

  @override
  String get sessionStartedToast => '会话已启动：点按此处打开。';

  @override
  String get biometricConfirmReason => '请确认是你本人';

  @override
  String get dictationOnDeviceNotice => '语音输入在本机上进行：音频不会离开设备。';

  @override
  String get dictationServiceNotice => '语音输入使用手机的语音服务，音频可能会发送给 Apple 或 Google。';

  @override
  String get dictationAskServiceTitle => '这部手机无法自行听写';

  @override
  String get dictationAskServiceAction =>
      '你可以使用手机的语音服务：音频可能会发送给 Apple 或 Google。';

  @override
  String get dictationUseService => '使用语音服务';

  @override
  String get dictationServiceSettingNote =>
      '仅在手机无法自行听写时需要。音频可能会发送给 Apple 或 Google。';

  @override
  String get dictationNoMicrophoneTitle => 'Totum 无法使用麦克风。';

  @override
  String get dictationNoMicrophoneAction =>
      '要使用语音输入，请在手机设置中允许 Totum 使用麦克风（iPhone 上还需允许语音识别），然后重试。';

  @override
  String get dictationNoServiceTitle => '手机的语音识别不可用。';

  @override
  String get dictationNoServiceAction => '目前无法在这台手机上语音输入：请用键盘输入你想说的话。';

  @override
  String get dictationNoSpeechTitle => '没有听到你说话。';

  @override
  String get dictationNoSpeechAction => '请靠近麦克风后重新口述。';

  @override
  String get dictationNetworkTitle => '语音服务没有响应。';

  @override
  String get dictationNetworkAction => '请检查网络连接后重新口述。';

  @override
  String get dictationAudioTitle => '麦克风不可用。';

  @override
  String get dictationAudioAction => '可能是其他应用正在使用：请关闭该应用后重新口述。';

  @override
  String get dictationBusyTitle => '语音服务正忙。';

  @override
  String get dictationBusyAction => '请稍等片刻后重新口述。';

  @override
  String get dictationLanguageTitle => '该语言不支持语音输入。';

  @override
  String get dictationLanguageAction => '请在手机设置中添加该语言，或用键盘输入。';

  @override
  String get dictationDisabledTitle => '语音识别已关闭。';

  @override
  String get dictationDisabledAction => '请在手机设置中开启，或用键盘输入。';

  @override
  String get dictationListenFailedTitle => '未能开始收听。';

  @override
  String get dictationListenFailedAction => '请重新口述；如果仍未开始，请关闭并重新打开应用。';

  @override
  String get dictationInterruptedTitle => '语音输入已中断。';

  @override
  String get dictationInterruptedAction => '请重新口述；如果再次发生，请用键盘输入。';

  @override
  String get voicePreparingMicrophone => '正在准备麦克风…';

  @override
  String get voiceListeningPrompt => '正在聆听：请说话。';

  @override
  String get voiceListeningOrAsk => '正在聆听：说出你的需要，或问“Codex 在做什么？”';

  @override
  String get voiceSettingsFailed => '无法打开设置：请在手机上打开。';

  @override
  String get permissionCamera => '相机用于扫描配对二维码。';

  @override
  String get permissionFaceId => '面容 ID 用于在此设备上解锁 Totum。';

  @override
  String get permissionLocalNetwork => 'Totum 使用本地网络连接到运行守护进程的电脑。';

  @override
  String get permissionMicrophone => '麦克风用于向 Totum 口述给智能体的回复和新任务的指令。';

  @override
  String get permissionSpeechRecognition =>
      '手机的语音识别会把你说给智能体的内容转成文字。在手机支持的情况下，语音不会离开设备。';

  @override
  String get requestChanged => '请求已更改：决定前请重新阅读。';

  @override
  String get actionCopy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get timelineTitle => '历史记录';

  @override
  String failureUnknown(String agent) {
    return '$agent 没有说明原因：请在电脑上查看。';
  }

  @override
  String get fullMessageLoading => '正在加载完整回答…';

  @override
  String get fullMessageMissing => '此处缺少中间部分：完整回答在电脑上。';

  @override
  String get conversationLoading => '正在加载之前的消息…';

  @override
  String get conversationMissing => '现在无法读取之前的消息。';

  @override
  String get conversationPartial => '智能体已总结了之前的内容，这些消息无法再从这里查看。';

  @override
  String noticeAuthorization(String agent) {
    return '$agent 请求授权';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent 正在等待回答';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent 已完成';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent 因错误而停止';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个会话有新动态',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return '已选择。$row';
  }

  @override
  String get actionInterrupt => '停止';

  @override
  String get verbInterrupt => '中断';

  @override
  String get verbSendInstruction => '发送指令';

  @override
  String interruptTitle(String agent) {
    return '中断 $agent？';
  }

  @override
  String get interruptDetail => '正在进行的工作会就此停止，已完成的部分会保留。';

  @override
  String get answerAllFirst => '请先回答所有问题。';

  @override
  String get answerOther => '输入其他回答…';

  @override
  String get decideFirst => '请先批准或拒绝待处理的请求。';

  @override
  String get abilityInstruct => '可以向它发送指令。';

  @override
  String get abilityInterrupt => '可以中断它。';

  @override
  String suggestToAgent(String agent) {
    return '向 $agent 提建议';
  }

  @override
  String suggestWhenFinished(String agent) {
    return '$agent 完成下一次回复后可用。';
  }

  @override
  String suggestOnItsWay(String agent) {
    return '建议已发出，正在等待 $agent 接收。';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent 会把它当作你的建议，而不是授权。电脑上已允许的操作可以立即执行。';
  }

  @override
  String autonomyEdits(String agent) {
    return '上次收到信号时，$agent 会直接修改文件而不询问你。';
  }

  @override
  String autonomyAutomatic(String agent) {
    return '上次收到信号时，$agent 处于自动模式：可能不经询问就执行操作。';
  }

  @override
  String autonomyEverything(String agent) {
    return '上次收到信号时，$agent 不请求任何权限：可以不经询问执行任何操作。';
  }

  @override
  String get suggestionSentTitle => '建议已发送';

  @override
  String suggestionResumedTitle(String agent) {
    return '$agent 已接收';
  }

  @override
  String get suggestionNotDeliveredTitle => '建议未送达';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent 没有收到，也没有任何内容在排队。你可以重新输入。';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return '已发送，但不确定 $agent 是否已接收';
  }

  @override
  String get suggestionUnsureAction => '再次发送前，请先查看该会话。';

  @override
  String get verbSendSuggestion => '发送建议';

  @override
  String get abilitySuggest => '它回复完后，你可以向它发送建议。';

  @override
  String get reasonSessionGone => 'Totum 已看不到此会话。请在电脑上重新打开以继续。';

  @override
  String get nothingToInterrupt => '已经完成，没有可中断的内容。';

  @override
  String get sessionMissing => 'Totum 已看不到此会话。如果它在电脑上仍然打开，你可以在列表中找到它。';

  @override
  String get backToList => '返回列表';

  @override
  String get pairingWrongCode => '代码不匹配。请在电脑上显示新的代码并输入。';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent 仍在工作，消息未发送。';
  }

  @override
  String get messageAgentBusyAction => '等它完成后再发送，或将其中断。';

  @override
  String agentWaits(String agent) {
    return '$agent 在等你';
  }

  @override
  String get actionHandOff => '交办';

  @override
  String get readWhole => '阅读全文';

  @override
  String get onlyRefuse => '无法确保完整显示此命令：它太长，或包含看不见的字符。在这里只能拒绝；如需批准，请使用电脑。';

  @override
  String get secretsCovered => '机密内容显示为 •••。';

  @override
  String get wantsPermission => '请求执行此操作的许可';

  @override
  String get actionShowAll => '显示全部';

  @override
  String writeWhenFinished(String agent) {
    return '$agent 正在工作，完成后即可发送消息。';
  }

  @override
  String get handOffTitle => '你需要什么？';

  @override
  String get handOffHint => '用自己的话说就好。例如：一个能预订我餐厅餐桌的应用';

  @override
  String get handOffWho => '交给谁？';

  @override
  String get handOffWhere => '在哪里工作？';

  @override
  String handOffTo(String agent) {
    return '交给 $agent';
  }

  @override
  String othersCount(int count) {
    return '其他 $count 个';
  }

  @override
  String allCount(int count) {
    return '全部（$count）';
  }

  @override
  String get searchHint => '搜索';

  @override
  String get searchNothing => '没有结果。';

  @override
  String get searchWorks => '搜索工作';

  @override
  String get searchRecent => '最近';

  @override
  String searchNoWorks(String words) {
    return '没有包含“$words”的工作';
  }

  @override
  String get passOn => '转给另一个代理';

  @override
  String passOnIntro(String agent) {
    return '请从 $agent 的这条回复开始：';
  }

  @override
  String get interruptedWork => '中途停止：工作时程序被关闭了。';

  @override
  String get interruptedResume => '中途停止：工作时程序被关闭了。发送消息即可从这里继续。';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent 现在无法接收消息，消息未发送。';
  }

  @override
  String get messageNotTakenAction => '如果电脑上打开着该对话，请先在电脑上关闭再重试。';

  @override
  String queuedWaiting(String agent) {
    return '等待中：$agent 完成后会自动发出。';
  }

  @override
  String get mayNeedYou => '可能正在电脑上等待你的回复';

  @override
  String get queuedWithdraw => '取消消息';

  @override
  String get queuedLost => '你的消息没有发出：工作先停止了。';

  @override
  String queuedTooLate(String agent) {
    return '太晚了：$agent 已经收到。';
  }

  @override
  String get queuedWithdrawn => '消息已取消。';

  @override
  String get filterAgent => '智能体';

  @override
  String get filterStage => '进展';

  @override
  String get filterProject => '项目';

  @override
  String get filterOrder => '排序';

  @override
  String get orderRecent => '最近优先';

  @override
  String get orderWaiting => '等你的优先';

  @override
  String get phaseWaiting => '等你处理';

  @override
  String get phaseWorking => '工作中';

  @override
  String get phaseDone => '已完成';

  @override
  String get phaseStopped => '已停止';

  @override
  String get filterClear => '清除';

  @override
  String get filterNothing => '没有符合这些筛选条件的任务。';

  @override
  String get filterApprovals => '待批准';

  @override
  String get filterQuestions => '提问';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '显示 $count 个任务',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另有 $count 个任务在等你',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => '智能体';

  @override
  String get sectionSecurity => '安全';

  @override
  String get sectionVoice => '语音';

  @override
  String get sectionLook => '外观';

  @override
  String get sectionInfo => '关于';

  @override
  String get forgetComputerHint => '删除连接和密钥';

  @override
  String get tellAuthorization => '请求许可时';

  @override
  String get tellAnswer => '向你提问时';

  @override
  String get tellFinished => '完成时';

  @override
  String get tellFailed => '因错误停止时';

  @override
  String get quietNights => '22 点到 8 点静音';

  @override
  String get quietNightsHint => '只接收许可请求';

  @override
  String get confirmPermissions => '批准许可';

  @override
  String get confirmIfRisky => '有风险时用指纹';

  @override
  String get confirmAlways => '始终用指纹';

  @override
  String get confirmSends => '回复和交办';

  @override
  String get sendsStart => '点一下，交办用指纹';

  @override
  String get sendsNone => '全部点一下';

  @override
  String get sendsAll => '全部用指纹';

  @override
  String get lockApp => '锁定应用';

  @override
  String get lockAppHint => '每次打开都用指纹或面容';

  @override
  String get proofUnavailable => '要选择此项，请先在手机上设置指纹或面容。';

  @override
  String get dictationLanguage => '听写语言';

  @override
  String get likeTheApp => '与应用相同';

  @override
  String get appLanguageLabel => '应用语言';

  @override
  String get accentLabel => '按钮颜色';

  @override
  String get accentLime => 'Totum 绿';

  @override
  String get accentBlue => '蓝色';

  @override
  String get accentViolet => '紫色';

  @override
  String get accentMint => '薄荷';

  @override
  String get accentCoral => '珊瑚';

  @override
  String get accentPink => '粉色';

  @override
  String get accentNeutral => '中性';

  @override
  String get agentShowWorks => '查看它的任务';

  @override
  String get agentSymbol => '符号';

  @override
  String get agentColor => '颜色';

  @override
  String get agentOwnLogo => '自带标志';

  @override
  String get agentLookNote => '在智能体出现的所有位置生效，包括外屏。';

  @override
  String get signTerminal => '终端';

  @override
  String get signCode => '代码';

  @override
  String get signBinary => '零和一';

  @override
  String get signCursor => '文本光标';

  @override
  String get signBranch => '分支';

  @override
  String get signCircuits => '电路';

  @override
  String get signBraces => '花括号';

  @override
  String get signLaptop => '笔记本电脑';

  @override
  String get signRobot => '机器人';

  @override
  String get signChip => '芯片';

  @override
  String get signAt => '艾特符号';

  @override
  String get signNetwork => '网络';

  @override
  String get signDialog => '对话';

  @override
  String get signFile => '文件';

  @override
  String get signFolder => '文件夹';

  @override
  String get signWindow => '窗口';

  @override
  String get signColumns => '两栏';

  @override
  String get signPullRequest => '拉取请求';

  @override
  String get signMerge => '合并';

  @override
  String get signSearch => '搜索';

  @override
  String get signBrackets => '方括号';

  @override
  String get signRegex => '点和星号';

  @override
  String get signHash => '井号';

  @override
  String get signBug => '虫子';

  @override
  String get signPackage => '软件包';

  @override
  String get signWorkflow => '流程';

  @override
  String get signBlocks => '模块';

  @override
  String get signKeyboard => '键盘';

  @override
  String get signMouse => '鼠标';

  @override
  String get signDatabase => '数据库';

  @override
  String get signServer => '服务器';

  @override
  String get signCloud => '云';

  @override
  String get signWifi => '无线网络';

  @override
  String get signPlug => '插头';

  @override
  String get signKey => '钥匙';

  @override
  String get signMonitor => '显示器';

  @override
  String get signPhone => '手机';

  @override
  String get signDisk => '硬盘';

  @override
  String get signRouter => '路由器';

  @override
  String get signGamepad => '游戏手柄';

  @override
  String get signBolt => '闪电';

  @override
  String get signCompare => '配对';

  @override
  String get agentLookReset => '恢复初始设置';

  @override
  String get tintOrange => '橙色';

  @override
  String get tintBrown => '棕色';

  @override
  String get tintOlive => '橄榄绿';

  @override
  String get tintGreen => '绿色';

  @override
  String get tintTeal => '青绿色';

  @override
  String get tintSky => '天蓝色';

  @override
  String get tintIndigo => '靛蓝色';

  @override
  String get agentPicture => '你的图片';

  @override
  String get agentPictureNote => '可代替符号使用，只保存在这部手机上。';

  @override
  String get agentPicturePick => '选择';

  @override
  String get agentPictureChange => '更换';

  @override
  String get agentPictureFailed => '无法使用这张图片，请换一张。';

  @override
  String get textSizeLabel => '文字大小';

  @override
  String get textSizeNormal => '标准';

  @override
  String get textSizeLarge => '大';

  @override
  String get textSizeLargest => '最大';

  @override
  String get privacyTitle => '隐私';

  @override
  String get privacyNote => '对话保留在电脑上。这里只保留等待发送的消息，已加密，最多 12 小时。通知只显示是哪个智能体。';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyRead => '阅读';

  @override
  String get licenseTitle => '许可证';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone。本应用是自由软件，采用 GNU Affero General Public License 第 3 版，不提供任何担保。源代码：$source';
  }

  @override
  String get lockedTitle => 'Totum 已锁定';

  @override
  String get actionUnlock => '解锁';

  @override
  String get lockedHelp => '请使用手机上设置的指纹或面容。';

  @override
  String get actionLater => '稍后';

  @override
  String get laterHint => '长按设置提醒';

  @override
  String get actionLeave => '不回复';

  @override
  String get actionAwait => '放回等待列表';

  @override
  String get statusUnanswered => '未回复';

  @override
  String get leftUnanswered => '不再等你处理';

  @override
  String get leaveHint => '不会向智能体发送任何内容。只有它写了新内容才会再次出现。';

  @override
  String get leftHint => '只有它写了新内容才会再次出现。你仍然可以回复。';

  @override
  String get actionUndo => '撤销';

  @override
  String get actionBackToList => '放回列表';

  @override
  String get statusSetAside => '已搁置';

  @override
  String statusReminder(String time) {
    return '$time 提醒';
  }

  @override
  String statusReminderTomorrow(String time) {
    return '明天 $time 提醒';
  }

  @override
  String get backWaiting => '已放回等你处理的列表';

  @override
  String get actionRemindMe => '提醒我';

  @override
  String reminderSet(String time) {
    return '将在 $time 提醒你';
  }

  @override
  String reminderSetTomorrow(String time) {
    return '将在明天 $time 提醒你';
  }

  @override
  String get remindTitle => '什么时候提醒你？';

  @override
  String get remindQuarter => '15 分钟后';

  @override
  String get remindHour => '1 小时后';

  @override
  String get remindTonight => '今晚';

  @override
  String get remindThreeHours => '3 小时后';

  @override
  String get remindMorning => '今天早上';

  @override
  String get remindTomorrow => '明天早上';

  @override
  String remindAt(String time) {
    return '$time';
  }

  @override
  String get remindNoNotices => '手机通知已关闭：提醒只会显示在 Totum 里。';

  @override
  String reminderBody(String agent) {
    return '提醒：继续与 $agent 的工作';
  }

  @override
  String get newProject => '新项目';

  @override
  String get newProjectName => '项目名称';

  @override
  String get newProjectHint => '例如：购物清单';

  @override
  String get newProjectNotApproved => '还没有存放新项目的文件夹。';

  @override
  String get newProjectCreating => '正在电脑上创建项目…';

  @override
  String get newProjectOnComputerAction => '在电脑上选择一次即可：Totum → Projects。';

  @override
  String get newProjectDenied => '这部手机不能创建项目。';

  @override
  String get newProjectFolderMissing => '存放新项目的文件夹不见了。';

  @override
  String get newProjectInvalidName => '这个名称不能用作文件夹名。';

  @override
  String get newProjectInvalidNameAction => '请用文字、数字和空格试试。';

  @override
  String get newProjectNameTaken => '已有同名文件夹。';

  @override
  String get newProjectNameTakenAction => '换个名称，或从列表中选择那个项目。';

  @override
  String get newProjectTooMany => '项目列表已满。';

  @override
  String get newProjectTooManyAction => '请在电脑上移除一些：Totum → Projects。';

  @override
  String get newProjectFailed => '电脑未能创建文件夹。';

  @override
  String get newProjectFailedAction => '请重试，或换个名称。';

  @override
  String get newProjectUnknown => '电脑没有回应：不确定项目是否已创建。';

  @override
  String get newProjectUnknownAction => '没有开始任何工作。重试前请先查看列表。';

  @override
  String get messageFolderNotSeenTitle => '这个智能体不能在该文件夹中工作。';

  @override
  String get messageFolderNotSeenAction => '请选择其他智能体或其他项目。';

  @override
  String get reopenToSee => '如果这个对话已在电脑上打开，请在电脑上重新打开它，才能看到你在这里写的内容。';

  @override
  String get statusBackground => '正在后台工作';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 项任务在进行：结束后会自动继续。期间你可以写消息。',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay => '如果是特意保持运行的程序，例如服务器，那么工作其实已经完成。';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 个程序（例如服务器）仍在运行。',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent 会在设定的时间自动继续。';
  }

  @override
  String passageStays(String agent) {
    return '它也会留在 $agent 应用中。在电脑上，请等它完成后再写。';
  }

  @override
  String linkRefused(String agent) {
    return '$agent 没有在自己的应用中显示它：它只在 Totum 中继续。';
  }

  @override
  String modeFullAccess(String agent) {
    return '在电脑上 $agent 拥有完全访问权限：这个模式不会带到 Totum。';
  }

  @override
  String get interruptThereDetail => '正在进行的工作会就此停止，电脑窗口中的也一样，已完成的部分会保留。';

  @override
  String passageLeaves(String agent) {
    return '之后将无法再从手机上的 $agent 应用使用它：要在那里恢复，请在电脑的应用中重新打开，并再次开启远程控制。';
  }

  @override
  String get modeOnComputer => '模式：电脑上的模式';

  @override
  String modeTitle(String agent) {
    return '$agent 可以在不询问你的情况下做多少？';
  }

  @override
  String get queuedHeld => '已有一条消息在等待';

  @override
  String modeNow(String mode) {
    return '模式：$mode';
  }

  @override
  String get modePlans => '仅计划';

  @override
  String get modePlansDetail => '只准备计划，不做任何更改。';

  @override
  String get modeAsks => '先询问';

  @override
  String get modeAsksDetail => '像往常一样请求权限。';

  @override
  String get modeEdits => '编辑文件';

  @override
  String get modeEditsDetail => '编辑文件时不询问，其他操作会询问。';

  @override
  String get modeAutomatic => '自动';

  @override
  String get modeAutomaticDetail => '自行继续，遇到看起来有风险的操作会询问。';

  @override
  String get modeOther => '其他模式';

  @override
  String get modeCodexEdits => '请求批准';

  @override
  String get modeCodexEditsDetail => '在工作文件夹中直接写入，其他操作会先询问你。';

  @override
  String get modeCodexAsks => '每次修改前询问';

  @override
  String get modeCodexAsksDetail => '自行读取；修改文件前会询问你。';

  @override
  String get modeUnknown => '模式：无法识别';

  @override
  String get queuedTakeBack => '取回文字';

  @override
  String get modeFull => '完全访问';

  @override
  String get modeUncertain => '无法确定它在电脑上的模式，为谨慎起见，使用最严格的模式。';

  @override
  String get modeUnreadable => '无法识别在电脑上选择的模式。';

  @override
  String get modeUnreadableChoose => '请在这里选择一个，或在电脑上写。';

  @override
  String get modeUnreadableElsewhere => '请在电脑上写。';

  @override
  String modeLowered(String agent) {
    return '在电脑上，$agent 不请求任何权限。该模式不会带入 Totum：现在会询问。';
  }

  @override
  String get modeWider => '要允许它做更多，需要指纹或面容验证。';

  @override
  String get passageGo => '在 Totum 中继续';

  @override
  String get passageWait => '先等待';

  @override
  String get passageReady => '正在电脑上打开。如果你写消息，那边会关闭，并在这里继续：还是同一个对话。';

  @override
  String get passageFirstTime => '在这里使用期间，请不要同时在那边写。在电脑上重新打开后，Totum 会放开此对话。';

  @override
  String passageBusy(String agent) {
    return '$agent 在电脑上完成后就会发出。';
  }

  @override
  String get passageOpen => '正在电脑上打开：消息会在可以时自动发出。在那边打开期间，授权和停止可能需要在电脑上操作。';

  @override
  String get passageWaiting => '等待中：你在电脑上关闭此对话后会自动发出。';

  @override
  String passageFollowed(String agent) {
    return '已在 $agent 应用中打开：请在那里输入。在这里可以查看进展并回应权限请求。';
  }

  @override
  String openOtherApp(String agent) {
    return '打开 $agent';
  }

  @override
  String get passageLost => '你的消息没有发出。如果仍然需要，请重新发送。';

  @override
  String get passageFailedTitle => '没有转到 Totum';

  @override
  String get passageFailedAction => '对话仍像之前一样在电脑上打开。消息已回到输入框：请重试，或在那边关闭对话。';

  @override
  String suggestNotConsent(String agent) {
    return '$agent 会把它当作建议：不算你的同意。';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent 建议如何继续';
  }

  @override
  String get nextStepPick => '点按其中一项即可放入消息：发送前可以再看一遍。';

  @override
  String get nextStepElsewhere => '目前只能在电脑上选择。';

  @override
  String get messageProgramMissingTitle => '此智能体的程序已不在电脑上。';

  @override
  String get messageProgramMissingAction => '请在电脑上重新安装，或选择其他智能体。';

  @override
  String signInNeededTitle(String agent) {
    return '电脑上的 $agent 未登录你的账户。';
  }

  @override
  String signInWithCommand(String command) {
    return '请在电脑上打开终端，输入 $command 并按步骤操作，然后重试。在它的应用中登录在这里不算。';
  }

  @override
  String get someAgent => '智能体';

  @override
  String signInAgain(String agent) {
    return '看起来是登录问题：请在电脑上重新登录 $agent，然后重试。';
  }

  @override
  String handOffStartsAlone(String agent) {
    return '如果 $agent 在电脑上已关闭，它会自动启动。';
  }

  @override
  String get hintComputerAsleep => '如果电脑处于睡眠或关机状态，无法从这里唤醒。你写的内容会保留。';

  @override
  String get hintUpdatesItself => '完成后，此页面会自动更新。你写的内容会保留。';

  @override
  String get newDeviceTitle => '有新设备可以控制你的代理';

  @override
  String newDeviceBody(String names) {
    return '$names 已与你的电脑配对。不是你？请在电脑上打开 Totum 并撤销它。';
  }

  @override
  String get newDeviceKnown => '是我';

  @override
  String outboxAsleep(String computer) {
    return '$computer 正在休眠或未连接：它恢复后，只要 Totum 处于打开状态，消息就会发出。';
  }

  @override
  String outboxNext(String agent) {
    return '$agent 可以阅读时就会发出。';
  }

  @override
  String outboxUnsure(String computer) {
    return '已发送，但不确定是否送达：$computer 恢复后 Totum 会向它确认。';
  }

  @override
  String outboxHint(String computer) {
    return '$computer 没有响应：你写的内容会在这里等待，它恢复后就会发出。';
  }

  @override
  String get outboxExpiredTitle => '一条消息等待过久，没有发出。';

  @override
  String get outboxExpiredAction => '文字已回到输入框：请重新阅读，如仍需要再发送。';

  @override
  String get outboxFullTitle => '等待中的消息已经太多。';

  @override
  String get outboxFullAction => '取消一条，或等待电脑恢复。';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条消息在等待 $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return '等你处理：$count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return '等你处理：$count，可能还有 $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return '可能在等你：$maybe';
  }

  @override
  String get nothingWaits => '没有任务在等你';

  @override
  String get nothingWaitsDetail => '有智能体需要你时，会显示在这里。';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已搁置 $count 个任务。',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => '进行中和已完成';

  @override
  String get actionWriteOther => '输入其他内容';

  @override
  String actionSeeAnswers(int count) {
    return '查看全部 ($count)';
  }

  @override
  String answerSent(String answer) {
    return '已发送：$answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '代码，$count 行',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => '不用电脑先试试';

  @override
  String get demoStrip => '示例数据';

  @override
  String get demoExit => '退出';

  @override
  String get demoNote => '这里的内容都是虚构的，也不会保存。要使用你自己的智能体，请退出并配对你的电脑。';

  @override
  String get demoComputer => '示例电脑';

  @override
  String get demoDeployTitle => '发布新的营业时间';

  @override
  String get demoDeployAsk => '现在周六下午1点关门。请更新网站。';

  @override
  String get demoDeploySaid => '我已修改联系页面和页脚中的营业时间，只差发布了。';

  @override
  String get demoDeployWhy => '把更新后的页面发布上线，所有人都能看到。';

  @override
  String get demoDeployDone => '完成：新的营业时间已上线。我也在手机上检查了页面。';

  @override
  String get demoDeployRefused => '好的，我不发布。修改已准备好，随时可以发布。';

  @override
  String get demoSearchTitle => '按食材搜索菜谱';

  @override
  String get demoSearchAsk => '让大家可以按冰箱里有的食材搜索菜谱。';

  @override
  String get demoSearchQuestion => '缺少一种食材的菜谱也要显示吗？';

  @override
  String get demoSearchYes => '要，放在列表末尾';

  @override
  String get demoSearchNo => '不要，只显示食材齐全的';

  @override
  String get demoSearchDone => '搜索功能已完成，并按你的选择运行。我用12个菜谱试过，都能找到正确的结果。';

  @override
  String get demoTestsTitle => '测试浇水提醒';

  @override
  String get demoTestsAsk => '为浇水提醒编写测试。';

  @override
  String get demoTestsSaid => '我先从每天要浇水的植物开始，再处理每周浇一次的。';

  @override
  String get demoPhotosTitle => '加快照片页面';

  @override
  String get demoPhotosAsk => '照片页面打开很慢。你能修好吗？';

  @override
  String get demoPhotosDone =>
      '现在页面不到一秒就能打开，以前要四秒。照片比实际需要的大得多，我把它们缩小了，看起来没有区别。';

  @override
  String get demoReply => '这是一条示例回复。连接你自己的电脑后，你会在这里看到智能体的回答。';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => '取消';

  @override
  String get actionClose => '关闭';

  @override
  String get actionRetry => '重试';

  @override
  String get actionDone => '完成';

  @override
  String get actionApprove => '批准';

  @override
  String get actionReject => '拒绝';

  @override
  String get actionReply => '回复';

  @override
  String get actionSend => '发送';

  @override
  String get actionDetails => '详情';

  @override
  String get actionOpen => '打开';

  @override
  String get actionBack => '返回';

  @override
  String get actionPairComputer => '配对电脑';

  @override
  String get actionPairAgain => '重新配对';

  @override
  String get actionForgetComputer => '移除此电脑';

  @override
  String get actionForget => '移除';

  @override
  String get actionRemoveAndPairAgain => '移除并重新配对';

  @override
  String get actionOpenSession => '打开会话';

  @override
  String get actionCheckAgain => '重新查询';

  @override
  String get actionOpenSettings => '打开设置';

  @override
  String get actionTypeWithKeyboard => '用键盘输入';

  @override
  String get actionEnableNotifications => '开启通知';

  @override
  String get actionOpenSystemSettings => '打开系统设置';

  @override
  String get statusWorking => '工作中';

  @override
  String get statusApproval => '请求许可';

  @override
  String get statusInput => '待回复';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusAsks => '向你提问';

  @override
  String get statusFinished => '已完成';

  @override
  String get statusError => '已停止';

  @override
  String get statusPaused => '已暂停';

  @override
  String get statusOffline => '未知';

  @override
  String get stateUnknown => '状态未知';

  @override
  String get filtersTitle => '筛选';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项待你处理',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => '目前没有会话。';

  @override
  String get emptySessionsWillAppear => '智能体的会话会显示在这里。';

  @override
  String get replyToSession => '回复会话';

  @override
  String updatedWithTimeState(String time, String state) {
    return '更新于 $time · $state';
  }

  @override
  String updatedState(String state) {
    return '已更新 · $state';
  }

  @override
  String get reconnectingLower => '正在重新连接…';

  @override
  String get connectionClosedLower => '连接已断开';

  @override
  String get loadingSessions => '正在加载会话…';

  @override
  String get semanticBrandSettings => 'Totum：设置';

  @override
  String get semanticSettings => '设置';

  @override
  String get semanticNewTask => '新任务';

  @override
  String get semanticRetryConnection => '重试连接';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项请求等你处理',
    );
    return '设置。$_temp0';
  }

  @override
  String get semanticNext => '下一个';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent，$device，$project。$status。$task。更新于 $updated';
  }

  @override
  String get semanticCloseSheet => '关闭';

  @override
  String get semanticCloseDetails => '关闭详情';

  @override
  String get semanticBackToCover => '返回 Cover';

  @override
  String get semanticDictateReply => '口述回复';

  @override
  String get semanticSendReply => '发送回复';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time，$kind：$text';
  }

  @override
  String get semanticHideTechnicalDetails => '隐藏技术详情';

  @override
  String get semanticShowTechnicalDetails => '显示技术详情';

  @override
  String get semanticCloseStartNotice => '关闭启动提示';

  @override
  String semanticMode(String mode) {
    return '$mode模式';
  }

  @override
  String get semanticEndListening => '结束收听';

  @override
  String get semanticCancelConfirmation => '取消确认';

  @override
  String get connectionLive => '已连接';

  @override
  String get connectionReconnecting => '正在重新连接…';

  @override
  String get connectionConnecting => '正在连接…';

  @override
  String get connectionUpdating => '正在更新…';

  @override
  String get connectionSyncing => '正在同步…';

  @override
  String get connectionClosedLabel => '连接已断开';

  @override
  String get accessRevokedLabel => '访问已撤销';

  @override
  String get computerChangedLabel => '电脑已更换';

  @override
  String get outdatedLabel => '需要更新';

  @override
  String get phoneKeysLostLabel => '手机密钥丢失';

  @override
  String get noComputerPaired => '未配对电脑';

  @override
  String get computerGeneric => '电脑';

  @override
  String get computerFallbackName => '电脑';

  @override
  String get computerShortGeneric => '电脑';

  @override
  String unreachableTitle(String computer) {
    return '无法连接到 $computer。';
  }

  @override
  String get unreachableDetail => '请检查电脑是否已开机、Totum 是否在运行，以及手机和电脑是否在同一网络。';

  @override
  String get unreachableCompactDetail => '请检查电脑是否已开机、是否在运行 Totum、是否在同一网络。';

  @override
  String get unreachableTipOn => '电脑已开机';

  @override
  String get unreachableTipRunning => 'Totum 正在运行';

  @override
  String get unreachableTipNetwork => '手机和电脑在同一网络';

  @override
  String get unreachableAwayDetail => '不在家？请打开 VPN。';

  @override
  String get unreachableTipVpn => '手机在同一网络，或已打开 VPN';

  @override
  String get connectionLiveAway => '已连接 · 经由网桥';

  @override
  String get connectionSearchingAway => '正在外出时查找电脑…';

  @override
  String get awayUnreachableDetail => '网桥没有响应：请检查网络，或确认你的服务器已开启。';

  @override
  String get awayRefusedDetail => '网桥不再识别这部手机：在家打开一次 Totum，它会自动更新。';

  @override
  String get awayMissingDetail => '外出时没有响应：电脑已关机、休眠或离线。';

  @override
  String get unreachableTipAwake => '电脑处于唤醒状态且已联网';

  @override
  String get unreachableTipAway => '外出时：在电脑上的 Totum 中选择方式，然后在家打开应用';

  @override
  String get awayTitle => '外出时';

  @override
  String awayDetail(String bridge) {
    return '手机与电脑不在同一网络时，经由你在电脑上选择的 $bridge。在同一网络时直接连接。';
  }

  @override
  String get awayNeedsComputer => '要在外使用，请在电脑上的 Totum 设置“外出时”中选择方式，然后在家打开此应用。';

  @override
  String get awayTest => '测试外出连接';

  @override
  String get awayTry => '测试';

  @override
  String get awayTestHint => '不使用家中网络查找电脑。';

  @override
  String get awayTesting => '正在查找电脑… 可能需要一分钟。';

  @override
  String awayTestWorks(int seconds) {
    return '可用：$seconds 秒内已连接。';
  }

  @override
  String get awayTestMissing => '电脑没有响应：请确认它已唤醒、已联网，并已开启“外出时”。';

  @override
  String connectionClosedWithComputer(String computer) {
    return '与 $computer 的连接已断开。';
  }

  @override
  String get connectionClosedGeneric => '与电脑的连接已断开。';

  @override
  String get connectionClosedDetail =>
      '电脑发送了此版本应用无法读取的数据。请更新应用或电脑上的 Totum，然后重试。';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer 不再授权此手机。';
  }

  @override
  String get noLongerAuthorizesGeneric => '电脑不再授权此手机。';

  @override
  String get pairAgainToContinue => '重新配对手机后才能继续使用。';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer 的身份已变更。';
  }

  @override
  String get computerChangedIdentityGeneric => '已配对电脑的身份已变更。';

  @override
  String get computerChangedDetail => '重新安装 Totum 后可能出现这种情况。请重新配对手机。';

  @override
  String get versionIncompatibleTitle => '版本不兼容。';

  @override
  String get updateAndRetryDetail => '请更新手机上的应用或电脑上的 Totum，然后重试。';

  @override
  String get outdatedTipApp => '更新手机上的应用';

  @override
  String get outdatedTipTotum => '更新电脑上的 Totum';

  @override
  String get identityLostTitle => '此手机的密钥已丢失。';

  @override
  String get identityLostDetail => '恢复或抹掉数据后可能出现这种情况。请重新配对电脑，之前的配对将被移除。';

  @override
  String get resyncComputerRestarted => '电脑已重启：列表已重新加载。';

  @override
  String get resyncPermissionsUpdated => '此手机的权限已更新。';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer 已于 $time 进入睡眠';
  }

  @override
  String get computerAsleepDetail => '在它唤醒之前，智能体会暂停。无法从这里唤醒它。';

  @override
  String get computerDataNotSavedNoSpace =>
      '电脑上的 Totum 已更新并正常运行，但磁盘空间不足，未能备份数据。请腾出空间：下次启动时会自动重试。';

  @override
  String get computerDataNotSaved => '电脑上的 Totum 已更新并正常运行，但数据备份失败。下次启动时会自动重试。';

  @override
  String get computerLowBattery => '电脑电量不足：可能会进入睡眠并让智能体停下。请接上电源。';

  @override
  String get computerAsleepWhileWorking => '智能体工作时电脑进入了睡眠。唤醒后会继续。';

  @override
  String get accessNotGranted => '电脑还没有授权这台手机。请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get resyncHistoryReset => '历史已重置：列表已重新加载。';

  @override
  String get resyncIdleTooLong => '连接闲置时间过长：列表已重新加载。';

  @override
  String get timeNow => '刚刚';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String get timeOverAWeekAgo => '一周多前';

  @override
  String get riskHigh => '高风险';

  @override
  String get riskMedium => '中风险';

  @override
  String get riskLow => '低风险';

  @override
  String get riskHighLower => '高风险';

  @override
  String get riskMediumLower => '中风险';

  @override
  String get riskLowLower => '低风险';

  @override
  String get cannotDecideHere => '你已无法在此处做决定，请在电脑上继续。';

  @override
  String get agentNotAwaitingReply => '智能体目前没有在等待回复。';

  @override
  String get workingIndicator => '正在处理…';

  @override
  String get timelineYou => '你';

  @override
  String get timelineRequestKind => '请求';

  @override
  String get timelineResultKind => '结果';

  @override
  String get timelineWarningKind => '提示';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => '状态无法确认';

  @override
  String get taskSessionUnreachable => '会话已无法访问';

  @override
  String get taskSessionCancelled => '会话已取消';

  @override
  String get taskSessionFailed => '会话因错误结束';

  @override
  String get taskSessionEnded => '会话已结束';

  @override
  String get taskAgentReportedError => '因错误而停止';

  @override
  String get taskSessionPaused => '会话已暂停';

  @override
  String get taskRunning => '执行中';

  @override
  String get taskAwaitingApproval => '等待批准';

  @override
  String get taskAwaitingReply => '等待回复';

  @override
  String get timelineStateUnverifiable => '智能体无法确认状态';

  @override
  String get timelineSessionRunning => '会话执行中';

  @override
  String get timelineAwaitingDecision => '会话正在等待你的决定';

  @override
  String get timelineAwaitingReply => '会话正在等待你的回复';

  @override
  String timelineRequestEntry(String risk, String action) {
    return '请求 · $risk：$action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return '决定已记录：$action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return '决定已应用：$action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return '决定未送达：$action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return '结果未确认：$action';
  }

  @override
  String timelineRequestExpired(String action) {
    return '请求已过期，未做决定：$action';
  }

  @override
  String get capabilitySessionNotPrepared => 'Totum 尚未连接到此会话：请在电脑上继续，或在电脑上重新打开';

  @override
  String get capabilityRuntimeUnsupported => '此版本的智能体不支持该操作：请在电脑上更新';

  @override
  String get capabilityPreviewOff => '此智能体未启用从手机执行该操作：请在电脑上进行';

  @override
  String get capabilityNotImplemented => '此智能体暂不支持从手机执行该操作：请在电脑上进行';

  @override
  String get reasonSessionNotGranted => '此手机没有该会话的权限。';

  @override
  String get reasonCannotReply => '此手机无法回答智能体的问题。';

  @override
  String get reasonCannotAuthorize => '此手机无法批准智能体的操作。';

  @override
  String get reasonRiskTooHigh => '风险过高，超出此手机的权限。';

  @override
  String get reasonAgentNoReplies => '智能体不接受来自此处的回复。';

  @override
  String get reasonAgentNoDecisions => '智能体不接受来自此处的决定。';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return '未连接到 $computer：正在重新连接，之后即可决定。';
  }

  @override
  String reasonNotConnected(String computer) {
    return '未连接到 $computer：请恢复连接后再做决定。';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => '在电脑上打开，由 Totum 跟踪';

  @override
  String get originPrepared => '由 Totum 准备';

  @override
  String get originManaged => '由 Totum 启动';

  @override
  String get originEnded => '由 Totum 启动，现已结束';

  @override
  String get abilityApprove => '你可以批准和拒绝。';

  @override
  String get abilityReply => '你可以回答问题。';

  @override
  String get abilityOnlyObserve => '你只能查看。';

  @override
  String get abilityOnlyObserveUntilConnected => '连接恢复之前，你只能查看。';

  @override
  String get answerOnComputer => '请在电脑上回答：目前在这里只能查看问题。';

  @override
  String get abilityNothingAsked => '目前没有任何请求：你可以在这里查看进展。';

  @override
  String get sectionResting => '其他工作';

  @override
  String get groupNoProject => '无项目';

  @override
  String activityRead(String target) {
    return '正在读取 $target';
  }

  @override
  String activityEdit(String target) {
    return '正在编辑 $target';
  }

  @override
  String activityExecute(String target) {
    return '正在运行 $target';
  }

  @override
  String activitySearch(String target) {
    return '正在搜索 $target';
  }

  @override
  String activityFetch(String target) {
    return '正在查阅 $target';
  }

  @override
  String activityDelegate(String target) {
    return '正在交给另一个智能体：$target';
  }

  @override
  String get activityRetry => '模型没有响应，正在重试';

  @override
  String activityOther(String target) {
    return '正在使用 $target';
  }

  @override
  String get questionMultiSelect => '可以选择多个答案。';

  @override
  String get abilityFollow => '你可以关注智能体的动态。';

  @override
  String get infoAgent => '智能体';

  @override
  String get infoComputer => '电脑';

  @override
  String get infoProject => '项目';

  @override
  String get infoStatus => '状态';

  @override
  String get infoOrigin => '来源';

  @override
  String get abilitiesHeader => '在这里你可以做什么';

  @override
  String get technicalDetailsTitle => '技术详情';

  @override
  String get capabilitiesPresent => '可用能力';

  @override
  String get capabilitiesMissing => '不可用能力';

  @override
  String get techSession => '会话';

  @override
  String get techProduct => '产品';

  @override
  String get techProject => '项目';

  @override
  String get techMode => '模式';

  @override
  String get techState => '状态';

  @override
  String get techRevision => '修订';

  @override
  String get techConversation => '对话';

  @override
  String get techExecution => '执行';

  @override
  String get techRequest => '请求';

  @override
  String get techRequestRevision => '请求修订';

  @override
  String get techActionDigest => '操作摘要';

  @override
  String get techRiskBasis => '风险依据';

  @override
  String get techNotPresent => '不存在';

  @override
  String holdToVerb(String verb) {
    return '长按$verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return '再点一次$verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return '点两次$verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return '$verb的明确确认';
  }

  @override
  String get semanticActivateAgainToConfirm => '再次激活以确认。';

  @override
  String get semanticTwoActivationsHint => '需激活两次才能确认：第一次准备，第二次发送。';

  @override
  String semanticHoldHint(String verb) {
    return '长按$verb。使用屏幕阅读器时请激活两次：第一次准备确认，第二次发送。';
  }

  @override
  String get alwaysAllow => '在此对话中始终允许';

  @override
  String alwaysAllowFor(String agent) {
    return '你批准此请求，并且在此对话期间，$agent 不再就以下内容询问你：';
  }

  @override
  String get verbAlways => '始终允许';

  @override
  String get verbApprove => '批准';

  @override
  String get verbReject => '拒绝';

  @override
  String get verbSendReply => '发送回复';

  @override
  String get sensitiveOperation => '敏感操作';

  @override
  String get startConfirmDetail => '智能体将在项目文件夹中以默认权限工作。会话创建后会立即在手机上打开。';

  @override
  String hintNotConnectedToHub(String computer) {
    return '未连接到 $computer：正在重新连接，之后即可启动。';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer 未响应项目列表请求。';
  }

  @override
  String get hintLoadingProjects => '正在加载可启动会话的项目…';

  @override
  String get hintEmptyProjectList =>
      'Totum 还没有可供智能体工作的项目。请在电脑上打开 Totum → Projects，添加它建议的项目。';

  @override
  String get hintTruncatedProjectList => '电脑截断了列表：部分项目未显示。';

  @override
  String hintNoProjectForAgent(String agent) {
    return '没有项目可启动 $agent。';
  }

  @override
  String get semanticDictateInstruction => '口述指令';

  @override
  String get cannotStartNoAction => '这台手机无法启动会话。请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get cannotStartClassTooLow =>
      '这台手机无法启动高风险会话，而每次启动都是高风险。请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get grantPermissionsFromComputer => '请在电脑上打开 Totum → 连接 → 修改权限。';

  @override
  String get welcomeSentence => '在手机上批准、回复并启动你电脑上的智能体。';

  @override
  String get welcomeStepInstall => '在电脑上安装 Totum';

  @override
  String get welcomeStepPair => '配对此手机';

  @override
  String get settingsTitle => '设置';

  @override
  String get sectionComputer => '电脑';

  @override
  String get sectionTheme => '主题';

  @override
  String get sectionNotifications => '通知';

  @override
  String get sectionVersion => '版本';

  @override
  String get versionNoAway => '缺少外出连接组件：只能在电脑所在的网络中使用。';

  @override
  String get sectionDevelopment => '开发';

  @override
  String fingerprintLabel(String fingerprint) {
    return '指纹 $fingerprint';
  }

  @override
  String get techChannelState => '通道状态';

  @override
  String get techNone => '无';

  @override
  String get techComputerFingerprint => '电脑指纹';

  @override
  String get techNotAvailable => '不可用';

  @override
  String get techPhoneId => '手机 ID';

  @override
  String get techUnknownValue => '未知';

  @override
  String get techPermissions => '权限';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return '目标 $destinations · 最高等级 $maxClass · 类型 $kinds · 操作 $actions';
  }

  @override
  String get techCustody => '存储';

  @override
  String get techCustodyUnreadable => '无法读取';

  @override
  String get techCustodyPaired => '已配对电脑，手机身份存在';

  @override
  String get techCustodyIdentityLost => '手机身份已丢失';

  @override
  String get techCustodyReading => '读取中';

  @override
  String get techChannel => '通道';

  @override
  String get techChannelValue => 'TLS 1.3，已验证电脑证书（固定证书）';

  @override
  String get devOnlyInDebug => '仅限调试版本，正式版本中没有。';

  @override
  String get devModeNormal => '正常';

  @override
  String get devSimulateRequest => '模拟新请求';

  @override
  String get devTestUnlock => '测试生物识别解锁';

  @override
  String get devUnlockTestReason => '生物识别解锁测试';

  @override
  String get devUnlockSuccess => '解锁成功';

  @override
  String get devUnlockCancelled => '解锁已取消';

  @override
  String get devUnlockUnavailable => '生物识别不可用';

  @override
  String get devUnlockFailed => '解锁失败';

  @override
  String get forgetComputerTitle => '移除此电脑？';

  @override
  String forgetComputerDetail(Object computer) {
    return '手机将不再接收 $computer 的会话，并忘记自己的密钥：下次配对时它会显示为一台新手机。要从电脑上也移除它，请在 Totum → 连接 中撤销这台手机。';
  }

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get languageSystem => '跟随系统';

  @override
  String languageSystemInUse(String name) {
    return '系统语言：$name';
  }

  @override
  String get languageSystemMissing => 'Totum 暂不支持你的系统语言，将使用英语。';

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
  String get notificationUnsupportedHere => '此手机不支持通知。';

  @override
  String get notificationPermissionUnknown => '尚未检查授权。';

  @override
  String get notificationNotAskedYet => '尚未请求授权。';

  @override
  String get notificationAskedAtFirstPairing => '首次配对电脑时才会请求授权。';

  @override
  String get notificationDeniedForTotum => 'Totum 的通知已在手机设置中关闭。';

  @override
  String get notificationAskedWhenPairing => '配对电脑时才会请求授权。';

  @override
  String get notificationAndroidNote =>
      '配对电脑后会保留一条固定通知“Totum 已连接到电脑”，用于在应用处于后台时保持连接。';

  @override
  String get notificationIosNote =>
      '在 iPhone 上，只有应用仍在后台运行时才能收到提醒：一段时间后 iOS 会将其挂起，此后 Totum 无法再提醒你，直到你重新打开应用。';

  @override
  String get notificationIosClosedNote =>
      '应用关闭时，提醒经由 Totum 的服务和 Apple 发送，只说明有新动态，不包含是哪个智能体或具体内容。关闭提醒后，不会使用该服务。';

  @override
  String get notificationSettingsFailed => '无法打开手机设置。';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个会话在等你处理',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => '请求';

  @override
  String get channelRequestsDescription => '等待你决定的会话。';

  @override
  String get channelConnectionName => '连接';

  @override
  String get channelConnectionDescription => '在后台保持与电脑连接的固定通知。';

  @override
  String get connectionNotificationBody => 'Totum 已连接到电脑';

  @override
  String get pairingIntro => '在电脑上打开 Totum 并开始配对，它会显示一个供你扫描或输入的代码。';

  @override
  String get pairingScanQr => '扫描二维码';

  @override
  String get pairingEnterShortCode => '输入短码';

  @override
  String get pairingScanPrompt => '将摄像头对准电脑上显示的二维码。';

  @override
  String get pairingManualIntro => '电脑上会显示一个地址和一个六位数代码。';

  @override
  String get pairingAddressLabel => '电脑地址';

  @override
  String get pairingCodeLabel => '短码';

  @override
  String get pairingStart => '开始配对';

  @override
  String get pairingVerificationCode => '验证码';

  @override
  String get pairingCompareCode => '请将此代码与电脑上显示的代码核对。';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return '已用尝试次数：$used / $total。';
  }

  @override
  String get pairingAwaitingComputer => '正在等待电脑…';

  @override
  String get pairingSendingRequest => '正在向电脑发送请求…';

  @override
  String get pairingVerifyingComputer => '正在验证电脑…';

  @override
  String get pairingConfirmOnComputer => '请在电脑上确认，并等待结果。';

  @override
  String get pairingInterrupted => '配对已中断。';

  @override
  String get pairingConfirmedNotSaved => '电脑已确认，但配对未能保存：请重试。';

  @override
  String get pairingWaitingForComputer => '已配对，正在等待电脑确认…';

  @override
  String pairingConnectedTo(String computer) {
    return '已连接到 $computer。';
  }

  @override
  String get pairingFirstContactFailedTitle => '电脑还没有响应。';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return '配对已保存。请检查 $computer 是否已开机并在同一网络中，然后重试。';
  }

  @override
  String get removePreviousPairingTitle => '移除之前的配对？';

  @override
  String get pairingIdentityLostDetail => '要重新配对电脑，需要先移除之前的配对，其密钥已不再需要。';

  @override
  String get pairingInvalidCode => '代码无效：请在电脑上核对。';

  @override
  String get pairingInvalidQr => '二维码无效，或属于另一台电脑。';

  @override
  String get pairingInvalidAddress => '电脑地址无效。';

  @override
  String get pairingAskNewCode => '代码无效：请让电脑生成新代码。';

  @override
  String get pairingExpired => '代码已过期：请让电脑生成新代码后重试。';

  @override
  String get pairingCancelled => '电脑取消了配对。没有配对任何电脑：你可以重试。';

  @override
  String get pairingAttemptsExhausted => '尝试次数已用完：请让电脑生成新代码。';

  @override
  String get pairingInvalidMessage => '电脑发送了无效消息：请重新配对。';

  @override
  String get pairingUnexpectedMessage => '电脑发送了意外消息：请重新配对。';

  @override
  String get pairingUnsupportedSchema => '版本不兼容：请更新应用或电脑上的 Totum。';

  @override
  String get pairingConfirmationFailed => '电脑的确认无效：请重新配对。';

  @override
  String get pairingChannelRejected => '安全通道拒绝了某条消息：请重新配对。';

  @override
  String get pairingInvalidData => '从电脑收到的数据无效：请重新配对。';

  @override
  String get pairingVerificationMismatch => '验证码不一致：请与电脑上显示的代码核对。';

  @override
  String get pairingOutcomeMismatch => '无法验证配对结果：请重试。';

  @override
  String get pairingInvalidState => '配对处于意外状态：请重试。';

  @override
  String get pairingChannelUnavailable =>
      '电脑没有告诉手机如何连接。请在电脑上更新并重新打开 Totum，然后显示新的代码。';

  @override
  String get pairingConnectionLost => '与电脑的连接已断开：请重新配对。';

  @override
  String get pairingMessageTooLarge => '电脑发送的消息过大：请重新配对。';

  @override
  String get pairingUnreachable => '无法连接到电脑。请检查手机和电脑是否在同一网络，例如同一 Wi-Fi，然后重试。';

  @override
  String get pairingIdentityNewerApp => '已保存的数据来自比此应用更新的版本：请更新应用。';

  @override
  String get pairingIdentityUnreadable => '无法读取此手机上保存的数据。';

  @override
  String get pairingFailed => '配对失败：请重试。';

  @override
  String pairingAlreadyAssociated(String computer) {
    return '这台手机已经与$computer配对。请在 Totum → 连接 中撤销它，然后重试。';
  }

  @override
  String get messageStartNeedsConfirmationTitle => '此启动需要明确确认。';

  @override
  String get messageActionNeedsConfirmationTitle => '此操作需要明确确认。';

  @override
  String get messageHoldConfirmAction => '请长按确认按钮直到结束。';

  @override
  String get messageRequestChangedTitle => '请求在此期间已更改。';

  @override
  String get messageRequestChangedAction => '请阅读更新后的版本并重新决定。';

  @override
  String get messageRequestUpdatedTitle => '请求已更新。';

  @override
  String get messageRequestUpdatedAction => '请等待更新完成后重新决定。';

  @override
  String get messageAlreadyResolvedTitle => '请求已处理。';

  @override
  String get messageAlreadyResolvedAction => '它已在别处被决定，例如在电脑上。无需任何操作。';

  @override
  String get messageRequestExpiredTitle => '请求已过期。';

  @override
  String get messageRequestExpiredAction => '无法再在此处决定：请在电脑上查看是否仍然需要。';

  @override
  String get messageStartUnsupportedTitle => '智能体无法远程启动会话。';

  @override
  String get messageActionUnsupportedTitle => '此操作对此会话不可用。';

  @override
  String get messageStartFromComputerAction => '请在电脑上启动会话。';

  @override
  String get messageContinueFromComputerAction => '请在电脑上继续。';

  @override
  String get messageNoAgentReadyTitle => '没有可启动的智能体。';

  @override
  String get messageNoAgentReadyAction => '请稍后重试，或在电脑上检查智能体。';

  @override
  String get messageTargetUnavailableTitle => '目前无法访问会话或请求。';

  @override
  String get messageTargetUnavailableAction => '请稍后重试；如果仍未恢复，请在电脑上检查。';

  @override
  String get messageProjectNotListedTitle => '该项目已不在电脑的列表中。';

  @override
  String get messageProjectNotListedAction => '请重新打开“新任务”以刷新列表，或在电脑上检查。';

  @override
  String get messageProductAmbiguousTitle => '无法在此处选择要启动的智能体。';

  @override
  String get messageOperationRejectedTitle => '智能体未接受文件夹或指令。';

  @override
  String get messageCheckProjectAction => '请在电脑上检查项目后重试。';

  @override
  String get messageStartRejectedTitle => '启动未被接受。';

  @override
  String get messageStartRejectedAction => '请在电脑上检查智能体和项目后重试。';

  @override
  String get messageCommandInvalidTitle => '命令对此请求无效。';

  @override
  String get messageCommandInvalidAction => '请重新阅读请求后重试。';

  @override
  String get messageAnotherStartTitle => '另一个启动仍在进行中。';

  @override
  String get messageAnotherStartAction => '请等待其结果后重试。';

  @override
  String get messageTooManyCommandsTitle => '短时间内命令过多。';

  @override
  String get messageWaitAndRetryAction => '请稍等片刻后重试。';

  @override
  String get messageAgentStartFailedTitle => '智能体未能启动会话。';

  @override
  String get messageAgentRejectedTitle => '智能体未接受命令。';

  @override
  String get messageCheckAgentAction => '请在电脑上检查智能体后重试。';

  @override
  String get messageProtocolTitle => '协议版本不兼容。';

  @override
  String get messageUpdateAction => '请更新应用或电脑上的 Totum。';

  @override
  String get messageCannotStartTitle => '此手机无法启动会话。';

  @override
  String get messageCannotDecideHighRiskTitle => '此手机无法决定风险如此高的操作。';

  @override
  String get messageAllowStartAction => '请在电脑上打开 Totum → 连接 → 修改权限，或者直接在电脑上启动。';

  @override
  String get messageRaiseClassAction => '请在电脑上打开 Totum → 连接 → 修改权限，或者直接在电脑上决定。';

  @override
  String get messageNoSessionPermissionTitle => '此手机没有该会话的权限。';

  @override
  String get messageNoProjectPermissionTitle => '此手机没有该项目的权限。';

  @override
  String get messageNoKindPermissionTitle => '此手机无法处理此类请求。';

  @override
  String get messageDecisionsSuspendedTitle => '此智能体的远程决定已被暂停。';

  @override
  String get messageDecideFromComputerAction => '请在电脑上做决定。';

  @override
  String get messageNoPermissionTitle => '此手机没有执行此操作的权限。';

  @override
  String get messageDecisionAppliedTitle => '决定已应用。';

  @override
  String get messageCommandCancelledTitle => '命令已取消。';

  @override
  String get messageNoEffectDecideAgainAction => '它未生效：如有需要，请重新决定。';

  @override
  String get messageOutcomeUnknownTitle => '结果未确认。';

  @override
  String get messageCommandExpiredTitle => '命令已过期。';

  @override
  String get messageAgentCouldNotApplyTitle => '智能体未能应用该决定。';

  @override
  String get messageComputerRejectedTitle => '电脑拒绝了命令。';

  @override
  String get messageRetryOrCheckPermissionsAction => '请重试；如果仍被拒绝，请在电脑上检查权限。';

  @override
  String get messageStartSentTitle => '启动已发送…';

  @override
  String get messageCommandSentTitle => '命令已发送…';

  @override
  String get messageStartRegisteredTitle => '电脑已记录启动…';

  @override
  String get messageCommandRegisteredTitle => '电脑已记录命令…';

  @override
  String get messageAgentCreatingSessionTitle => '智能体正在创建会话…';

  @override
  String get messageDecisionDeliveredTitle => '已送达智能体。';

  @override
  String get messageCommandDeliveredTitle => '命令已送达智能体…';

  @override
  String get messageSessionStartedTitle => '会话已启动。';

  @override
  String get messageStartCancelledTitle => '启动已取消。';

  @override
  String get messageStartExpiredTitle => '启动已过期。';

  @override
  String get messageAgentFailedTitle => '智能体操作失败。';

  @override
  String get messageStartRejectedByComputerTitle => '电脑拒绝了启动。';

  @override
  String get messageCommandRejectedByComputerTitle => '电脑拒绝了命令。';

  @override
  String get outcomeAgentNoAckCap => '智能体未确认结果';

  @override
  String get outcomeConnectionLostCap => '与智能体的连接已断开';

  @override
  String get outcomeNoSignCap => '智能体在截止时间前没有响应';

  @override
  String get outcomeUnverifiableCap => '无法验证结果';

  @override
  String get outcomeAgentNoAck => '智能体未确认结果';

  @override
  String get outcomeConnectionLost => '与智能体的连接已断开';

  @override
  String get outcomeNoSign => '智能体在截止时间前没有响应';

  @override
  String get outcomeUnverifiable => '无法验证结果';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause，但有一个会话显示为已创建：重试前请在电脑上检查，它可能已经在工作。';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return '既不要假定成功，也不要假定失败：$reason，重试前请在电脑上检查。';
  }

  @override
  String get messageSessionWillAppearAction => '它会很快出现在列表中：如果没看到，请重新打开应用。';

  @override
  String get messageStartFailedWithSessionTitle => '启动失败：会话已存在，但没有开始运行。';

  @override
  String get messageCheckSessionAction => '重试前请在电脑上检查。';

  @override
  String get messageStartFailedNoSessionTitle => '启动失败：没有创建任何会话。';

  @override
  String get messageStartOutcomeUnknownTitle => '启动结果未确认。';

  @override
  String get messageComputerRestartedAction =>
      '电脑上的 Totum 在送达前重启了。没有创建任何会话：请重试。';

  @override
  String get messageNotTakenInChargeAction => '电脑未及时接手。没有创建任何会话：请重试。';

  @override
  String get messageComputerRejectedStartTitle => '电脑拒绝了启动。';

  @override
  String get messageNoConnectionTitle => '未连接到电脑。';

  @override
  String get messageCommandNotSentAction => '命令未发出：连接恢复后请重试。';

  @override
  String get messageSendFailedTitle => '发送失败。';

  @override
  String get messageSendFailedAction => '结果未知：重新连接时，应用会先询问电脑再重新发送。';

  @override
  String get messageStartNotSentAction => '启动未发出：连接恢复后请重试。';

  @override
  String get messageExpiredInQueueTitle => '命令在发出前已过期。';

  @override
  String get messageNeverSentAction => '它从未发出：如有需要，请重新决定。';

  @override
  String get messageDiscardedTitle => '应用已丢弃该命令。';

  @override
  String get messageDiscardedAction => '命令中的某些内容无效。请重试；如果再次发生，请更新应用。';

  @override
  String get messageUnlockUnavailableTitle => '生物识别解锁不可用。';

  @override
  String get messageUnlockDecideAction => '请在手机上设置指纹或面容识别，或在电脑上做决定。决定未发出。';

  @override
  String get messageUnlockStartAction => '请在手机上设置指纹或面容识别，或在电脑上启动会话。启动未发出。';

  @override
  String get messageRequestClosedTitle => '此请求已不再处于打开状态。';

  @override
  String get messageNothingToDecideAction => '没有需要决定的内容：请在电脑上查看是否仍然需要。';

  @override
  String get messageAgentNotWaitingTitle => '智能体不再等待回复。';

  @override
  String get messageNothingToSendAction => '没有可发送的内容。';

  @override
  String get messageReplyFromComputerAction => '请在电脑上回复。';

  @override
  String get messageStartInProgressTitle => '已有一个启动正在进行中。';

  @override
  String get messageWaitOutcomeAction => '请等待其结果后再启动另一个。';

  @override
  String get messageStartExpiredNoReceiptTitle => '启动已过期，且没有回执。';

  @override
  String get messageStoppedFollowingAction =>
      '客户端已停止跟踪它。没有重新发送，也没有确认的会话：请在电脑上检查。';

  @override
  String get messageStartNotRegisteredTitle => '启动已过期，且电脑未记录。';

  @override
  String get messageNoSessionRetryAction => '没有创建任何会话：请重试。';

  @override
  String get messageStartLateTitle => '启动未确认。';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds 秒',
    );
    return '$_temp0内没有结果：启动未确认。请重新查询，或在电脑上检查。';
  }

  @override
  String get sessionStartedToast => '会话已启动：点按此处打开。';

  @override
  String get biometricConfirmReason => '请确认是你本人';

  @override
  String get dictationOnDeviceNotice => '语音输入在本机上进行：音频不会离开设备。';

  @override
  String get dictationServiceNotice => '语音输入使用手机的语音服务，音频可能会发送给 Apple 或 Google。';

  @override
  String get dictationAskServiceTitle => '这部手机无法自行听写';

  @override
  String get dictationAskServiceAction =>
      '你可以使用手机的语音服务：音频可能会发送给 Apple 或 Google。';

  @override
  String get dictationUseService => '使用语音服务';

  @override
  String get dictationServiceSettingNote =>
      '仅在手机无法自行听写时需要。音频可能会发送给 Apple 或 Google。';

  @override
  String get dictationNoMicrophoneTitle => 'Totum 无法使用麦克风。';

  @override
  String get dictationNoMicrophoneAction =>
      '要使用语音输入，请在手机设置中允许 Totum 使用麦克风（iPhone 上还需允许语音识别），然后重试。';

  @override
  String get dictationNoServiceTitle => '手机的语音识别不可用。';

  @override
  String get dictationNoServiceAction => '目前无法在这台手机上语音输入：请用键盘输入你想说的话。';

  @override
  String get dictationNoSpeechTitle => '没有听到你说话。';

  @override
  String get dictationNoSpeechAction => '请靠近麦克风后重新口述。';

  @override
  String get dictationNetworkTitle => '语音服务没有响应。';

  @override
  String get dictationNetworkAction => '请检查网络连接后重新口述。';

  @override
  String get dictationAudioTitle => '麦克风不可用。';

  @override
  String get dictationAudioAction => '可能是其他应用正在使用：请关闭该应用后重新口述。';

  @override
  String get dictationBusyTitle => '语音服务正忙。';

  @override
  String get dictationBusyAction => '请稍等片刻后重新口述。';

  @override
  String get dictationLanguageTitle => '该语言不支持语音输入。';

  @override
  String get dictationLanguageAction => '请在手机设置中添加该语言，或用键盘输入。';

  @override
  String get dictationDisabledTitle => '语音识别已关闭。';

  @override
  String get dictationDisabledAction => '请在手机设置中开启，或用键盘输入。';

  @override
  String get dictationListenFailedTitle => '未能开始收听。';

  @override
  String get dictationListenFailedAction => '请重新口述；如果仍未开始，请关闭并重新打开应用。';

  @override
  String get dictationInterruptedTitle => '语音输入已中断。';

  @override
  String get dictationInterruptedAction => '请重新口述；如果再次发生，请用键盘输入。';

  @override
  String get voicePreparingMicrophone => '正在准备麦克风…';

  @override
  String get voiceListeningPrompt => '正在聆听：请说话。';

  @override
  String get voiceListeningOrAsk => '正在聆听：说出你的需要，或问“Codex 在做什么？”';

  @override
  String get voiceSettingsFailed => '无法打开设置：请在手机上打开。';

  @override
  String get permissionCamera => '相机用于扫描配对二维码。';

  @override
  String get permissionFaceId => '面容 ID 用于在此设备上解锁 Totum。';

  @override
  String get permissionLocalNetwork => 'Totum 使用本地网络连接到运行守护进程的电脑。';

  @override
  String get permissionMicrophone => '麦克风用于向 Totum 口述给智能体的回复和新任务的指令。';

  @override
  String get permissionSpeechRecognition =>
      '手机的语音识别会把你说给智能体的内容转成文字。在手机支持的情况下，语音不会离开设备。';

  @override
  String get requestChanged => '请求已更改：决定前请重新阅读。';

  @override
  String get actionCopy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get timelineTitle => '历史记录';

  @override
  String failureUnknown(String agent) {
    return '$agent 没有说明原因：请在电脑上查看。';
  }

  @override
  String get fullMessageLoading => '正在加载完整回答…';

  @override
  String get fullMessageMissing => '此处缺少中间部分：完整回答在电脑上。';

  @override
  String get conversationLoading => '正在加载之前的消息…';

  @override
  String get conversationMissing => '现在无法读取之前的消息。';

  @override
  String get conversationPartial => '智能体已总结了之前的内容，这些消息无法再从这里查看。';

  @override
  String noticeAuthorization(String agent) {
    return '$agent 请求授权';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent 正在等待回答';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent 已完成';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent 因错误而停止';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个会话有新动态',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return '已选择。$row';
  }

  @override
  String get actionInterrupt => '停止';

  @override
  String get verbInterrupt => '中断';

  @override
  String get verbSendInstruction => '发送指令';

  @override
  String interruptTitle(String agent) {
    return '中断 $agent？';
  }

  @override
  String get interruptDetail => '正在进行的工作会就此停止，已完成的部分会保留。';

  @override
  String get answerAllFirst => '请先回答所有问题。';

  @override
  String get answerOther => '输入其他回答…';

  @override
  String get decideFirst => '请先批准或拒绝待处理的请求。';

  @override
  String get abilityInstruct => '可以向它发送指令。';

  @override
  String get abilityInterrupt => '可以中断它。';

  @override
  String suggestToAgent(String agent) {
    return '向 $agent 提建议';
  }

  @override
  String suggestWhenFinished(String agent) {
    return '$agent 完成下一次回复后可用。';
  }

  @override
  String suggestOnItsWay(String agent) {
    return '建议已发出，正在等待 $agent 接收。';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent 会把它当作你的建议，而不是授权。电脑上已允许的操作可以立即执行。';
  }

  @override
  String autonomyEdits(String agent) {
    return '上次收到信号时，$agent 会直接修改文件而不询问你。';
  }

  @override
  String autonomyAutomatic(String agent) {
    return '上次收到信号时，$agent 处于自动模式：可能不经询问就执行操作。';
  }

  @override
  String autonomyEverything(String agent) {
    return '上次收到信号时，$agent 不请求任何权限：可以不经询问执行任何操作。';
  }

  @override
  String get suggestionSentTitle => '建议已发送';

  @override
  String suggestionResumedTitle(String agent) {
    return '$agent 已接收';
  }

  @override
  String get suggestionNotDeliveredTitle => '建议未送达';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent 没有收到，也没有任何内容在排队。你可以重新输入。';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return '已发送，但不确定 $agent 是否已接收';
  }

  @override
  String get suggestionUnsureAction => '再次发送前，请先查看该会话。';

  @override
  String get verbSendSuggestion => '发送建议';

  @override
  String get abilitySuggest => '它回复完后，你可以向它发送建议。';

  @override
  String get reasonSessionGone => 'Totum 已看不到此会话。请在电脑上重新打开以继续。';

  @override
  String get nothingToInterrupt => '已经完成，没有可中断的内容。';

  @override
  String get sessionMissing => 'Totum 已看不到此会话。如果它在电脑上仍然打开，你可以在列表中找到它。';

  @override
  String get backToList => '返回列表';

  @override
  String get pairingWrongCode => '代码不匹配。请在电脑上显示新的代码并输入。';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent 仍在工作，消息未发送。';
  }

  @override
  String get messageAgentBusyAction => '等它完成后再发送，或将其中断。';

  @override
  String agentWaits(String agent) {
    return '$agent 在等你';
  }

  @override
  String get actionHandOff => '交办';

  @override
  String get readWhole => '阅读全文';

  @override
  String get onlyRefuse => '无法确保完整显示此命令：它太长，或包含看不见的字符。在这里只能拒绝；如需批准，请使用电脑。';

  @override
  String get secretsCovered => '机密内容显示为 •••。';

  @override
  String get wantsPermission => '请求执行此操作的许可';

  @override
  String get actionShowAll => '显示全部';

  @override
  String writeWhenFinished(String agent) {
    return '$agent 正在工作，完成后即可发送消息。';
  }

  @override
  String get handOffTitle => '你需要什么？';

  @override
  String get handOffHint => '用自己的话说就好。例如：一个能预订我餐厅餐桌的应用';

  @override
  String get handOffWho => '交给谁？';

  @override
  String get handOffWhere => '在哪里工作？';

  @override
  String handOffTo(String agent) {
    return '交给 $agent';
  }

  @override
  String othersCount(int count) {
    return '其他 $count 个';
  }

  @override
  String allCount(int count) {
    return '全部（$count）';
  }

  @override
  String get searchHint => '搜索';

  @override
  String get searchNothing => '没有结果。';

  @override
  String get searchWorks => '搜索工作';

  @override
  String get searchRecent => '最近';

  @override
  String searchNoWorks(String words) {
    return '没有包含“$words”的工作';
  }

  @override
  String get passOn => '转给另一个代理';

  @override
  String passOnIntro(String agent) {
    return '请从 $agent 的这条回复开始：';
  }

  @override
  String get interruptedWork => '中途停止：工作时程序被关闭了。';

  @override
  String get interruptedResume => '中途停止：工作时程序被关闭了。发送消息即可从这里继续。';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent 现在无法接收消息，消息未发送。';
  }

  @override
  String get messageNotTakenAction => '如果电脑上打开着该对话，请先在电脑上关闭再重试。';

  @override
  String queuedWaiting(String agent) {
    return '等待中：$agent 完成后会自动发出。';
  }

  @override
  String get mayNeedYou => '可能正在电脑上等待你的回复';

  @override
  String get queuedWithdraw => '取消消息';

  @override
  String get queuedLost => '你的消息没有发出：工作先停止了。';

  @override
  String queuedTooLate(String agent) {
    return '太晚了：$agent 已经收到。';
  }

  @override
  String get queuedWithdrawn => '消息已取消。';

  @override
  String get filterAgent => '智能体';

  @override
  String get filterStage => '进展';

  @override
  String get filterProject => '项目';

  @override
  String get filterOrder => '排序';

  @override
  String get orderRecent => '最近优先';

  @override
  String get orderWaiting => '等你的优先';

  @override
  String get phaseWaiting => '等你处理';

  @override
  String get phaseWorking => '工作中';

  @override
  String get phaseDone => '已完成';

  @override
  String get phaseStopped => '已停止';

  @override
  String get filterClear => '清除';

  @override
  String get filterNothing => '没有符合这些筛选条件的任务。';

  @override
  String get filterApprovals => '待批准';

  @override
  String get filterQuestions => '提问';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '显示 $count 个任务',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另有 $count 个任务在等你',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => '智能体';

  @override
  String get sectionSecurity => '安全';

  @override
  String get sectionVoice => '语音';

  @override
  String get sectionLook => '外观';

  @override
  String get sectionInfo => '关于';

  @override
  String get forgetComputerHint => '删除连接和密钥';

  @override
  String get tellAuthorization => '请求许可时';

  @override
  String get tellAnswer => '向你提问时';

  @override
  String get tellFinished => '完成时';

  @override
  String get tellFailed => '因错误停止时';

  @override
  String get quietNights => '22 点到 8 点静音';

  @override
  String get quietNightsHint => '只接收许可请求';

  @override
  String get confirmPermissions => '批准许可';

  @override
  String get confirmIfRisky => '有风险时用指纹';

  @override
  String get confirmAlways => '始终用指纹';

  @override
  String get confirmSends => '回复和交办';

  @override
  String get sendsStart => '点一下，交办用指纹';

  @override
  String get sendsNone => '全部点一下';

  @override
  String get sendsAll => '全部用指纹';

  @override
  String get lockApp => '锁定应用';

  @override
  String get lockAppHint => '每次打开都用指纹或面容';

  @override
  String get proofUnavailable => '要选择此项，请先在手机上设置指纹或面容。';

  @override
  String get dictationLanguage => '听写语言';

  @override
  String get likeTheApp => '与应用相同';

  @override
  String get appLanguageLabel => '应用语言';

  @override
  String get accentLabel => '按钮颜色';

  @override
  String get accentLime => 'Totum 绿';

  @override
  String get accentBlue => '蓝色';

  @override
  String get accentViolet => '紫色';

  @override
  String get accentMint => '薄荷';

  @override
  String get accentCoral => '珊瑚';

  @override
  String get accentPink => '粉色';

  @override
  String get accentNeutral => '中性';

  @override
  String get agentShowWorks => '查看它的任务';

  @override
  String get agentSymbol => '符号';

  @override
  String get agentColor => '颜色';

  @override
  String get agentOwnLogo => '自带标志';

  @override
  String get agentLookNote => '在智能体出现的所有位置生效，包括外屏。';

  @override
  String get signTerminal => '终端';

  @override
  String get signCode => '代码';

  @override
  String get signBinary => '零和一';

  @override
  String get signCursor => '文本光标';

  @override
  String get signBranch => '分支';

  @override
  String get signCircuits => '电路';

  @override
  String get signBraces => '花括号';

  @override
  String get signLaptop => '笔记本电脑';

  @override
  String get signRobot => '机器人';

  @override
  String get signChip => '芯片';

  @override
  String get signAt => '艾特符号';

  @override
  String get signNetwork => '网络';

  @override
  String get signDialog => '对话';

  @override
  String get signFile => '文件';

  @override
  String get signFolder => '文件夹';

  @override
  String get signWindow => '窗口';

  @override
  String get signColumns => '两栏';

  @override
  String get signPullRequest => '拉取请求';

  @override
  String get signMerge => '合并';

  @override
  String get signSearch => '搜索';

  @override
  String get signBrackets => '方括号';

  @override
  String get signRegex => '点和星号';

  @override
  String get signHash => '井号';

  @override
  String get signBug => '虫子';

  @override
  String get signPackage => '软件包';

  @override
  String get signWorkflow => '流程';

  @override
  String get signBlocks => '模块';

  @override
  String get signKeyboard => '键盘';

  @override
  String get signMouse => '鼠标';

  @override
  String get signDatabase => '数据库';

  @override
  String get signServer => '服务器';

  @override
  String get signCloud => '云';

  @override
  String get signWifi => '无线网络';

  @override
  String get signPlug => '插头';

  @override
  String get signKey => '钥匙';

  @override
  String get signMonitor => '显示器';

  @override
  String get signPhone => '手机';

  @override
  String get signDisk => '硬盘';

  @override
  String get signRouter => '路由器';

  @override
  String get signGamepad => '游戏手柄';

  @override
  String get signBolt => '闪电';

  @override
  String get signCompare => '配对';

  @override
  String get agentLookReset => '恢复初始设置';

  @override
  String get tintOrange => '橙色';

  @override
  String get tintBrown => '棕色';

  @override
  String get tintOlive => '橄榄绿';

  @override
  String get tintGreen => '绿色';

  @override
  String get tintTeal => '青绿色';

  @override
  String get tintSky => '天蓝色';

  @override
  String get tintIndigo => '靛蓝色';

  @override
  String get agentPicture => '你的图片';

  @override
  String get agentPictureNote => '可代替符号使用，只保存在这部手机上。';

  @override
  String get agentPicturePick => '选择';

  @override
  String get agentPictureChange => '更换';

  @override
  String get agentPictureFailed => '无法使用这张图片，请换一张。';

  @override
  String get textSizeLabel => '文字大小';

  @override
  String get textSizeNormal => '标准';

  @override
  String get textSizeLarge => '大';

  @override
  String get textSizeLargest => '最大';

  @override
  String get privacyTitle => '隐私';

  @override
  String get privacyNote => '对话保留在电脑上。这里只保留等待发送的消息，已加密，最多 12 小时。通知只显示是哪个智能体。';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyRead => '阅读';

  @override
  String get licenseTitle => '许可证';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone。本应用是自由软件，采用 GNU Affero General Public License 第 3 版，不提供任何担保。源代码：$source';
  }

  @override
  String get lockedTitle => 'Totum 已锁定';

  @override
  String get actionUnlock => '解锁';

  @override
  String get lockedHelp => '请使用手机上设置的指纹或面容。';

  @override
  String get actionLater => '稍后';

  @override
  String get laterHint => '长按设置提醒';

  @override
  String get actionLeave => '不回复';

  @override
  String get actionAwait => '放回等待列表';

  @override
  String get statusUnanswered => '未回复';

  @override
  String get leftUnanswered => '不再等你处理';

  @override
  String get leaveHint => '不会向智能体发送任何内容。只有它写了新内容才会再次出现。';

  @override
  String get leftHint => '只有它写了新内容才会再次出现。你仍然可以回复。';

  @override
  String get actionUndo => '撤销';

  @override
  String get actionBackToList => '放回列表';

  @override
  String get statusSetAside => '已搁置';

  @override
  String statusReminder(String time) {
    return '$time 提醒';
  }

  @override
  String statusReminderTomorrow(String time) {
    return '明天 $time 提醒';
  }

  @override
  String get backWaiting => '已放回等你处理的列表';

  @override
  String get actionRemindMe => '提醒我';

  @override
  String reminderSet(String time) {
    return '将在 $time 提醒你';
  }

  @override
  String reminderSetTomorrow(String time) {
    return '将在明天 $time 提醒你';
  }

  @override
  String get remindTitle => '什么时候提醒你？';

  @override
  String get remindQuarter => '15 分钟后';

  @override
  String get remindHour => '1 小时后';

  @override
  String get remindTonight => '今晚';

  @override
  String get remindThreeHours => '3 小时后';

  @override
  String get remindMorning => '今天早上';

  @override
  String get remindTomorrow => '明天早上';

  @override
  String remindAt(String time) {
    return '$time';
  }

  @override
  String get remindNoNotices => '手机通知已关闭：提醒只会显示在 Totum 里。';

  @override
  String reminderBody(String agent) {
    return '提醒：继续与 $agent 的工作';
  }

  @override
  String get newProject => '新项目';

  @override
  String get newProjectName => '项目名称';

  @override
  String get newProjectHint => '例如：购物清单';

  @override
  String get newProjectNotApproved => '还没有存放新项目的文件夹。';

  @override
  String get newProjectCreating => '正在电脑上创建项目…';

  @override
  String get newProjectOnComputerAction => '在电脑上选择一次即可：Totum → Projects。';

  @override
  String get newProjectDenied => '这部手机不能创建项目。';

  @override
  String get newProjectFolderMissing => '存放新项目的文件夹不见了。';

  @override
  String get newProjectInvalidName => '这个名称不能用作文件夹名。';

  @override
  String get newProjectInvalidNameAction => '请用文字、数字和空格试试。';

  @override
  String get newProjectNameTaken => '已有同名文件夹。';

  @override
  String get newProjectNameTakenAction => '换个名称，或从列表中选择那个项目。';

  @override
  String get newProjectTooMany => '项目列表已满。';

  @override
  String get newProjectTooManyAction => '请在电脑上移除一些：Totum → Projects。';

  @override
  String get newProjectFailed => '电脑未能创建文件夹。';

  @override
  String get newProjectFailedAction => '请重试，或换个名称。';

  @override
  String get newProjectUnknown => '电脑没有回应：不确定项目是否已创建。';

  @override
  String get newProjectUnknownAction => '没有开始任何工作。重试前请先查看列表。';

  @override
  String get messageFolderNotSeenTitle => '这个智能体不能在该文件夹中工作。';

  @override
  String get messageFolderNotSeenAction => '请选择其他智能体或其他项目。';

  @override
  String get reopenToSee => '如果这个对话已在电脑上打开，请在电脑上重新打开它，才能看到你在这里写的内容。';

  @override
  String get statusBackground => '正在后台工作';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 项任务在进行：结束后会自动继续。期间你可以写消息。',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay => '如果是特意保持运行的程序，例如服务器，那么工作其实已经完成。';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 个程序（例如服务器）仍在运行。',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent 会在设定的时间自动继续。';
  }

  @override
  String passageStays(String agent) {
    return '它也会留在 $agent 应用中。在电脑上，请等它完成后再写。';
  }

  @override
  String linkRefused(String agent) {
    return '$agent 没有在自己的应用中显示它：它只在 Totum 中继续。';
  }

  @override
  String modeFullAccess(String agent) {
    return '在电脑上 $agent 拥有完全访问权限：这个模式不会带到 Totum。';
  }

  @override
  String get interruptThereDetail => '正在进行的工作会就此停止，电脑窗口中的也一样，已完成的部分会保留。';

  @override
  String passageLeaves(String agent) {
    return '之后将无法再从手机上的 $agent 应用使用它：要在那里恢复，请在电脑的应用中重新打开，并再次开启远程控制。';
  }

  @override
  String get modeOnComputer => '模式：电脑上的模式';

  @override
  String modeTitle(String agent) {
    return '$agent 可以在不询问你的情况下做多少？';
  }

  @override
  String get queuedHeld => '已有一条消息在等待';

  @override
  String modeNow(String mode) {
    return '模式：$mode';
  }

  @override
  String get modePlans => '仅计划';

  @override
  String get modePlansDetail => '只准备计划，不做任何更改。';

  @override
  String get modeAsks => '先询问';

  @override
  String get modeAsksDetail => '像往常一样请求权限。';

  @override
  String get modeEdits => '编辑文件';

  @override
  String get modeEditsDetail => '编辑文件时不询问，其他操作会询问。';

  @override
  String get modeAutomatic => '自动';

  @override
  String get modeAutomaticDetail => '自行继续，遇到看起来有风险的操作会询问。';

  @override
  String get modeOther => '其他模式';

  @override
  String get modeCodexEdits => '请求批准';

  @override
  String get modeCodexEditsDetail => '在工作文件夹中直接写入，其他操作会先询问你。';

  @override
  String get modeCodexAsks => '每次修改前询问';

  @override
  String get modeCodexAsksDetail => '自行读取；修改文件前会询问你。';

  @override
  String get modeUnknown => '模式：无法识别';

  @override
  String get queuedTakeBack => '取回文字';

  @override
  String get modeFull => '完全访问';

  @override
  String get modeUncertain => '无法确定它在电脑上的模式，为谨慎起见，使用最严格的模式。';

  @override
  String get modeUnreadable => '无法识别在电脑上选择的模式。';

  @override
  String get modeUnreadableChoose => '请在这里选择一个，或在电脑上写。';

  @override
  String get modeUnreadableElsewhere => '请在电脑上写。';

  @override
  String modeLowered(String agent) {
    return '在电脑上，$agent 不请求任何权限。该模式不会带入 Totum：现在会询问。';
  }

  @override
  String get modeWider => '要允许它做更多，需要指纹或面容验证。';

  @override
  String get passageGo => '在 Totum 中继续';

  @override
  String get passageWait => '先等待';

  @override
  String get passageReady => '正在电脑上打开。如果你写消息，那边会关闭，并在这里继续：还是同一个对话。';

  @override
  String get passageFirstTime => '在这里使用期间，请不要同时在那边写。在电脑上重新打开后，Totum 会放开此对话。';

  @override
  String passageBusy(String agent) {
    return '$agent 在电脑上完成后就会发出。';
  }

  @override
  String get passageOpen => '正在电脑上打开：消息会在可以时自动发出。在那边打开期间，授权和停止可能需要在电脑上操作。';

  @override
  String get passageWaiting => '等待中：你在电脑上关闭此对话后会自动发出。';

  @override
  String passageFollowed(String agent) {
    return '已在 $agent 应用中打开：请在那里输入。在这里可以查看进展并回应权限请求。';
  }

  @override
  String openOtherApp(String agent) {
    return '打开 $agent';
  }

  @override
  String get passageLost => '你的消息没有发出。如果仍然需要，请重新发送。';

  @override
  String get passageFailedTitle => '没有转到 Totum';

  @override
  String get passageFailedAction => '对话仍像之前一样在电脑上打开。消息已回到输入框：请重试，或在那边关闭对话。';

  @override
  String suggestNotConsent(String agent) {
    return '$agent 会把它当作建议：不算你的同意。';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent 建议如何继续';
  }

  @override
  String get nextStepPick => '点按其中一项即可放入消息：发送前可以再看一遍。';

  @override
  String get nextStepElsewhere => '目前只能在电脑上选择。';

  @override
  String get messageProgramMissingTitle => '此智能体的程序已不在电脑上。';

  @override
  String get messageProgramMissingAction => '请在电脑上重新安装，或选择其他智能体。';

  @override
  String signInNeededTitle(String agent) {
    return '电脑上的 $agent 未登录你的账户。';
  }

  @override
  String signInWithCommand(String command) {
    return '请在电脑上打开终端，输入 $command 并按步骤操作，然后重试。在它的应用中登录在这里不算。';
  }

  @override
  String get someAgent => '智能体';

  @override
  String signInAgain(String agent) {
    return '看起来是登录问题：请在电脑上重新登录 $agent，然后重试。';
  }

  @override
  String handOffStartsAlone(String agent) {
    return '如果 $agent 在电脑上已关闭，它会自动启动。';
  }

  @override
  String get hintComputerAsleep => '如果电脑处于睡眠或关机状态，无法从这里唤醒。你写的内容会保留。';

  @override
  String get hintUpdatesItself => '完成后，此页面会自动更新。你写的内容会保留。';

  @override
  String get newDeviceTitle => '有新设备可以控制你的代理';

  @override
  String newDeviceBody(String names) {
    return '$names 已与你的电脑配对。不是你？请在电脑上打开 Totum 并撤销它。';
  }

  @override
  String get newDeviceKnown => '是我';

  @override
  String outboxAsleep(String computer) {
    return '$computer 正在休眠或未连接：它恢复后，只要 Totum 处于打开状态，消息就会发出。';
  }

  @override
  String outboxNext(String agent) {
    return '$agent 可以阅读时就会发出。';
  }

  @override
  String outboxUnsure(String computer) {
    return '已发送，但不确定是否送达：$computer 恢复后 Totum 会向它确认。';
  }

  @override
  String outboxHint(String computer) {
    return '$computer 没有响应：你写的内容会在这里等待，它恢复后就会发出。';
  }

  @override
  String get outboxExpiredTitle => '一条消息等待过久，没有发出。';

  @override
  String get outboxExpiredAction => '文字已回到输入框：请重新阅读，如仍需要再发送。';

  @override
  String get outboxFullTitle => '等待中的消息已经太多。';

  @override
  String get outboxFullAction => '取消一条，或等待电脑恢复。';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条消息在等待 $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return '等你处理：$count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return '等你处理：$count，可能还有 $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return '可能在等你：$maybe';
  }

  @override
  String get nothingWaits => '没有任务在等你';

  @override
  String get nothingWaitsDetail => '有智能体需要你时，会显示在这里。';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已搁置 $count 个任务。',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => '进行中和已完成';

  @override
  String get actionWriteOther => '输入其他内容';

  @override
  String actionSeeAnswers(int count) {
    return '查看全部 ($count)';
  }

  @override
  String answerSent(String answer) {
    return '已发送：$answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '代码，$count 行',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => '不用电脑先试试';

  @override
  String get demoStrip => '示例数据';

  @override
  String get demoExit => '退出';

  @override
  String get demoNote => '这里的内容都是虚构的，也不会保存。要使用你自己的智能体，请退出并配对你的电脑。';

  @override
  String get demoComputer => '示例电脑';

  @override
  String get demoDeployTitle => '发布新的营业时间';

  @override
  String get demoDeployAsk => '现在周六下午1点关门。请更新网站。';

  @override
  String get demoDeploySaid => '我已修改联系页面和页脚中的营业时间，只差发布了。';

  @override
  String get demoDeployWhy => '把更新后的页面发布上线，所有人都能看到。';

  @override
  String get demoDeployDone => '完成：新的营业时间已上线。我也在手机上检查了页面。';

  @override
  String get demoDeployRefused => '好的，我不发布。修改已准备好，随时可以发布。';

  @override
  String get demoSearchTitle => '按食材搜索菜谱';

  @override
  String get demoSearchAsk => '让大家可以按冰箱里有的食材搜索菜谱。';

  @override
  String get demoSearchQuestion => '缺少一种食材的菜谱也要显示吗？';

  @override
  String get demoSearchYes => '要，放在列表末尾';

  @override
  String get demoSearchNo => '不要，只显示食材齐全的';

  @override
  String get demoSearchDone => '搜索功能已完成，并按你的选择运行。我用12个菜谱试过，都能找到正确的结果。';

  @override
  String get demoTestsTitle => '测试浇水提醒';

  @override
  String get demoTestsAsk => '为浇水提醒编写测试。';

  @override
  String get demoTestsSaid => '我先从每天要浇水的植物开始，再处理每周浇一次的。';

  @override
  String get demoPhotosTitle => '加快照片页面';

  @override
  String get demoPhotosAsk => '照片页面打开很慢。你能修好吗？';

  @override
  String get demoPhotosDone =>
      '现在页面不到一秒就能打开，以前要四秒。照片比实际需要的大得多，我把它们缩小了，看起来没有区别。';

  @override
  String get demoReply => '这是一条示例回复。连接你自己的电脑后，你会在这里看到智能体的回答。';
}
