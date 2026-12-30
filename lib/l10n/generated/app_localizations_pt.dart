// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionClose => 'Fechar';

  @override
  String get actionRetry => 'Tentar novamente';

  @override
  String get actionDone => 'Concluído';

  @override
  String get actionApprove => 'Aprovar';

  @override
  String get actionReject => 'Rejeitar';

  @override
  String get actionReply => 'Responder';

  @override
  String get actionSend => 'Enviar';

  @override
  String get actionDetails => 'Detalhes';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionBack => 'Voltar';

  @override
  String get actionPairComputer => 'Parear um computador';

  @override
  String get actionPairAgain => 'Parear novamente';

  @override
  String get actionForgetComputer => 'Esquecer este computador';

  @override
  String get actionForget => 'Esquecer';

  @override
  String get actionRemoveAndPairAgain => 'Remover e parear novamente';

  @override
  String get actionOpenSession => 'Abrir sessão';

  @override
  String get actionCheckAgain => 'Consultar';

  @override
  String get actionOpenSettings => 'Abrir configurações';

  @override
  String get actionTypeWithKeyboard => 'Digitar com o teclado';

  @override
  String get actionEnableNotifications => 'Ativar notificações';

  @override
  String get actionOpenSystemSettings => 'Abrir configurações do sistema';

  @override
  String get statusWorking => 'Trabalhando';

  @override
  String get statusApproval => 'Pede permissão';

  @override
  String get statusInput => 'Resposta';

  @override
  String get statusCompleted => 'Concluído';

  @override
  String get statusAsks => 'Pergunta a você';

  @override
  String get statusFinished => 'Concluído';

  @override
  String get statusError => 'Parou';

  @override
  String get statusPaused => 'Pausada';

  @override
  String get statusOffline => 'Desconhecido';

  @override
  String get stateUnknown => 'Estado desconhecido';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count precisam de você',
      one: '$count precisa de você',
      zero: '$count precisa de você',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'Nenhuma sessão no momento.';

  @override
  String get emptySessionsWillAppear =>
      'As sessões dos seus agentes vão aparecer aqui.';

  @override
  String get replyToSession => 'Responder a uma sessão';

  @override
  String updatedWithTimeState(String time, String state) {
    return 'Atualizado $time · $state';
  }

  @override
  String updatedState(String state) {
    return 'Atualizado · $state';
  }

  @override
  String get reconnectingLower => 'reconectando…';

  @override
  String get connectionClosedLower => 'conexão fechada';

  @override
  String get loadingSessions => 'Carregando sessões…';

  @override
  String get semanticBrandSettings => 'Totum: configurações';

  @override
  String get semanticSettings => 'Configurações';

  @override
  String get semanticNewTask => 'Nova tarefa';

  @override
  String get semanticRetryConnection => 'Tentar a conexão novamente';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitações precisam de você',
      one: '$count solicitação precisa de você',
    );
    return 'Configurações. $_temp0';
  }

  @override
  String get semanticNext => 'Próxima';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. Atualizado $updated';
  }

  @override
  String get semanticCloseSheet => 'Fechar';

  @override
  String get semanticCloseDetails => 'Fechar detalhes';

  @override
  String get semanticBackToCover => 'Voltar à Cover';

  @override
  String get semanticDictateReply => 'Ditar a resposta';

  @override
  String get semanticSendReply => 'Enviar resposta';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => 'Ocultar detalhes técnicos';

  @override
  String get semanticShowTechnicalDetails => 'Mostrar detalhes técnicos';

  @override
  String get semanticCloseStartNotice => 'Fechar o aviso do início';

  @override
  String semanticMode(String mode) {
    return 'Modo $mode';
  }

  @override
  String get semanticEndListening => 'Encerrar a escuta';

  @override
  String get semanticCancelConfirmation => 'Cancelar confirmação';

  @override
  String get connectionLive => 'Conectado';

  @override
  String get connectionReconnecting => 'Reconectando…';

  @override
  String get connectionConnecting => 'Conectando…';

  @override
  String get connectionUpdating => 'Atualizando…';

  @override
  String get connectionSyncing => 'Sincronizando…';

  @override
  String get connectionClosedLabel => 'Conexão fechada';

  @override
  String get accessRevokedLabel => 'Acesso revogado';

  @override
  String get computerChangedLabel => 'Computador alterado';

  @override
  String get outdatedLabel => 'Precisa atualizar';

  @override
  String get phoneKeysLostLabel => 'Chaves do telefone perdidas';

  @override
  String get noComputerPaired => 'Nenhum computador pareado';

  @override
  String get computerGeneric => 'o computador';

  @override
  String get computerFallbackName => 'Computador';

  @override
  String get computerShortGeneric => 'computador';

  @override
  String unreachableTitle(String computer) {
    return 'Não consigo alcançar $computer.';
  }

  @override
  String get unreachableDetail =>
      'Verifique se o computador está ligado, se o Totum está em execução e se o telefone e o computador estão na mesma rede.';

  @override
  String get unreachableCompactDetail =>
      'Verifique se ele está ligado, com o Totum em execução e na mesma rede.';

  @override
  String get unreachableTipOn => 'O computador está ligado';

  @override
  String get unreachableTipRunning => 'O Totum está em execução';

  @override
  String get unreachableTipNetwork =>
      'O telefone e o computador estão na mesma rede';

  @override
  String get unreachableAwayDetail => 'Está fora de casa? Ative a VPN.';

  @override
  String get unreachableTipVpn =>
      'O telefone está na mesma rede ou com a VPN ativada';

  @override
  String get connectionLiveAway => 'Conectado · pela ponte';

  @override
  String get connectionSearchingAway => 'Procurando o computador fora de casa…';

  @override
  String get awayUnreachableDetail =>
      'A ponte não responde: verifique a internet, ou se o seu servidor está ligado.';

  @override
  String get awayRefusedDetail =>
      'A ponte não reconhece mais este celular: abra o Totum em casa uma vez e ele se renova sozinho.';

  @override
  String get awayMissingDetail =>
      'Fora de casa não responde: o computador está desligado, em repouso ou sem internet.';

  @override
  String get unreachableTipAwake => 'O computador está ativo e com internet';

  @override
  String get unreachableTipAway =>
      'Fora de casa: escolha como no Totum no computador e depois abra o app em casa';

  @override
  String get awayTitle => 'Fora de casa';

  @override
  String awayDetail(String bridge) {
    return 'Se o telefone não está na mesma rede do computador, passa por $bridge, escolhido no computador. Na mesma rede a conexão é direta.';
  }

  @override
  String get awayNeedsComputer =>
      'Para usar fora de casa, escolha como no Totum no computador: Ajustes, “Fora de casa”. Depois abra o app aqui, em casa.';

  @override
  String get awayTest => 'Testar a conexão fora de casa';

  @override
  String get awayTry => 'Testar';

  @override
  String get awayTestHint => 'Procura o computador sem usar a rede de casa.';

  @override
  String get awayTesting => 'Procurando o computador… pode levar um minuto.';

  @override
  String awayTestWorks(int seconds) {
    return 'Funciona: conectado em $seconds s.';
  }

  @override
  String get awayTestMissing =>
      'O computador não responde: verifique se está ativo, com internet e com “Fora de casa” ativado.';

  @override
  String connectionClosedWithComputer(String computer) {
    return 'A conexão com $computer está fechada.';
  }

  @override
  String get connectionClosedGeneric =>
      'A conexão com o computador está fechada.';

  @override
  String get connectionClosedDetail =>
      'O computador enviou dados que esta versão do app não consegue ler. Atualize o app ou o Totum no computador e tente novamente.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer não autoriza mais este telefone.';
  }

  @override
  String get noLongerAuthorizesGeneric =>
      'O computador não autoriza mais este telefone.';

  @override
  String get pairAgainToContinue =>
      'Pareie o telefone novamente para continuar usando.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer mudou de identidade.';
  }

  @override
  String get computerChangedIdentityGeneric =>
      'O computador pareado mudou de identidade.';

  @override
  String get computerChangedDetail =>
      'Pode acontecer depois de reinstalar o Totum. Pareie o telefone novamente.';

  @override
  String get versionIncompatibleTitle => 'Versão incompatível.';

  @override
  String get updateAndRetryDetail =>
      'Atualize o app no telefone ou o Totum no computador e tente novamente.';

  @override
  String get outdatedTipApp => 'Atualizar o app no telefone';

  @override
  String get outdatedTipTotum => 'Atualizar o Totum no computador';

  @override
  String get identityLostTitle => 'As chaves deste telefone foram perdidas.';

  @override
  String get identityLostDetail =>
      'Pode acontecer depois de uma restauração ou apagamento dos dados. Pareie o computador novamente: o pareamento anterior será removido.';

  @override
  String get resyncComputerRestarted =>
      'Computador reiniciado: lista recarregada.';

  @override
  String get resyncPermissionsUpdated =>
      'As permissões deste telefone foram atualizadas.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer entrou em repouso às $time';
  }

  @override
  String get computerAsleepDetail =>
      'Os agentes estão parados até ele despertar. Daqui não dá para despertá-lo.';

  @override
  String get computerDataNotSavedNoSpace =>
      'O Totum foi atualizado no computador e funciona, mas não havia espaço no disco para copiar os dados. Libere espaço: ele tenta de novo na próxima inicialização.';

  @override
  String get computerDataNotSaved =>
      'O Totum foi atualizado no computador e funciona, mas a cópia dos dados falhou. Ele tenta de novo na próxima inicialização.';

  @override
  String get computerLowBattery =>
      'O computador está com pouca bateria: pode entrar em repouso e parar os agentes. Ligue-o na tomada.';

  @override
  String get computerAsleepWhileWorking =>
      'O computador entrou em repouso com um agente trabalhando. Ele continua quando você o despertar.';

  @override
  String get accessNotGranted =>
      'O computador ainda não deu acesso a este telefone. No computador: Totum → Conexões → Editar permissões.';

  @override
  String get resyncHistoryReset => 'Histórico zerado: lista recarregada.';

  @override
  String get resyncIdleTooLong =>
      'Conexão parada por muito tempo: lista recarregada.';

  @override
  String get timeNow => 'agora';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
    );
    return 'há $_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h',
    );
    return 'há $_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d',
    );
    return 'há $_temp0';
  }

  @override
  String get timeOverAWeekAgo => 'há mais de uma semana';

  @override
  String get riskHigh => 'Risco alto';

  @override
  String get riskMedium => 'Risco médio';

  @override
  String get riskLow => 'Risco baixo';

  @override
  String get riskHighLower => 'risco alto';

  @override
  String get riskMediumLower => 'risco médio';

  @override
  String get riskLowLower => 'risco baixo';

  @override
  String get cannotDecideHere =>
      'Você não pode mais decidir daqui: continue no computador.';

  @override
  String get agentNotAwaitingReply =>
      'O agente não está esperando uma resposta agora.';

  @override
  String get workingIndicator => 'Trabalhando…';

  @override
  String get timelineYou => 'Você';

  @override
  String get timelineRequestKind => 'Solicitação';

  @override
  String get timelineResultKind => 'Resultado';

  @override
  String get timelineWarningKind => 'Aviso';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => 'Estado não verificável';

  @override
  String get taskSessionUnreachable => 'Sessão não mais acessível';

  @override
  String get taskSessionCancelled => 'Sessão cancelada';

  @override
  String get taskSessionFailed => 'Sessão encerrada com erros';

  @override
  String get taskSessionEnded => 'Sessão encerrada';

  @override
  String get taskAgentReportedError => 'Interrompida por um erro';

  @override
  String get taskSessionPaused => 'Sessão pausada';

  @override
  String get taskRunning => 'Em execução';

  @override
  String get taskAwaitingApproval => 'Aguardando aprovação';

  @override
  String get taskAwaitingReply => 'Aguardando uma resposta';

  @override
  String get timelineStateUnverifiable => 'Estado não verificável pelo agente';

  @override
  String get timelineSessionRunning => 'Sessão em execução';

  @override
  String get timelineAwaitingDecision => 'Sessão aguardando sua decisão';

  @override
  String get timelineAwaitingReply => 'Sessão aguardando sua resposta';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'Solicitação · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return 'Decisão registrada: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return 'Decisão aplicada: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return 'Decisão não entregue: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return 'Resultado não confirmado: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'Solicitação expirada sem decisão: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'O Totum ainda não está conectado a esta sessão: continue no computador ou reabra a sessão lá';

  @override
  String get capabilityRuntimeUnsupported =>
      'A versão do agente não oferece suporte a esta ação: atualize-o no computador';

  @override
  String get capabilityPreviewOff =>
      'Esta ação não está ativada pelo celular para este agente: faça no computador';

  @override
  String get capabilityNotImplemented =>
      'O agente ainda não permite esta ação pelo celular: faça no computador';

  @override
  String get reasonSessionNotGranted =>
      'Este telefone não tem permissão para esta sessão.';

  @override
  String get reasonCannotReply =>
      'Este telefone não pode responder às perguntas dos agentes.';

  @override
  String get reasonCannotAuthorize =>
      'Este telefone não pode autorizar as ações dos agentes.';

  @override
  String get reasonRiskTooHigh =>
      'Risco alto demais para as permissões deste telefone.';

  @override
  String get reasonAgentNoReplies => 'O agente não aceita respostas daqui.';

  @override
  String get reasonAgentNoDecisions => 'O agente não aceita decisões daqui.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return 'Sem conexão com $computer: reabrindo a conexão, depois você poderá decidir.';
  }

  @override
  String reasonNotConnected(String computer) {
    return 'Sem conexão com $computer: restaure a conexão para decidir.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'Aberta no computador, acompanhada pelo Totum';

  @override
  String get originPrepared => 'Preparada pelo Totum';

  @override
  String get originManaged => 'Iniciada pelo Totum';

  @override
  String get originEnded => 'Iniciada pelo Totum, já encerrada';

  @override
  String get abilityApprove => 'Você pode aprovar e rejeitar.';

  @override
  String get abilityReply => 'Você pode responder a perguntas.';

  @override
  String get abilityOnlyObserve => 'Você só pode observar.';

  @override
  String get abilityOnlyObserveUntilConnected =>
      'Você só pode observar até a conexão voltar.';

  @override
  String get answerOnComputer =>
      'Responda no computador: daqui, por enquanto, você só pode ler a pergunta.';

  @override
  String get abilityNothingAsked =>
      'Não está pedindo nada agora: aqui você vê em que ponto está.';

  @override
  String get sectionResting => 'Outros trabalhos';

  @override
  String get groupNoProject => 'Sem projeto';

  @override
  String activityRead(String target) {
    return 'Lendo $target';
  }

  @override
  String activityEdit(String target) {
    return 'Editando $target';
  }

  @override
  String activityExecute(String target) {
    return 'Executando $target';
  }

  @override
  String activitySearch(String target) {
    return 'Buscando $target';
  }

  @override
  String activityFetch(String target) {
    return 'Consultando $target';
  }

  @override
  String activityDelegate(String target) {
    return 'Passando para outro agente: $target';
  }

  @override
  String get activityRetry => 'O modelo não responde, tentando de novo';

  @override
  String activityOther(String target) {
    return 'Usando $target';
  }

  @override
  String get questionMultiSelect => 'É possível escolher mais de uma resposta.';

  @override
  String get abilityFollow => 'Você pode acompanhar a atividade do agente.';

  @override
  String get infoAgent => 'Agente';

  @override
  String get infoComputer => 'Computador';

  @override
  String get infoProject => 'Projeto';

  @override
  String get infoStatus => 'Estado';

  @override
  String get infoOrigin => 'Origem';

  @override
  String get abilitiesHeader => 'O que você pode fazer daqui';

  @override
  String get technicalDetailsTitle => 'Detalhes técnicos';

  @override
  String get capabilitiesPresent => 'Capacidades disponíveis';

  @override
  String get capabilitiesMissing => 'Capacidades ausentes';

  @override
  String get techSession => 'Sessão';

  @override
  String get techProduct => 'Produto';

  @override
  String get techProject => 'Projeto';

  @override
  String get techMode => 'Modo';

  @override
  String get techState => 'Estado';

  @override
  String get techRevision => 'Revisão';

  @override
  String get techConversation => 'Conversa';

  @override
  String get techExecution => 'Execução';

  @override
  String get techRequest => 'Solicitação';

  @override
  String get techRequestRevision => 'Revisão da solicitação';

  @override
  String get techActionDigest => 'Impressão da ação';

  @override
  String get techRiskBasis => 'Base do risco';

  @override
  String get techNotPresent => 'não presente';

  @override
  String holdToVerb(String verb) {
    return 'Segure para $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'Toque de novo para $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return 'Toque duas vezes para $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return 'Confirmação explícita para $verb';
  }

  @override
  String get semanticActivateAgainToConfirm => 'Ative de novo para confirmar.';

  @override
  String get semanticTwoActivationsHint =>
      'Duas ativações para confirmar: a primeira prepara, a segunda envia.';

  @override
  String semanticHoldHint(String verb) {
    return 'Segure para $verb. Com um leitor de tela, ative duas vezes: a primeira prepara a confirmação, a segunda a envia.';
  }

  @override
  String get alwaysAllow => 'Permitir sempre neste chat';

  @override
  String alwaysAllowFor(String agent) {
    return 'Você aprova este pedido e, enquanto este chat durar, $agent não perguntará mais sobre:';
  }

  @override
  String get verbAlways => 'permitir sempre';

  @override
  String get verbApprove => 'aprovar';

  @override
  String get verbReject => 'rejeitar';

  @override
  String get verbSendReply => 'enviar a resposta';

  @override
  String get sensitiveOperation => 'Operação sensível';

  @override
  String get startConfirmDetail =>
      'O agente trabalha na pasta do projeto com as permissões padrão. A sessão abre no telefone assim que é criada.';

  @override
  String hintNotConnectedToHub(String computer) {
    return 'Sem conexão com $computer: reabrindo a conexão, depois você poderá iniciar.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer não respondeu ao pedido dos projetos.';
  }

  @override
  String get hintLoadingProjects =>
      'Carregando os projetos em que você pode iniciar uma sessão…';

  @override
  String get hintEmptyProjectList =>
      'O Totum ainda não tem um projeto em que um agente possa trabalhar. No computador, abra Totum → Projects e adicione os que ele sugere.';

  @override
  String get hintTruncatedProjectList =>
      'O computador encurtou a lista: alguns projetos não aparecem.';

  @override
  String hintNoProjectForAgent(String agent) {
    return 'Nenhum projeto tem $agent pronto para iniciar.';
  }

  @override
  String get semanticDictateInstruction => 'Ditar a instrução';

  @override
  String get cannotStartNoAction =>
      'Este telefone não pode iniciar sessões. No computador: Totum → Conexões → Editar permissões.';

  @override
  String get cannotStartClassTooLow =>
      'Este telefone não pode iniciar sessões de risco alto, e toda sessão é uma. No computador: Totum → Conexões → Editar permissões.';

  @override
  String get grantPermissionsFromComputer =>
      'No computador: Totum → Conexões → Editar permissões.';

  @override
  String get welcomeSentence =>
      'Aprove, responda aos agentes dos seus computadores e inicie sessões pelo telefone.';

  @override
  String get welcomeStepInstall => 'Instale o Totum no computador';

  @override
  String get welcomeStepPair => 'Pareie este telefone';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get sectionComputer => 'Computador';

  @override
  String get sectionTheme => 'Tema';

  @override
  String get sectionNotifications => 'Notificações';

  @override
  String get sectionVersion => 'Versão';

  @override
  String get versionNoAway =>
      'Falta a conexão fora de casa: só funciona na rede do computador.';

  @override
  String get sectionDevelopment => 'Desenvolvimento';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'Impressão digital $fingerprint';
  }

  @override
  String get techChannelState => 'Estado do canal';

  @override
  String get techNone => 'nenhum';

  @override
  String get techComputerFingerprint => 'Impressão digital do computador';

  @override
  String get techNotAvailable => 'não disponível';

  @override
  String get techPhoneId => 'ID do telefone';

  @override
  String get techUnknownValue => 'desconhecido';

  @override
  String get techPermissions => 'Permissões';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return 'destinos $destinations · classe máxima $maxClass · tipos $kinds · ações $actions';
  }

  @override
  String get techCustody => 'Armazenamento';

  @override
  String get techCustodyUnreadable => 'ilegível';

  @override
  String get techCustodyPaired =>
      'computador pareado, identidade do telefone presente';

  @override
  String get techCustodyIdentityLost => 'identidade do telefone perdida';

  @override
  String get techCustodyReading => 'lendo';

  @override
  String get techChannel => 'Canal';

  @override
  String get techChannelValue =>
      'TLS 1.3 com certificado do computador verificado (pinning)';

  @override
  String get devOnlyInDebug =>
      'Somente em builds de depuração: nunca em builds release.';

  @override
  String get devModeNormal => 'Normal';

  @override
  String get devSimulateRequest => 'Simular nova solicitação';

  @override
  String get devTestUnlock => 'Testar desbloqueio biométrico';

  @override
  String get devUnlockTestReason => 'Teste do desbloqueio biométrico';

  @override
  String get devUnlockSuccess => 'Desbloqueio bem-sucedido';

  @override
  String get devUnlockCancelled => 'Desbloqueio cancelado';

  @override
  String get devUnlockUnavailable => 'Biometria indisponível';

  @override
  String get devUnlockFailed => 'Falha no desbloqueio';

  @override
  String get forgetComputerTitle => 'Esquecer este computador?';

  @override
  String forgetComputerDetail(Object computer) {
    return 'O telefone para de receber as sessões de $computer e esquece as próprias chaves: no próximo pareamento ele vai aparecer como um telefone novo. Para removê-lo também do computador, revogue o telefone em Totum → Conexões.';
  }

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get languageSystem => 'Sistema';

  @override
  String languageSystemInUse(String name) {
    return 'Idioma do sistema: $name';
  }

  @override
  String get languageSystemMissing =>
      'O Totum ainda não está disponível no idioma deste sistema: o inglês é usado.';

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
      'As notificações não estão disponíveis neste telefone.';

  @override
  String get notificationPermissionUnknown => 'Permissão não verificada.';

  @override
  String get notificationNotAskedYet => 'A permissão ainda não foi solicitada.';

  @override
  String get notificationAskedAtFirstPairing =>
      'A permissão é solicitada quando você pareia seu primeiro computador.';

  @override
  String get notificationDeniedForTotum =>
      'As notificações do Totum estão desativadas nas configurações do telefone.';

  @override
  String get notificationAskedWhenPairing =>
      'A permissão é solicitada quando você pareia um computador.';

  @override
  String get notificationAndroidNote =>
      'Com um computador pareado, fica uma notificação fixa, “Totum está conectado ao computador”: ela mantém a conexão aberta enquanto o app está em segundo plano.';

  @override
  String get notificationIosNote =>
      'No iPhone, o aviso só chega enquanto o app ainda está ativo em segundo plano: depois de um tempo o iOS o suspende e, a partir daí, o Totum não pode mais avisar até você reabri-lo.';

  @override
  String get notificationIosClosedNote =>
      'Com o app fechado, o aviso passa pelo serviço do Totum e pela Apple e diz apenas que há novidades: nem de qual agente, nem sobre o quê. Se você desativar os avisos, o serviço não é usado.';

  @override
  String get notificationSettingsFailed =>
      'As configurações do telefone não abrem.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões estão esperando por você',
      one: '$count sessão está esperando por você',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'Solicitações';

  @override
  String get channelRequestsDescription => 'Sessões esperando sua decisão.';

  @override
  String get channelConnectionName => 'Conexão';

  @override
  String get channelConnectionDescription =>
      'A notificação fixa que mantém aberta a conexão com o computador em segundo plano.';

  @override
  String get connectionNotificationBody =>
      'O Totum está conectado ao computador';

  @override
  String get pairingIntro =>
      'Abra o Totum no computador e inicie o pareamento: ele vai mostrar um código para você escanear ou digitar.';

  @override
  String get pairingScanQr => 'Escanear o código QR';

  @override
  String get pairingEnterShortCode => 'Inserir o código curto';

  @override
  String get pairingScanPrompt =>
      'Aponte a câmera para o código QR mostrado pelo computador.';

  @override
  String get pairingManualIntro =>
      'O computador mostra um endereço e um código de seis dígitos.';

  @override
  String get pairingAddressLabel => 'Endereço do computador';

  @override
  String get pairingCodeLabel => 'Código curto';

  @override
  String get pairingStart => 'Iniciar o pareamento';

  @override
  String get pairingVerificationCode => 'Código de verificação';

  @override
  String get pairingCompareCode =>
      'Compare este código com o mostrado pelo computador.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return 'Tentativas usadas: $used de $total.';
  }

  @override
  String get pairingAwaitingComputer => 'Esperando o computador…';

  @override
  String get pairingSendingRequest => 'Enviando a solicitação ao computador…';

  @override
  String get pairingVerifyingComputer => 'Verificando o computador…';

  @override
  String get pairingConfirmOnComputer =>
      'Confirme no computador e aguarde o resultado.';

  @override
  String get pairingInterrupted => 'Pareamento interrompido.';

  @override
  String get pairingConfirmedNotSaved =>
      'O computador confirmou, mas o pareamento não foi salvo: tente novamente.';

  @override
  String get pairingWaitingForComputer =>
      'Pareado, aguardando a confirmação do computador…';

  @override
  String pairingConnectedTo(String computer) {
    return 'Conectado a $computer.';
  }

  @override
  String get pairingFirstContactFailedTitle =>
      'O computador ainda não respondeu.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'O pareamento está salvo. Verifique se $computer está ligado e na mesma rede, então tente de novo.';
  }

  @override
  String get removePreviousPairingTitle => 'Remover o pareamento anterior?';

  @override
  String get pairingIdentityLostDetail =>
      'Para parear o computador de novo, é preciso remover o pareamento anterior: as chaves dele não servem mais.';

  @override
  String get pairingInvalidCode =>
      'O código não é válido: confira no computador.';

  @override
  String get pairingInvalidQr =>
      'O código QR não é válido ou pertence a outro computador.';

  @override
  String get pairingInvalidAddress => 'O endereço do computador não é válido.';

  @override
  String get pairingAskNewCode =>
      'O código não é válido: peça um novo ao computador.';

  @override
  String get pairingExpired =>
      'O código expirou: peça um novo ao computador e tente novamente.';

  @override
  String get pairingCancelled =>
      'O computador cancelou o pareamento. Nenhum computador foi pareado: você pode tentar novamente.';

  @override
  String get pairingAttemptsExhausted =>
      'Tentativas esgotadas: peça um código novo ao computador.';

  @override
  String get pairingInvalidMessage =>
      'O computador enviou uma mensagem inválida: tente o pareamento novamente.';

  @override
  String get pairingUnexpectedMessage =>
      'O computador enviou uma mensagem inesperada: tente o pareamento novamente.';

  @override
  String get pairingUnsupportedSchema =>
      'Versão incompatível: atualize o app ou o Totum no computador.';

  @override
  String get pairingConfirmationFailed =>
      'A confirmação do computador não é válida: tente o pareamento novamente.';

  @override
  String get pairingChannelRejected =>
      'O canal seguro rejeitou uma mensagem: tente o pareamento novamente.';

  @override
  String get pairingInvalidData =>
      'Os dados recebidos do computador não são válidos: tente o pareamento novamente.';

  @override
  String get pairingVerificationMismatch =>
      'O código de verificação não confere: compare com o mostrado pelo computador.';

  @override
  String get pairingOutcomeMismatch =>
      'O resultado do pareamento não pode ser verificado: tente novamente.';

  @override
  String get pairingInvalidState =>
      'O pareamento está em um estado inesperado: tente novamente.';

  @override
  String get pairingChannelUnavailable =>
      'O computador não informou ao telefone como se conectar. Atualize e reabra o Totum no computador e mostre um código novo.';

  @override
  String get pairingConnectionLost =>
      'A conexão com o computador caiu: tente o pareamento novamente.';

  @override
  String get pairingMessageTooLarge =>
      'O computador enviou uma mensagem grande demais: tente o pareamento novamente.';

  @override
  String get pairingUnreachable =>
      'Não dá para alcançar o computador. Verifique se o telefone e o computador estão na mesma rede, por exemplo no mesmo Wi-Fi, e tente novamente.';

  @override
  String get pairingIdentityNewerApp =>
      'Os dados salvos usam uma versão mais recente que este app: atualize-o.';

  @override
  String get pairingIdentityUnreadable =>
      'Não é possível ler os dados salvos neste telefone.';

  @override
  String get pairingFailed => 'O pareamento falhou: tente novamente.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'Este telefone já está pareado com $computer. Revogue-o em Totum → Conexões e tente de novo.';
  }

  @override
  String get messageStartNeedsConfirmationTitle =>
      'Este início exige uma confirmação explícita.';

  @override
  String get messageActionNeedsConfirmationTitle =>
      'Esta ação exige uma confirmação explícita.';

  @override
  String get messageHoldConfirmAction =>
      'Segure o botão de confirmação até o fim.';

  @override
  String get messageRequestChangedTitle =>
      'A solicitação mudou nesse meio tempo.';

  @override
  String get messageRequestChangedAction =>
      'Leia de novo a versão atualizada e decida novamente.';

  @override
  String get messageRequestUpdatedTitle => 'A solicitação foi atualizada.';

  @override
  String get messageRequestUpdatedAction =>
      'Aguarde a atualização e decida novamente.';

  @override
  String get messageAlreadyResolvedTitle => 'Solicitação já encerrada.';

  @override
  String get messageAlreadyResolvedAction =>
      'Ela foi decidida em outro lugar, por exemplo no computador. Não há nada a fazer.';

  @override
  String get messageRequestExpiredTitle => 'Solicitação expirada.';

  @override
  String get messageRequestExpiredAction =>
      'Não dá mais para decidir daqui: veja no computador se ela ainda é necessária.';

  @override
  String get messageStartUnsupportedTitle =>
      'O agente não pode iniciar sessões remotamente.';

  @override
  String get messageActionUnsupportedTitle =>
      'Esta ação não está disponível para esta sessão.';

  @override
  String get messageStartFromComputerAction =>
      'Inicie a sessão pelo computador.';

  @override
  String get messageContinueFromComputerAction => 'Continue pelo computador.';

  @override
  String get messageNoAgentReadyTitle =>
      'Nenhum agente está pronto para iniciar.';

  @override
  String get messageNoAgentReadyAction =>
      'Tente novamente mais tarde ou verifique o agente no computador.';

  @override
  String get messageTargetUnavailableTitle =>
      'Sessão ou solicitação fora do alcance neste momento.';

  @override
  String get messageTargetUnavailableAction =>
      'Tente novamente em instantes; se não voltar, verifique no computador.';

  @override
  String get messageProjectNotListedTitle =>
      'O projeto não está mais na lista do computador.';

  @override
  String get messageProjectNotListedAction =>
      'Reabra “Nova tarefa” para atualizar a lista, ou verifique no computador.';

  @override
  String get messageProductAmbiguousTitle =>
      'Não dá para escolher qual agente iniciar daqui.';

  @override
  String get messageOperationRejectedTitle =>
      'O agente não aceitou a pasta nem a instrução.';

  @override
  String get messageCheckProjectAction =>
      'Verifique o projeto no computador e tente novamente.';

  @override
  String get messageStartRejectedTitle => 'O início não foi aceito.';

  @override
  String get messageStartRejectedAction =>
      'Verifique o agente e o projeto no computador e tente novamente.';

  @override
  String get messageCommandInvalidTitle =>
      'O comando não é válido para esta solicitação.';

  @override
  String get messageCommandInvalidAction =>
      'Leia a solicitação de novo e tente novamente.';

  @override
  String get messageAnotherStartTitle =>
      'Outro início ainda está em andamento.';

  @override
  String get messageAnotherStartAction =>
      'Aguarde o resultado dele e tente novamente.';

  @override
  String get messageTooManyCommandsTitle => 'Comandos demais em sequência.';

  @override
  String get messageWaitAndRetryAction =>
      'Aguarde um instante e tente novamente.';

  @override
  String get messageAgentStartFailedTitle =>
      'O agente não conseguiu iniciar a sessão.';

  @override
  String get messageAgentRejectedTitle => 'O agente não aceitou o comando.';

  @override
  String get messageCheckAgentAction =>
      'Verifique o agente no computador e tente novamente.';

  @override
  String get messageProtocolTitle => 'Versão do protocolo incompatível.';

  @override
  String get messageUpdateAction => 'Atualize o app ou o Totum no computador.';

  @override
  String get messageCannotStartTitle =>
      'Este telefone não pode iniciar sessões.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      'Este telefone não pode decidir ações de risco tão alto.';

  @override
  String get messageAllowStartAction =>
      'No computador: Totum → Conexões → Editar permissões, ou inicie por lá.';

  @override
  String get messageRaiseClassAction =>
      'No computador: Totum → Conexões → Editar permissões, ou decida por lá.';

  @override
  String get messageNoSessionPermissionTitle =>
      'Este telefone não tem permissão para esta sessão.';

  @override
  String get messageNoProjectPermissionTitle =>
      'Este telefone não tem permissão para este projeto.';

  @override
  String get messageNoKindPermissionTitle =>
      'Este telefone não pode lidar com este tipo de solicitação.';

  @override
  String get messageDecisionsSuspendedTitle =>
      'As decisões remotas estão suspensas para este agente.';

  @override
  String get messageDecideFromComputerAction => 'Decida pelo computador.';

  @override
  String get messageNoPermissionTitle =>
      'Este telefone não tem permissão para fazer isso.';

  @override
  String get messageDecisionAppliedTitle => 'Decisão aplicada.';

  @override
  String get messageCommandCancelledTitle => 'Comando cancelado.';

  @override
  String get messageNoEffectDecideAgainAction =>
      'Ele não teve efeito: se for preciso, decida novamente.';

  @override
  String get messageOutcomeUnknownTitle => 'Resultado não confirmado.';

  @override
  String get messageCommandExpiredTitle => 'Comando expirado.';

  @override
  String get messageAgentCouldNotApplyTitle =>
      'O agente não conseguiu aplicar a decisão.';

  @override
  String get messageComputerRejectedTitle => 'O computador rejeitou o comando.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'Tente novamente; se continuar rejeitado, verifique as permissões no computador.';

  @override
  String get messageStartSentTitle => 'Início enviado…';

  @override
  String get messageCommandSentTitle => 'Comando enviado…';

  @override
  String get messageStartRegisteredTitle =>
      'Início registrado pelo computador…';

  @override
  String get messageCommandRegisteredTitle =>
      'Comando registrado pelo computador…';

  @override
  String get messageAgentCreatingSessionTitle =>
      'O agente está criando a sessão…';

  @override
  String get messageDecisionDeliveredTitle => 'Entregue ao agente.';

  @override
  String get messageCommandDeliveredTitle => 'Comando entregue ao agente…';

  @override
  String get messageSessionStartedTitle => 'Sessão iniciada.';

  @override
  String get messageStartCancelledTitle => 'Início cancelado.';

  @override
  String get messageStartExpiredTitle => 'Início expirado.';

  @override
  String get messageAgentFailedTitle => 'Operação falhou no agente.';

  @override
  String get messageStartRejectedByComputerTitle =>
      'Início rejeitado pelo computador.';

  @override
  String get messageCommandRejectedByComputerTitle =>
      'Comando rejeitado pelo computador.';

  @override
  String get outcomeAgentNoAckCap => 'O agente não confirmou o resultado';

  @override
  String get outcomeConnectionLostCap => 'A conexão com o agente caiu';

  @override
  String get outcomeNoSignCap => 'O agente não deu sinal antes do prazo';

  @override
  String get outcomeUnverifiableCap => 'O resultado não pode ser verificado';

  @override
  String get outcomeAgentNoAck => 'o agente não confirmou o resultado';

  @override
  String get outcomeConnectionLost => 'a conexão com o agente caiu';

  @override
  String get outcomeNoSign => 'o agente não deu sinal antes do prazo';

  @override
  String get outcomeUnverifiable => 'o resultado não pode ser verificado';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause, mas consta uma sessão criada: verifique-a no computador antes de tentar de novo, ela pode já estar trabalhando.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return 'Não presuma sucesso nem falha: $reason, verifique no computador antes de tentar de novo.';
  }

  @override
  String get messageSessionWillAppearAction =>
      'Ela aparece na lista em instantes: se você não a vir, reabra o app.';

  @override
  String get messageStartFailedWithSessionTitle =>
      'Início falhou: a sessão existe, mas não começou a rodar.';

  @override
  String get messageCheckSessionAction =>
      'Verifique-a no computador antes de tentar de novo.';

  @override
  String get messageStartFailedNoSessionTitle =>
      'Início falhou: nenhuma sessão foi criada.';

  @override
  String get messageStartOutcomeUnknownTitle =>
      'Resultado do início não confirmado.';

  @override
  String get messageComputerRestartedAction =>
      'O Totum no computador reiniciou antes de entregá-lo. Nenhuma sessão foi criada: tente novamente.';

  @override
  String get messageNotTakenInChargeAction =>
      'O computador não o assumiu a tempo. Nenhuma sessão foi criada: tente novamente.';

  @override
  String get messageComputerRejectedStartTitle =>
      'O computador rejeitou o início.';

  @override
  String get messageNoConnectionTitle => 'Sem conexão com o computador.';

  @override
  String get messageCommandNotSentAction =>
      'O comando não saiu: tente novamente quando a conexão voltar.';

  @override
  String get messageSendFailedTitle => 'Falha no envio.';

  @override
  String get messageSendFailedAction =>
      'O resultado não é conhecido: na reconexão, o app pergunta ao computador antes de reenviar.';

  @override
  String get messageStartNotSentAction =>
      'O início não saiu: tente novamente quando a conexão voltar.';

  @override
  String get messageExpiredInQueueTitle =>
      'Comando expirado antes de ser enviado.';

  @override
  String get messageNeverSentAction =>
      'Ele nunca foi enviado: se for preciso, decida novamente.';

  @override
  String get messageDiscardedTitle => 'O app descartou o comando.';

  @override
  String get messageDiscardedAction =>
      'Algo no comando não é válido. Tente novamente; se acontecer de novo, atualize o app.';

  @override
  String get messageUnlockUnavailableTitle =>
      'Desbloqueio biométrico indisponível.';

  @override
  String get messageUnlockDecideAction =>
      'Configure a impressão digital ou o rosto no telefone, ou decida pelo computador. A decisão não saiu.';

  @override
  String get messageUnlockStartAction =>
      'Configure a impressão digital ou o rosto no telefone, ou inicie a sessão pelo computador. O início não saiu.';

  @override
  String get messageRequestClosedTitle =>
      'Esta solicitação não está mais aberta.';

  @override
  String get messageNothingToDecideAction =>
      'Não há nada a decidir: veja no computador se ela ainda é necessária.';

  @override
  String get messageAgentNotWaitingTitle =>
      'O agente não está mais esperando uma resposta.';

  @override
  String get messageNothingToSendAction => 'Não há nada a enviar.';

  @override
  String get messageReplyFromComputerAction => 'Responda pelo computador.';

  @override
  String get messageStartInProgressTitle => 'Um início já está em andamento.';

  @override
  String get messageWaitOutcomeAction =>
      'Aguarde o resultado dele antes de iniciar outro.';

  @override
  String get messageStartExpiredNoReceiptTitle => 'Início expirado sem recibo.';

  @override
  String get messageStoppedFollowingAction =>
      'O cliente parou de acompanhá-lo. Sem reenvio, sem sessão confirmada: verifique no computador.';

  @override
  String get messageStartNotRegisteredTitle =>
      'Início expirado e não registrado pelo computador.';

  @override
  String get messageNoSessionRetryAction =>
      'Nenhuma sessão foi criada: tente novamente.';

  @override
  String get messageStartLateTitle => 'Início não confirmado.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '$seconds segundo',
    );
    return 'Nenhum resultado em $_temp0: o início não está confirmado. Consulte de novo ou verifique no computador.';
  }

  @override
  String get sessionStartedToast => 'Sessão iniciada: toque aqui para abri-la.';

  @override
  String get biometricConfirmReason => 'Confirme que é você';

  @override
  String get dictationOnDeviceNotice =>
      'O ditado acontece neste telefone: o áudio não sai do dispositivo.';

  @override
  String get dictationServiceNotice =>
      'O ditado usa o serviço de voz do telefone, que pode enviar o áudio para a Apple ou o Google.';

  @override
  String get dictationAskServiceTitle =>
      'Este telefone não consegue ditar sozinho';

  @override
  String get dictationAskServiceAction =>
      'Você pode usar o serviço de voz dele: o áudio pode chegar à Apple ou ao Google.';

  @override
  String get dictationUseService => 'Usar o serviço de voz';

  @override
  String get dictationServiceSettingNote =>
      'Só é necessário quando o telefone não consegue ditar sozinho. O áudio pode chegar à Apple ou ao Google.';

  @override
  String get dictationNoMicrophoneTitle => 'O Totum não pode usar o microfone.';

  @override
  String get dictationNoMicrophoneAction =>
      'Para ditar, permita o microfone para o Totum nas configurações do telefone (no iPhone, também o reconhecimento de fala) e tente novamente.';

  @override
  String get dictationNoServiceTitle =>
      'O reconhecimento de voz do telefone não está disponível.';

  @override
  String get dictationNoServiceAction =>
      'Não dá para ditar por este telefone agora: escreva o que você quer dizer com o teclado.';

  @override
  String get dictationNoSpeechTitle => 'Não ouvi você.';

  @override
  String get dictationNoSpeechAction =>
      'Chegue mais perto do microfone e dite de novo.';

  @override
  String get dictationNetworkTitle => 'O serviço de voz não respondeu.';

  @override
  String get dictationNetworkAction => 'Verifique a conexão e dite de novo.';

  @override
  String get dictationAudioTitle => 'O microfone não está disponível.';

  @override
  String get dictationAudioAction =>
      'Talvez outro app esteja usando: feche-o e dite de novo.';

  @override
  String get dictationBusyTitle => 'O serviço de voz está ocupado.';

  @override
  String get dictationBusyAction => 'Aguarde um instante e dite de novo.';

  @override
  String get dictationLanguageTitle =>
      'O idioma não está disponível para o ditado.';

  @override
  String get dictationLanguageAction =>
      'Adicione o idioma nas configurações do telefone, ou escreva com o teclado.';

  @override
  String get dictationDisabledTitle =>
      'O reconhecimento de voz está desativado.';

  @override
  String get dictationDisabledAction =>
      'Ative-o nas configurações do telefone, ou escreva com o teclado.';

  @override
  String get dictationListenFailedTitle => 'A escuta não começou.';

  @override
  String get dictationListenFailedAction =>
      'Dite de novo; se não começar, feche e reabra o app.';

  @override
  String get dictationInterruptedTitle => 'O ditado foi interrompido.';

  @override
  String get dictationInterruptedAction =>
      'Dite de novo; se continuar acontecendo, escreva com o teclado.';

  @override
  String get voicePreparingMicrophone => 'Preparando o microfone…';

  @override
  String get voiceListeningPrompt => 'Estou ouvindo: pode falar.';

  @override
  String get voiceListeningOrAsk =>
      'Estou ouvindo: diga o que você precisa, ou pergunte “o que o Codex está fazendo?”';

  @override
  String get voiceSettingsFailed =>
      'Não consigo abrir as configurações: abra-as pelo telefone.';

  @override
  String get permissionCamera =>
      'A câmera serve para ler o código QR de pareamento.';

  @override
  String get permissionFaceId =>
      'O Face ID serve para desbloquear o Totum neste dispositivo.';

  @override
  String get permissionLocalNetwork =>
      'O Totum usa a rede local para se conectar ao computador que executa o daemon.';

  @override
  String get permissionMicrophone =>
      'O microfone serve para ditar ao Totum suas respostas aos agentes e as instruções das novas tarefas.';

  @override
  String get permissionSpeechRecognition =>
      'O reconhecimento de voz do telefone transforma em texto o que você dita para os agentes. Quando o telefone permite, sua voz não sai do dispositivo.';

  @override
  String get requestChanged =>
      'A solicitação mudou: leia de novo antes de decidir.';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get timelineTitle => 'Histórico';

  @override
  String failureUnknown(String agent) {
    return '$agent não disse o motivo: veja no computador.';
  }

  @override
  String get fullMessageLoading => 'Carregando a resposta completa…';

  @override
  String get fullMessageMissing =>
      'Falta aqui a parte central: a resposta completa está no computador.';

  @override
  String get conversationLoading => 'Carregando as mensagens anteriores…';

  @override
  String get conversationMissing =>
      'Não consigo ler as mensagens anteriores agora.';

  @override
  String get conversationPartial =>
      'O agente resumiu o que veio antes: essas mensagens não podem mais ser lidas daqui.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent pede uma autorização';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent espera uma resposta';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent terminou';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent parou por causa de um erro';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Novidades de $count sessões',
      one: 'Novidades de $count sessão',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return 'Selecionada. $row';
  }

  @override
  String get actionInterrupt => 'Parar';

  @override
  String get verbInterrupt => 'interromper';

  @override
  String get verbSendInstruction => 'enviar a instrução';

  @override
  String interruptTitle(String agent) {
    return 'Interromper $agent?';
  }

  @override
  String get interruptDetail =>
      'O trabalho em andamento para onde está. O que já foi feito permanece.';

  @override
  String get answerAllFirst => 'Responda primeiro a todas as perguntas.';

  @override
  String get answerOther => 'Escreva outra resposta…';

  @override
  String get decideFirst => 'Primeiro aprove ou recuse a solicitação aberta.';

  @override
  String get abilityInstruct => 'Você pode dar uma instrução a ele.';

  @override
  String get abilityInterrupt => 'Você pode interrompê-lo.';

  @override
  String suggestToAgent(String agent) {
    return 'Sugerir a $agent';
  }

  @override
  String suggestWhenFinished(String agent) {
    return 'Disponível quando $agent terminar a próxima resposta.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return 'A sugestão está a caminho: estou esperando $agent retomá-la.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent a lê como uma sugestão sua, não como uma permissão. O que já está permitido no computador pode ser feito na hora.';
  }

  @override
  String autonomyEdits(String agent) {
    return 'No último sinal, $agent modificava arquivos sem perguntar.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return 'No último sinal, $agent estava em modo automático: pode agir sem perguntar.';
  }

  @override
  String autonomyEverything(String agent) {
    return 'No último sinal, $agent não pedia nenhuma permissão: pode fazer tudo sem perguntar.';
  }

  @override
  String get suggestionSentTitle => 'Sugestão enviada';

  @override
  String suggestionResumedTitle(String agent) {
    return 'Retomada por $agent';
  }

  @override
  String get suggestionNotDeliveredTitle => 'Sugestão não entregue';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent não a recebeu e nada fica na fila. Você pode escrevê-la de novo.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return 'Enviada, mas não sei se $agent a retomou';
  }

  @override
  String get suggestionUnsureAction => 'Veja a sessão antes de enviar de novo.';

  @override
  String get verbSendSuggestion => 'enviar a sugestão';

  @override
  String get abilitySuggest =>
      'Você pode enviar uma sugestão quando ele terminar de responder.';

  @override
  String get reasonSessionGone =>
      'O Totum não vê mais esta sessão. Reabra-a no computador para continuar.';

  @override
  String get nothingToInterrupt =>
      'Já terminou: não há mais nada para interromper.';

  @override
  String get sessionMissing =>
      'O Totum não vê mais esta sessão. Se ainda estiver aberta no computador, você a encontra na lista.';

  @override
  String get backToList => 'Voltar à lista';

  @override
  String get pairingWrongCode =>
      'O código não confere. Mostre um novo no computador e digite esse.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent ainda está trabalhando: a mensagem não foi enviada.';
  }

  @override
  String get messageAgentBusyAction =>
      'Envie de novo quando terminar, ou interrompa.';

  @override
  String agentWaits(String agent) {
    return '$agent espera por você';
  }

  @override
  String get actionHandOff => 'Delegar';

  @override
  String get readWhole => 'Ler tudo';

  @override
  String get onlyRefuse =>
      'Não é possível mostrar este comando inteiro com certeza: é longo demais ou contém caracteres que não se veem. Daqui você só pode recusá-lo; para aprová-lo, use o computador.';

  @override
  String get secretsCovered => 'Os segredos aparecem como •••.';

  @override
  String get wantsPermission => 'Pede permissão para isto';

  @override
  String get actionShowAll => 'Mostrar tudo';

  @override
  String writeWhenFinished(String agent) {
    return '$agent está trabalhando: você poderá escrever quando terminar.';
  }

  @override
  String get handOffTitle => 'Do que você precisa?';

  @override
  String get handOffHint =>
      'Diga com suas palavras. Por exemplo: um app para reservar mesas no meu restaurante';

  @override
  String get handOffWho => 'Quem vai fazer?';

  @override
  String get handOffWhere => 'Onde vai trabalhar?';

  @override
  String handOffTo(String agent) {
    return 'Entregar a $agent';
  }

  @override
  String othersCount(int count) {
    return 'Mais $count';
  }

  @override
  String allCount(int count) {
    return 'Todos ($count)';
  }

  @override
  String get searchHint => 'Buscar';

  @override
  String get searchNothing => 'Nenhum resultado.';

  @override
  String get searchWorks => 'Buscar um trabalho';

  @override
  String get searchRecent => 'Recentes';

  @override
  String searchNoWorks(String words) {
    return 'Nenhum trabalho com “$words”';
  }

  @override
  String get passOn => 'Passar para outro agente';

  @override
  String passOnIntro(String agent) {
    return 'Parta desta resposta de $agent:';
  }

  @override
  String get interruptedWork =>
      'Parou no meio: o programa fechou enquanto trabalhava.';

  @override
  String get interruptedResume =>
      'Parou no meio: o programa fechou enquanto trabalhava. Escreva para continuar daqui.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent não pode receber a mensagem agora: ela não foi enviada.';
  }

  @override
  String get messageNotTakenAction =>
      'Se a conversa estiver aberta no computador, feche-a lá e tente de novo.';

  @override
  String queuedWaiting(String agent) {
    return 'Em espera: segue sozinha assim que $agent terminar.';
  }

  @override
  String get mayNeedYou => 'Talvez espere uma resposta sua no computador';

  @override
  String get queuedWithdraw => 'Cancelar a mensagem';

  @override
  String get queuedLost =>
      'Sua mensagem não foi enviada: o trabalho parou antes.';

  @override
  String queuedTooLate(String agent) {
    return 'Tarde demais: $agent já a recebeu.';
  }

  @override
  String get queuedWithdrawn => 'Mensagem cancelada.';

  @override
  String get filterAgent => 'Agente';

  @override
  String get filterStage => 'Em que ponto está';

  @override
  String get filterProject => 'Projeto';

  @override
  String get filterOrder => 'Ordem';

  @override
  String get orderRecent => 'Mais recentes';

  @override
  String get orderWaiting => 'Quem espera você';

  @override
  String get phaseWaiting => 'Esperam você';

  @override
  String get phaseWorking => 'Trabalhando';

  @override
  String get phaseDone => 'Concluídos';

  @override
  String get phaseStopped => 'Parados';

  @override
  String get filterClear => 'Limpar';

  @override
  String get filterNothing => 'Nenhum trabalho com esses filtros.';

  @override
  String get filterApprovals => 'Para aprovar';

  @override
  String get filterQuestions => 'Perguntas';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabalhos',
      one: '$count trabalho',
      zero: '$count trabalhos',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count trabalhos',
      one: 'Mostrar $count trabalho',
      zero: 'Mostrar $count trabalhos',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count trabalhos esperam você',
      one: 'Mais $count trabalho espera você',
      zero: 'Mais $count trabalhos esperam você',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'Agentes';

  @override
  String get sectionSecurity => 'Segurança';

  @override
  String get sectionVoice => 'Voz';

  @override
  String get sectionLook => 'Aparência';

  @override
  String get sectionInfo => 'Informações';

  @override
  String get forgetComputerHint => 'Apaga a conexão e as chaves';

  @override
  String get tellAuthorization => 'Pede uma permissão';

  @override
  String get tellAnswer => 'Faz uma pergunta a você';

  @override
  String get tellFinished => 'Terminou';

  @override
  String get tellFailed => 'Para por causa de um erro';

  @override
  String get quietNights => 'Silêncio das 22h às 8h';

  @override
  String get quietNightsHint => 'Só chegam as permissões';

  @override
  String get confirmPermissions => 'Aprovar uma permissão';

  @override
  String get confirmIfRisky => 'Digital se for arriscado';

  @override
  String get confirmAlways => 'Sempre digital';

  @override
  String get confirmSends => 'Responder e delegar';

  @override
  String get sendsStart => 'Um toque, digital para delegar';

  @override
  String get sendsNone => 'Um toque para tudo';

  @override
  String get sendsAll => 'Digital para tudo';

  @override
  String get lockApp => 'Bloquear o app';

  @override
  String get lockAppHint => 'Digital ou rosto a cada abertura';

  @override
  String get proofUnavailable =>
      'Para esta escolha, configure antes a digital ou o rosto no telefone.';

  @override
  String get dictationLanguage => 'Idioma do ditado';

  @override
  String get likeTheApp => 'Igual ao app';

  @override
  String get appLanguageLabel => 'Idioma do app';

  @override
  String get accentLabel => 'Cor dos botões';

  @override
  String get accentLime => 'Verde Totum';

  @override
  String get accentBlue => 'Azul';

  @override
  String get accentViolet => 'Violeta';

  @override
  String get accentMint => 'Menta';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentPink => 'Rosa';

  @override
  String get accentNeutral => 'Neutro';

  @override
  String get agentShowWorks => 'Ver as tarefas dele';

  @override
  String get agentSymbol => 'Símbolo';

  @override
  String get agentColor => 'Cor';

  @override
  String get agentOwnLogo => 'Logo próprio';

  @override
  String get agentLookNote =>
      'Valem em todo lugar onde o agente aparece, também na tela externa.';

  @override
  String get signTerminal => 'Terminal';

  @override
  String get signCode => 'Código';

  @override
  String get signBinary => 'Zeros e uns';

  @override
  String get signCursor => 'Cursor de texto';

  @override
  String get signBranch => 'Ramificação';

  @override
  String get signCircuits => 'Circuitos';

  @override
  String get signBraces => 'Chaves';

  @override
  String get signLaptop => 'Notebook';

  @override
  String get signRobot => 'Robô';

  @override
  String get signChip => 'Chip';

  @override
  String get signAt => 'Arroba';

  @override
  String get signNetwork => 'Rede';

  @override
  String get signDialog => 'Diálogo';

  @override
  String get signFile => 'Arquivo';

  @override
  String get signFolder => 'Pasta';

  @override
  String get signWindow => 'Janela';

  @override
  String get signColumns => 'Dois painéis';

  @override
  String get signPullRequest => 'Proposta';

  @override
  String get signMerge => 'Mesclagem';

  @override
  String get signSearch => 'Busca';

  @override
  String get signBrackets => 'Colchetes';

  @override
  String get signRegex => 'Ponto e asterisco';

  @override
  String get signHash => 'Cerquilha';

  @override
  String get signBug => 'Bug';

  @override
  String get signPackage => 'Pacote';

  @override
  String get signWorkflow => 'Processo';

  @override
  String get signBlocks => 'Módulos';

  @override
  String get signKeyboard => 'Teclado';

  @override
  String get signMouse => 'Mouse';

  @override
  String get signDatabase => 'Banco de dados';

  @override
  String get signServer => 'Servidor';

  @override
  String get signCloud => 'Nuvem';

  @override
  String get signWifi => 'Wi-Fi';

  @override
  String get signPlug => 'Tomada';

  @override
  String get signKey => 'Chave';

  @override
  String get signMonitor => 'Monitor';

  @override
  String get signPhone => 'Celular';

  @override
  String get signDisk => 'Disco';

  @override
  String get signRouter => 'Roteador';

  @override
  String get signGamepad => 'Controle';

  @override
  String get signBolt => 'Raio';

  @override
  String get signCompare => 'Par';

  @override
  String get agentLookReset => 'Restaurar original';

  @override
  String get tintOrange => 'Laranja';

  @override
  String get tintBrown => 'Marrom';

  @override
  String get tintOlive => 'Oliva';

  @override
  String get tintGreen => 'Verde';

  @override
  String get tintTeal => 'Verde-azulado';

  @override
  String get tintSky => 'Azul-celeste';

  @override
  String get tintIndigo => 'Índigo';

  @override
  String get agentPicture => 'Sua própria imagem';

  @override
  String get agentPictureNote =>
      'Use no lugar do símbolo. Ela fica neste celular.';

  @override
  String get agentPicturePick => 'Escolher';

  @override
  String get agentPictureChange => 'Trocar';

  @override
  String get agentPictureFailed =>
      'Não consegui usar esta imagem. Tente outra.';

  @override
  String get textSizeLabel => 'Tamanho do texto';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeLargest => 'Máximo';

  @override
  String get privacyTitle => 'Privacidade';

  @override
  String get privacyNote =>
      'As conversas ficam no computador. Aqui ficam só as mensagens à espera de envio, criptografadas, por no máximo 12 horas. As notificações dizem só qual agente.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyRead => 'Ler';

  @override
  String get licenseTitle => 'Licença';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. Software livre sob a GNU Affero General Public License, versão 3, sem nenhuma garantia. Código: $source';
  }

  @override
  String get lockedTitle => 'O Totum está bloqueado';

  @override
  String get actionUnlock => 'Desbloquear';

  @override
  String get lockedHelp => 'Use a digital ou o rosto configurado no telefone.';

  @override
  String get actionLater => 'Mais tarde';

  @override
  String get laterHint => 'Segure para um lembrete';

  @override
  String get actionLeave => 'Não responder';

  @override
  String get actionAwait => 'Voltar para os que esperam';

  @override
  String get statusUnanswered => 'Sem resposta';

  @override
  String get leftUnanswered => 'Não espera mais você';

  @override
  String get leaveHint =>
      'Nada é enviado ao agente. Ele volta só se escrever algo novo.';

  @override
  String get leftHint =>
      'Volta só se escrever algo novo. Você ainda pode responder.';

  @override
  String get actionUndo => 'Desfazer';

  @override
  String get actionBackToList => 'Voltar à lista';

  @override
  String get statusSetAside => 'Deixado de lado';

  @override
  String statusReminder(String time) {
    return 'Lembrete às $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'Lembrete amanhã às $time';
  }

  @override
  String get backWaiting => 'De volta entre os que esperam você';

  @override
  String get actionRemindMe => 'Lembrar';

  @override
  String reminderSet(String time) {
    return 'Lembro você às $time';
  }

  @override
  String reminderSetTomorrow(String time) {
    return 'Lembro você amanhã às $time';
  }

  @override
  String get remindTitle => 'Quando devo lembrar você?';

  @override
  String get remindQuarter => 'Em 15 minutos';

  @override
  String get remindHour => 'Em uma hora';

  @override
  String get remindTonight => 'Hoje à noite';

  @override
  String get remindThreeHours => 'Em 3 horas';

  @override
  String get remindMorning => 'Hoje de manhã';

  @override
  String get remindTomorrow => 'Amanhã de manhã';

  @override
  String remindAt(String time) {
    return 'às $time';
  }

  @override
  String get remindNoNotices =>
      'As notificações do telefone estão desativadas: o lembrete só aparecerá no Totum.';

  @override
  String reminderBody(String agent) {
    return 'Lembrete: retome o trabalho com $agent';
  }

  @override
  String get newProject => 'Projeto novo';

  @override
  String get newProjectName => 'Nome do projeto';

  @override
  String get newProjectHint => 'Ex.: Lista de compras';

  @override
  String get newProjectNotApproved =>
      'Ainda não há pasta para os projetos novos.';

  @override
  String get newProjectCreating => 'Criando o projeto no computador…';

  @override
  String get newProjectOnComputerAction =>
      'Escolha-a uma vez no computador: Totum → Projects.';

  @override
  String get newProjectDenied => 'Este telefone não pode criar projetos.';

  @override
  String get newProjectFolderMissing =>
      'A pasta dos projetos novos não existe mais.';

  @override
  String get newProjectInvalidName => 'Este nome não serve para uma pasta.';

  @override
  String get newProjectInvalidNameAction =>
      'Tente com letras, números e espaços.';

  @override
  String get newProjectNameTaken => 'Já existe uma pasta com este nome.';

  @override
  String get newProjectNameTakenAction =>
      'Escolha outro nome, ou esse projeto na lista.';

  @override
  String get newProjectTooMany => 'A lista de projetos está cheia.';

  @override
  String get newProjectTooManyAction =>
      'Remova alguns no computador: Totum → Projects.';

  @override
  String get newProjectFailed => 'O computador não conseguiu criar a pasta.';

  @override
  String get newProjectFailedAction => 'Tente de novo ou escolha outro nome.';

  @override
  String get newProjectUnknown =>
      'O computador não respondeu: não sei se o projeto existe.';

  @override
  String get newProjectUnknownAction =>
      'Nenhum trabalho foi iniciado. Veja a lista antes de tentar de novo.';

  @override
  String get messageFolderNotSeenTitle =>
      'Este agente não pode trabalhar nessa pasta.';

  @override
  String get messageFolderNotSeenAction =>
      'Escolha outro agente ou outro projeto.';

  @override
  String get reopenToSee =>
      'Se esta conversa estiver aberta no computador, abra-a de novo lá para ver o que você escreve aqui.';

  @override
  String get statusBackground => 'Trabalhando em segundo plano';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Restam $count tarefas em andamento: quando terminarem, o trabalho continua sozinho. Enquanto isso, você pode escrever.',
      one:
          'Resta uma tarefa em andamento: quando terminar, o trabalho continua sozinho. Enquanto isso, você pode escrever.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay =>
      'Se for um programa deixado ligado de propósito, como um servidor, o trabalho já terminou.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas, como servidores, continuam ligados.',
      one: 'Um programa, como um servidor, continua ligado.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent vai continuar sozinho no horário que definiu.';
  }

  @override
  String passageStays(String agent) {
    return 'Ela também continua no app $agent. No computador, espere terminar antes de escrever lá.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent não a mostra também no próprio app: ela continua só no Totum.';
  }

  @override
  String modeFullAccess(String agent) {
    return 'No computador, $agent tem acesso total: esse modo não passa para o Totum.';
  }

  @override
  String get interruptThereDetail =>
      'O trabalho em andamento para onde está, também na janela do computador. O que já foi feito permanece.';

  @override
  String passageLeaves(String agent) {
    return 'Você não poderá mais usá-la no app $agent do celular: para tê-la lá de novo, reabra-a no app do computador e ligue outra vez o controle remoto.';
  }

  @override
  String get modeOnComputer => 'Modo: o do computador';

  @override
  String modeTitle(String agent) {
    return 'Quanto $agent pode fazer sem perguntar a você?';
  }

  @override
  String get queuedHeld => 'Já há uma mensagem em espera';

  @override
  String modeNow(String mode) {
    return 'Modo: $mode';
  }

  @override
  String get modePlans => 'Só planos';

  @override
  String get modePlansDetail => 'Prepara um plano e não muda nada.';

  @override
  String get modeAsks => 'Pergunta antes';

  @override
  String get modeAsksDetail => 'Pede permissões como sempre.';

  @override
  String get modeEdits => 'Edita arquivos';

  @override
  String get modeEditsDetail =>
      'Edita arquivos sem perguntar; para o resto pergunta.';

  @override
  String get modeAutomatic => 'Automático';

  @override
  String get modeAutomaticDetail =>
      'Segue sozinho e pergunta o que parece arriscado.';

  @override
  String get modeOther => 'Outro';

  @override
  String get modeCodexEdits => 'Pedir aprovação';

  @override
  String get modeCodexEditsDetail =>
      'Escreve na pasta do trabalho sem perguntar; para o resto pergunta.';

  @override
  String get modeCodexAsks => 'Pergunta antes de cada alteração';

  @override
  String get modeCodexAsksDetail =>
      'Lê sozinho; pergunta antes de alterar arquivos.';

  @override
  String get modeUnknown => 'Modo: não reconhecido';

  @override
  String get queuedTakeBack => 'Recuperar o texto';

  @override
  String get modeFull => 'Acesso total';

  @override
  String get modeUncertain =>
      'Não sei com certeza qual modo ela tinha no computador: por prudência, uso o mais restrito.';

  @override
  String get modeUnreadable => 'Não reconheço o modo escolhido no computador.';

  @override
  String get modeUnreadableChoose =>
      'Escolha um aqui ou escreva pelo computador.';

  @override
  String get modeUnreadableElsewhere => 'Escreva pelo computador.';

  @override
  String modeLowered(String agent) {
    return 'No computador, $agent não pedia nenhuma permissão. Esse modo não passa para o Totum: agora pergunta.';
  }

  @override
  String get modeWider =>
      'Para deixar fazer mais é preciso sua digital ou seu rosto.';

  @override
  String get passageGo => 'Continuar no Totum';

  @override
  String get passageWait => 'Deixar em espera';

  @override
  String get passageReady =>
      'Aberta no seu computador. Se você escrever, ela se fecha lá e continua aqui: é a mesma conversa.';

  @override
  String get passageFirstTime =>
      'Enquanto você a usa daqui, não escreva lá também. Quando você a reabre no computador, o Totum a libera.';

  @override
  String passageBusy(String agent) {
    return 'Segue assim que $agent terminar no computador.';
  }

  @override
  String get passageOpen =>
      'Aberta no seu computador: a mensagem segue sozinha assim que puder. Enquanto ficar aberta lá, talvez seja preciso dar permissões ou interromper no computador.';

  @override
  String get passageWaiting =>
      'Em espera: segue sozinha assim que você fechar esta conversa no computador.';

  @override
  String passageFollowed(String agent) {
    return 'Aberta no app $agent: escreva lá. Daqui você acompanha e responde às permissões.';
  }

  @override
  String openOtherApp(String agent) {
    return 'Abrir $agent';
  }

  @override
  String get passageLost =>
      'Sua mensagem não foi enviada. Se ainda precisar, envie de novo.';

  @override
  String get passageFailedTitle => 'Não passou para o Totum';

  @override
  String get passageFailedAction =>
      'A conversa continua aberta no seu computador, como estava. A mensagem voltou ao campo: tente de novo ou feche a conversa lá.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent vai ler como uma sugestão: não vale como o seu sim.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent sugere como continuar';
  }

  @override
  String get nextStepPick =>
      'Toque em uma para colocá-la na mensagem: você a relê antes de enviar.';

  @override
  String get nextStepElsewhere =>
      'Por enquanto, só dá para escolher no computador.';

  @override
  String get messageProgramMissingTitle =>
      'O programa deste agente não está mais no computador.';

  @override
  String get messageProgramMissingAction =>
      'Instale-o de novo no computador, ou escolha outro agente.';

  @override
  String signInNeededTitle(String agent) {
    return '$agent não está ligado à sua conta no computador.';
  }

  @override
  String signInWithCommand(String command) {
    return 'No computador, abra o Terminal, digite $command e siga os passos; depois tente de novo. O acesso feito no app dele não vale aqui.';
  }

  @override
  String get someAgent => 'O agente';

  @override
  String signInAgain(String agent) {
    return 'Parece um problema de acesso: entre de novo no $agent no computador e tente outra vez.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'Se o $agent estiver fechado no computador, ele inicia sozinho.';
  }

  @override
  String get hintComputerAsleep =>
      'Se o computador estiver suspenso ou desligado, não dá para acordá-lo daqui. O que você escreveu fica.';

  @override
  String get hintUpdatesItself =>
      'Assim que você fizer isso, esta página se atualiza sozinha. O que você escreveu fica.';

  @override
  String get newDeviceTitle => 'Um novo dispositivo pode comandar seus agentes';

  @override
  String newDeviceBody(String names) {
    return '$names agora está pareado com seu computador. Não foi você? Abra o Totum no computador e revogue.';
  }

  @override
  String get newDeviceKnown => 'Fui eu';

  @override
  String outboxAsleep(String computer) {
    return '$computer está em repouso ou sem conexão: a mensagem sai assim que ele voltar, com o Totum aberto.';
  }

  @override
  String outboxNext(String agent) {
    return 'Sai assim que $agent puder ler.';
  }

  @override
  String outboxUnsure(String computer) {
    return 'Enviada, mas não se sabe se chegou: o Totum pergunta a $computer assim que ele voltar.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer não responde: o que você escrever espera aqui e sai assim que ele voltar.';
  }

  @override
  String get outboxExpiredTitle =>
      'Uma mensagem esperou demais e não foi enviada.';

  @override
  String get outboxExpiredAction =>
      'O texto está de novo no campo: releia e envie se ainda precisar.';

  @override
  String get outboxFullTitle => 'Já há mensagens demais em espera.';

  @override
  String get outboxFullAction => 'Cancele uma ou espere o computador voltar.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens esperam por $computer',
      one: 'Uma mensagem espera por $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'Espera você: $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'Espera você: $count, talvez $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'Talvez espere você: $maybe';
  }

  @override
  String get nothingWaits => 'Nada espera você';

  @override
  String get nothingWaitsDetail =>
      'Quando um agente precisar de você, aparece aqui.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabalhos estão deixados de lado.',
      one: 'Um trabalho está deixado de lado.',
      zero: '$count trabalhos estão deixados de lado.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => 'Em andamento e concluídos';

  @override
  String get actionWriteOther => 'Escrever outra coisa';

  @override
  String actionSeeAnswers(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String answerSent(String answer) {
    return 'Enviada: $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Código, $count linhas',
      one: 'Código, $count linha',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'Testar sem computador';

  @override
  String get demoStrip => 'Dados de exemplo';

  @override
  String get demoExit => 'Sair';

  @override
  String get demoNote =>
      'Nada aqui é real e nada é salvo. Para usar seus agentes, saia e pareie seu computador.';

  @override
  String get demoComputer => 'Computador de exemplo';

  @override
  String get demoDeployTitle => 'Publicar o novo horário';

  @override
  String get demoDeployAsk =>
      'Aos sábados agora fechamos às 13h. Atualize o site.';

  @override
  String get demoDeploySaid =>
      'Mudei o horário na página de contato e no rodapé. Só falta publicar.';

  @override
  String get demoDeployWhy =>
      'Coloca no ar a página atualizada, onde todos podem ver.';

  @override
  String get demoDeployDone =>
      'Pronto: o novo horário está no ar. Também conferi a página em um telefone.';

  @override
  String get demoDeployRefused =>
      'Tudo bem, não vou publicar. A mudança está pronta para quando você quiser.';

  @override
  String get demoSearchTitle => 'Buscar receitas por ingrediente';

  @override
  String get demoSearchAsk =>
      'Permita buscar receitas pelo que a pessoa tem na geladeira.';

  @override
  String get demoSearchQuestion =>
      'Mostro também as receitas em que falta um ingrediente?';

  @override
  String get demoSearchYes => 'Sim, no fim da lista';

  @override
  String get demoSearchNo => 'Não, só as completas';

  @override
  String get demoSearchDone =>
      'A busca está pronta e segue a sua escolha. Testei com 12 receitas e ela encontra as certas.';

  @override
  String get demoTestsTitle => 'Testar os lembretes de rega';

  @override
  String get demoTestsAsk => 'Escreva testes para os lembretes de rega.';

  @override
  String get demoTestsSaid =>
      'Vou começar pelas plantas regadas todo dia e depois passo para as semanais.';

  @override
  String get demoPhotosTitle => 'Acelerar a página de fotos';

  @override
  String get demoPhotosAsk =>
      'A página de fotos demora para abrir. Você pode resolver?';

  @override
  String get demoPhotosDone =>
      'Agora a página abre em menos de um segundo; antes levava quatro. As fotos eram muito maiores que o necessário, e eu as reduzi. Elas parecem iguais.';

  @override
  String get demoReply =>
      'Esta é uma resposta de exemplo. Com o seu computador, aqui você leria a do seu agente.';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionClose => 'Fechar';

  @override
  String get actionRetry => 'Tentar novamente';

  @override
  String get actionDone => 'Concluído';

  @override
  String get actionApprove => 'Aprovar';

  @override
  String get actionReject => 'Rejeitar';

  @override
  String get actionReply => 'Responder';

  @override
  String get actionSend => 'Enviar';

  @override
  String get actionDetails => 'Detalhes';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionBack => 'Voltar';

  @override
  String get actionPairComputer => 'Parear um computador';

  @override
  String get actionPairAgain => 'Parear novamente';

  @override
  String get actionForgetComputer => 'Esquecer este computador';

  @override
  String get actionForget => 'Esquecer';

  @override
  String get actionRemoveAndPairAgain => 'Remover e parear novamente';

  @override
  String get actionOpenSession => 'Abrir sessão';

  @override
  String get actionCheckAgain => 'Consultar';

  @override
  String get actionOpenSettings => 'Abrir configurações';

  @override
  String get actionTypeWithKeyboard => 'Digitar com o teclado';

  @override
  String get actionEnableNotifications => 'Ativar notificações';

  @override
  String get actionOpenSystemSettings => 'Abrir configurações do sistema';

  @override
  String get statusWorking => 'Trabalhando';

  @override
  String get statusApproval => 'Pede permissão';

  @override
  String get statusInput => 'Resposta';

  @override
  String get statusCompleted => 'Concluído';

  @override
  String get statusAsks => 'Pergunta a você';

  @override
  String get statusFinished => 'Concluído';

  @override
  String get statusError => 'Parou';

  @override
  String get statusPaused => 'Pausada';

  @override
  String get statusOffline => 'Desconhecido';

  @override
  String get stateUnknown => 'Estado desconhecido';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count precisam de você',
      one: '$count precisa de você',
      zero: '$count precisa de você',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'Nenhuma sessão no momento.';

  @override
  String get emptySessionsWillAppear =>
      'As sessões dos seus agentes vão aparecer aqui.';

  @override
  String get replyToSession => 'Responder a uma sessão';

  @override
  String updatedWithTimeState(String time, String state) {
    return 'Atualizado $time · $state';
  }

  @override
  String updatedState(String state) {
    return 'Atualizado · $state';
  }

  @override
  String get reconnectingLower => 'reconectando…';

  @override
  String get connectionClosedLower => 'conexão fechada';

  @override
  String get loadingSessions => 'Carregando sessões…';

  @override
  String get semanticBrandSettings => 'Totum: configurações';

  @override
  String get semanticSettings => 'Configurações';

  @override
  String get semanticNewTask => 'Nova tarefa';

  @override
  String get semanticRetryConnection => 'Tentar a conexão novamente';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitações precisam de você',
      one: '$count solicitação precisa de você',
    );
    return 'Configurações. $_temp0';
  }

  @override
  String get semanticNext => 'Próxima';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. Atualizado $updated';
  }

  @override
  String get semanticCloseSheet => 'Fechar';

  @override
  String get semanticCloseDetails => 'Fechar detalhes';

  @override
  String get semanticBackToCover => 'Voltar à Cover';

  @override
  String get semanticDictateReply => 'Ditar a resposta';

  @override
  String get semanticSendReply => 'Enviar resposta';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => 'Ocultar detalhes técnicos';

  @override
  String get semanticShowTechnicalDetails => 'Mostrar detalhes técnicos';

  @override
  String get semanticCloseStartNotice => 'Fechar o aviso do início';

  @override
  String semanticMode(String mode) {
    return 'Modo $mode';
  }

  @override
  String get semanticEndListening => 'Encerrar a escuta';

  @override
  String get semanticCancelConfirmation => 'Cancelar confirmação';

  @override
  String get connectionLive => 'Conectado';

  @override
  String get connectionReconnecting => 'Reconectando…';

  @override
  String get connectionConnecting => 'Conectando…';

  @override
  String get connectionUpdating => 'Atualizando…';

  @override
  String get connectionSyncing => 'Sincronizando…';

  @override
  String get connectionClosedLabel => 'Conexão fechada';

  @override
  String get accessRevokedLabel => 'Acesso revogado';

  @override
  String get computerChangedLabel => 'Computador alterado';

  @override
  String get outdatedLabel => 'Precisa atualizar';

  @override
  String get phoneKeysLostLabel => 'Chaves do telefone perdidas';

  @override
  String get noComputerPaired => 'Nenhum computador pareado';

  @override
  String get computerGeneric => 'o computador';

  @override
  String get computerFallbackName => 'Computador';

  @override
  String get computerShortGeneric => 'computador';

  @override
  String unreachableTitle(String computer) {
    return 'Não consigo alcançar $computer.';
  }

  @override
  String get unreachableDetail =>
      'Verifique se o computador está ligado, se o Totum está em execução e se o telefone e o computador estão na mesma rede.';

  @override
  String get unreachableCompactDetail =>
      'Verifique se ele está ligado, com o Totum em execução e na mesma rede.';

  @override
  String get unreachableTipOn => 'O computador está ligado';

  @override
  String get unreachableTipRunning => 'O Totum está em execução';

  @override
  String get unreachableTipNetwork =>
      'O telefone e o computador estão na mesma rede';

  @override
  String get unreachableAwayDetail => 'Está fora de casa? Ative a VPN.';

  @override
  String get unreachableTipVpn =>
      'O telefone está na mesma rede ou com a VPN ativada';

  @override
  String get connectionLiveAway => 'Conectado · pela ponte';

  @override
  String get connectionSearchingAway => 'Procurando o computador fora de casa…';

  @override
  String get awayUnreachableDetail =>
      'A ponte não responde: verifique a internet, ou se o seu servidor está ligado.';

  @override
  String get awayRefusedDetail =>
      'A ponte não reconhece mais este celular: abra o Totum em casa uma vez e ele se renova sozinho.';

  @override
  String get awayMissingDetail =>
      'Fora de casa não responde: o computador está desligado, em repouso ou sem internet.';

  @override
  String get unreachableTipAwake => 'O computador está ativo e com internet';

  @override
  String get unreachableTipAway =>
      'Fora de casa: escolha como no Totum no computador e depois abra o app em casa';

  @override
  String get awayTitle => 'Fora de casa';

  @override
  String awayDetail(String bridge) {
    return 'Se o telefone não está na mesma rede do computador, passa por $bridge, escolhido no computador. Na mesma rede a conexão é direta.';
  }

  @override
  String get awayNeedsComputer =>
      'Para usar fora de casa, escolha como no Totum no computador: Ajustes, “Fora de casa”. Depois abra o app aqui, em casa.';

  @override
  String get awayTest => 'Testar a conexão fora de casa';

  @override
  String get awayTry => 'Testar';

  @override
  String get awayTestHint => 'Procura o computador sem usar a rede de casa.';

  @override
  String get awayTesting => 'Procurando o computador… pode levar um minuto.';

  @override
  String awayTestWorks(int seconds) {
    return 'Funciona: conectado em $seconds s.';
  }

  @override
  String get awayTestMissing =>
      'O computador não responde: verifique se está ativo, com internet e com “Fora de casa” ativado.';

  @override
  String connectionClosedWithComputer(String computer) {
    return 'A conexão com $computer está fechada.';
  }

  @override
  String get connectionClosedGeneric =>
      'A conexão com o computador está fechada.';

  @override
  String get connectionClosedDetail =>
      'O computador enviou dados que esta versão do app não consegue ler. Atualize o app ou o Totum no computador e tente novamente.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer não autoriza mais este telefone.';
  }

  @override
  String get noLongerAuthorizesGeneric =>
      'O computador não autoriza mais este telefone.';

  @override
  String get pairAgainToContinue =>
      'Pareie o telefone novamente para continuar usando.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer mudou de identidade.';
  }

  @override
  String get computerChangedIdentityGeneric =>
      'O computador pareado mudou de identidade.';

  @override
  String get computerChangedDetail =>
      'Pode acontecer depois de reinstalar o Totum. Pareie o telefone novamente.';

  @override
  String get versionIncompatibleTitle => 'Versão incompatível.';

  @override
  String get updateAndRetryDetail =>
      'Atualize o app no telefone ou o Totum no computador e tente novamente.';

  @override
  String get outdatedTipApp => 'Atualizar o app no telefone';

  @override
  String get outdatedTipTotum => 'Atualizar o Totum no computador';

  @override
  String get identityLostTitle => 'As chaves deste telefone foram perdidas.';

  @override
  String get identityLostDetail =>
      'Pode acontecer depois de uma restauração ou apagamento dos dados. Pareie o computador novamente: o pareamento anterior será removido.';

  @override
  String get resyncComputerRestarted =>
      'Computador reiniciado: lista recarregada.';

  @override
  String get resyncPermissionsUpdated =>
      'As permissões deste telefone foram atualizadas.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer entrou em repouso às $time';
  }

  @override
  String get computerAsleepDetail =>
      'Os agentes estão parados até ele despertar. Daqui não dá para despertá-lo.';

  @override
  String get computerDataNotSavedNoSpace =>
      'O Totum foi atualizado no computador e funciona, mas não havia espaço no disco para copiar os dados. Libere espaço: ele tenta de novo na próxima inicialização.';

  @override
  String get computerDataNotSaved =>
      'O Totum foi atualizado no computador e funciona, mas a cópia dos dados falhou. Ele tenta de novo na próxima inicialização.';

  @override
  String get computerLowBattery =>
      'O computador está com pouca bateria: pode entrar em repouso e parar os agentes. Ligue-o na tomada.';

  @override
  String get computerAsleepWhileWorking =>
      'O computador entrou em repouso com um agente trabalhando. Ele continua quando você o despertar.';

  @override
  String get accessNotGranted =>
      'O computador ainda não deu acesso a este telefone. No computador: Totum → Conexões → Editar permissões.';

  @override
  String get resyncHistoryReset => 'Histórico zerado: lista recarregada.';

  @override
  String get resyncIdleTooLong =>
      'Conexão parada por muito tempo: lista recarregada.';

  @override
  String get timeNow => 'agora';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
    );
    return 'há $_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h',
    );
    return 'há $_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d',
    );
    return 'há $_temp0';
  }

  @override
  String get timeOverAWeekAgo => 'há mais de uma semana';

  @override
  String get riskHigh => 'Risco alto';

  @override
  String get riskMedium => 'Risco médio';

  @override
  String get riskLow => 'Risco baixo';

  @override
  String get riskHighLower => 'risco alto';

  @override
  String get riskMediumLower => 'risco médio';

  @override
  String get riskLowLower => 'risco baixo';

  @override
  String get cannotDecideHere =>
      'Você não pode mais decidir daqui: continue no computador.';

  @override
  String get agentNotAwaitingReply =>
      'O agente não está esperando uma resposta agora.';

  @override
  String get workingIndicator => 'Trabalhando…';

  @override
  String get timelineYou => 'Você';

  @override
  String get timelineRequestKind => 'Solicitação';

  @override
  String get timelineResultKind => 'Resultado';

  @override
  String get timelineWarningKind => 'Aviso';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => 'Estado não verificável';

  @override
  String get taskSessionUnreachable => 'Sessão não mais acessível';

  @override
  String get taskSessionCancelled => 'Sessão cancelada';

  @override
  String get taskSessionFailed => 'Sessão encerrada com erros';

  @override
  String get taskSessionEnded => 'Sessão encerrada';

  @override
  String get taskAgentReportedError => 'Interrompida por um erro';

  @override
  String get taskSessionPaused => 'Sessão pausada';

  @override
  String get taskRunning => 'Em execução';

  @override
  String get taskAwaitingApproval => 'Aguardando aprovação';

  @override
  String get taskAwaitingReply => 'Aguardando uma resposta';

  @override
  String get timelineStateUnverifiable => 'Estado não verificável pelo agente';

  @override
  String get timelineSessionRunning => 'Sessão em execução';

  @override
  String get timelineAwaitingDecision => 'Sessão aguardando sua decisão';

  @override
  String get timelineAwaitingReply => 'Sessão aguardando sua resposta';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'Solicitação · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return 'Decisão registrada: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return 'Decisão aplicada: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return 'Decisão não entregue: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return 'Resultado não confirmado: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'Solicitação expirada sem decisão: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'O Totum ainda não está conectado a esta sessão: continue no computador ou reabra a sessão lá';

  @override
  String get capabilityRuntimeUnsupported =>
      'A versão do agente não oferece suporte a esta ação: atualize-o no computador';

  @override
  String get capabilityPreviewOff =>
      'Esta ação não está ativada pelo celular para este agente: faça no computador';

  @override
  String get capabilityNotImplemented =>
      'O agente ainda não permite esta ação pelo celular: faça no computador';

  @override
  String get reasonSessionNotGranted =>
      'Este telefone não tem permissão para esta sessão.';

  @override
  String get reasonCannotReply =>
      'Este telefone não pode responder às perguntas dos agentes.';

  @override
  String get reasonCannotAuthorize =>
      'Este telefone não pode autorizar as ações dos agentes.';

  @override
  String get reasonRiskTooHigh =>
      'Risco alto demais para as permissões deste telefone.';

  @override
  String get reasonAgentNoReplies => 'O agente não aceita respostas daqui.';

  @override
  String get reasonAgentNoDecisions => 'O agente não aceita decisões daqui.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return 'Sem conexão com $computer: reabrindo a conexão, depois você poderá decidir.';
  }

  @override
  String reasonNotConnected(String computer) {
    return 'Sem conexão com $computer: restaure a conexão para decidir.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'Aberta no computador, acompanhada pelo Totum';

  @override
  String get originPrepared => 'Preparada pelo Totum';

  @override
  String get originManaged => 'Iniciada pelo Totum';

  @override
  String get originEnded => 'Iniciada pelo Totum, já encerrada';

  @override
  String get abilityApprove => 'Você pode aprovar e rejeitar.';

  @override
  String get abilityReply => 'Você pode responder a perguntas.';

  @override
  String get abilityOnlyObserve => 'Você só pode observar.';

  @override
  String get abilityOnlyObserveUntilConnected =>
      'Você só pode observar até a conexão voltar.';

  @override
  String get answerOnComputer =>
      'Responda no computador: daqui, por enquanto, você só pode ler a pergunta.';

  @override
  String get abilityNothingAsked =>
      'Não está pedindo nada agora: aqui você vê em que ponto está.';

  @override
  String get sectionResting => 'Outros trabalhos';

  @override
  String get groupNoProject => 'Sem projeto';

  @override
  String activityRead(String target) {
    return 'Lendo $target';
  }

  @override
  String activityEdit(String target) {
    return 'Editando $target';
  }

  @override
  String activityExecute(String target) {
    return 'Executando $target';
  }

  @override
  String activitySearch(String target) {
    return 'Buscando $target';
  }

  @override
  String activityFetch(String target) {
    return 'Consultando $target';
  }

  @override
  String activityDelegate(String target) {
    return 'Passando para outro agente: $target';
  }

  @override
  String get activityRetry => 'O modelo não responde, tentando de novo';

  @override
  String activityOther(String target) {
    return 'Usando $target';
  }

  @override
  String get questionMultiSelect => 'É possível escolher mais de uma resposta.';

  @override
  String get abilityFollow => 'Você pode acompanhar a atividade do agente.';

  @override
  String get infoAgent => 'Agente';

  @override
  String get infoComputer => 'Computador';

  @override
  String get infoProject => 'Projeto';

  @override
  String get infoStatus => 'Estado';

  @override
  String get infoOrigin => 'Origem';

  @override
  String get abilitiesHeader => 'O que você pode fazer daqui';

  @override
  String get technicalDetailsTitle => 'Detalhes técnicos';

  @override
  String get capabilitiesPresent => 'Capacidades disponíveis';

  @override
  String get capabilitiesMissing => 'Capacidades ausentes';

  @override
  String get techSession => 'Sessão';

  @override
  String get techProduct => 'Produto';

  @override
  String get techProject => 'Projeto';

  @override
  String get techMode => 'Modo';

  @override
  String get techState => 'Estado';

  @override
  String get techRevision => 'Revisão';

  @override
  String get techConversation => 'Conversa';

  @override
  String get techExecution => 'Execução';

  @override
  String get techRequest => 'Solicitação';

  @override
  String get techRequestRevision => 'Revisão da solicitação';

  @override
  String get techActionDigest => 'Impressão da ação';

  @override
  String get techRiskBasis => 'Base do risco';

  @override
  String get techNotPresent => 'não presente';

  @override
  String holdToVerb(String verb) {
    return 'Segure para $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'Toque de novo para $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return 'Toque duas vezes para $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return 'Confirmação explícita para $verb';
  }

  @override
  String get semanticActivateAgainToConfirm => 'Ative de novo para confirmar.';

  @override
  String get semanticTwoActivationsHint =>
      'Duas ativações para confirmar: a primeira prepara, a segunda envia.';

  @override
  String semanticHoldHint(String verb) {
    return 'Segure para $verb. Com um leitor de tela, ative duas vezes: a primeira prepara a confirmação, a segunda a envia.';
  }

  @override
  String get alwaysAllow => 'Permitir sempre neste chat';

  @override
  String alwaysAllowFor(String agent) {
    return 'Você aprova este pedido e, enquanto este chat durar, $agent não perguntará mais sobre:';
  }

  @override
  String get verbAlways => 'permitir sempre';

  @override
  String get verbApprove => 'aprovar';

  @override
  String get verbReject => 'rejeitar';

  @override
  String get verbSendReply => 'enviar a resposta';

  @override
  String get sensitiveOperation => 'Operação sensível';

  @override
  String get startConfirmDetail =>
      'O agente trabalha na pasta do projeto com as permissões padrão. A sessão abre no telefone assim que é criada.';

  @override
  String hintNotConnectedToHub(String computer) {
    return 'Sem conexão com $computer: reabrindo a conexão, depois você poderá iniciar.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer não respondeu ao pedido dos projetos.';
  }

  @override
  String get hintLoadingProjects =>
      'Carregando os projetos em que você pode iniciar uma sessão…';

  @override
  String get hintEmptyProjectList =>
      'O Totum ainda não tem um projeto em que um agente possa trabalhar. No computador, abra Totum → Projects e adicione os que ele sugere.';

  @override
  String get hintTruncatedProjectList =>
      'O computador encurtou a lista: alguns projetos não aparecem.';

  @override
  String hintNoProjectForAgent(String agent) {
    return 'Nenhum projeto tem $agent pronto para iniciar.';
  }

  @override
  String get semanticDictateInstruction => 'Ditar a instrução';

  @override
  String get cannotStartNoAction =>
      'Este telefone não pode iniciar sessões. No computador: Totum → Conexões → Editar permissões.';

  @override
  String get cannotStartClassTooLow =>
      'Este telefone não pode iniciar sessões de risco alto, e toda sessão é uma. No computador: Totum → Conexões → Editar permissões.';

  @override
  String get grantPermissionsFromComputer =>
      'No computador: Totum → Conexões → Editar permissões.';

  @override
  String get welcomeSentence =>
      'Aprove, responda aos agentes dos seus computadores e inicie sessões pelo telefone.';

  @override
  String get welcomeStepInstall => 'Instale o Totum no computador';

  @override
  String get welcomeStepPair => 'Pareie este telefone';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get sectionComputer => 'Computador';

  @override
  String get sectionTheme => 'Tema';

  @override
  String get sectionNotifications => 'Notificações';

  @override
  String get sectionVersion => 'Versão';

  @override
  String get versionNoAway =>
      'Falta a conexão fora de casa: só funciona na rede do computador.';

  @override
  String get sectionDevelopment => 'Desenvolvimento';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'Impressão digital $fingerprint';
  }

  @override
  String get techChannelState => 'Estado do canal';

  @override
  String get techNone => 'nenhum';

  @override
  String get techComputerFingerprint => 'Impressão digital do computador';

  @override
  String get techNotAvailable => 'não disponível';

  @override
  String get techPhoneId => 'ID do telefone';

  @override
  String get techUnknownValue => 'desconhecido';

  @override
  String get techPermissions => 'Permissões';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return 'destinos $destinations · classe máxima $maxClass · tipos $kinds · ações $actions';
  }

  @override
  String get techCustody => 'Armazenamento';

  @override
  String get techCustodyUnreadable => 'ilegível';

  @override
  String get techCustodyPaired =>
      'computador pareado, identidade do telefone presente';

  @override
  String get techCustodyIdentityLost => 'identidade do telefone perdida';

  @override
  String get techCustodyReading => 'lendo';

  @override
  String get techChannel => 'Canal';

  @override
  String get techChannelValue =>
      'TLS 1.3 com certificado do computador verificado (pinning)';

  @override
  String get devOnlyInDebug =>
      'Somente em builds de depuração: nunca em builds release.';

  @override
  String get devModeNormal => 'Normal';

  @override
  String get devSimulateRequest => 'Simular nova solicitação';

  @override
  String get devTestUnlock => 'Testar desbloqueio biométrico';

  @override
  String get devUnlockTestReason => 'Teste do desbloqueio biométrico';

  @override
  String get devUnlockSuccess => 'Desbloqueio bem-sucedido';

  @override
  String get devUnlockCancelled => 'Desbloqueio cancelado';

  @override
  String get devUnlockUnavailable => 'Biometria indisponível';

  @override
  String get devUnlockFailed => 'Falha no desbloqueio';

  @override
  String get forgetComputerTitle => 'Esquecer este computador?';

  @override
  String forgetComputerDetail(Object computer) {
    return 'O telefone para de receber as sessões de $computer e esquece as próprias chaves: no próximo pareamento ele vai aparecer como um telefone novo. Para removê-lo também do computador, revogue o telefone em Totum → Conexões.';
  }

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get languageSystem => 'Sistema';

  @override
  String languageSystemInUse(String name) {
    return 'Idioma do sistema: $name';
  }

  @override
  String get languageSystemMissing =>
      'O Totum ainda não está disponível no idioma deste sistema: o inglês é usado.';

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
      'As notificações não estão disponíveis neste telefone.';

  @override
  String get notificationPermissionUnknown => 'Permissão não verificada.';

  @override
  String get notificationNotAskedYet => 'A permissão ainda não foi solicitada.';

  @override
  String get notificationAskedAtFirstPairing =>
      'A permissão é solicitada quando você pareia seu primeiro computador.';

  @override
  String get notificationDeniedForTotum =>
      'As notificações do Totum estão desativadas nas configurações do telefone.';

  @override
  String get notificationAskedWhenPairing =>
      'A permissão é solicitada quando você pareia um computador.';

  @override
  String get notificationAndroidNote =>
      'Com um computador pareado, fica uma notificação fixa, “Totum está conectado ao computador”: ela mantém a conexão aberta enquanto o app está em segundo plano.';

  @override
  String get notificationIosNote =>
      'No iPhone, o aviso só chega enquanto o app ainda está ativo em segundo plano: depois de um tempo o iOS o suspende e, a partir daí, o Totum não pode mais avisar até você reabri-lo.';

  @override
  String get notificationIosClosedNote =>
      'Com o app fechado, o aviso passa pelo serviço do Totum e pela Apple e diz apenas que há novidades: nem de qual agente, nem sobre o quê. Se você desativar os avisos, o serviço não é usado.';

  @override
  String get notificationSettingsFailed =>
      'As configurações do telefone não abrem.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões estão esperando por você',
      one: '$count sessão está esperando por você',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'Solicitações';

  @override
  String get channelRequestsDescription => 'Sessões esperando sua decisão.';

  @override
  String get channelConnectionName => 'Conexão';

  @override
  String get channelConnectionDescription =>
      'A notificação fixa que mantém aberta a conexão com o computador em segundo plano.';

  @override
  String get connectionNotificationBody =>
      'O Totum está conectado ao computador';

  @override
  String get pairingIntro =>
      'Abra o Totum no computador e inicie o pareamento: ele vai mostrar um código para você escanear ou digitar.';

  @override
  String get pairingScanQr => 'Escanear o código QR';

  @override
  String get pairingEnterShortCode => 'Inserir o código curto';

  @override
  String get pairingScanPrompt =>
      'Aponte a câmera para o código QR mostrado pelo computador.';

  @override
  String get pairingManualIntro =>
      'O computador mostra um endereço e um código de seis dígitos.';

  @override
  String get pairingAddressLabel => 'Endereço do computador';

  @override
  String get pairingCodeLabel => 'Código curto';

  @override
  String get pairingStart => 'Iniciar o pareamento';

  @override
  String get pairingVerificationCode => 'Código de verificação';

  @override
  String get pairingCompareCode =>
      'Compare este código com o mostrado pelo computador.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return 'Tentativas usadas: $used de $total.';
  }

  @override
  String get pairingAwaitingComputer => 'Esperando o computador…';

  @override
  String get pairingSendingRequest => 'Enviando a solicitação ao computador…';

  @override
  String get pairingVerifyingComputer => 'Verificando o computador…';

  @override
  String get pairingConfirmOnComputer =>
      'Confirme no computador e aguarde o resultado.';

  @override
  String get pairingInterrupted => 'Pareamento interrompido.';

  @override
  String get pairingConfirmedNotSaved =>
      'O computador confirmou, mas o pareamento não foi salvo: tente novamente.';

  @override
  String get pairingWaitingForComputer =>
      'Pareado, aguardando a confirmação do computador…';

  @override
  String pairingConnectedTo(String computer) {
    return 'Conectado a $computer.';
  }

  @override
  String get pairingFirstContactFailedTitle =>
      'O computador ainda não respondeu.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'O pareamento está salvo. Verifique se $computer está ligado e na mesma rede, então tente de novo.';
  }

  @override
  String get removePreviousPairingTitle => 'Remover o pareamento anterior?';

  @override
  String get pairingIdentityLostDetail =>
      'Para parear o computador de novo, é preciso remover o pareamento anterior: as chaves dele não servem mais.';

  @override
  String get pairingInvalidCode =>
      'O código não é válido: confira no computador.';

  @override
  String get pairingInvalidQr =>
      'O código QR não é válido ou pertence a outro computador.';

  @override
  String get pairingInvalidAddress => 'O endereço do computador não é válido.';

  @override
  String get pairingAskNewCode =>
      'O código não é válido: peça um novo ao computador.';

  @override
  String get pairingExpired =>
      'O código expirou: peça um novo ao computador e tente novamente.';

  @override
  String get pairingCancelled =>
      'O computador cancelou o pareamento. Nenhum computador foi pareado: você pode tentar novamente.';

  @override
  String get pairingAttemptsExhausted =>
      'Tentativas esgotadas: peça um código novo ao computador.';

  @override
  String get pairingInvalidMessage =>
      'O computador enviou uma mensagem inválida: tente o pareamento novamente.';

  @override
  String get pairingUnexpectedMessage =>
      'O computador enviou uma mensagem inesperada: tente o pareamento novamente.';

  @override
  String get pairingUnsupportedSchema =>
      'Versão incompatível: atualize o app ou o Totum no computador.';

  @override
  String get pairingConfirmationFailed =>
      'A confirmação do computador não é válida: tente o pareamento novamente.';

  @override
  String get pairingChannelRejected =>
      'O canal seguro rejeitou uma mensagem: tente o pareamento novamente.';

  @override
  String get pairingInvalidData =>
      'Os dados recebidos do computador não são válidos: tente o pareamento novamente.';

  @override
  String get pairingVerificationMismatch =>
      'O código de verificação não confere: compare com o mostrado pelo computador.';

  @override
  String get pairingOutcomeMismatch =>
      'O resultado do pareamento não pode ser verificado: tente novamente.';

  @override
  String get pairingInvalidState =>
      'O pareamento está em um estado inesperado: tente novamente.';

  @override
  String get pairingChannelUnavailable =>
      'O computador não informou ao telefone como se conectar. Atualize e reabra o Totum no computador e mostre um código novo.';

  @override
  String get pairingConnectionLost =>
      'A conexão com o computador caiu: tente o pareamento novamente.';

  @override
  String get pairingMessageTooLarge =>
      'O computador enviou uma mensagem grande demais: tente o pareamento novamente.';

  @override
  String get pairingUnreachable =>
      'Não dá para alcançar o computador. Verifique se o telefone e o computador estão na mesma rede, por exemplo no mesmo Wi-Fi, e tente novamente.';

  @override
  String get pairingIdentityNewerApp =>
      'Os dados salvos usam uma versão mais recente que este app: atualize-o.';

  @override
  String get pairingIdentityUnreadable =>
      'Não é possível ler os dados salvos neste telefone.';

  @override
  String get pairingFailed => 'O pareamento falhou: tente novamente.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'Este telefone já está pareado com $computer. Revogue-o em Totum → Conexões e tente de novo.';
  }

  @override
  String get messageStartNeedsConfirmationTitle =>
      'Este início exige uma confirmação explícita.';

  @override
  String get messageActionNeedsConfirmationTitle =>
      'Esta ação exige uma confirmação explícita.';

  @override
  String get messageHoldConfirmAction =>
      'Segure o botão de confirmação até o fim.';

  @override
  String get messageRequestChangedTitle =>
      'A solicitação mudou nesse meio tempo.';

  @override
  String get messageRequestChangedAction =>
      'Leia de novo a versão atualizada e decida novamente.';

  @override
  String get messageRequestUpdatedTitle => 'A solicitação foi atualizada.';

  @override
  String get messageRequestUpdatedAction =>
      'Aguarde a atualização e decida novamente.';

  @override
  String get messageAlreadyResolvedTitle => 'Solicitação já encerrada.';

  @override
  String get messageAlreadyResolvedAction =>
      'Ela foi decidida em outro lugar, por exemplo no computador. Não há nada a fazer.';

  @override
  String get messageRequestExpiredTitle => 'Solicitação expirada.';

  @override
  String get messageRequestExpiredAction =>
      'Não dá mais para decidir daqui: veja no computador se ela ainda é necessária.';

  @override
  String get messageStartUnsupportedTitle =>
      'O agente não pode iniciar sessões remotamente.';

  @override
  String get messageActionUnsupportedTitle =>
      'Esta ação não está disponível para esta sessão.';

  @override
  String get messageStartFromComputerAction =>
      'Inicie a sessão pelo computador.';

  @override
  String get messageContinueFromComputerAction => 'Continue pelo computador.';

  @override
  String get messageNoAgentReadyTitle =>
      'Nenhum agente está pronto para iniciar.';

  @override
  String get messageNoAgentReadyAction =>
      'Tente novamente mais tarde ou verifique o agente no computador.';

  @override
  String get messageTargetUnavailableTitle =>
      'Sessão ou solicitação fora do alcance neste momento.';

  @override
  String get messageTargetUnavailableAction =>
      'Tente novamente em instantes; se não voltar, verifique no computador.';

  @override
  String get messageProjectNotListedTitle =>
      'O projeto não está mais na lista do computador.';

  @override
  String get messageProjectNotListedAction =>
      'Reabra “Nova tarefa” para atualizar a lista, ou verifique no computador.';

  @override
  String get messageProductAmbiguousTitle =>
      'Não dá para escolher qual agente iniciar daqui.';

  @override
  String get messageOperationRejectedTitle =>
      'O agente não aceitou a pasta nem a instrução.';

  @override
  String get messageCheckProjectAction =>
      'Verifique o projeto no computador e tente novamente.';

  @override
  String get messageStartRejectedTitle => 'O início não foi aceito.';

  @override
  String get messageStartRejectedAction =>
      'Verifique o agente e o projeto no computador e tente novamente.';

  @override
  String get messageCommandInvalidTitle =>
      'O comando não é válido para esta solicitação.';

  @override
  String get messageCommandInvalidAction =>
      'Leia a solicitação de novo e tente novamente.';

  @override
  String get messageAnotherStartTitle =>
      'Outro início ainda está em andamento.';

  @override
  String get messageAnotherStartAction =>
      'Aguarde o resultado dele e tente novamente.';

  @override
  String get messageTooManyCommandsTitle => 'Comandos demais em sequência.';

  @override
  String get messageWaitAndRetryAction =>
      'Aguarde um instante e tente novamente.';

  @override
  String get messageAgentStartFailedTitle =>
      'O agente não conseguiu iniciar a sessão.';

  @override
  String get messageAgentRejectedTitle => 'O agente não aceitou o comando.';

  @override
  String get messageCheckAgentAction =>
      'Verifique o agente no computador e tente novamente.';

  @override
  String get messageProtocolTitle => 'Versão do protocolo incompatível.';

  @override
  String get messageUpdateAction => 'Atualize o app ou o Totum no computador.';

  @override
  String get messageCannotStartTitle =>
      'Este telefone não pode iniciar sessões.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      'Este telefone não pode decidir ações de risco tão alto.';

  @override
  String get messageAllowStartAction =>
      'No computador: Totum → Conexões → Editar permissões, ou inicie por lá.';

  @override
  String get messageRaiseClassAction =>
      'No computador: Totum → Conexões → Editar permissões, ou decida por lá.';

  @override
  String get messageNoSessionPermissionTitle =>
      'Este telefone não tem permissão para esta sessão.';

  @override
  String get messageNoProjectPermissionTitle =>
      'Este telefone não tem permissão para este projeto.';

  @override
  String get messageNoKindPermissionTitle =>
      'Este telefone não pode lidar com este tipo de solicitação.';

  @override
  String get messageDecisionsSuspendedTitle =>
      'As decisões remotas estão suspensas para este agente.';

  @override
  String get messageDecideFromComputerAction => 'Decida pelo computador.';

  @override
  String get messageNoPermissionTitle =>
      'Este telefone não tem permissão para fazer isso.';

  @override
  String get messageDecisionAppliedTitle => 'Decisão aplicada.';

  @override
  String get messageCommandCancelledTitle => 'Comando cancelado.';

  @override
  String get messageNoEffectDecideAgainAction =>
      'Ele não teve efeito: se for preciso, decida novamente.';

  @override
  String get messageOutcomeUnknownTitle => 'Resultado não confirmado.';

  @override
  String get messageCommandExpiredTitle => 'Comando expirado.';

  @override
  String get messageAgentCouldNotApplyTitle =>
      'O agente não conseguiu aplicar a decisão.';

  @override
  String get messageComputerRejectedTitle => 'O computador rejeitou o comando.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'Tente novamente; se continuar rejeitado, verifique as permissões no computador.';

  @override
  String get messageStartSentTitle => 'Início enviado…';

  @override
  String get messageCommandSentTitle => 'Comando enviado…';

  @override
  String get messageStartRegisteredTitle =>
      'Início registrado pelo computador…';

  @override
  String get messageCommandRegisteredTitle =>
      'Comando registrado pelo computador…';

  @override
  String get messageAgentCreatingSessionTitle =>
      'O agente está criando a sessão…';

  @override
  String get messageDecisionDeliveredTitle => 'Entregue ao agente.';

  @override
  String get messageCommandDeliveredTitle => 'Comando entregue ao agente…';

  @override
  String get messageSessionStartedTitle => 'Sessão iniciada.';

  @override
  String get messageStartCancelledTitle => 'Início cancelado.';

  @override
  String get messageStartExpiredTitle => 'Início expirado.';

  @override
  String get messageAgentFailedTitle => 'Operação falhou no agente.';

  @override
  String get messageStartRejectedByComputerTitle =>
      'Início rejeitado pelo computador.';

  @override
  String get messageCommandRejectedByComputerTitle =>
      'Comando rejeitado pelo computador.';

  @override
  String get outcomeAgentNoAckCap => 'O agente não confirmou o resultado';

  @override
  String get outcomeConnectionLostCap => 'A conexão com o agente caiu';

  @override
  String get outcomeNoSignCap => 'O agente não deu sinal antes do prazo';

  @override
  String get outcomeUnverifiableCap => 'O resultado não pode ser verificado';

  @override
  String get outcomeAgentNoAck => 'o agente não confirmou o resultado';

  @override
  String get outcomeConnectionLost => 'a conexão com o agente caiu';

  @override
  String get outcomeNoSign => 'o agente não deu sinal antes do prazo';

  @override
  String get outcomeUnverifiable => 'o resultado não pode ser verificado';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause, mas consta uma sessão criada: verifique-a no computador antes de tentar de novo, ela pode já estar trabalhando.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return 'Não presuma sucesso nem falha: $reason, verifique no computador antes de tentar de novo.';
  }

  @override
  String get messageSessionWillAppearAction =>
      'Ela aparece na lista em instantes: se você não a vir, reabra o app.';

  @override
  String get messageStartFailedWithSessionTitle =>
      'Início falhou: a sessão existe, mas não começou a rodar.';

  @override
  String get messageCheckSessionAction =>
      'Verifique-a no computador antes de tentar de novo.';

  @override
  String get messageStartFailedNoSessionTitle =>
      'Início falhou: nenhuma sessão foi criada.';

  @override
  String get messageStartOutcomeUnknownTitle =>
      'Resultado do início não confirmado.';

  @override
  String get messageComputerRestartedAction =>
      'O Totum no computador reiniciou antes de entregá-lo. Nenhuma sessão foi criada: tente novamente.';

  @override
  String get messageNotTakenInChargeAction =>
      'O computador não o assumiu a tempo. Nenhuma sessão foi criada: tente novamente.';

  @override
  String get messageComputerRejectedStartTitle =>
      'O computador rejeitou o início.';

  @override
  String get messageNoConnectionTitle => 'Sem conexão com o computador.';

  @override
  String get messageCommandNotSentAction =>
      'O comando não saiu: tente novamente quando a conexão voltar.';

  @override
  String get messageSendFailedTitle => 'Falha no envio.';

  @override
  String get messageSendFailedAction =>
      'O resultado não é conhecido: na reconexão, o app pergunta ao computador antes de reenviar.';

  @override
  String get messageStartNotSentAction =>
      'O início não saiu: tente novamente quando a conexão voltar.';

  @override
  String get messageExpiredInQueueTitle =>
      'Comando expirado antes de ser enviado.';

  @override
  String get messageNeverSentAction =>
      'Ele nunca foi enviado: se for preciso, decida novamente.';

  @override
  String get messageDiscardedTitle => 'O app descartou o comando.';

  @override
  String get messageDiscardedAction =>
      'Algo no comando não é válido. Tente novamente; se acontecer de novo, atualize o app.';

  @override
  String get messageUnlockUnavailableTitle =>
      'Desbloqueio biométrico indisponível.';

  @override
  String get messageUnlockDecideAction =>
      'Configure a impressão digital ou o rosto no telefone, ou decida pelo computador. A decisão não saiu.';

  @override
  String get messageUnlockStartAction =>
      'Configure a impressão digital ou o rosto no telefone, ou inicie a sessão pelo computador. O início não saiu.';

  @override
  String get messageRequestClosedTitle =>
      'Esta solicitação não está mais aberta.';

  @override
  String get messageNothingToDecideAction =>
      'Não há nada a decidir: veja no computador se ela ainda é necessária.';

  @override
  String get messageAgentNotWaitingTitle =>
      'O agente não está mais esperando uma resposta.';

  @override
  String get messageNothingToSendAction => 'Não há nada a enviar.';

  @override
  String get messageReplyFromComputerAction => 'Responda pelo computador.';

  @override
  String get messageStartInProgressTitle => 'Um início já está em andamento.';

  @override
  String get messageWaitOutcomeAction =>
      'Aguarde o resultado dele antes de iniciar outro.';

  @override
  String get messageStartExpiredNoReceiptTitle => 'Início expirado sem recibo.';

  @override
  String get messageStoppedFollowingAction =>
      'O cliente parou de acompanhá-lo. Sem reenvio, sem sessão confirmada: verifique no computador.';

  @override
  String get messageStartNotRegisteredTitle =>
      'Início expirado e não registrado pelo computador.';

  @override
  String get messageNoSessionRetryAction =>
      'Nenhuma sessão foi criada: tente novamente.';

  @override
  String get messageStartLateTitle => 'Início não confirmado.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '$seconds segundo',
    );
    return 'Nenhum resultado em $_temp0: o início não está confirmado. Consulte de novo ou verifique no computador.';
  }

  @override
  String get sessionStartedToast => 'Sessão iniciada: toque aqui para abri-la.';

  @override
  String get biometricConfirmReason => 'Confirme que é você';

  @override
  String get dictationOnDeviceNotice =>
      'O ditado acontece neste telefone: o áudio não sai do dispositivo.';

  @override
  String get dictationServiceNotice =>
      'O ditado usa o serviço de voz do telefone, que pode enviar o áudio para a Apple ou o Google.';

  @override
  String get dictationAskServiceTitle =>
      'Este telefone não consegue ditar sozinho';

  @override
  String get dictationAskServiceAction =>
      'Você pode usar o serviço de voz dele: o áudio pode chegar à Apple ou ao Google.';

  @override
  String get dictationUseService => 'Usar o serviço de voz';

  @override
  String get dictationServiceSettingNote =>
      'Só é necessário quando o telefone não consegue ditar sozinho. O áudio pode chegar à Apple ou ao Google.';

  @override
  String get dictationNoMicrophoneTitle => 'O Totum não pode usar o microfone.';

  @override
  String get dictationNoMicrophoneAction =>
      'Para ditar, permita o microfone para o Totum nas configurações do telefone (no iPhone, também o reconhecimento de fala) e tente novamente.';

  @override
  String get dictationNoServiceTitle =>
      'O reconhecimento de voz do telefone não está disponível.';

  @override
  String get dictationNoServiceAction =>
      'Não dá para ditar por este telefone agora: escreva o que você quer dizer com o teclado.';

  @override
  String get dictationNoSpeechTitle => 'Não ouvi você.';

  @override
  String get dictationNoSpeechAction =>
      'Chegue mais perto do microfone e dite de novo.';

  @override
  String get dictationNetworkTitle => 'O serviço de voz não respondeu.';

  @override
  String get dictationNetworkAction => 'Verifique a conexão e dite de novo.';

  @override
  String get dictationAudioTitle => 'O microfone não está disponível.';

  @override
  String get dictationAudioAction =>
      'Talvez outro app esteja usando: feche-o e dite de novo.';

  @override
  String get dictationBusyTitle => 'O serviço de voz está ocupado.';

  @override
  String get dictationBusyAction => 'Aguarde um instante e dite de novo.';

  @override
  String get dictationLanguageTitle =>
      'O idioma não está disponível para o ditado.';

  @override
  String get dictationLanguageAction =>
      'Adicione o idioma nas configurações do telefone, ou escreva com o teclado.';

  @override
  String get dictationDisabledTitle =>
      'O reconhecimento de voz está desativado.';

  @override
  String get dictationDisabledAction =>
      'Ative-o nas configurações do telefone, ou escreva com o teclado.';

  @override
  String get dictationListenFailedTitle => 'A escuta não começou.';

  @override
  String get dictationListenFailedAction =>
      'Dite de novo; se não começar, feche e reabra o app.';

  @override
  String get dictationInterruptedTitle => 'O ditado foi interrompido.';

  @override
  String get dictationInterruptedAction =>
      'Dite de novo; se continuar acontecendo, escreva com o teclado.';

  @override
  String get voicePreparingMicrophone => 'Preparando o microfone…';

  @override
  String get voiceListeningPrompt => 'Estou ouvindo: pode falar.';

  @override
  String get voiceListeningOrAsk =>
      'Estou ouvindo: diga o que você precisa, ou pergunte “o que o Codex está fazendo?”';

  @override
  String get voiceSettingsFailed =>
      'Não consigo abrir as configurações: abra-as pelo telefone.';

  @override
  String get permissionCamera =>
      'A câmera serve para ler o código QR de pareamento.';

  @override
  String get permissionFaceId =>
      'O Face ID serve para desbloquear o Totum neste dispositivo.';

  @override
  String get permissionLocalNetwork =>
      'O Totum usa a rede local para se conectar ao computador que executa o daemon.';

  @override
  String get permissionMicrophone =>
      'O microfone serve para ditar ao Totum suas respostas aos agentes e as instruções das novas tarefas.';

  @override
  String get permissionSpeechRecognition =>
      'O reconhecimento de voz do telefone transforma em texto o que você dita para os agentes. Quando o telefone permite, sua voz não sai do dispositivo.';

  @override
  String get requestChanged =>
      'A solicitação mudou: leia de novo antes de decidir.';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get timelineTitle => 'Histórico';

  @override
  String failureUnknown(String agent) {
    return '$agent não disse o motivo: veja no computador.';
  }

  @override
  String get fullMessageLoading => 'Carregando a resposta completa…';

  @override
  String get fullMessageMissing =>
      'Falta aqui a parte central: a resposta completa está no computador.';

  @override
  String get conversationLoading => 'Carregando as mensagens anteriores…';

  @override
  String get conversationMissing =>
      'Não consigo ler as mensagens anteriores agora.';

  @override
  String get conversationPartial =>
      'O agente resumiu o que veio antes: essas mensagens não podem mais ser lidas daqui.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent pede uma autorização';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent espera uma resposta';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent terminou';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent parou por causa de um erro';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Novidades de $count sessões',
      one: 'Novidades de $count sessão',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return 'Selecionada. $row';
  }

  @override
  String get actionInterrupt => 'Parar';

  @override
  String get verbInterrupt => 'interromper';

  @override
  String get verbSendInstruction => 'enviar a instrução';

  @override
  String interruptTitle(String agent) {
    return 'Interromper $agent?';
  }

  @override
  String get interruptDetail =>
      'O trabalho em andamento para onde está. O que já foi feito permanece.';

  @override
  String get answerAllFirst => 'Responda primeiro a todas as perguntas.';

  @override
  String get answerOther => 'Escreva outra resposta…';

  @override
  String get decideFirst => 'Primeiro aprove ou recuse a solicitação aberta.';

  @override
  String get abilityInstruct => 'Você pode dar uma instrução a ele.';

  @override
  String get abilityInterrupt => 'Você pode interrompê-lo.';

  @override
  String suggestToAgent(String agent) {
    return 'Sugerir a $agent';
  }

  @override
  String suggestWhenFinished(String agent) {
    return 'Disponível quando $agent terminar a próxima resposta.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return 'A sugestão está a caminho: estou esperando $agent retomá-la.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent a lê como uma sugestão sua, não como uma permissão. O que já está permitido no computador pode ser feito na hora.';
  }

  @override
  String autonomyEdits(String agent) {
    return 'No último sinal, $agent modificava arquivos sem perguntar.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return 'No último sinal, $agent estava em modo automático: pode agir sem perguntar.';
  }

  @override
  String autonomyEverything(String agent) {
    return 'No último sinal, $agent não pedia nenhuma permissão: pode fazer tudo sem perguntar.';
  }

  @override
  String get suggestionSentTitle => 'Sugestão enviada';

  @override
  String suggestionResumedTitle(String agent) {
    return 'Retomada por $agent';
  }

  @override
  String get suggestionNotDeliveredTitle => 'Sugestão não entregue';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent não a recebeu e nada fica na fila. Você pode escrevê-la de novo.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return 'Enviada, mas não sei se $agent a retomou';
  }

  @override
  String get suggestionUnsureAction => 'Veja a sessão antes de enviar de novo.';

  @override
  String get verbSendSuggestion => 'enviar a sugestão';

  @override
  String get abilitySuggest =>
      'Você pode enviar uma sugestão quando ele terminar de responder.';

  @override
  String get reasonSessionGone =>
      'O Totum não vê mais esta sessão. Reabra-a no computador para continuar.';

  @override
  String get nothingToInterrupt =>
      'Já terminou: não há mais nada para interromper.';

  @override
  String get sessionMissing =>
      'O Totum não vê mais esta sessão. Se ainda estiver aberta no computador, você a encontra na lista.';

  @override
  String get backToList => 'Voltar à lista';

  @override
  String get pairingWrongCode =>
      'O código não confere. Mostre um novo no computador e digite esse.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent ainda está trabalhando: a mensagem não foi enviada.';
  }

  @override
  String get messageAgentBusyAction =>
      'Envie de novo quando terminar, ou interrompa.';

  @override
  String agentWaits(String agent) {
    return '$agent espera por você';
  }

  @override
  String get actionHandOff => 'Delegar';

  @override
  String get readWhole => 'Ler tudo';

  @override
  String get onlyRefuse =>
      'Não é possível mostrar este comando inteiro com certeza: é longo demais ou contém caracteres que não se veem. Daqui você só pode recusá-lo; para aprová-lo, use o computador.';

  @override
  String get secretsCovered => 'Os segredos aparecem como •••.';

  @override
  String get wantsPermission => 'Pede permissão para isto';

  @override
  String get actionShowAll => 'Mostrar tudo';

  @override
  String writeWhenFinished(String agent) {
    return '$agent está trabalhando: você poderá escrever quando terminar.';
  }

  @override
  String get handOffTitle => 'Do que você precisa?';

  @override
  String get handOffHint =>
      'Diga com suas palavras. Por exemplo: um app para reservar mesas no meu restaurante';

  @override
  String get handOffWho => 'Quem vai fazer?';

  @override
  String get handOffWhere => 'Onde vai trabalhar?';

  @override
  String handOffTo(String agent) {
    return 'Entregar a $agent';
  }

  @override
  String othersCount(int count) {
    return 'Mais $count';
  }

  @override
  String allCount(int count) {
    return 'Todos ($count)';
  }

  @override
  String get searchHint => 'Buscar';

  @override
  String get searchNothing => 'Nenhum resultado.';

  @override
  String get searchWorks => 'Buscar um trabalho';

  @override
  String get searchRecent => 'Recentes';

  @override
  String searchNoWorks(String words) {
    return 'Nenhum trabalho com “$words”';
  }

  @override
  String get passOn => 'Passar para outro agente';

  @override
  String passOnIntro(String agent) {
    return 'Parta desta resposta de $agent:';
  }

  @override
  String get interruptedWork =>
      'Parou no meio: o programa fechou enquanto trabalhava.';

  @override
  String get interruptedResume =>
      'Parou no meio: o programa fechou enquanto trabalhava. Escreva para continuar daqui.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent não pode receber a mensagem agora: ela não foi enviada.';
  }

  @override
  String get messageNotTakenAction =>
      'Se a conversa estiver aberta no computador, feche-a lá e tente de novo.';

  @override
  String queuedWaiting(String agent) {
    return 'Em espera: segue sozinha assim que $agent terminar.';
  }

  @override
  String get mayNeedYou => 'Talvez espere uma resposta sua no computador';

  @override
  String get queuedWithdraw => 'Cancelar a mensagem';

  @override
  String get queuedLost =>
      'Sua mensagem não foi enviada: o trabalho parou antes.';

  @override
  String queuedTooLate(String agent) {
    return 'Tarde demais: $agent já a recebeu.';
  }

  @override
  String get queuedWithdrawn => 'Mensagem cancelada.';

  @override
  String get filterAgent => 'Agente';

  @override
  String get filterStage => 'Em que ponto está';

  @override
  String get filterProject => 'Projeto';

  @override
  String get filterOrder => 'Ordem';

  @override
  String get orderRecent => 'Mais recentes';

  @override
  String get orderWaiting => 'Quem espera você';

  @override
  String get phaseWaiting => 'Esperam você';

  @override
  String get phaseWorking => 'Trabalhando';

  @override
  String get phaseDone => 'Concluídos';

  @override
  String get phaseStopped => 'Parados';

  @override
  String get filterClear => 'Limpar';

  @override
  String get filterNothing => 'Nenhum trabalho com esses filtros.';

  @override
  String get filterApprovals => 'Para aprovar';

  @override
  String get filterQuestions => 'Perguntas';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabalhos',
      one: '$count trabalho',
      zero: '$count trabalhos',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count trabalhos',
      one: 'Mostrar $count trabalho',
      zero: 'Mostrar $count trabalhos',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count trabalhos esperam você',
      one: 'Mais $count trabalho espera você',
      zero: 'Mais $count trabalhos esperam você',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'Agentes';

  @override
  String get sectionSecurity => 'Segurança';

  @override
  String get sectionVoice => 'Voz';

  @override
  String get sectionLook => 'Aparência';

  @override
  String get sectionInfo => 'Informações';

  @override
  String get forgetComputerHint => 'Apaga a conexão e as chaves';

  @override
  String get tellAuthorization => 'Pede uma permissão';

  @override
  String get tellAnswer => 'Faz uma pergunta a você';

  @override
  String get tellFinished => 'Terminou';

  @override
  String get tellFailed => 'Para por causa de um erro';

  @override
  String get quietNights => 'Silêncio das 22h às 8h';

  @override
  String get quietNightsHint => 'Só chegam as permissões';

  @override
  String get confirmPermissions => 'Aprovar uma permissão';

  @override
  String get confirmIfRisky => 'Digital se for arriscado';

  @override
  String get confirmAlways => 'Sempre digital';

  @override
  String get confirmSends => 'Responder e delegar';

  @override
  String get sendsStart => 'Um toque, digital para delegar';

  @override
  String get sendsNone => 'Um toque para tudo';

  @override
  String get sendsAll => 'Digital para tudo';

  @override
  String get lockApp => 'Bloquear o app';

  @override
  String get lockAppHint => 'Digital ou rosto a cada abertura';

  @override
  String get proofUnavailable =>
      'Para esta escolha, configure antes a digital ou o rosto no telefone.';

  @override
  String get dictationLanguage => 'Idioma do ditado';

  @override
  String get likeTheApp => 'Igual ao app';

  @override
  String get appLanguageLabel => 'Idioma do app';

  @override
  String get accentLabel => 'Cor dos botões';

  @override
  String get accentLime => 'Verde Totum';

  @override
  String get accentBlue => 'Azul';

  @override
  String get accentViolet => 'Violeta';

  @override
  String get accentMint => 'Menta';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentPink => 'Rosa';

  @override
  String get accentNeutral => 'Neutro';

  @override
  String get agentShowWorks => 'Ver as tarefas dele';

  @override
  String get agentSymbol => 'Símbolo';

  @override
  String get agentColor => 'Cor';

  @override
  String get agentOwnLogo => 'Logo próprio';

  @override
  String get agentLookNote =>
      'Valem em todo lugar onde o agente aparece, também na tela externa.';

  @override
  String get signTerminal => 'Terminal';

  @override
  String get signCode => 'Código';

  @override
  String get signBinary => 'Zeros e uns';

  @override
  String get signCursor => 'Cursor de texto';

  @override
  String get signBranch => 'Ramificação';

  @override
  String get signCircuits => 'Circuitos';

  @override
  String get signBraces => 'Chaves';

  @override
  String get signLaptop => 'Notebook';

  @override
  String get signRobot => 'Robô';

  @override
  String get signChip => 'Chip';

  @override
  String get signAt => 'Arroba';

  @override
  String get signNetwork => 'Rede';

  @override
  String get signDialog => 'Diálogo';

  @override
  String get signFile => 'Arquivo';

  @override
  String get signFolder => 'Pasta';

  @override
  String get signWindow => 'Janela';

  @override
  String get signColumns => 'Dois painéis';

  @override
  String get signPullRequest => 'Proposta';

  @override
  String get signMerge => 'Mesclagem';

  @override
  String get signSearch => 'Busca';

  @override
  String get signBrackets => 'Colchetes';

  @override
  String get signRegex => 'Ponto e asterisco';

  @override
  String get signHash => 'Cerquilha';

  @override
  String get signBug => 'Bug';

  @override
  String get signPackage => 'Pacote';

  @override
  String get signWorkflow => 'Processo';

  @override
  String get signBlocks => 'Módulos';

  @override
  String get signKeyboard => 'Teclado';

  @override
  String get signMouse => 'Mouse';

  @override
  String get signDatabase => 'Banco de dados';

  @override
  String get signServer => 'Servidor';

  @override
  String get signCloud => 'Nuvem';

  @override
  String get signWifi => 'Wi-Fi';

  @override
  String get signPlug => 'Tomada';

  @override
  String get signKey => 'Chave';

  @override
  String get signMonitor => 'Monitor';

  @override
  String get signPhone => 'Celular';

  @override
  String get signDisk => 'Disco';

  @override
  String get signRouter => 'Roteador';

  @override
  String get signGamepad => 'Controle';

  @override
  String get signBolt => 'Raio';

  @override
  String get signCompare => 'Par';

  @override
  String get agentLookReset => 'Restaurar original';

  @override
  String get tintOrange => 'Laranja';

  @override
  String get tintBrown => 'Marrom';

  @override
  String get tintOlive => 'Oliva';

  @override
  String get tintGreen => 'Verde';

  @override
  String get tintTeal => 'Verde-azulado';

  @override
  String get tintSky => 'Azul-celeste';

  @override
  String get tintIndigo => 'Índigo';

  @override
  String get agentPicture => 'Sua própria imagem';

  @override
  String get agentPictureNote =>
      'Use no lugar do símbolo. Ela fica neste celular.';

  @override
  String get agentPicturePick => 'Escolher';

  @override
  String get agentPictureChange => 'Trocar';

  @override
  String get agentPictureFailed =>
      'Não consegui usar esta imagem. Tente outra.';

  @override
  String get textSizeLabel => 'Tamanho do texto';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeLargest => 'Máximo';

  @override
  String get privacyTitle => 'Privacidade';

  @override
  String get privacyNote =>
      'As conversas ficam no computador. Aqui ficam só as mensagens à espera de envio, criptografadas, por no máximo 12 horas. As notificações dizem só qual agente.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyRead => 'Ler';

  @override
  String get licenseTitle => 'Licença';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. Software livre sob a GNU Affero General Public License, versão 3, sem nenhuma garantia. Código: $source';
  }

  @override
  String get lockedTitle => 'O Totum está bloqueado';

  @override
  String get actionUnlock => 'Desbloquear';

  @override
  String get lockedHelp => 'Use a digital ou o rosto configurado no telefone.';

  @override
  String get actionLater => 'Mais tarde';

  @override
  String get laterHint => 'Segure para um lembrete';

  @override
  String get actionLeave => 'Não responder';

  @override
  String get actionAwait => 'Voltar para os que esperam';

  @override
  String get statusUnanswered => 'Sem resposta';

  @override
  String get leftUnanswered => 'Não espera mais você';

  @override
  String get leaveHint =>
      'Nada é enviado ao agente. Ele volta só se escrever algo novo.';

  @override
  String get leftHint =>
      'Volta só se escrever algo novo. Você ainda pode responder.';

  @override
  String get actionUndo => 'Desfazer';

  @override
  String get actionBackToList => 'Voltar à lista';

  @override
  String get statusSetAside => 'Deixado de lado';

  @override
  String statusReminder(String time) {
    return 'Lembrete às $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'Lembrete amanhã às $time';
  }

  @override
  String get backWaiting => 'De volta entre os que esperam você';

  @override
  String get actionRemindMe => 'Lembrar';

  @override
  String reminderSet(String time) {
    return 'Lembro você às $time';
  }

  @override
  String reminderSetTomorrow(String time) {
    return 'Lembro você amanhã às $time';
  }

  @override
  String get remindTitle => 'Quando devo lembrar você?';

  @override
  String get remindQuarter => 'Em 15 minutos';

  @override
  String get remindHour => 'Em uma hora';

  @override
  String get remindTonight => 'Hoje à noite';

  @override
  String get remindThreeHours => 'Em 3 horas';

  @override
  String get remindMorning => 'Hoje de manhã';

  @override
  String get remindTomorrow => 'Amanhã de manhã';

  @override
  String remindAt(String time) {
    return 'às $time';
  }

  @override
  String get remindNoNotices =>
      'As notificações do telefone estão desativadas: o lembrete só aparecerá no Totum.';

  @override
  String reminderBody(String agent) {
    return 'Lembrete: retome o trabalho com $agent';
  }

  @override
  String get newProject => 'Projeto novo';

  @override
  String get newProjectName => 'Nome do projeto';

  @override
  String get newProjectHint => 'Ex.: Lista de compras';

  @override
  String get newProjectNotApproved =>
      'Ainda não há pasta para os projetos novos.';

  @override
  String get newProjectCreating => 'Criando o projeto no computador…';

  @override
  String get newProjectOnComputerAction =>
      'Escolha-a uma vez no computador: Totum → Projects.';

  @override
  String get newProjectDenied => 'Este telefone não pode criar projetos.';

  @override
  String get newProjectFolderMissing =>
      'A pasta dos projetos novos não existe mais.';

  @override
  String get newProjectInvalidName => 'Este nome não serve para uma pasta.';

  @override
  String get newProjectInvalidNameAction =>
      'Tente com letras, números e espaços.';

  @override
  String get newProjectNameTaken => 'Já existe uma pasta com este nome.';

  @override
  String get newProjectNameTakenAction =>
      'Escolha outro nome, ou esse projeto na lista.';

  @override
  String get newProjectTooMany => 'A lista de projetos está cheia.';

  @override
  String get newProjectTooManyAction =>
      'Remova alguns no computador: Totum → Projects.';

  @override
  String get newProjectFailed => 'O computador não conseguiu criar a pasta.';

  @override
  String get newProjectFailedAction => 'Tente de novo ou escolha outro nome.';

  @override
  String get newProjectUnknown =>
      'O computador não respondeu: não sei se o projeto existe.';

  @override
  String get newProjectUnknownAction =>
      'Nenhum trabalho foi iniciado. Veja a lista antes de tentar de novo.';

  @override
  String get messageFolderNotSeenTitle =>
      'Este agente não pode trabalhar nessa pasta.';

  @override
  String get messageFolderNotSeenAction =>
      'Escolha outro agente ou outro projeto.';

  @override
  String get reopenToSee =>
      'Se esta conversa estiver aberta no computador, abra-a de novo lá para ver o que você escreve aqui.';

  @override
  String get statusBackground => 'Trabalhando em segundo plano';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Restam $count tarefas em andamento: quando terminarem, o trabalho continua sozinho. Enquanto isso, você pode escrever.',
      one:
          'Resta uma tarefa em andamento: quando terminar, o trabalho continua sozinho. Enquanto isso, você pode escrever.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay =>
      'Se for um programa deixado ligado de propósito, como um servidor, o trabalho já terminou.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas, como servidores, continuam ligados.',
      one: 'Um programa, como um servidor, continua ligado.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent vai continuar sozinho no horário que definiu.';
  }

  @override
  String passageStays(String agent) {
    return 'Ela também continua no app $agent. No computador, espere terminar antes de escrever lá.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent não a mostra também no próprio app: ela continua só no Totum.';
  }

  @override
  String modeFullAccess(String agent) {
    return 'No computador, $agent tem acesso total: esse modo não passa para o Totum.';
  }

  @override
  String get interruptThereDetail =>
      'O trabalho em andamento para onde está, também na janela do computador. O que já foi feito permanece.';

  @override
  String passageLeaves(String agent) {
    return 'Você não poderá mais usá-la no app $agent do celular: para tê-la lá de novo, reabra-a no app do computador e ligue outra vez o controle remoto.';
  }

  @override
  String get modeOnComputer => 'Modo: o do computador';

  @override
  String modeTitle(String agent) {
    return 'Quanto $agent pode fazer sem perguntar a você?';
  }

  @override
  String get queuedHeld => 'Já há uma mensagem em espera';

  @override
  String modeNow(String mode) {
    return 'Modo: $mode';
  }

  @override
  String get modePlans => 'Só planos';

  @override
  String get modePlansDetail => 'Prepara um plano e não muda nada.';

  @override
  String get modeAsks => 'Pergunta antes';

  @override
  String get modeAsksDetail => 'Pede permissões como sempre.';

  @override
  String get modeEdits => 'Edita arquivos';

  @override
  String get modeEditsDetail =>
      'Edita arquivos sem perguntar; para o resto pergunta.';

  @override
  String get modeAutomatic => 'Automático';

  @override
  String get modeAutomaticDetail =>
      'Segue sozinho e pergunta o que parece arriscado.';

  @override
  String get modeOther => 'Outro';

  @override
  String get modeCodexEdits => 'Pedir aprovação';

  @override
  String get modeCodexEditsDetail =>
      'Escreve na pasta do trabalho sem perguntar; para o resto pergunta.';

  @override
  String get modeCodexAsks => 'Pergunta antes de cada alteração';

  @override
  String get modeCodexAsksDetail =>
      'Lê sozinho; pergunta antes de alterar arquivos.';

  @override
  String get modeUnknown => 'Modo: não reconhecido';

  @override
  String get queuedTakeBack => 'Recuperar o texto';

  @override
  String get modeFull => 'Acesso total';

  @override
  String get modeUncertain =>
      'Não sei com certeza qual modo ela tinha no computador: por prudência, uso o mais restrito.';

  @override
  String get modeUnreadable => 'Não reconheço o modo escolhido no computador.';

  @override
  String get modeUnreadableChoose =>
      'Escolha um aqui ou escreva pelo computador.';

  @override
  String get modeUnreadableElsewhere => 'Escreva pelo computador.';

  @override
  String modeLowered(String agent) {
    return 'No computador, $agent não pedia nenhuma permissão. Esse modo não passa para o Totum: agora pergunta.';
  }

  @override
  String get modeWider =>
      'Para deixar fazer mais é preciso sua digital ou seu rosto.';

  @override
  String get passageGo => 'Continuar no Totum';

  @override
  String get passageWait => 'Deixar em espera';

  @override
  String get passageReady =>
      'Aberta no seu computador. Se você escrever, ela se fecha lá e continua aqui: é a mesma conversa.';

  @override
  String get passageFirstTime =>
      'Enquanto você a usa daqui, não escreva lá também. Quando você a reabre no computador, o Totum a libera.';

  @override
  String passageBusy(String agent) {
    return 'Segue assim que $agent terminar no computador.';
  }

  @override
  String get passageOpen =>
      'Aberta no seu computador: a mensagem segue sozinha assim que puder. Enquanto ficar aberta lá, talvez seja preciso dar permissões ou interromper no computador.';

  @override
  String get passageWaiting =>
      'Em espera: segue sozinha assim que você fechar esta conversa no computador.';

  @override
  String passageFollowed(String agent) {
    return 'Aberta no app $agent: escreva lá. Daqui você acompanha e responde às permissões.';
  }

  @override
  String openOtherApp(String agent) {
    return 'Abrir $agent';
  }

  @override
  String get passageLost =>
      'Sua mensagem não foi enviada. Se ainda precisar, envie de novo.';

  @override
  String get passageFailedTitle => 'Não passou para o Totum';

  @override
  String get passageFailedAction =>
      'A conversa continua aberta no seu computador, como estava. A mensagem voltou ao campo: tente de novo ou feche a conversa lá.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent vai ler como uma sugestão: não vale como o seu sim.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent sugere como continuar';
  }

  @override
  String get nextStepPick =>
      'Toque em uma para colocá-la na mensagem: você a relê antes de enviar.';

  @override
  String get nextStepElsewhere =>
      'Por enquanto, só dá para escolher no computador.';

  @override
  String get messageProgramMissingTitle =>
      'O programa deste agente não está mais no computador.';

  @override
  String get messageProgramMissingAction =>
      'Instale-o de novo no computador, ou escolha outro agente.';

  @override
  String signInNeededTitle(String agent) {
    return '$agent não está ligado à sua conta no computador.';
  }

  @override
  String signInWithCommand(String command) {
    return 'No computador, abra o Terminal, digite $command e siga os passos; depois tente de novo. O acesso feito no app dele não vale aqui.';
  }

  @override
  String get someAgent => 'O agente';

  @override
  String signInAgain(String agent) {
    return 'Parece um problema de acesso: entre de novo no $agent no computador e tente outra vez.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'Se o $agent estiver fechado no computador, ele inicia sozinho.';
  }

  @override
  String get hintComputerAsleep =>
      'Se o computador estiver suspenso ou desligado, não dá para acordá-lo daqui. O que você escreveu fica.';

  @override
  String get hintUpdatesItself =>
      'Assim que você fizer isso, esta página se atualiza sozinha. O que você escreveu fica.';

  @override
  String get newDeviceTitle => 'Um novo dispositivo pode comandar seus agentes';

  @override
  String newDeviceBody(String names) {
    return '$names agora está pareado com seu computador. Não foi você? Abra o Totum no computador e revogue.';
  }

  @override
  String get newDeviceKnown => 'Fui eu';

  @override
  String outboxAsleep(String computer) {
    return '$computer está em repouso ou sem conexão: a mensagem sai assim que ele voltar, com o Totum aberto.';
  }

  @override
  String outboxNext(String agent) {
    return 'Sai assim que $agent puder ler.';
  }

  @override
  String outboxUnsure(String computer) {
    return 'Enviada, mas não se sabe se chegou: o Totum pergunta a $computer assim que ele voltar.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer não responde: o que você escrever espera aqui e sai assim que ele voltar.';
  }

  @override
  String get outboxExpiredTitle =>
      'Uma mensagem esperou demais e não foi enviada.';

  @override
  String get outboxExpiredAction =>
      'O texto está de novo no campo: releia e envie se ainda precisar.';

  @override
  String get outboxFullTitle => 'Já há mensagens demais em espera.';

  @override
  String get outboxFullAction => 'Cancele uma ou espere o computador voltar.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens esperam por $computer',
      one: 'Uma mensagem espera por $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'Espera você: $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'Espera você: $count, talvez $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'Talvez espere você: $maybe';
  }

  @override
  String get nothingWaits => 'Nada espera você';

  @override
  String get nothingWaitsDetail =>
      'Quando um agente precisar de você, aparece aqui.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabalhos estão deixados de lado.',
      one: 'Um trabalho está deixado de lado.',
      zero: '$count trabalhos estão deixados de lado.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => 'Em andamento e concluídos';

  @override
  String get actionWriteOther => 'Escrever outra coisa';

  @override
  String actionSeeAnswers(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String answerSent(String answer) {
    return 'Enviada: $answer';
  }

  @override
  String codeLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Código, $count linhas',
      one: 'Código, $count linha',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'Testar sem computador';

  @override
  String get demoStrip => 'Dados de exemplo';

  @override
  String get demoExit => 'Sair';

  @override
  String get demoNote =>
      'Nada aqui é real e nada é salvo. Para usar seus agentes, saia e pareie seu computador.';

  @override
  String get demoComputer => 'Computador de exemplo';

  @override
  String get demoDeployTitle => 'Publicar o novo horário';

  @override
  String get demoDeployAsk =>
      'Aos sábados agora fechamos às 13h. Atualize o site.';

  @override
  String get demoDeploySaid =>
      'Mudei o horário na página de contato e no rodapé. Só falta publicar.';

  @override
  String get demoDeployWhy =>
      'Coloca no ar a página atualizada, onde todos podem ver.';

  @override
  String get demoDeployDone =>
      'Pronto: o novo horário está no ar. Também conferi a página em um telefone.';

  @override
  String get demoDeployRefused =>
      'Tudo bem, não vou publicar. A mudança está pronta para quando você quiser.';

  @override
  String get demoSearchTitle => 'Buscar receitas por ingrediente';

  @override
  String get demoSearchAsk =>
      'Permita buscar receitas pelo que a pessoa tem na geladeira.';

  @override
  String get demoSearchQuestion =>
      'Mostro também as receitas em que falta um ingrediente?';

  @override
  String get demoSearchYes => 'Sim, no fim da lista';

  @override
  String get demoSearchNo => 'Não, só as completas';

  @override
  String get demoSearchDone =>
      'A busca está pronta e segue a sua escolha. Testei com 12 receitas e ela encontra as certas.';

  @override
  String get demoTestsTitle => 'Testar os lembretes de rega';

  @override
  String get demoTestsAsk => 'Escreva testes para os lembretes de rega.';

  @override
  String get demoTestsSaid =>
      'Vou começar pelas plantas regadas todo dia e depois passo para as semanais.';

  @override
  String get demoPhotosTitle => 'Acelerar a página de fotos';

  @override
  String get demoPhotosAsk =>
      'A página de fotos demora para abrir. Você pode resolver?';

  @override
  String get demoPhotosDone =>
      'Agora a página abre em menos de um segundo; antes levava quatro. As fotos eram muito maiores que o necessário, e eu as reduzi. Elas parecem iguais.';

  @override
  String get demoReply =>
      'Esta é uma resposta de exemplo. Com o seu computador, aqui você leria a do seu agente.';
}
