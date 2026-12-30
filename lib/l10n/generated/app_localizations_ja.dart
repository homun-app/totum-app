// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionClose => '閉じる';

  @override
  String get actionRetry => '再試行';

  @override
  String get actionDone => '完了';

  @override
  String get actionApprove => '承認';

  @override
  String get actionReject => '拒否';

  @override
  String get actionReply => '返信';

  @override
  String get actionSend => '送信';

  @override
  String get actionDetails => '詳細';

  @override
  String get actionOpen => '開く';

  @override
  String get actionBack => '戻る';

  @override
  String get actionPairComputer => 'コンピュータをペアリング';

  @override
  String get actionPairAgain => '再度ペアリング';

  @override
  String get actionForgetComputer => 'このコンピュータを削除';

  @override
  String get actionForget => '削除';

  @override
  String get actionRemoveAndPairAgain => '削除して再度ペアリング';

  @override
  String get actionOpenSession => 'セッションを開く';

  @override
  String get actionCheckAgain => '再確認';

  @override
  String get actionOpenSettings => '設定を開く';

  @override
  String get actionTypeWithKeyboard => 'キーボードで入力';

  @override
  String get actionEnableNotifications => '通知を有効にする';

  @override
  String get actionOpenSystemSettings => 'システム設定を開く';

  @override
  String get statusWorking => '作業中';

  @override
  String get statusApproval => '許可を求めています';

  @override
  String get statusInput => '返信待ち';

  @override
  String get statusCompleted => '完了';

  @override
  String get statusAsks => '質問あり';

  @override
  String get statusFinished => '完了';

  @override
  String get statusError => '停止しました';

  @override
  String get statusPaused => '一時停止';

  @override
  String get statusOffline => '不明';

  @override
  String get stateUnknown => '状態不明';

  @override
  String get filtersTitle => 'フィルター';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '要対応 $count件',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'セッションはありません。';

  @override
  String get emptySessionsWillAppear => 'エージェントのセッションはここに表示されます。';

  @override
  String get replyToSession => 'セッションに返信';

  @override
  String updatedWithTimeState(String time, String state) {
    return '$timeに更新 · $state';
  }

  @override
  String updatedState(String state) {
    return '更新 · $state';
  }

  @override
  String get reconnectingLower => '再接続中…';

  @override
  String get connectionClosedLower => '接続終了';

  @override
  String get loadingSessions => 'セッションを読み込み中…';

  @override
  String get semanticBrandSettings => 'Totum: 設定';

  @override
  String get semanticSettings => '設定';

  @override
  String get semanticNewTask => '新しいタスク';

  @override
  String get semanticRetryConnection => '接続を再試行';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あなたへのリクエスト $count件',
    );
    return '設定。$_temp0';
  }

  @override
  String get semanticNext => '次へ';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent、$device、$project。$status。$task。$updatedに更新';
  }

  @override
  String get semanticCloseSheet => '閉じる';

  @override
  String get semanticCloseDetails => '詳細を閉じる';

  @override
  String get semanticBackToCover => 'Coverに戻る';

  @override
  String get semanticDictateReply => '返信を音声入力';

  @override
  String get semanticSendReply => '返信を送信';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time、$kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => '技術的な詳細を隠す';

  @override
  String get semanticShowTechnicalDetails => '技術的な詳細を表示';

  @override
  String get semanticCloseStartNotice => '開始の通知を閉じる';

  @override
  String semanticMode(String mode) {
    return '$modeモード';
  }

  @override
  String get semanticEndListening => '音声入力を終了';

  @override
  String get semanticCancelConfirmation => '確認をキャンセル';

  @override
  String get connectionLive => '接続済み';

  @override
  String get connectionReconnecting => '再接続中…';

  @override
  String get connectionConnecting => '接続中…';

  @override
  String get connectionUpdating => '更新中…';

  @override
  String get connectionSyncing => '同期中…';

  @override
  String get connectionClosedLabel => '接続終了';

  @override
  String get accessRevokedLabel => 'アクセス取り消し済み';

  @override
  String get computerChangedLabel => 'コンピュータ変更';

  @override
  String get outdatedLabel => '要更新';

  @override
  String get phoneKeysLostLabel => '端末の鍵を紛失';

  @override
  String get noComputerPaired => 'ペアリング済みのコンピュータなし';

  @override
  String get computerGeneric => 'コンピュータ';

  @override
  String get computerFallbackName => 'コンピュータ';

  @override
  String get computerShortGeneric => 'コンピュータ';

  @override
  String unreachableTitle(String computer) {
    return '$computerに接続できません。';
  }

  @override
  String get unreachableDetail =>
      'コンピュータの電源が入っていること、Totumが実行中であること、スマートフォンとコンピュータが同じネットワーク上にあることを確認してください。';

  @override
  String get unreachableCompactDetail =>
      '電源が入っていて、Totumが実行中で、同じネットワークにつながっているか確認してください。';

  @override
  String get unreachableTipOn => 'コンピュータの電源が入っている';

  @override
  String get unreachableTipRunning => 'Totumが実行中である';

  @override
  String get unreachableTipNetwork => 'スマートフォンとコンピュータが同じネットワーク上にある';

  @override
  String get unreachableAwayDetail => '外出中ですか？VPNをオンにしてください。';

  @override
  String get unreachableTipVpn => 'スマートフォンが同じネットワーク上にある、またはVPNがオン';

  @override
  String get connectionLiveAway => '接続済み・ブリッジ経由';

  @override
  String get connectionSearchingAway => '外出先からコンピュータを探しています…';

  @override
  String get awayUnreachableDetail =>
      'ブリッジが応答しません。インターネット接続、またはサーバーが動いているか確認してください。';

  @override
  String get awayRefusedDetail =>
      'ブリッジがこの電話を認識しなくなりました。自宅で一度 Totum を開くと自動で更新されます。';

  @override
  String get awayMissingDetail =>
      '外出先から応答がありません。コンピュータの電源が切れているか、スリープ中か、オフラインです。';

  @override
  String get unreachableTipAwake => 'コンピュータがスリープしておらず、オンラインである';

  @override
  String get unreachableTipAway => '外出先：パソコンの Totum で方法を選び、自宅でアプリを開いてください';

  @override
  String get awayTitle => '外出先';

  @override
  String awayDetail(String bridge) {
    return 'スマートフォンがパソコンと同じネットワークにないときは、パソコンで選んだ $bridge を経由します。同じネットワークでは直接つながります。';
  }

  @override
  String get awayNeedsComputer =>
      '外出先で使うには、パソコンの Totum の設定「外出先」で方法を選び、自宅でこのアプリを開いてください。';

  @override
  String get awayTest => '外出先からの接続をテスト';

  @override
  String get awayTry => 'テスト';

  @override
  String get awayTestHint => '自宅のネットワークを使わずにコンピュータを探します。';

  @override
  String get awayTesting => 'コンピュータを探しています… 1分ほどかかることがあります。';

  @override
  String awayTestWorks(int seconds) {
    return '成功：$seconds秒で接続しました。';
  }

  @override
  String get awayTestMissing =>
      'コンピュータが応答しません。スリープしていないこと、オンラインであること、「外出先」がオンであることを確認してください。';

  @override
  String connectionClosedWithComputer(String computer) {
    return '$computerとの接続が終了しました。';
  }

  @override
  String get connectionClosedGeneric => 'コンピュータとの接続が終了しました。';

  @override
  String get connectionClosedDetail =>
      'コンピュータが、このバージョンのアプリで読み取れないデータを送信しました。アプリかコンピュータのTotumを更新してから、もう一度お試しください。';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computerはこの端末を許可しなくなりました。';
  }

  @override
  String get noLongerAuthorizesGeneric => 'コンピュータはこの端末を許可しなくなりました。';

  @override
  String get pairAgainToContinue => '使い続けるには、端末を再度ペアリングしてください。';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computerの識別情報が変わりました。';
  }

  @override
  String get computerChangedIdentityGeneric => 'ペアリング済みのコンピュータの識別情報が変わりました。';

  @override
  String get computerChangedDetail =>
      'Totumを再インストールすると起こることがあります。端末を再度ペアリングしてください。';

  @override
  String get versionIncompatibleTitle => 'バージョン非対応です。';

  @override
  String get updateAndRetryDetail =>
      'スマートフォンのアプリ、またはコンピュータのTotumを更新してから、もう一度お試しください。';

  @override
  String get outdatedTipApp => 'スマートフォンのアプリを更新する';

  @override
  String get outdatedTipTotum => 'コンピュータのTotumを更新する';

  @override
  String get identityLostTitle => 'この端末の鍵が失われました。';

  @override
  String get identityLostDetail =>
      '復元やデータの消去後に起こることがあります。コンピュータを再度ペアリングしてください。以前のペアリングは削除されます。';

  @override
  String get resyncComputerRestarted => 'コンピュータが再起動しました: 一覧を再読み込みしました。';

  @override
  String get resyncPermissionsUpdated => 'この端末の権限が更新されました。';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computerは$timeにスリープしました';
  }

  @override
  String get computerAsleepDetail => 'スリープが解除されるまでエージェントは止まります。ここからは解除できません。';

  @override
  String get computerDataNotSavedNoSpace =>
      'コンピュータのTotumは更新され、動作していますが、ディスクの空きが足りずデータをコピーできませんでした。空きを増やしてください。次の起動時にもう一度試します。';

  @override
  String get computerDataNotSaved =>
      'コンピュータのTotumは更新され、動作していますが、データをコピーできませんでした。次の起動時にもう一度試します。';

  @override
  String get computerLowBattery =>
      'コンピュータのバッテリー残量が少なくなっています。スリープしてエージェントが止まることがあります。電源につないでください。';

  @override
  String get computerAsleepWhileWorking =>
      'エージェントの作業中にコンピュータがスリープしました。スリープを解除すると再開します。';

  @override
  String get accessNotGranted =>
      'コンピュータはまだこの端末にアクセスを許可していません。コンピュータで「Totum → 接続先 → 権限を編集」を開いてください。';

  @override
  String get resyncHistoryReset => '履歴がリセットされました: 一覧を再読み込みしました。';

  @override
  String get resyncIdleTooLong => '接続が長時間停止していたため、一覧を再読み込みしました。';

  @override
  String get timeNow => 'たった今';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分前',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間前',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日前',
    );
    return '$_temp0';
  }

  @override
  String get timeOverAWeekAgo => '1週間以上前';

  @override
  String get riskHigh => '高リスク';

  @override
  String get riskMedium => '中リスク';

  @override
  String get riskLow => '低リスク';

  @override
  String get riskHighLower => '高リスク';

  @override
  String get riskMediumLower => '中リスク';

  @override
  String get riskLowLower => '低リスク';

  @override
  String get cannotDecideHere => 'ここではもう承認できません。コンピューターで続けてください。';

  @override
  String get agentNotAwaitingReply => 'エージェントは今、返信を待っていません。';

  @override
  String get workingIndicator => '作業中…';

  @override
  String get timelineYou => 'あなた';

  @override
  String get timelineRequestKind => 'リクエスト';

  @override
  String get timelineResultKind => '結果';

  @override
  String get timelineWarningKind => '通知';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => '状態を確認できません';

  @override
  String get taskSessionUnreachable => 'セッションに接続できません';

  @override
  String get taskSessionCancelled => 'セッションはキャンセルされました';

  @override
  String get taskSessionFailed => 'セッションがエラーで終了';

  @override
  String get taskSessionEnded => 'セッション終了';

  @override
  String get taskAgentReportedError => 'エラーで停止しました';

  @override
  String get taskSessionPaused => 'セッション一時停止中';

  @override
  String get taskRunning => '実行中';

  @override
  String get taskAwaitingApproval => '承認待ち';

  @override
  String get taskAwaitingReply => '返信待ち';

  @override
  String get timelineStateUnverifiable => 'エージェントが状態を確認できません';

  @override
  String get timelineSessionRunning => 'セッション実行中';

  @override
  String get timelineAwaitingDecision => 'セッションがあなたの決定を待っています';

  @override
  String get timelineAwaitingReply => 'セッションがあなたの返信を待っています';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'リクエスト · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return '決定を記録しました: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return '決定を適用しました: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return '決定が配信されませんでした: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return '結果は未確認です: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'リクエストが未決定のまま期限切れになりました: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'Totumはまだこのセッションに接続していません: コンピューターで続けるか、開き直してください';

  @override
  String get capabilityRuntimeUnsupported =>
      'このバージョンのエージェントはこの操作に対応していません: コンピューターで更新してください';

  @override
  String get capabilityPreviewOff =>
      'このエージェントではスマートフォンからのこの操作が有効になっていません: コンピューターで行ってください';

  @override
  String get capabilityNotImplemented =>
      'エージェントはまだスマートフォンからのこの操作に対応していません: コンピューターで行ってください';

  @override
  String get reasonSessionNotGranted => 'この端末にはこのセッションの権限がありません。';

  @override
  String get reasonCannotReply => 'この端末はエージェントの質問に回答できません。';

  @override
  String get reasonCannotAuthorize => 'この端末はエージェントの操作を承認できません。';

  @override
  String get reasonRiskTooHigh => 'この端末の権限ではリスクが高すぎます。';

  @override
  String get reasonAgentNoReplies => 'エージェントはここからの返信を受け付けません。';

  @override
  String get reasonAgentNoDecisions => 'エージェントはここからの決定を受け付けません。';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return '$computerに接続されていません: 接続を再開したら決定できます。';
  }

  @override
  String reasonNotConnected(String computer) {
    return '$computerに接続されていません: 決定するには接続を回復してください。';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'コンピューターで開かれ、Totumが追跡中';

  @override
  String get originPrepared => 'Totumが準備';

  @override
  String get originManaged => 'Totumが開始';

  @override
  String get originEnded => 'Totumが開始、現在は終了';

  @override
  String get abilityApprove => '承認と拒否ができます。';

  @override
  String get abilityReply => '質問に回答できます。';

  @override
  String get abilityOnlyObserve => '閲覧のみ可能です。';

  @override
  String get abilityOnlyObserveUntilConnected => '接続が回復するまで閲覧のみ可能です。';

  @override
  String get answerOnComputer => 'コンピューターで回答してください。今のところ、ここでは質問を読むことだけができます。';

  @override
  String get abilityNothingAsked => '今は何も求めていません。ここで進み具合を確認できます。';

  @override
  String get sectionResting => 'その他の作業';

  @override
  String get groupNoProject => 'プロジェクトなし';

  @override
  String activityRead(String target) {
    return '$target を読み取り中';
  }

  @override
  String activityEdit(String target) {
    return '$target を編集中';
  }

  @override
  String activityExecute(String target) {
    return '$target を実行中';
  }

  @override
  String activitySearch(String target) {
    return '$target を検索中';
  }

  @override
  String activityFetch(String target) {
    return '$target を参照中';
  }

  @override
  String activityDelegate(String target) {
    return '別のエージェントに依頼中: $target';
  }

  @override
  String get activityRetry => 'モデルが応答しないため再試行中';

  @override
  String activityOther(String target) {
    return '$target を使用中';
  }

  @override
  String get questionMultiSelect => '複数の回答を選べます。';

  @override
  String get abilityFollow => 'エージェントのアクティビティを確認できます。';

  @override
  String get infoAgent => 'エージェント';

  @override
  String get infoComputer => 'コンピュータ';

  @override
  String get infoProject => 'プロジェクト';

  @override
  String get infoStatus => '状態';

  @override
  String get infoOrigin => '由来';

  @override
  String get abilitiesHeader => 'ここでできること';

  @override
  String get technicalDetailsTitle => '技術的な詳細';

  @override
  String get capabilitiesPresent => '利用できる機能';

  @override
  String get capabilitiesMissing => '利用できない機能';

  @override
  String get techSession => 'セッション';

  @override
  String get techProduct => 'プロダクト';

  @override
  String get techProject => 'プロジェクト';

  @override
  String get techMode => 'モード';

  @override
  String get techState => '状態';

  @override
  String get techRevision => 'リビジョン';

  @override
  String get techConversation => '会話';

  @override
  String get techExecution => '実行';

  @override
  String get techRequest => 'リクエスト';

  @override
  String get techRequestRevision => 'リクエストのリビジョン';

  @override
  String get techActionDigest => 'アクションのダイジェスト';

  @override
  String get techRiskBasis => 'リスクの根拠';

  @override
  String get techNotPresent => 'なし';

  @override
  String holdToVerb(String verb) {
    return '長押しで$verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'もう一度タップで$verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return '2回タップで$verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return '$verbの明示的な確認';
  }

  @override
  String get semanticActivateAgainToConfirm => '確認するにはもう一度有効にしてください。';

  @override
  String get semanticTwoActivationsHint => '確認には2回の操作が必要です。1回目で準備し、2回目で送信します。';

  @override
  String semanticHoldHint(String verb) {
    return '長押しで$verb。スクリーンリーダーでは2回有効にしてください。1回目で確認を準備し、2回目で送信します。';
  }

  @override
  String get alwaysAllow => 'このチャットでは常に許可';

  @override
  String alwaysAllowFor(String agent) {
    return 'このリクエストを承認し、このチャットが続く間、$agentは次について確認しなくなります：';
  }

  @override
  String get verbAlways => '常に許可';

  @override
  String get verbApprove => '承認';

  @override
  String get verbReject => '拒否';

  @override
  String get verbSendReply => '返信を送信';

  @override
  String get sensitiveOperation => '重要な操作';

  @override
  String get startConfirmDetail =>
      'エージェントはプロジェクトのフォルダーで、既定の権限で作業します。セッションが作成されると、すぐにスマートフォンに開きます。';

  @override
  String hintNotConnectedToHub(String computer) {
    return '$computerに接続されていません: 接続を再開したら開始できます。';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computerがプロジェクトの要求に応答しませんでした。';
  }

  @override
  String get hintLoadingProjects => 'セッションを開始できるプロジェクトを読み込み中…';

  @override
  String get hintEmptyProjectList =>
      'エージェントが作業できるプロジェクトがまだありません。パソコンでTotum → Projectsを開き、提案されたものを追加してください。';

  @override
  String get hintTruncatedProjectList =>
      'コンピュータが一覧を短縮しました: 一部のプロジェクトが表示されていません。';

  @override
  String hintNoProjectForAgent(String agent) {
    return '$agentを開始できるプロジェクトがありません。';
  }

  @override
  String get semanticDictateInstruction => '指示を音声入力';

  @override
  String get cannotStartNoAction =>
      'この端末はセッションを開始できません。コンピュータで「Totum → 接続先 → 権限を編集」を開いてください。';

  @override
  String get cannotStartClassTooLow =>
      'この端末はリスクの高いセッションを開始できません。セッションの開始はどれもリスクが高くなります。コンピュータで「Totum → 接続先 → 権限を編集」を開いてください。';

  @override
  String get grantPermissionsFromComputer =>
      'コンピュータで「Totum → 接続先 → 権限を編集」を開いてください。';

  @override
  String get welcomeSentence => 'スマートフォンから、コンピュータのエージェントを承認・返信・開始できます。';

  @override
  String get welcomeStepInstall => 'コンピュータにTotumをインストール';

  @override
  String get welcomeStepPair => 'この端末をペアリング';

  @override
  String get settingsTitle => '設定';

  @override
  String get sectionComputer => 'コンピュータ';

  @override
  String get sectionTheme => 'テーマ';

  @override
  String get sectionNotifications => '通知';

  @override
  String get sectionVersion => 'バージョン';

  @override
  String get versionNoAway => '外出先からの接続機能がありません。コンピューターと同じネットワークでのみ使えます。';

  @override
  String get sectionDevelopment => '開発';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'フィンガープリント $fingerprint';
  }

  @override
  String get techChannelState => 'チャネルの状態';

  @override
  String get techNone => 'なし';

  @override
  String get techComputerFingerprint => 'コンピュータのフィンガープリント';

  @override
  String get techNotAvailable => '利用できません';

  @override
  String get techPhoneId => '端末ID';

  @override
  String get techUnknownValue => '不明';

  @override
  String get techPermissions => '権限';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return '対象 $destinations · 最大クラス $maxClass · 種類 $kinds · アクション $actions';
  }

  @override
  String get techCustody => 'ストレージ';

  @override
  String get techCustodyUnreadable => '読み取れません';

  @override
  String get techCustodyPaired => 'コンピュータペアリング済み、端末の識別情報あり';

  @override
  String get techCustodyIdentityLost => '端末の識別情報を紛失';

  @override
  String get techCustodyReading => '読み取り中';

  @override
  String get techChannel => 'チャネル';

  @override
  String get techChannelValue => 'TLS 1.3（コンピュータの証明書を検証、ピンニング）';

  @override
  String get devOnlyInDebug => 'デバッグビルドのみです。リリースビルドにはありません。';

  @override
  String get devModeNormal => '通常';

  @override
  String get devSimulateRequest => '新しいリクエストをシミュレート';

  @override
  String get devTestUnlock => '生体認証ロック解除をテスト';

  @override
  String get devUnlockTestReason => '生体認証ロック解除のテスト';

  @override
  String get devUnlockSuccess => 'ロック解除に成功しました';

  @override
  String get devUnlockCancelled => 'ロック解除をキャンセルしました';

  @override
  String get devUnlockUnavailable => '生体認証を利用できません';

  @override
  String get devUnlockFailed => 'ロック解除に失敗しました';

  @override
  String get forgetComputerTitle => 'このコンピュータを削除しますか？';

  @override
  String forgetComputerDetail(Object computer) {
    return 'この端末は$computerのセッションを受け取らなくなり、自分の鍵を消去します。次のペアリングでは新しい端末として表示されます。コンピュータからも取り除きたい場合は、Totum → 接続先でこの端末を取り消してください。';
  }

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get languageSystem => 'システム';

  @override
  String languageSystemInUse(String name) {
    return 'システムの言語: $name';
  }

  @override
  String get languageSystemMissing => 'Totumはまだこのシステムの言語に対応していません: 英語を使用します。';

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
  String get notificationUnsupportedHere => 'この端末では通知を利用できません。';

  @override
  String get notificationPermissionUnknown => '許可を確認できません。';

  @override
  String get notificationNotAskedYet => '許可はまだ求められていません。';

  @override
  String get notificationAskedAtFirstPairing =>
      '許可は、最初のコンピュータをペアリングするときに求められます。';

  @override
  String get notificationDeniedForTotum => '端末の設定でTotumの通知がオフになっています。';

  @override
  String get notificationAskedWhenPairing => '許可は、コンピュータをペアリングするときに求められます。';

  @override
  String get notificationAndroidNote =>
      'ペアリング済みのコンピュータがあるときは、「Totumがコンピュータに接続されています」という固定通知が残ります: アプリがバックグラウンドの間、接続を維持するためのものです。';

  @override
  String get notificationIosNote =>
      'iPhoneでは、アプリがバックグラウンドで動作している間だけ通知が届きます: しばらくするとiOSがアプリを一時停止し、再度開くまでTotumは通知できません。';

  @override
  String get notificationIosClosedNote =>
      'アプリを閉じている間の通知はTotumのサービスとAppleを経由し、新しいお知らせがあることだけを伝えます。どのエージェントか、何についてかは含みません。通知をオフにすると、このサービスは使われません。';

  @override
  String get notificationSettingsFailed => '端末の設定を開けません。';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のセッションがあなたを待っています',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'リクエスト';

  @override
  String get channelRequestsDescription => '決定を待っているセッション。';

  @override
  String get channelConnectionName => '接続';

  @override
  String get channelConnectionDescription => 'バックグラウンドでコンピュータとの接続を維持する固定通知。';

  @override
  String get connectionNotificationBody => 'Totumがコンピュータに接続されています';

  @override
  String get pairingIntro =>
      'コンピュータでTotumを開き、ペアリングを開始してください。スキャンまたは入力するコードが表示されます。';

  @override
  String get pairingScanQr => 'QRコードをスキャン';

  @override
  String get pairingEnterShortCode => '短縮コードを入力';

  @override
  String get pairingScanPrompt => 'コンピュータに表示されたQRコードにカメラを向けてください。';

  @override
  String get pairingManualIntro => 'コンピュータにアドレスと6桁のコードが表示されます。';

  @override
  String get pairingAddressLabel => 'コンピュータのアドレス';

  @override
  String get pairingCodeLabel => '短縮コード';

  @override
  String get pairingStart => 'ペアリングを開始';

  @override
  String get pairingVerificationCode => '確認コード';

  @override
  String get pairingCompareCode => 'このコードをコンピュータに表示されたコードと照合してください。';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return '試行回数: $used / $total。';
  }

  @override
  String get pairingAwaitingComputer => 'コンピュータを待っています…';

  @override
  String get pairingSendingRequest => 'コンピュータにリクエストを送信中…';

  @override
  String get pairingVerifyingComputer => 'コンピュータを確認中…';

  @override
  String get pairingConfirmOnComputer => 'コンピュータで確認してください: 結果を待っています。';

  @override
  String get pairingInterrupted => 'ペアリングが中断されました。';

  @override
  String get pairingConfirmedNotSaved =>
      'コンピュータは確認しましたが、ペアリングを保存できませんでした: もう一度お試しください。';

  @override
  String get pairingWaitingForComputer => 'ペアリング済み。コンピュータの確認を待っています…';

  @override
  String pairingConnectedTo(String computer) {
    return '$computerに接続しました。';
  }

  @override
  String get pairingFirstContactFailedTitle => 'コンピュータからまだ応答がありません。';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'ペアリングは保存されています。$computerの電源とネットワークを確認して、もう一度お試しください。';
  }

  @override
  String get removePreviousPairingTitle => '以前のペアリングを削除しますか？';

  @override
  String get pairingIdentityLostDetail =>
      'コンピュータを再度ペアリングするには、以前のペアリングを削除する必要があります: その鍵はもう使われません。';

  @override
  String get pairingInvalidCode => 'コードが正しくありません: コンピュータで確認してください。';

  @override
  String get pairingInvalidQr => 'QRコードが正しくないか、別のコンピュータのものです。';

  @override
  String get pairingInvalidAddress => 'コンピュータのアドレスが正しくありません。';

  @override
  String get pairingAskNewCode => 'コードが正しくありません: コンピュータで新しいコードを発行してください。';

  @override
  String get pairingExpired =>
      'コードの有効期限が切れました: コンピュータで新しいコードを発行して、もう一度お試しください。';

  @override
  String get pairingCancelled =>
      'コンピュータがペアリングをキャンセルしました。コンピュータはペアリングされていません: もう一度お試しください。';

  @override
  String get pairingAttemptsExhausted =>
      '試行回数を使い切りました: コンピュータで新しいコードを発行してください。';

  @override
  String get pairingInvalidMessage =>
      'コンピュータが無効なメッセージを送信しました: もう一度ペアリングしてください。';

  @override
  String get pairingUnexpectedMessage =>
      'コンピュータが予期しないメッセージを送信しました: もう一度ペアリングしてください。';

  @override
  String get pairingUnsupportedSchema =>
      'バージョン非対応です: アプリかコンピュータのTotumを更新してください。';

  @override
  String get pairingConfirmationFailed =>
      'コンピュータの確認が正しくありません: もう一度ペアリングしてください。';

  @override
  String get pairingChannelRejected =>
      'セキュアなチャネルがメッセージを拒否しました: もう一度ペアリングしてください。';

  @override
  String get pairingInvalidData =>
      'コンピュータから受け取ったデータが正しくありません: もう一度ペアリングしてください。';

  @override
  String get pairingVerificationMismatch =>
      '確認コードが一致しません: コンピュータに表示されたコードと照合してください。';

  @override
  String get pairingOutcomeMismatch => 'ペアリングの結果を確認できません: もう一度お試しください。';

  @override
  String get pairingInvalidState => 'ペアリングが予期しない状態です: もう一度お試しください。';

  @override
  String get pairingChannelUnavailable =>
      'コンピュータから接続方法が届きませんでした。コンピュータでTotumを更新して開き直し、新しいコードを表示してください。';

  @override
  String get pairingConnectionLost => 'コンピュータとの接続が切れました: もう一度ペアリングしてください。';

  @override
  String get pairingMessageTooLarge =>
      'コンピュータが大きすぎるメッセージを送信しました: もう一度ペアリングしてください。';

  @override
  String get pairingUnreachable =>
      'コンピュータに接続できません。スマートフォンとコンピュータが同じWi-Fiなど、同じネットワーク上にあることを確認して、もう一度お試しください。';

  @override
  String get pairingIdentityNewerApp =>
      '保存されたデータはこのアプリより新しいバージョンのものです: アプリを更新してください。';

  @override
  String get pairingIdentityUnreadable => 'この端末に保存されたデータを読み取れません。';

  @override
  String get pairingFailed => 'ペアリングに失敗しました: もう一度お試しください。';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'この端末はすでに$computerとペアリングされています。Totum → 接続先で取り消してから、もう一度お試しください。';
  }

  @override
  String get messageStartNeedsConfirmationTitle => 'この開始には明示的な確認が必要です。';

  @override
  String get messageActionNeedsConfirmationTitle => 'この操作には明示的な確認が必要です。';

  @override
  String get messageHoldConfirmAction => '確認ボタンを最後まで長押ししてください。';

  @override
  String get messageRequestChangedTitle => 'リクエストが変更されました。';

  @override
  String get messageRequestChangedAction => '更新後の内容を確認して、もう一度決定してください。';

  @override
  String get messageRequestUpdatedTitle => 'リクエストが更新されました。';

  @override
  String get messageRequestUpdatedAction => '更新を待って、もう一度決定してください。';

  @override
  String get messageAlreadyResolvedTitle => 'リクエストはすでに完了しています。';

  @override
  String get messageAlreadyResolvedAction =>
      '別の場所（例: コンピュータ）で決定されました。何もする必要はありません。';

  @override
  String get messageRequestExpiredTitle => 'リクエストの期限が切れました。';

  @override
  String get messageRequestExpiredAction =>
      'ここではもう決定できません: コンピュータでまだ必要か確認してください。';

  @override
  String get messageStartUnsupportedTitle => 'エージェントはリモートでセッションを開始できません。';

  @override
  String get messageActionUnsupportedTitle => 'この操作はこのセッションでは利用できません。';

  @override
  String get messageStartFromComputerAction => 'コンピュータからセッションを開始してください。';

  @override
  String get messageContinueFromComputerAction => 'コンピュータで続行してください。';

  @override
  String get messageNoAgentReadyTitle => '開始可能なエージェントがありません。';

  @override
  String get messageNoAgentReadyAction => '後でもう一度試すか、コンピュータでエージェントを確認してください。';

  @override
  String get messageTargetUnavailableTitle => 'セッションまたはリクエストに今は接続できません。';

  @override
  String get messageTargetUnavailableAction =>
      '少し待ってからもう一度試してください。戻らない場合はコンピュータで確認してください。';

  @override
  String get messageProjectNotListedTitle => 'プロジェクトはコンピュータの一覧にありません。';

  @override
  String get messageProjectNotListedAction =>
      '「新しいタスク」を開き直して一覧を更新するか、コンピュータで確認してください。';

  @override
  String get messageProductAmbiguousTitle => 'ここではどのエージェントを開始するか選べません。';

  @override
  String get messageOperationRejectedTitle => 'エージェントがフォルダーまたは指示を受け付けませんでした。';

  @override
  String get messageCheckProjectAction => 'コンピュータでプロジェクトを確認してもう一度お試しください。';

  @override
  String get messageStartRejectedTitle => '開始は受け付けられませんでした。';

  @override
  String get messageStartRejectedAction =>
      'コンピュータでエージェントとプロジェクトを確認してもう一度お試しください。';

  @override
  String get messageCommandInvalidTitle => 'コマンドがこのリクエストに対して無効です。';

  @override
  String get messageCommandInvalidAction => 'リクエストを確認してもう一度お試しください。';

  @override
  String get messageAnotherStartTitle => '別の開始がまだ進行中です。';

  @override
  String get messageAnotherStartAction => 'その結果を待ってからもう一度お試しください。';

  @override
  String get messageTooManyCommandsTitle => 'コマンドの送信が短時間に多すぎます。';

  @override
  String get messageWaitAndRetryAction => '少し待ってからもう一度お試しください。';

  @override
  String get messageAgentStartFailedTitle => 'エージェントがセッションを開始できませんでした。';

  @override
  String get messageAgentRejectedTitle => 'エージェントがコマンドを受け付けませんでした。';

  @override
  String get messageCheckAgentAction => 'コンピュータでエージェントを確認してもう一度お試しください。';

  @override
  String get messageProtocolTitle => 'プロトコルのバージョンが非対応です。';

  @override
  String get messageUpdateAction => 'アプリかコンピュータのTotumを更新してください。';

  @override
  String get messageCannotStartTitle => 'この端末はセッションを開始できません。';

  @override
  String get messageCannotDecideHighRiskTitle => 'この端末は、これほど高いリスクの操作を決定できません。';

  @override
  String get messageAllowStartAction =>
      'コンピュータで「Totum → 接続先 → 権限を編集」を開くか、コンピュータから開始してください。';

  @override
  String get messageRaiseClassAction =>
      'コンピュータで「Totum → 接続先 → 権限を編集」を開くか、コンピュータで決定してください。';

  @override
  String get messageNoSessionPermissionTitle => 'この端末にはこのセッションの権限がありません。';

  @override
  String get messageNoProjectPermissionTitle => 'この端末にはこのプロジェクトの権限がありません。';

  @override
  String get messageNoKindPermissionTitle => 'この端末はこの種類のリクエストを扱えません。';

  @override
  String get messageDecisionsSuspendedTitle => 'このエージェントのリモートからの決定は停止されています。';

  @override
  String get messageDecideFromComputerAction => 'コンピュータで決定してください。';

  @override
  String get messageNoPermissionTitle => 'この端末にはこれを行う権限がありません。';

  @override
  String get messageDecisionAppliedTitle => '決定を適用しました。';

  @override
  String get messageCommandCancelledTitle => 'コマンドをキャンセルしました。';

  @override
  String get messageNoEffectDecideAgainAction => '反映されていません: 必要ならもう一度決定してください。';

  @override
  String get messageOutcomeUnknownTitle => '結果は未確認です。';

  @override
  String get messageCommandExpiredTitle => 'コマンドの期限が切れました。';

  @override
  String get messageAgentCouldNotApplyTitle => 'エージェントが決定を適用できませんでした。';

  @override
  String get messageComputerRejectedTitle => 'コンピュータがコマンドを拒否しました。';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'もう一度お試しください。拒否される場合は、コンピュータで権限を確認してください。';

  @override
  String get messageStartSentTitle => '開始を送信しました…';

  @override
  String get messageCommandSentTitle => 'コマンドを送信しました…';

  @override
  String get messageStartRegisteredTitle => 'コンピュータが開始を記録しました…';

  @override
  String get messageCommandRegisteredTitle => 'コンピュータがコマンドを記録しました…';

  @override
  String get messageAgentCreatingSessionTitle => 'エージェントがセッションを作成しています…';

  @override
  String get messageDecisionDeliveredTitle => 'エージェントに届きました。';

  @override
  String get messageCommandDeliveredTitle => 'コマンドをエージェントに配信しました…';

  @override
  String get messageSessionStartedTitle => 'セッションを開始しました。';

  @override
  String get messageStartCancelledTitle => '開始をキャンセルしました。';

  @override
  String get messageStartExpiredTitle => '開始の期限が切れました。';

  @override
  String get messageAgentFailedTitle => 'エージェントで操作が失敗しました。';

  @override
  String get messageStartRejectedByComputerTitle => 'コンピュータが開始を拒否しました。';

  @override
  String get messageCommandRejectedByComputerTitle => 'コンピュータがコマンドを拒否しました。';

  @override
  String get outcomeAgentNoAckCap => 'エージェントが結果を確認しませんでした';

  @override
  String get outcomeConnectionLostCap => 'エージェントとの接続が切れました';

  @override
  String get outcomeNoSignCap => '期限内にエージェントから応答がありませんでした';

  @override
  String get outcomeUnverifiableCap => '結果を確認できません';

  @override
  String get outcomeAgentNoAck => 'エージェントが結果を確認しなかった';

  @override
  String get outcomeConnectionLost => 'エージェントとの接続が切れた';

  @override
  String get outcomeNoSign => '期限内にエージェントから応答がなかった';

  @override
  String get outcomeUnverifiable => '結果を確認できない';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause。ただしセッションは作成済みとされています: 再試行する前にコンピュータで確認してください。すでに作業中の可能性があります。';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return '成功とも失敗とも決めつけないでください: $reasonため、再試行する前にコンピュータで確認してください。';
  }

  @override
  String get messageSessionWillAppearAction =>
      'まもなく一覧に表示されます: 表示されない場合は、アプリを開き直してください。';

  @override
  String get messageStartFailedWithSessionTitle =>
      '開始に失敗しました: セッションは存在しますが、動き出していません。';

  @override
  String get messageCheckSessionAction => '再試行する前にコンピュータで確認してください。';

  @override
  String get messageStartFailedNoSessionTitle => '開始に失敗しました: セッションは作成されませんでした。';

  @override
  String get messageStartOutcomeUnknownTitle => '開始の結果は未確認です。';

  @override
  String get messageComputerRestartedAction =>
      '配信前にコンピュータのTotumが再起動しました。セッションは作成されていません: もう一度お試しください。';

  @override
  String get messageNotTakenInChargeAction =>
      'コンピュータが時間内に受け付けませんでした。セッションは作成されていません: もう一度お試しください。';

  @override
  String get messageComputerRejectedStartTitle => 'コンピュータが開始を拒否しました。';

  @override
  String get messageNoConnectionTitle => 'コンピュータに接続されていません。';

  @override
  String get messageCommandNotSentAction =>
      'コマンドは送信されていません: 接続が戻ったらもう一度お試しください。';

  @override
  String get messageSendFailedTitle => '送信に失敗しました。';

  @override
  String get messageSendFailedAction => '結果は不明です: 再接続時に、アプリは再送の前にコンピュータへ確認します。';

  @override
  String get messageStartNotSentAction => '開始は送信されていません: 接続が戻ったらもう一度お試しください。';

  @override
  String get messageExpiredInQueueTitle => '送信前にコマンドの期限が切れました。';

  @override
  String get messageNeverSentAction => '送信されていません: 必要ならもう一度決定してください。';

  @override
  String get messageDiscardedTitle => 'アプリがコマンドを破棄しました。';

  @override
  String get messageDiscardedAction =>
      'コマンドに不正な部分があります。もう一度お試しください。再発する場合はアプリを更新してください。';

  @override
  String get messageUnlockUnavailableTitle => '生体認証によるロック解除を利用できません。';

  @override
  String get messageUnlockDecideAction =>
      'スマートフォンで指紋または顔認証を設定するか、コンピュータで決定してください。決定は送信されていません。';

  @override
  String get messageUnlockStartAction =>
      'スマートフォンで指紋または顔認証を設定するか、コンピュータからセッションを開始してください。開始は送信されていません。';

  @override
  String get messageRequestClosedTitle => 'このリクエストはすでに完了しています。';

  @override
  String get messageNothingToDecideAction =>
      '決定するものはありません: コンピュータでまだ必要か確認してください。';

  @override
  String get messageAgentNotWaitingTitle => 'エージェントはもう返信を待っていません。';

  @override
  String get messageNothingToSendAction => '送信するものがありません。';

  @override
  String get messageReplyFromComputerAction => 'コンピュータから返信してください。';

  @override
  String get messageStartInProgressTitle => '開始がすでに進行中です。';

  @override
  String get messageWaitOutcomeAction => 'その結果を待ってから別の開始を行ってください。';

  @override
  String get messageStartExpiredNoReceiptTitle => '開始が、受領なしのまま期限切れになりました。';

  @override
  String get messageStoppedFollowingAction =>
      'クライアントはこの開始の追跡を終了しました。再送もセッションの確認もされていません: コンピュータで確認してください。';

  @override
  String get messageStartNotRegisteredTitle => '開始の期限が切れ、コンピュータに記録されていません。';

  @override
  String get messageNoSessionRetryAction => 'セッションは作成されませんでした: もう一度お試しください。';

  @override
  String get messageStartLateTitle => '開始は未確認です。';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds秒',
    );
    return '$_temp0以内に結果がありませんでした: 開始は確認されていません。再確認するか、コンピュータで確認してください。';
  }

  @override
  String get sessionStartedToast => 'セッションを開始しました: ここをタップして開きます。';

  @override
  String get biometricConfirmReason => '本人確認をしてください';

  @override
  String get dictationOnDeviceNotice => '音声入力はこの端末上で行われます: 音声が端末の外に出ることはありません。';

  @override
  String get dictationServiceNotice =>
      '音声入力は端末の音声サービスを使います。音声がAppleまたはGoogleに送られる場合があります。';

  @override
  String get dictationAskServiceTitle => 'この端末だけでは音声入力ができません';

  @override
  String get dictationAskServiceAction =>
      '端末の音声サービスを使えます。音声がAppleまたはGoogleに送られる場合があります。';

  @override
  String get dictationUseService => '音声サービスを使う';

  @override
  String get dictationServiceSettingNote =>
      '端末だけで音声入力ができない場合にのみ必要です。音声がAppleまたはGoogleに送られる場合があります。';

  @override
  String get dictationNoMicrophoneTitle => 'Totumがマイクを使えません。';

  @override
  String get dictationNoMicrophoneAction =>
      '音声入力をするには、端末の設定でTotumにマイクを許可してください（iPhoneでは音声認識も）。その後、もう一度お試しください。';

  @override
  String get dictationNoServiceTitle => '端末の音声認識を利用できません。';

  @override
  String get dictationNoServiceAction => 'この端末では今、音声入力ができません: キーボードで入力してください。';

  @override
  String get dictationNoSpeechTitle => '声を聞き取れませんでした。';

  @override
  String get dictationNoSpeechAction => 'マイクに近づいて、もう一度話してください。';

  @override
  String get dictationNetworkTitle => '音声サービスが応答しませんでした。';

  @override
  String get dictationNetworkAction => '接続を確認してもう一度話してください。';

  @override
  String get dictationAudioTitle => 'マイクを利用できません。';

  @override
  String get dictationAudioAction =>
      '別のアプリが使用中の可能性があります: そのアプリを閉じて、もう一度話してください。';

  @override
  String get dictationBusyTitle => '音声サービスは使用中です。';

  @override
  String get dictationBusyAction => '少し待ってからもう一度話してください。';

  @override
  String get dictationLanguageTitle => 'この言語は音声入力に対応していません。';

  @override
  String get dictationLanguageAction => '端末の設定で言語を追加するか、キーボードで入力してください。';

  @override
  String get dictationDisabledTitle => '音声認識がオフになっています。';

  @override
  String get dictationDisabledAction => '端末の設定でオンにするか、キーボードで入力してください。';

  @override
  String get dictationListenFailedTitle => '音声入力を開始できませんでした。';

  @override
  String get dictationListenFailedAction =>
      'もう一度話してください。開始しない場合は、アプリを閉じて開き直してください。';

  @override
  String get dictationInterruptedTitle => '音声入力が中断されました。';

  @override
  String get dictationInterruptedAction => 'もう一度話してください。繰り返す場合はキーボードで入力してください。';

  @override
  String get voicePreparingMicrophone => 'マイクを準備中…';

  @override
  String get voiceListeningPrompt => '音声を聞き取っています: 話してください。';

  @override
  String get voiceListeningOrAsk => '聞いています。必要なことを話すか、「Codexは何をしている？」と聞いてください。';

  @override
  String get voiceSettingsFailed => '設定を開けません: 端末から開いてください。';

  @override
  String get permissionCamera => 'カメラはペアリングのQRコードを読み取るために使います。';

  @override
  String get permissionFaceId => 'Face IDはこのデバイスでTotumのロックを解除するために使います。';

  @override
  String get permissionLocalNetwork =>
      'Totumは、デーモンを実行しているコンピュータに接続するためにローカルネットワークを使います。';

  @override
  String get permissionMicrophone =>
      'マイクは、エージェントへの返信や新しいタスクの指示をTotumに音声入力するために使います。';

  @override
  String get permissionSpeechRecognition =>
      '端末の音声認識が、エージェント向けに話した内容をテキストに変換します。端末が対応している場合、音声が端末の外に出ることはありません。';

  @override
  String get requestChanged => 'リクエストが変わりました。決める前にもう一度読んでください。';

  @override
  String get actionCopy => 'コピー';

  @override
  String get copied => 'コピーしました';

  @override
  String get timelineTitle => '履歴';

  @override
  String failureUnknown(String agent) {
    return '$agentは理由を伝えていません。コンピューターで確認してください。';
  }

  @override
  String get fullMessageLoading => '回答の全文を読み込んでいます…';

  @override
  String get fullMessageMissing => 'ここでは中間部分が省略されています。全文はコンピューターにあります。';

  @override
  String get conversationLoading => '以前のメッセージを読み込んでいます…';

  @override
  String get conversationMissing => '今は以前のメッセージを読み込めません。';

  @override
  String get conversationPartial => 'これより前はエージェントが要約済みのため、ここからは読めません。';

  @override
  String noticeAuthorization(String agent) {
    return '$agentが許可を求めています';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agentが回答を待っています';
  }

  @override
  String noticeFinished(String agent) {
    return '$agentが完了しました';
  }

  @override
  String noticeFailed(String agent) {
    return '$agentがエラーで停止しました';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のセッションに動きがあります',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return '選択中。$row';
  }

  @override
  String get actionInterrupt => '停止';

  @override
  String get verbInterrupt => '中断';

  @override
  String get verbSendInstruction => '指示を送信';

  @override
  String interruptTitle(String agent) {
    return '$agentを中断しますか?';
  }

  @override
  String get interruptDetail => '進行中の作業はその時点で止まります。完了した分は残ります。';

  @override
  String get answerAllFirst => '先にすべての質問に答えてください。';

  @override
  String get answerOther => '別の回答を入力…';

  @override
  String get decideFirst => '先に未対応のリクエストを承認または拒否してください。';

  @override
  String get abilityInstruct => '指示を送れます。';

  @override
  String get abilityInterrupt => '中断できます。';

  @override
  String suggestToAgent(String agent) {
    return '$agentに提案する';
  }

  @override
  String suggestWhenFinished(String agent) {
    return '$agentが次の返信を終えると使えます。';
  }

  @override
  String suggestOnItsWay(String agent) {
    return '提案を送信中です。$agentが受け取るのを待っています。';
  }

  @override
  String suggestDetail(String agent) {
    return '$agentはこれを許可ではなく、あなたからの提案として読みます。コンピューターですでに許可されていることは、すぐに実行できます。';
  }

  @override
  String autonomyEdits(String agent) {
    return '最後の確認時、$agentは確認なしでファイルを変更していました。';
  }

  @override
  String autonomyAutomatic(String agent) {
    return '最後の確認時、$agentは自動モードでした。確認なしで動作することがあります。';
  }

  @override
  String autonomyEverything(String agent) {
    return '最後の確認時、$agentは許可を一切求めていませんでした。確認なしで何でも実行できます。';
  }

  @override
  String get suggestionSentTitle => '提案を送信しました';

  @override
  String suggestionResumedTitle(String agent) {
    return '$agentが受け取りました';
  }

  @override
  String get suggestionNotDeliveredTitle => '提案は届きませんでした';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agentは受け取っておらず、待機中のものもありません。もう一度入力できます。';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return '送信しましたが、$agentが受け取ったかは不明です';
  }

  @override
  String get suggestionUnsureAction => 'もう一度送る前に、セッションを確認してください。';

  @override
  String get verbSendSuggestion => '提案を送信';

  @override
  String get abilitySuggest => '返信が終わっているときに提案を送れます。';

  @override
  String get reasonSessionGone =>
      'Totumからこのセッションが見えなくなりました。続けるには、コンピューターで開き直してください。';

  @override
  String get nothingToInterrupt => 'すでに完了しています。中断するものはありません。';

  @override
  String get sessionMissing =>
      'Totumからこのセッションが見えなくなりました。コンピューターで開いたままなら、一覧にあります。';

  @override
  String get backToList => '一覧に戻る';

  @override
  String get pairingWrongCode => 'コードが一致しません。コンピューターに新しいコードを表示して、それを入力してください。';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agentはまだ作業中です。メッセージは送信されていません。';
  }

  @override
  String get messageAgentBusyAction => '作業が終わってから送り直すか、中断してください。';

  @override
  String agentWaits(String agent) {
    return '$agentが待っています';
  }

  @override
  String get actionHandOff => '任せる';

  @override
  String get readWhole => '全文を読む';

  @override
  String get onlyRefuse =>
      'このコマンドは全文を確実に表示できません。長すぎるか、見えない文字が含まれています。ここでは拒否のみできます。許可するにはパソコンを使ってください。';

  @override
  String get secretsCovered => '秘密の値は ••• と表示されます。';

  @override
  String get wantsPermission => 'この操作の許可を求めています';

  @override
  String get actionShowAll => 'すべて表示';

  @override
  String writeWhenFinished(String agent) {
    return '$agentは作業中です。終わったら書けます。';
  }

  @override
  String get handOffTitle => '何が必要ですか？';

  @override
  String get handOffHint => '自分の言葉でどうぞ。例：レストランの席を予約するアプリ';

  @override
  String get handOffWho => '誰に任せますか？';

  @override
  String get handOffWhere => 'どこで作業しますか？';

  @override
  String handOffTo(String agent) {
    return '$agentに任せる';
  }

  @override
  String othersCount(int count) {
    return '他$count件';
  }

  @override
  String allCount(int count) {
    return 'すべて（$count）';
  }

  @override
  String get searchHint => '検索';

  @override
  String get searchNothing => '結果はありません。';

  @override
  String get searchWorks => '作業を検索';

  @override
  String get searchRecent => '最近';

  @override
  String searchNoWorks(String words) {
    return '「$words」を含む作業はありません';
  }

  @override
  String get passOn => '別のエージェントに渡す';

  @override
  String passOnIntro(String agent) {
    return '$agentのこの返信をもとに進めてください：';
  }

  @override
  String get interruptedWork => '途中で止まりました。作業中にプログラムが終了しました。';

  @override
  String get interruptedResume =>
      '途中で止まりました。作業中にプログラムが終了しました。メッセージを送ると続きから再開します。';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agentは今メッセージを受け取れません。送信されていません。';
  }

  @override
  String get messageNotTakenAction => 'コンピューターでチャットを開いている場合は、閉じてからもう一度お試しください。';

  @override
  String queuedWaiting(String agent) {
    return '待機中：$agent の作業が終わると自動で送られます。';
  }

  @override
  String get mayNeedYou => 'コンピューターであなたの返答を待っているかもしれません';

  @override
  String get queuedWithdraw => 'メッセージを取り消す';

  @override
  String get queuedLost => 'メッセージは送信されませんでした。先に作業が止まりました。';

  @override
  String queuedTooLate(String agent) {
    return '間に合いませんでした。$agent はすでに受け取っています。';
  }

  @override
  String get queuedWithdrawn => 'メッセージを取り消しました。';

  @override
  String get filterAgent => 'エージェント';

  @override
  String get filterStage => '状況';

  @override
  String get filterProject => 'プロジェクト';

  @override
  String get filterOrder => '並び順';

  @override
  String get orderRecent => '新しい順';

  @override
  String get orderWaiting => 'あなた待ちを先に';

  @override
  String get phaseWaiting => 'あなた待ち';

  @override
  String get phaseWorking => '作業中';

  @override
  String get phaseDone => '完了';

  @override
  String get phaseStopped => '停止';

  @override
  String get filterClear => 'クリア';

  @override
  String get filterNothing => 'この条件に合う作業はありません。';

  @override
  String get filterApprovals => '承認待ち';

  @override
  String get filterQuestions => '質問';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の作業',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の作業を表示',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほかに$count件があなたを待っています',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'エージェント';

  @override
  String get sectionSecurity => 'セキュリティ';

  @override
  String get sectionVoice => '音声';

  @override
  String get sectionLook => '外観';

  @override
  String get sectionInfo => '情報';

  @override
  String get forgetComputerHint => '接続と鍵を削除します';

  @override
  String get tellAuthorization => '許可を求めたとき';

  @override
  String get tellAnswer => '質問があるとき';

  @override
  String get tellFinished => '完了したとき';

  @override
  String get tellFailed => 'エラーで止まったとき';

  @override
  String get quietNights => '22時から8時まで静かに';

  @override
  String get quietNightsHint => '許可の依頼だけ届きます';

  @override
  String get confirmPermissions => '許可の承認';

  @override
  String get confirmIfRisky => '危険なときは指紋';

  @override
  String get confirmAlways => '常に指紋';

  @override
  String get confirmSends => '返信と依頼';

  @override
  String get sendsStart => 'タップ、依頼は指紋';

  @override
  String get sendsNone => 'すべてタップ';

  @override
  String get sendsAll => 'すべて指紋';

  @override
  String get lockApp => 'アプリをロック';

  @override
  String get lockAppHint => '開くたびに指紋または顔';

  @override
  String get proofUnavailable => 'この設定には、先に電話で指紋または顔を登録してください。';

  @override
  String get dictationLanguage => '音声入力の言語';

  @override
  String get likeTheApp => 'アプリと同じ';

  @override
  String get appLanguageLabel => 'アプリの言語';

  @override
  String get accentLabel => 'ボタンの色';

  @override
  String get accentLime => 'Totumグリーン';

  @override
  String get accentBlue => 'ブルー';

  @override
  String get accentViolet => 'バイオレット';

  @override
  String get accentMint => 'ミント';

  @override
  String get accentCoral => 'コーラル';

  @override
  String get accentPink => 'ピンク';

  @override
  String get accentNeutral => 'ニュートラル';

  @override
  String get agentShowWorks => '作業を見る';

  @override
  String get agentSymbol => 'シンボル';

  @override
  String get agentColor => '色';

  @override
  String get agentOwnLogo => '公式ロゴ';

  @override
  String get agentLookNote => 'エージェントが表示されるすべての場所に反映されます。カバー画面も含みます。';

  @override
  String get signTerminal => 'ターミナル';

  @override
  String get signCode => 'コード';

  @override
  String get signBinary => '0と1';

  @override
  String get signCursor => 'テキストカーソル';

  @override
  String get signBranch => 'ブランチ';

  @override
  String get signCircuits => '回路';

  @override
  String get signBraces => '波かっこ';

  @override
  String get signLaptop => 'ノートパソコン';

  @override
  String get signRobot => 'ロボット';

  @override
  String get signChip => 'チップ';

  @override
  String get signAt => 'アットマーク';

  @override
  String get signNetwork => 'ネットワーク';

  @override
  String get signDialog => '対話';

  @override
  String get signFile => 'ファイル';

  @override
  String get signFolder => 'フォルダ';

  @override
  String get signWindow => 'ウインドウ';

  @override
  String get signColumns => '2つの枠';

  @override
  String get signPullRequest => 'プルリクエスト';

  @override
  String get signMerge => 'マージ';

  @override
  String get signSearch => '検索';

  @override
  String get signBrackets => '角かっこ';

  @override
  String get signRegex => '点とアスタリスク';

  @override
  String get signHash => 'ハッシュ記号';

  @override
  String get signBug => 'バグ';

  @override
  String get signPackage => 'パッケージ';

  @override
  String get signWorkflow => 'ワークフロー';

  @override
  String get signBlocks => 'ブロック';

  @override
  String get signKeyboard => 'キーボード';

  @override
  String get signMouse => 'マウス';

  @override
  String get signDatabase => 'データベース';

  @override
  String get signServer => 'サーバー';

  @override
  String get signCloud => 'クラウド';

  @override
  String get signWifi => 'Wi-Fi';

  @override
  String get signPlug => 'プラグ';

  @override
  String get signKey => '鍵';

  @override
  String get signMonitor => 'モニター';

  @override
  String get signPhone => 'スマートフォン';

  @override
  String get signDisk => 'ドライブ';

  @override
  String get signRouter => 'ルーター';

  @override
  String get signGamepad => 'ゲームパッド';

  @override
  String get signBolt => '稲妻';

  @override
  String get signCompare => 'ペア';

  @override
  String get agentLookReset => '元に戻す';

  @override
  String get tintOrange => 'オレンジ';

  @override
  String get tintBrown => '茶色';

  @override
  String get tintOlive => 'オリーブ';

  @override
  String get tintGreen => '緑';

  @override
  String get tintTeal => '青緑';

  @override
  String get tintSky => '空色';

  @override
  String get tintIndigo => '藍色';

  @override
  String get agentPicture => '自分の画像';

  @override
  String get agentPictureNote => 'シンボルの代わりに使えます。画像はこの端末にだけ保存されます。';

  @override
  String get agentPicturePick => '選択';

  @override
  String get agentPictureChange => '変更';

  @override
  String get agentPictureFailed => 'この画像は使用できませんでした。別の画像をお試しください。';

  @override
  String get textSizeLabel => '文字の大きさ';

  @override
  String get textSizeNormal => '標準';

  @override
  String get textSizeLarge => '大';

  @override
  String get textSizeLargest => '最大';

  @override
  String get privacyTitle => 'プライバシー';

  @override
  String get privacyNote =>
      '会話はコンピュータに残ります。ここに残るのは送信待ちのメッセージだけで、暗号化され、最長12時間です。通知にはエージェント名だけが出ます。';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get privacyRead => '読む';

  @override
  String get licenseTitle => 'ライセンス';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone。GNU Affero General Public License バージョン 3 に基づくフリーソフトウェアです。いかなる保証もありません。ソースコード: $source';
  }

  @override
  String get lockedTitle => 'Totumはロック中です';

  @override
  String get actionUnlock => 'ロックを解除';

  @override
  String get lockedHelp => '電話に登録した指紋または顔を使ってください。';

  @override
  String get actionLater => 'あとで';

  @override
  String get laterHint => '長押しでリマインダー';

  @override
  String get actionLeave => '返信しない';

  @override
  String get actionAwait => '対応待ちに戻す';

  @override
  String get statusUnanswered => '未返信のまま';

  @override
  String get leftUnanswered => 'もう対応待ちではありません';

  @override
  String get leaveHint => 'エージェントには何も送られません。新しい内容が届いたときだけ戻ります。';

  @override
  String get leftHint => '新しい内容が届いたときだけ戻ります。今からでも返信できます。';

  @override
  String get actionUndo => '元に戻す';

  @override
  String get actionBackToList => 'リストに戻す';

  @override
  String get statusSetAside => '保留中';

  @override
  String statusReminder(String time) {
    return 'リマインダー $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'リマインダー 明日 $time';
  }

  @override
  String get backWaiting => '対応待ちに戻しました';

  @override
  String get actionRemindMe => 'リマインド';

  @override
  String reminderSet(String time) {
    return '$timeにお知らせします';
  }

  @override
  String reminderSetTomorrow(String time) {
    return '明日の$timeにお知らせします';
  }

  @override
  String get remindTitle => 'いつお知らせしますか？';

  @override
  String get remindQuarter => '15分後';

  @override
  String get remindHour => '1時間後';

  @override
  String get remindTonight => '今夜';

  @override
  String get remindThreeHours => '3時間後';

  @override
  String get remindMorning => '今朝';

  @override
  String get remindTomorrow => '明日の朝';

  @override
  String remindAt(String time) {
    return '$time';
  }

  @override
  String get remindNoNotices => '電話の通知がオフです。リマインダーはTotumの中でだけ表示されます。';

  @override
  String reminderBody(String agent) {
    return 'リマインダー：$agentの作業に戻りましょう';
  }

  @override
  String get newProject => '新しいプロジェクト';

  @override
  String get newProjectName => 'プロジェクト名';

  @override
  String get newProjectHint => '例：買い物リスト';

  @override
  String get newProjectNotApproved => '新しいプロジェクト用のフォルダがまだありません。';

  @override
  String get newProjectCreating => 'コンピュータでプロジェクトを作成中…';

  @override
  String get newProjectOnComputerAction =>
      'コンピュータで一度だけ選んでください：Totum → Projects。';

  @override
  String get newProjectDenied => 'この電話からはプロジェクトを作成できません。';

  @override
  String get newProjectFolderMissing => '新しいプロジェクト用のフォルダが見つかりません。';

  @override
  String get newProjectInvalidName => 'この名前はフォルダに使えません。';

  @override
  String get newProjectInvalidNameAction => '文字、数字、スペースで試してください。';

  @override
  String get newProjectNameTaken => '同じ名前のフォルダがすでにあります。';

  @override
  String get newProjectNameTakenAction => '別の名前にするか、一覧からそのプロジェクトを選んでください。';

  @override
  String get newProjectTooMany => 'プロジェクトの一覧がいっぱいです。';

  @override
  String get newProjectTooManyAction => 'コンピュータでいくつか外してください：Totum → Projects。';

  @override
  String get newProjectFailed => 'コンピュータがフォルダを作成できませんでした。';

  @override
  String get newProjectFailedAction => 'もう一度試すか、別の名前にしてください。';

  @override
  String get newProjectUnknown => 'コンピュータから応答がなく、プロジェクトができたかどうか分かりません。';

  @override
  String get newProjectUnknownAction => '作業は始まっていません。もう一度試す前に一覧を確認してください。';

  @override
  String get messageFolderNotSeenTitle => 'このエージェントはそのフォルダでは作業できません。';

  @override
  String get messageFolderNotSeenAction => '別のエージェントか別のプロジェクトを選んでください。';

  @override
  String get reopenToSee => 'このチャットをパソコンで開いている場合は、開き直すとここで書いた内容が表示されます。';

  @override
  String get statusBackground => 'バックグラウンドで作業中';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の作業がまだ進行中です。終わると自動で再開します。その間も書き込めます。',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay => 'サーバーのように意図的に動かしたままのプログラムなら、作業はすでに終わっています。';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'サーバーなどのプログラムが$count件、動いたままです。',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agentは設定した時刻に自動で再開します。';
  }

  @override
  String passageStays(String agent) {
    return '$agentアプリにも残ります。コンピューターでは、終わるまで書くのを待ってください。';
  }

  @override
  String linkRefused(String agent) {
    return '$agentは自分のアプリには表示しません。Totumだけで続きます。';
  }

  @override
  String modeFullAccess(String agent) {
    return 'コンピューターでは$agentにフルアクセスがあります。このモードはTotumに引き継がれません。';
  }

  @override
  String get interruptThereDetail =>
      '進行中の作業は、コンピューターのウィンドウでもその時点で止まります。完了した分は残ります。';

  @override
  String passageLeaves(String agent) {
    return 'スマートフォンの$agentアプリからは使えなくなります。そちらで再び使うには、コンピューターのアプリで開き直し、リモートコントロールをもう一度オンにしてください。';
  }

  @override
  String get modeOnComputer => 'モード：コンピューターの設定';

  @override
  String modeTitle(String agent) {
    return '$agent は確認なしでどこまでできますか？';
  }

  @override
  String get queuedHeld => 'すでに待機中のメッセージがあります';

  @override
  String modeNow(String mode) {
    return 'モード：$mode';
  }

  @override
  String get modePlans => '計画のみ';

  @override
  String get modePlansDetail => '計画を立てるだけで、何も変更しません。';

  @override
  String get modeAsks => '先に確認';

  @override
  String get modeAsksDetail => 'いつもどおり許可を求めます。';

  @override
  String get modeEdits => 'ファイルを編集';

  @override
  String get modeEditsDetail => 'ファイルは確認なしで編集し、それ以外は確認します。';

  @override
  String get modeAutomatic => '自動';

  @override
  String get modeAutomaticDetail => '自分で進め、危険と思われることは確認します。';

  @override
  String get modeOther => 'その他';

  @override
  String get modeCodexEdits => '承認を求める';

  @override
  String get modeCodexEditsDetail => '作業フォルダーには確認なしで書き込み、それ以外は確認します。';

  @override
  String get modeCodexAsks => '変更のたびに確認';

  @override
  String get modeCodexAsksDetail => '読むのは自動、ファイルを変更する前に確認します。';

  @override
  String get modeUnknown => 'モード: 認識できません';

  @override
  String get queuedTakeBack => '文章を取り戻す';

  @override
  String get modeFull => 'フルアクセス';

  @override
  String get modeUncertain => 'パソコンでのモードを確実に読み取れないため、安全のため最も厳しいモードを使います。';

  @override
  String get modeUnreadable => 'パソコンで選んだモードを認識できません。';

  @override
  String get modeUnreadableChoose => 'ここで選ぶか、パソコンから書いてください。';

  @override
  String get modeUnreadableElsewhere => 'パソコンから書いてください。';

  @override
  String modeLowered(String agent) {
    return 'コンピューターでは$agentは許可を求めていませんでした。そのモードはTotumには引き継がれません。今は確認します。';
  }

  @override
  String get modeWider => 'より多くを任せるには、指紋または顔の認証が必要です。';

  @override
  String get passageGo => 'Totumで続ける';

  @override
  String get passageWait => '待機させる';

  @override
  String get passageReady => 'コンピューターで開いています。書くとそちらでは閉じて、ここで続きます。同じチャットです。';

  @override
  String get passageFirstTime =>
      'ここから使っている間は、そちらでは書かないでください。コンピューターで開き直すと、Totumはチャットを手放します。';

  @override
  String passageBusy(String agent) {
    return '$agent がコンピューターでの作業を終えると送られます。';
  }

  @override
  String get passageOpen =>
      'コンピューターで開いています。メッセージは送れるようになると自動で送られます。そちらで開いている間は、許可や停止をコンピューターで行う必要がある場合があります。';

  @override
  String get passageWaiting => '待機中：コンピューターでこのチャットを閉じると自動で送られます。';

  @override
  String passageFollowed(String agent) {
    return '$agentアプリで開いています。入力はそちらでどうぞ。ここでは確認と許可への回答ができます。';
  }

  @override
  String openOtherApp(String agent) {
    return '$agentを開く';
  }

  @override
  String get passageLost => 'メッセージは送信されませんでした。まだ必要なら、もう一度送ってください。';

  @override
  String get passageFailedTitle => 'Totumに移りませんでした';

  @override
  String get passageFailedAction =>
      'チャットはコンピューターで元のまま開いています。メッセージは入力欄に戻りました。もう一度試すか、そちらでチャットを閉じてください。';

  @override
  String suggestNotConsent(String agent) {
    return '$agentは提案として読みます。あなたの同意にはなりません。';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agentからの次の提案';
  }

  @override
  String get nextStepPick => 'タップするとメッセージに入ります。送信前に読み直せます。';

  @override
  String get nextStepElsewhere => '今のところ、選べるのはパソコンだけです。';

  @override
  String get messageProgramMissingTitle => 'このエージェントのプログラムがパソコンにありません。';

  @override
  String get messageProgramMissingAction => 'パソコンに入れ直すか、別のエージェントを選んでください。';

  @override
  String signInNeededTitle(String agent) {
    return 'パソコンの$agentがアカウントにサインインしていません。';
  }

  @override
  String signInWithCommand(String command) {
    return 'パソコンでターミナルを開き、$command と入力して手順に従ってから、やり直してください。アプリでのサインインはここでは使えません。';
  }

  @override
  String get someAgent => 'エージェント';

  @override
  String signInAgain(String agent) {
    return 'サインインの問題のようです。パソコンで$agentにもう一度サインインしてから、やり直してください。';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'パソコンで$agentが閉じていても、自動で起動します。';
  }

  @override
  String get hintComputerAsleep =>
      'パソコンがスリープ中か電源オフの場合、ここからは起動できません。書いた内容は残ります。';

  @override
  String get hintUpdatesItself => '完了すると、このページは自動で更新されます。書いた内容は残ります。';

  @override
  String get newDeviceTitle => '新しいデバイスがエージェントを操作できます';

  @override
  String newDeviceBody(String names) {
    return '$names がコンピューターにペアリングされました。心当たりがなければ、コンピューターで Totum を開いて取り消してください。';
  }

  @override
  String get newDeviceKnown => '自分です';

  @override
  String outboxAsleep(String computer) {
    return '$computer はスリープ中かオフラインです。戻りしだい、Totum を開いていれば送信されます。';
  }

  @override
  String outboxNext(String agent) {
    return '$agent が読めるようになりしだい送信されます。';
  }

  @override
  String outboxUnsure(String computer) {
    return '送信しましたが、届いたか不明です。$computer が戻りしだい Totum が確認します。';
  }

  @override
  String outboxHint(String computer) {
    return '$computer が応答しません。書いた内容はここで待機し、戻りしだい送信されます。';
  }

  @override
  String get outboxExpiredTitle => '待ち時間が長すぎたため、メッセージは送信されませんでした。';

  @override
  String get outboxExpiredAction => 'テキストは入力欄に戻りました。読み直して、必要なら送信してください。';

  @override
  String get outboxFullTitle => '待機中のメッセージが多すぎます。';

  @override
  String get outboxFullAction => '1 件取り消すか、パソコンが戻るのを待ってください。';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のメッセージが $computer を待っています',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'あなた待ち: $count件';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'あなた待ち: $count件、可能性あり: $maybe件';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'あなた待ちの可能性: $maybe件';
  }

  @override
  String get nothingWaits => 'あなた待ちはありません';

  @override
  String get nothingWaitsDetail => 'エージェントがあなたを必要とすると、ここに表示されます。';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を保留中です。',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => '作業中と完了';

  @override
  String get actionWriteOther => '別の内容を書く';

  @override
  String actionSeeAnswers(int count) {
    return 'すべて見る ($count)';
  }

  @override
  String answerSent(String answer) {
    return '送信済み: $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'コード、$count行',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'コンピュータなしで試す';

  @override
  String get demoStrip => 'サンプルデータ';

  @override
  String get demoExit => '終了';

  @override
  String get demoNote =>
      'ここにあるものはすべて架空で、何も保存されません。自分のエージェントを使うには、終了してコンピュータをペアリングしてください。';

  @override
  String get demoComputer => 'サンプルのコンピュータ';

  @override
  String get demoDeployTitle => '新しい営業時間を公開する';

  @override
  String get demoDeployAsk => '土曜日は13時閉店になりました。サイトを更新してください。';

  @override
  String get demoDeploySaid => '連絡先ページとフッターの営業時間を変更しました。あとは公開するだけです。';

  @override
  String get demoDeployWhy => '更新したページを、誰でも見られるように公開します。';

  @override
  String get demoDeployDone => '完了しました。新しい営業時間が公開されています。スマートフォンでもページを確認しました。';

  @override
  String get demoDeployRefused => 'わかりました。公開はしません。変更はいつでも公開できる状態です。';

  @override
  String get demoSearchTitle => '材料でレシピを検索する';

  @override
  String get demoSearchAsk => '冷蔵庫にあるものからレシピを検索できるようにしてください。';

  @override
  String get demoSearchQuestion => '材料が1つ足りないレシピも表示しますか？';

  @override
  String get demoSearchYes => 'はい、リストの最後に';

  @override
  String get demoSearchNo => 'いいえ、すべてそろうものだけ';

  @override
  String get demoSearchDone => '検索ができました。選んだとおりに動きます。12件のレシピで試し、正しく見つかりました。';

  @override
  String get demoTestsTitle => '水やりリマインダーをテストする';

  @override
  String get demoTestsAsk => '水やりリマインダーのテストを書いてください。';

  @override
  String get demoTestsSaid => '毎日水やりが必要な植物から始めて、次に週1回のものに進みます。';

  @override
  String get demoPhotosTitle => '写真ページを速くする';

  @override
  String get demoPhotosAsk => '写真ページが開くのが遅いです。直せますか？';

  @override
  String get demoPhotosDone =>
      'ページは1秒以内に開くようになりました。以前は4秒かかっていました。写真が必要以上に大きかったので縮小しました。見た目は変わりません。';

  @override
  String get demoReply => 'これはサンプルの返信です。自分のコンピュータをつなぐと、ここにエージェントの返信が表示されます。';
}
