// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Totum';

  @override
  String get appTitle => 'Totum — All your agents. One place.';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionDone => 'Listo';

  @override
  String get actionApprove => 'Aprobar';

  @override
  String get actionReject => 'Rechazar';

  @override
  String get actionReply => 'Responder';

  @override
  String get actionSend => 'Enviar';

  @override
  String get actionDetails => 'Detalles';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionBack => 'Atrás';

  @override
  String get actionPairComputer => 'Vincular un equipo';

  @override
  String get actionPairAgain => 'Volver a vincular';

  @override
  String get actionForgetComputer => 'Olvidar este equipo';

  @override
  String get actionForget => 'Olvidar';

  @override
  String get actionRemoveAndPairAgain => 'Quitar y volver a vincular';

  @override
  String get actionOpenSession => 'Abrir sesión';

  @override
  String get actionCheckAgain => 'Consultar';

  @override
  String get actionOpenSettings => 'Abrir ajustes';

  @override
  String get actionTypeWithKeyboard => 'Escribir con el teclado';

  @override
  String get actionEnableNotifications => 'Activar notificaciones';

  @override
  String get actionOpenSystemSettings => 'Abrir ajustes del sistema';

  @override
  String get statusWorking => 'Trabajando';

  @override
  String get statusApproval => 'Pide permiso';

  @override
  String get statusInput => 'Respuesta';

  @override
  String get statusCompleted => 'Terminado';

  @override
  String get statusAsks => 'Te pregunta';

  @override
  String get statusFinished => 'Terminado';

  @override
  String get statusError => 'Se ha detenido';

  @override
  String get statusPaused => 'En pausa';

  @override
  String get statusOffline => 'Desconocido';

  @override
  String get stateUnknown => 'Estado desconocido';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String needsYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count te esperan',
      one: '$count te espera',
    );
    return '$_temp0';
  }

  @override
  String get emptyNoSessionsNow => 'No hay sesiones en este momento.';

  @override
  String get emptySessionsWillAppear =>
      'Aquí aparecerán las sesiones de tus agentes.';

  @override
  String get replyToSession => 'Responder a una sesión';

  @override
  String updatedWithTimeState(String time, String state) {
    return 'Actualizado $time · $state';
  }

  @override
  String updatedState(String state) {
    return 'Actualizado · $state';
  }

  @override
  String get reconnectingLower => 'reconectando…';

  @override
  String get connectionClosedLower => 'conexión cerrada';

  @override
  String get loadingSessions => 'Cargando sesiones…';

  @override
  String get semanticBrandSettings => 'Totum: ajustes';

  @override
  String get semanticSettings => 'Ajustes';

  @override
  String get semanticNewTask => 'Nueva tarea';

  @override
  String get semanticRetryConnection => 'Reintentar la conexión';

  @override
  String semanticSettingsNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes te esperan',
      one: '$count solicitud te espera',
    );
    return 'Ajustes. $_temp0';
  }

  @override
  String get semanticNext => 'Siguiente';

  @override
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  ) {
    return '$agent, $device, $project. $status. $task. Actualizado $updated';
  }

  @override
  String get semanticCloseSheet => 'Cerrar';

  @override
  String get semanticCloseDetails => 'Cerrar detalles';

  @override
  String get semanticBackToCover => 'Volver a la Cover';

  @override
  String get semanticDictateReply => 'Dictar la respuesta';

  @override
  String get semanticSendReply => 'Enviar respuesta';

  @override
  String semanticTimelineRow(String time, String kind, String text) {
    return '$time, $kind: $text';
  }

  @override
  String get semanticHideTechnicalDetails => 'Ocultar los detalles técnicos';

  @override
  String get semanticShowTechnicalDetails => 'Mostrar los detalles técnicos';

  @override
  String get semanticCloseStartNotice => 'Cerrar el aviso del inicio';

  @override
  String semanticMode(String mode) {
    return 'Modo $mode';
  }

  @override
  String get semanticEndListening => 'Terminar la escucha';

  @override
  String get semanticCancelConfirmation => 'Cancelar la confirmación';

  @override
  String get connectionLive => 'Conectado';

  @override
  String get connectionReconnecting => 'Reconectando…';

  @override
  String get connectionConnecting => 'Conectando…';

  @override
  String get connectionUpdating => 'Actualizando…';

  @override
  String get connectionSyncing => 'Sincronizando…';

  @override
  String get connectionClosedLabel => 'Conexión cerrada';

  @override
  String get accessRevokedLabel => 'Acceso revocado';

  @override
  String get computerChangedLabel => 'Equipo cambiado';

  @override
  String get outdatedLabel => 'Por actualizar';

  @override
  String get phoneKeysLostLabel => 'Claves del teléfono perdidas';

  @override
  String get noComputerPaired => 'Ningún equipo vinculado';

  @override
  String get computerGeneric => 'el equipo';

  @override
  String get computerFallbackName => 'Equipo';

  @override
  String get computerShortGeneric => 'equipo';

  @override
  String unreachableTitle(String computer) {
    return 'No puedo conectar con $computer.';
  }

  @override
  String get unreachableDetail =>
      'Comprueba que el equipo esté encendido, que Totum se esté ejecutando y que el teléfono y el equipo estén en la misma red.';

  @override
  String get unreachableCompactDetail =>
      'Comprueba que esté encendido, con Totum en ejecución y en la misma red.';

  @override
  String get unreachableTipOn => 'El equipo está encendido';

  @override
  String get unreachableTipRunning => 'Totum se está ejecutando';

  @override
  String get unreachableTipNetwork =>
      'El teléfono y el equipo están en la misma red';

  @override
  String get unreachableAwayDetail => '¿Estás fuera de casa? Activa la VPN.';

  @override
  String get unreachableTipVpn =>
      'El teléfono está en la misma red o con la VPN activada';

  @override
  String get connectionLiveAway => 'Conectado · por el puente';

  @override
  String get connectionSearchingAway => 'Buscando el equipo fuera de casa…';

  @override
  String get awayUnreachableDetail =>
      'El puente no responde: comprueba tu conexión o que tu servidor esté encendido.';

  @override
  String get awayRefusedDetail =>
      'El puente ya no reconoce este teléfono: abre Totum en casa una vez y se renueva solo.';

  @override
  String get awayMissingDetail =>
      'Fuera de casa no responde: el equipo está apagado, en reposo o sin internet.';

  @override
  String get unreachableTipAwake => 'El equipo está activo y con internet';

  @override
  String get unreachableTipAway =>
      'Fuera de casa: elige cómo en Totum en el ordenador y luego abre la app en casa';

  @override
  String get awayTitle => 'Fuera de casa';

  @override
  String awayDetail(String bridge) {
    return 'Si el teléfono no está en la misma red que el ordenador, pasa por $bridge, elegido en el ordenador. En la misma red la conexión es directa.';
  }

  @override
  String get awayNeedsComputer =>
      'Para usarlo fuera de casa, elige cómo en Totum en el ordenador: Ajustes, «Fuera de casa». Luego abre la app aquí, en casa.';

  @override
  String get awayTest => 'Probar la conexión fuera de casa';

  @override
  String get awayTry => 'Probar';

  @override
  String get awayTestHint => 'Busca el equipo sin usar la red de casa.';

  @override
  String get awayTesting => 'Buscando el equipo… puede tardar un minuto.';

  @override
  String awayTestWorks(int seconds) {
    return 'Funciona: conectado en $seconds s.';
  }

  @override
  String get awayTestMissing =>
      'El equipo no responde: comprueba que esté activo, con internet y con «Fuera de casa» activado.';

  @override
  String connectionClosedWithComputer(String computer) {
    return 'La conexión con $computer está cerrada.';
  }

  @override
  String get connectionClosedGeneric =>
      'La conexión con el equipo está cerrada.';

  @override
  String get connectionClosedDetail =>
      'El equipo envió datos que esta versión de la app no sabe leer. Actualiza la app o Totum en el equipo y vuelve a intentarlo.';

  @override
  String noLongerAuthorizesWith(String computer) {
    return '$computer ya no autoriza a este teléfono.';
  }

  @override
  String get noLongerAuthorizesGeneric =>
      'El equipo ya no autoriza a este teléfono.';

  @override
  String get pairAgainToContinue =>
      'Vuelve a vincular el teléfono para seguir usándolo.';

  @override
  String computerChangedIdentityWith(String computer) {
    return '$computer ha cambiado de identidad.';
  }

  @override
  String get computerChangedIdentityGeneric =>
      'El equipo vinculado ha cambiado de identidad.';

  @override
  String get computerChangedDetail =>
      'Puede pasar tras reinstalar Totum. Vuelve a vincular el teléfono.';

  @override
  String get versionIncompatibleTitle => 'Versión no compatible.';

  @override
  String get updateAndRetryDetail =>
      'Actualiza la app en el teléfono o Totum en el equipo y vuelve a intentarlo.';

  @override
  String get outdatedTipApp => 'Actualiza la app en el teléfono';

  @override
  String get outdatedTipTotum => 'Actualiza Totum en el equipo';

  @override
  String get identityLostTitle => 'Las claves de este teléfono se han perdido.';

  @override
  String get identityLostDetail =>
      'Puede pasar tras restaurar o borrar los datos. Vuelve a vincular el equipo: se quitará la vinculación anterior.';

  @override
  String get resyncComputerRestarted => 'Equipo reiniciado: lista recargada.';

  @override
  String get resyncPermissionsUpdated =>
      'Los permisos de este teléfono se han actualizado.';

  @override
  String computerAsleepTitle(String computer, String time) {
    return '$computer entró en reposo a las $time';
  }

  @override
  String get computerAsleepDetail =>
      'Los agentes están parados hasta que despierte. Desde aquí no se puede despertar.';

  @override
  String get computerDataNotSavedNoSpace =>
      'Totum se actualizó en el ordenador y funciona, pero no había espacio en el disco para copiar los datos. Libera espacio: lo intentará de nuevo en el próximo inicio.';

  @override
  String get computerDataNotSaved =>
      'Totum se actualizó en el ordenador y funciona, pero no se pudieron copiar los datos. Lo intentará de nuevo en el próximo inicio.';

  @override
  String get computerLowBattery =>
      'El ordenador tiene poca batería: puede entrar en reposo y parar a los agentes. Conéctalo a la corriente.';

  @override
  String get computerAsleepWhileWorking =>
      'El ordenador entró en reposo con un agente trabajando. Sigue cuando lo despiertes.';

  @override
  String get accessNotGranted =>
      'El ordenador todavía no ha dado acceso a este teléfono. En el ordenador: Totum → Conexiones → Editar permisos.';

  @override
  String get resyncHistoryReset => 'Historial reiniciado: lista recargada.';

  @override
  String get resyncIdleTooLong =>
      'Conexión parada demasiado tiempo: lista recargada.';

  @override
  String get timeNow => 'ahora';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
    );
    return 'hace $_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h',
    );
    return 'hace $_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d',
    );
    return 'hace $_temp0';
  }

  @override
  String get timeOverAWeekAgo => 'hace más de una semana';

  @override
  String get riskHigh => 'Riesgo alto';

  @override
  String get riskMedium => 'Riesgo medio';

  @override
  String get riskLow => 'Riesgo bajo';

  @override
  String get riskHighLower => 'riesgo alto';

  @override
  String get riskMediumLower => 'riesgo medio';

  @override
  String get riskLowLower => 'riesgo bajo';

  @override
  String get cannotDecideHere =>
      'Ya no puedes decidir desde aquí: sigue en el ordenador.';

  @override
  String get agentNotAwaitingReply =>
      'El agente no espera una respuesta ahora.';

  @override
  String get workingIndicator => 'Trabajando…';

  @override
  String get timelineYou => 'Tú';

  @override
  String get timelineRequestKind => 'Solicitud';

  @override
  String get timelineResultKind => 'Resultado';

  @override
  String get timelineWarningKind => 'Aviso';

  @override
  String timelineRowHeader(String time, String kind) {
    return '$time · $kind';
  }

  @override
  String get taskStateUnverifiable => 'Estado no verificable';

  @override
  String get taskSessionUnreachable => 'Sesión ya no accesible';

  @override
  String get taskSessionCancelled => 'Sesión cancelada';

  @override
  String get taskSessionFailed => 'Sesión terminada con errores';

  @override
  String get taskSessionEnded => 'Sesión terminada';

  @override
  String get taskAgentReportedError => 'Detenida por un error';

  @override
  String get taskSessionPaused => 'Sesión en pausa';

  @override
  String get taskRunning => 'En ejecución';

  @override
  String get taskAwaitingApproval => 'Esperando autorización';

  @override
  String get taskAwaitingReply => 'Esperando una respuesta';

  @override
  String get timelineStateUnverifiable => 'Estado no verificable por el agente';

  @override
  String get timelineSessionRunning => 'Sesión en ejecución';

  @override
  String get timelineAwaitingDecision => 'Sesión a la espera de tu decisión';

  @override
  String get timelineAwaitingReply => 'Sesión a la espera de tu respuesta';

  @override
  String timelineRequestEntry(String risk, String action) {
    return 'Solicitud · $risk: $action';
  }

  @override
  String timelineDecisionRecorded(String action) {
    return 'Decisión registrada: $action';
  }

  @override
  String timelineDecisionApplied(String action) {
    return 'Decisión aplicada: $action';
  }

  @override
  String timelineDecisionNotDelivered(String action) {
    return 'Decisión no entregada: $action';
  }

  @override
  String timelineOutcomeUnconfirmed(String action) {
    return 'Resultado sin confirmar: $action';
  }

  @override
  String timelineRequestExpired(String action) {
    return 'Solicitud caducada sin decisión: $action';
  }

  @override
  String get capabilitySessionNotPrepared =>
      'Totum aún no está conectado a esta sesión: continúala en el ordenador o vuelve a abrirla allí';

  @override
  String get capabilityRuntimeUnsupported =>
      'La versión del agente no admite esta acción: actualízalo en el ordenador';

  @override
  String get capabilityPreviewOff =>
      'Esta acción no está activada desde el teléfono para este agente: hazla en el ordenador';

  @override
  String get capabilityNotImplemented =>
      'El agente aún no permite esta acción desde el teléfono: hazla en el ordenador';

  @override
  String get reasonSessionNotGranted =>
      'Este teléfono no tiene permiso para esta sesión.';

  @override
  String get reasonCannotReply =>
      'Este teléfono no puede responder a las preguntas de los agentes.';

  @override
  String get reasonCannotAuthorize =>
      'Este teléfono no puede autorizar las acciones de los agentes.';

  @override
  String get reasonRiskTooHigh =>
      'Riesgo demasiado alto para los permisos de este teléfono.';

  @override
  String get reasonAgentNoReplies =>
      'El agente no acepta respuestas desde aquí.';

  @override
  String get reasonAgentNoDecisions =>
      'El agente no acepta decisiones desde aquí.';

  @override
  String reasonNotConnectedRetrying(String computer) {
    return 'Sin conexión con $computer: reabriendo la conexión, luego podrás decidir.';
  }

  @override
  String reasonNotConnected(String computer) {
    return 'Sin conexión con $computer: restablece la conexión para decidir.';
  }

  @override
  String get sheetFrameTitle => 'Totum';

  @override
  String get originObserved => 'Abierta en el ordenador, seguida por Totum';

  @override
  String get originPrepared => 'Preparada por Totum';

  @override
  String get originManaged => 'Iniciada por Totum';

  @override
  String get originEnded => 'Iniciada por Totum, ya terminada';

  @override
  String get abilityApprove => 'Puedes aprobar y rechazar.';

  @override
  String get abilityReply => 'Puedes responder a las preguntas.';

  @override
  String get abilityOnlyObserve => 'Solo puedes observar.';

  @override
  String get abilityOnlyObserveUntilConnected =>
      'Solo puedes observar hasta que vuelva la conexión.';

  @override
  String get answerOnComputer =>
      'Responde en el ordenador: desde aquí, por ahora, solo puedes leer la pregunta.';

  @override
  String get abilityNothingAsked => 'Ahora no pide nada: aquí ves cómo va.';

  @override
  String get sectionResting => 'Otros trabajos';

  @override
  String get groupNoProject => 'Sin proyecto';

  @override
  String activityRead(String target) {
    return 'Lee $target';
  }

  @override
  String activityEdit(String target) {
    return 'Modifica $target';
  }

  @override
  String activityExecute(String target) {
    return 'Ejecuta $target';
  }

  @override
  String activitySearch(String target) {
    return 'Busca $target';
  }

  @override
  String activityFetch(String target) {
    return 'Consulta $target';
  }

  @override
  String activityDelegate(String target) {
    return 'Encarga a otro agente: $target';
  }

  @override
  String get activityRetry => 'El modelo no responde, reintentando';

  @override
  String activityOther(String target) {
    return 'Usa $target';
  }

  @override
  String get questionMultiSelect => 'Se puede elegir más de una respuesta.';

  @override
  String get abilityFollow => 'Puedes seguir la actividad del agente.';

  @override
  String get infoAgent => 'Agente';

  @override
  String get infoComputer => 'Equipo';

  @override
  String get infoProject => 'Proyecto';

  @override
  String get infoStatus => 'Estado';

  @override
  String get infoOrigin => 'Origen';

  @override
  String get abilitiesHeader => 'Qué puedes hacer desde aquí';

  @override
  String get technicalDetailsTitle => 'Detalles técnicos';

  @override
  String get capabilitiesPresent => 'Capacidades disponibles';

  @override
  String get capabilitiesMissing => 'Capacidades ausentes';

  @override
  String get techSession => 'Sesión';

  @override
  String get techProduct => 'Producto';

  @override
  String get techProject => 'Proyecto';

  @override
  String get techMode => 'Modo';

  @override
  String get techState => 'Estado';

  @override
  String get techRevision => 'Revisión';

  @override
  String get techConversation => 'Conversación';

  @override
  String get techExecution => 'Ejecución';

  @override
  String get techRequest => 'Solicitud';

  @override
  String get techRequestRevision => 'Revisión de la solicitud';

  @override
  String get techActionDigest => 'Huella de la acción';

  @override
  String get techRiskBasis => 'Base del riesgo';

  @override
  String get techNotPresent => 'no presente';

  @override
  String holdToVerb(String verb) {
    return 'Mantén pulsado para $verb';
  }

  @override
  String tapAgainToVerb(String verb) {
    return 'Toca otra vez para $verb';
  }

  @override
  String tapTwiceToVerb(String verb) {
    return 'Toca dos veces para $verb';
  }

  @override
  String semanticExplicitConfirmFor(String verb) {
    return 'Confirmación explícita para $verb';
  }

  @override
  String get semanticActivateAgainToConfirm =>
      'Activa otra vez para confirmar.';

  @override
  String get semanticTwoActivationsHint =>
      'Dos activaciones para confirmar: la primera prepara, la segunda envía.';

  @override
  String semanticHoldHint(String verb) {
    return 'Mantén pulsado para $verb. Con un lector de pantalla, activa dos veces: la primera prepara la confirmación, la segunda la envía.';
  }

  @override
  String get alwaysAllow => 'Permitir siempre en este chat';

  @override
  String alwaysAllowFor(String agent) {
    return 'Apruebas esta solicitud y, mientras dure este chat, $agent ya no te preguntará por:';
  }

  @override
  String get verbAlways => 'permitir siempre';

  @override
  String get verbApprove => 'aprobar';

  @override
  String get verbReject => 'rechazar';

  @override
  String get verbSendReply => 'enviar la respuesta';

  @override
  String get sensitiveOperation => 'Operación sensible';

  @override
  String get startConfirmDetail =>
      'El agente trabaja en la carpeta del proyecto con los permisos predeterminados. La sesión se abre en el teléfono en cuanto se crea.';

  @override
  String hintNotConnectedToHub(String computer) {
    return 'Sin conexión con $computer: reabriendo la conexión, luego podrás iniciar.';
  }

  @override
  String hintProjectsFailed(String computer) {
    return '$computer no respondió a la solicitud de proyectos.';
  }

  @override
  String get hintLoadingProjects =>
      'Cargando los proyectos donde puedes iniciar una sesión…';

  @override
  String get hintEmptyProjectList =>
      'Totum aún no tiene un proyecto en el que un agente pueda trabajar. En el ordenador abre Totum → Projects y añade los que te propone.';

  @override
  String get hintTruncatedProjectList =>
      'El equipo recortó la lista: faltan algunos proyectos.';

  @override
  String hintNoProjectForAgent(String agent) {
    return 'Ningún proyecto tiene $agent listo para iniciar.';
  }

  @override
  String get semanticDictateInstruction => 'Dictar la instrucción';

  @override
  String get cannotStartNoAction =>
      'Este teléfono no puede iniciar sesiones. En el ordenador: Totum → Conexiones → Editar permisos.';

  @override
  String get cannotStartClassTooLow =>
      'Este teléfono no puede iniciar sesiones de riesgo alto, y todas las sesiones lo son. En el ordenador: Totum → Conexiones → Editar permisos.';

  @override
  String get grantPermissionsFromComputer =>
      'En el ordenador: Totum → Conexiones → Editar permisos.';

  @override
  String get welcomeSentence =>
      'Aprueba, responde a los agentes de tus equipos e inicia sesiones desde el teléfono.';

  @override
  String get welcomeStepInstall => 'Instala Totum en el equipo';

  @override
  String get welcomeStepPair => 'Vincula este teléfono';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get sectionComputer => 'Equipo';

  @override
  String get sectionTheme => 'Tema';

  @override
  String get sectionNotifications => 'Notificaciones';

  @override
  String get sectionVersion => 'Versión';

  @override
  String get versionNoAway =>
      'Falta la conexión fuera de casa: solo funciona en la red del ordenador.';

  @override
  String get sectionDevelopment => 'Desarrollo';

  @override
  String fingerprintLabel(String fingerprint) {
    return 'Huella $fingerprint';
  }

  @override
  String get techChannelState => 'Estado del canal';

  @override
  String get techNone => 'ninguno';

  @override
  String get techComputerFingerprint => 'Huella del equipo';

  @override
  String get techNotAvailable => 'no disponible';

  @override
  String get techPhoneId => 'ID del teléfono';

  @override
  String get techUnknownValue => 'desconocido';

  @override
  String get techPermissions => 'Permisos';

  @override
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  ) {
    return 'destinos $destinations · clase máxima $maxClass · tipos $kinds · acciones $actions';
  }

  @override
  String get techCustody => 'Almacén';

  @override
  String get techCustodyUnreadable => 'ilegible';

  @override
  String get techCustodyPaired =>
      'equipo vinculado, identidad del teléfono presente';

  @override
  String get techCustodyIdentityLost => 'identidad del teléfono perdida';

  @override
  String get techCustodyReading => 'leyendo';

  @override
  String get techChannel => 'Canal';

  @override
  String get techChannelValue =>
      'TLS 1.3 con el certificado del equipo verificado (pinning)';

  @override
  String get devOnlyInDebug =>
      'Solo en compilaciones de depuración: nunca en versiones release.';

  @override
  String get devModeNormal => 'Normal';

  @override
  String get devSimulateRequest => 'Simular nueva solicitud';

  @override
  String get devTestUnlock => 'Probar el desbloqueo biométrico';

  @override
  String get devUnlockTestReason => 'Prueba del desbloqueo biométrico';

  @override
  String get devUnlockSuccess => 'Desbloqueo correcto';

  @override
  String get devUnlockCancelled => 'Desbloqueo cancelado';

  @override
  String get devUnlockUnavailable => 'Biometría no disponible';

  @override
  String get devUnlockFailed => 'Desbloqueo fallido';

  @override
  String get forgetComputerTitle => '¿Olvidar este equipo?';

  @override
  String forgetComputerDetail(Object computer) {
    return 'El teléfono deja de recibir las sesiones de $computer y olvida sus propias claves: en la próxima vinculación se presentará como un teléfono nuevo. Para quitarlo también del ordenador, revoca el teléfono en Totum → Conexiones.';
  }

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get languageSystem => 'Sistema';

  @override
  String languageSystemInUse(String name) {
    return 'Idioma del sistema: $name';
  }

  @override
  String get languageSystemMissing =>
      'Totum aún no está disponible en el idioma de este sistema: se usa el inglés.';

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
      'Las notificaciones no están disponibles en este teléfono.';

  @override
  String get notificationPermissionUnknown => 'Permiso sin comprobar.';

  @override
  String get notificationNotAskedYet => 'Aún no se ha pedido el permiso.';

  @override
  String get notificationAskedAtFirstPairing =>
      'El permiso se pide cuando vinculas tu primer equipo.';

  @override
  String get notificationDeniedForTotum =>
      'Las notificaciones de Totum están desactivadas en los ajustes del teléfono.';

  @override
  String get notificationAskedWhenPairing =>
      'El permiso se pide cuando vinculas un equipo.';

  @override
  String get notificationAndroidNote =>
      'Con un equipo vinculado queda una notificación fija, «Totum está conectado al equipo»: sirve para mantener abierta la conexión mientras la app está en segundo plano.';

  @override
  String get notificationIosNote =>
      'En iPhone el aviso llega solo mientras la app sigue activa en segundo plano: al cabo de un rato iOS la suspende y desde entonces Totum no puede avisarte hasta que la vuelvas a abrir.';

  @override
  String get notificationIosClosedNote =>
      'Con la app cerrada, el aviso pasa por el servicio de Totum y por Apple, y solo dice que hay novedades: ni de qué agente ni sobre qué. Si desactivas los avisos, el servicio no se usa.';

  @override
  String get notificationSettingsFailed =>
      'Los ajustes del teléfono no se abren.';

  @override
  String notificationGroupedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones te esperan',
      one: '$count sesión te espera',
    );
    return '$_temp0';
  }

  @override
  String get channelRequestsName => 'Solicitudes';

  @override
  String get channelRequestsDescription => 'Sesiones que esperan tu decisión.';

  @override
  String get channelConnectionName => 'Conexión';

  @override
  String get channelConnectionDescription =>
      'La notificación fija que mantiene abierta la conexión con el equipo en segundo plano.';

  @override
  String get connectionNotificationBody => 'Totum está conectado al equipo';

  @override
  String get pairingIntro =>
      'Abre Totum en el equipo e inicia la vinculación: te mostrará un código para escanear o escribir.';

  @override
  String get pairingScanQr => 'Escanear el código QR';

  @override
  String get pairingEnterShortCode => 'Introducir el código corto';

  @override
  String get pairingScanPrompt =>
      'Apunta la cámara al código QR que muestra el equipo.';

  @override
  String get pairingManualIntro =>
      'El equipo muestra una dirección y un código de seis cifras.';

  @override
  String get pairingAddressLabel => 'Dirección del equipo';

  @override
  String get pairingCodeLabel => 'Código corto';

  @override
  String get pairingStart => 'Iniciar la vinculación';

  @override
  String get pairingVerificationCode => 'Código de verificación';

  @override
  String get pairingCompareCode =>
      'Compara este código con el que muestra el equipo.';

  @override
  String pairingAttemptsUsed(int used, int total) {
    return 'Intentos usados: $used de $total.';
  }

  @override
  String get pairingAwaitingComputer => 'Esperando al equipo…';

  @override
  String get pairingSendingRequest => 'Enviando la solicitud al equipo…';

  @override
  String get pairingVerifyingComputer => 'Verificando el equipo…';

  @override
  String get pairingConfirmOnComputer =>
      'Confirma en el equipo: espera el resultado.';

  @override
  String get pairingInterrupted => 'Vinculación interrumpida.';

  @override
  String get pairingConfirmedNotSaved =>
      'El equipo confirmó, pero la vinculación no se guardó: vuelve a intentarlo.';

  @override
  String get pairingWaitingForComputer =>
      'Vinculado, a la espera de la confirmación del ordenador…';

  @override
  String pairingConnectedTo(String computer) {
    return 'Conectado a $computer.';
  }

  @override
  String get pairingFirstContactFailedTitle =>
      'El ordenador todavía no ha respondido.';

  @override
  String pairingFirstContactFailedDetail(String computer) {
    return 'La vinculación está guardada. Comprueba que $computer esté encendido y en la misma red, y vuelve a intentarlo.';
  }

  @override
  String get removePreviousPairingTitle => '¿Quitar la vinculación anterior?';

  @override
  String get pairingIdentityLostDetail =>
      'Para volver a vincular el equipo hay que quitar la vinculación anterior: sus claves ya no hacen falta.';

  @override
  String get pairingInvalidCode =>
      'El código no es válido: compruébalo en el equipo.';

  @override
  String get pairingInvalidQr =>
      'El código QR no es válido o pertenece a otro equipo.';

  @override
  String get pairingInvalidAddress => 'La dirección del equipo no es válida.';

  @override
  String get pairingAskNewCode =>
      'El código no es válido: pide uno nuevo al equipo.';

  @override
  String get pairingExpired =>
      'El código caducó: pide uno nuevo al equipo y vuelve a intentarlo.';

  @override
  String get pairingCancelled =>
      'El equipo canceló la vinculación. No se vinculó ningún equipo: puedes volver a intentarlo.';

  @override
  String get pairingAttemptsExhausted =>
      'Intentos agotados: pide un código nuevo al equipo.';

  @override
  String get pairingInvalidMessage =>
      'El equipo envió un mensaje no válido: vuelve a intentar la vinculación.';

  @override
  String get pairingUnexpectedMessage =>
      'El equipo envió un mensaje inesperado: vuelve a intentar la vinculación.';

  @override
  String get pairingUnsupportedSchema =>
      'Versión no compatible: actualiza la app o Totum en el equipo.';

  @override
  String get pairingConfirmationFailed =>
      'La confirmación del equipo no es válida: vuelve a intentar la vinculación.';

  @override
  String get pairingChannelRejected =>
      'El canal seguro rechazó un mensaje: vuelve a intentar la vinculación.';

  @override
  String get pairingInvalidData =>
      'Los datos recibidos del equipo no son válidos: vuelve a intentar la vinculación.';

  @override
  String get pairingVerificationMismatch =>
      'El código de verificación no coincide: compáralo con el que muestra el equipo.';

  @override
  String get pairingOutcomeMismatch =>
      'El resultado de la vinculación no se puede verificar: vuelve a intentarlo.';

  @override
  String get pairingInvalidState =>
      'La vinculación está en un estado inesperado: vuelve a intentarlo.';

  @override
  String get pairingChannelUnavailable =>
      'El equipo no ha indicado al teléfono cómo conectarse. Actualiza y vuelve a abrir Totum en el equipo y muestra un código nuevo.';

  @override
  String get pairingConnectionLost =>
      'Se perdió la conexión con el equipo: vuelve a intentar la vinculación.';

  @override
  String get pairingMessageTooLarge =>
      'El equipo envió un mensaje demasiado grande: vuelve a intentar la vinculación.';

  @override
  String get pairingUnreachable =>
      'No se puede conectar con el equipo. Comprueba que el teléfono y el equipo estén en la misma red, por ejemplo la misma wifi, y vuelve a intentarlo.';

  @override
  String get pairingIdentityNewerApp =>
      'Los datos guardados usan una versión más reciente que esta app: actualízala.';

  @override
  String get pairingIdentityUnreadable =>
      'No se pueden leer los datos guardados en este teléfono.';

  @override
  String get pairingFailed => 'La vinculación falló: vuelve a intentarlo.';

  @override
  String pairingAlreadyAssociated(String computer) {
    return 'Este teléfono ya está vinculado a $computer. Revócalo en Totum → Conexiones y vuelve a intentarlo.';
  }

  @override
  String get messageStartNeedsConfirmationTitle =>
      'Este inicio requiere una confirmación explícita.';

  @override
  String get messageActionNeedsConfirmationTitle =>
      'Esta acción requiere una confirmación explícita.';

  @override
  String get messageHoldConfirmAction =>
      'Mantén pulsado el botón de confirmación hasta el final.';

  @override
  String get messageRequestChangedTitle =>
      'La solicitud ha cambiado mientras tanto.';

  @override
  String get messageRequestChangedAction =>
      'Lee de nuevo la versión actualizada y decide otra vez.';

  @override
  String get messageRequestUpdatedTitle => 'La solicitud se ha actualizado.';

  @override
  String get messageRequestUpdatedAction =>
      'Espera la actualización y decide otra vez.';

  @override
  String get messageAlreadyResolvedTitle => 'Solicitud ya cerrada.';

  @override
  String get messageAlreadyResolvedAction =>
      'Se decidió en otro lugar, por ejemplo desde el equipo. No hay nada que hacer.';

  @override
  String get messageRequestExpiredTitle => 'Solicitud caducada.';

  @override
  String get messageRequestExpiredAction =>
      'Ya no se puede decidir desde aquí: comprueba en el equipo si sigue siendo necesaria.';

  @override
  String get messageStartUnsupportedTitle =>
      'El agente no puede iniciar sesiones de forma remota.';

  @override
  String get messageActionUnsupportedTitle =>
      'Esta acción no está disponible para esta sesión.';

  @override
  String get messageStartFromComputerAction =>
      'Inicia la sesión desde el equipo.';

  @override
  String get messageContinueFromComputerAction => 'Continúa desde el equipo.';

  @override
  String get messageNoAgentReadyTitle =>
      'Ningún agente está listo para iniciar.';

  @override
  String get messageNoAgentReadyAction =>
      'Reinténtalo más tarde o comprueba el agente en el equipo.';

  @override
  String get messageTargetUnavailableTitle =>
      'La sesión o la solicitud no están accesibles en este momento.';

  @override
  String get messageTargetUnavailableAction =>
      'Reinténtalo dentro de un momento; si no vuelve, compruébalo en el equipo.';

  @override
  String get messageProjectNotListedTitle =>
      'El proyecto ya no está en la lista del equipo.';

  @override
  String get messageProjectNotListedAction =>
      'Vuelve a abrir «Nueva tarea» para actualizar la lista, o compruébalo en el equipo.';

  @override
  String get messageProductAmbiguousTitle =>
      'Qué agente iniciar no se puede elegir desde aquí.';

  @override
  String get messageOperationRejectedTitle =>
      'El agente no aceptó la carpeta ni la instrucción.';

  @override
  String get messageCheckProjectAction =>
      'Comprueba el proyecto en el equipo y vuelve a intentarlo.';

  @override
  String get messageStartRejectedTitle => 'El inicio no fue aceptado.';

  @override
  String get messageStartRejectedAction =>
      'Comprueba el agente y el proyecto en el equipo y vuelve a intentarlo.';

  @override
  String get messageCommandInvalidTitle =>
      'El comando no es válido para esta solicitud.';

  @override
  String get messageCommandInvalidAction =>
      'Lee de nuevo la solicitud y reinténtalo.';

  @override
  String get messageAnotherStartTitle => 'Hay otro inicio en curso.';

  @override
  String get messageAnotherStartAction =>
      'Espera su resultado y vuelve a intentarlo.';

  @override
  String get messageTooManyCommandsTitle => 'Demasiados comandos seguidos.';

  @override
  String get messageWaitAndRetryAction =>
      'Espera un momento y vuelve a intentarlo.';

  @override
  String get messageAgentStartFailedTitle =>
      'El agente no pudo iniciar la sesión.';

  @override
  String get messageAgentRejectedTitle => 'El agente no aceptó el comando.';

  @override
  String get messageCheckAgentAction =>
      'Comprueba el agente en el equipo y vuelve a intentarlo.';

  @override
  String get messageProtocolTitle => 'Versión del protocollo no compatible.';

  @override
  String get messageUpdateAction => 'Actualiza la app o Totum en el equipo.';

  @override
  String get messageCannotStartTitle =>
      'Este teléfono no puede iniciar sesiones.';

  @override
  String get messageCannotDecideHighRiskTitle =>
      'Este teléfono no puede decidir acciones de riesgo tan alto.';

  @override
  String get messageAllowStartAction =>
      'En el ordenador: Totum → Conexiones → Editar permisos, o inicia desde allí.';

  @override
  String get messageRaiseClassAction =>
      'En el ordenador: Totum → Conexiones → Editar permisos, o decide desde allí.';

  @override
  String get messageNoSessionPermissionTitle =>
      'Este teléfono no tiene permiso para esta sesión.';

  @override
  String get messageNoProjectPermissionTitle =>
      'Este teléfono no tiene permiso para este proyecto.';

  @override
  String get messageNoKindPermissionTitle =>
      'Este teléfono no puede gestionar este tipo de solicitud.';

  @override
  String get messageDecisionsSuspendedTitle =>
      'Las decisiones remotas están suspendidas para este agente.';

  @override
  String get messageDecideFromComputerAction => 'Decide desde el equipo.';

  @override
  String get messageNoPermissionTitle =>
      'Este teléfono no tiene permiso para hacerlo.';

  @override
  String get messageDecisionAppliedTitle => 'Decisión aplicada.';

  @override
  String get messageCommandCancelledTitle => 'Comando cancelado.';

  @override
  String get messageNoEffectDecideAgainAction =>
      'No tuvo efecto: si hace falta, decide otra vez.';

  @override
  String get messageOutcomeUnknownTitle => 'Resultado sin confirmar.';

  @override
  String get messageCommandExpiredTitle => 'Comando caducado.';

  @override
  String get messageAgentCouldNotApplyTitle =>
      'El agente no pudo aplicar la decisión.';

  @override
  String get messageComputerRejectedTitle => 'El equipo rechazó el comando.';

  @override
  String get messageRetryOrCheckPermissionsAction =>
      'Reinténtalo; si sigue rechazado, comprueba los permisos en el equipo.';

  @override
  String get messageStartSentTitle => 'Inicio enviado…';

  @override
  String get messageCommandSentTitle => 'Comando enviado…';

  @override
  String get messageStartRegisteredTitle => 'Inicio registrado por el equipo…';

  @override
  String get messageCommandRegisteredTitle =>
      'Comando registrado por el equipo…';

  @override
  String get messageAgentCreatingSessionTitle =>
      'El agente está creando la sesión…';

  @override
  String get messageDecisionDeliveredTitle => 'Entregada al agente.';

  @override
  String get messageCommandDeliveredTitle => 'Comando entregado al agente…';

  @override
  String get messageSessionStartedTitle => 'Sesión iniciada.';

  @override
  String get messageStartCancelledTitle => 'Inicio cancelado.';

  @override
  String get messageStartExpiredTitle => 'Inicio caducado.';

  @override
  String get messageAgentFailedTitle => 'Operación fallida del agente.';

  @override
  String get messageStartRejectedByComputerTitle =>
      'Inicio rechazado por el equipo.';

  @override
  String get messageCommandRejectedByComputerTitle =>
      'Comando rechazado por el equipo.';

  @override
  String get outcomeAgentNoAckCap => 'El agente no confirmó el resultado';

  @override
  String get outcomeConnectionLostCap =>
      'Se interrumpió la conexión con el agente';

  @override
  String get outcomeNoSignCap => 'El agente no dio señal antes del plazo';

  @override
  String get outcomeUnverifiableCap => 'El resultado no se puede verificar';

  @override
  String get outcomeAgentNoAck => 'el agente no confirmó el resultado';

  @override
  String get outcomeConnectionLost =>
      'se interrumpió la conexión con el agente';

  @override
  String get outcomeNoSign => 'el agente no dio señal antes del plazo';

  @override
  String get outcomeUnverifiable => 'el resultado no se puede verificar';

  @override
  String outcomeWithSessionAction(String cause) {
    return '$cause, pero consta una sesión creada: compruébala en el equipo antes de reintentar, puede que ya esté trabajando.';
  }

  @override
  String outcomeNoSessionAction(String reason) {
    return 'No des por hecho ni el éxito ni el fallo: $reason, compruébalo en el equipo antes de reintentar.';
  }

  @override
  String get messageSessionWillAppearAction =>
      'Aparece en la lista en un momento: si no la ves, vuelve a abrir la app.';

  @override
  String get messageStartFailedWithSessionTitle =>
      'Inicio fallido: la sesión existe pero no arrancó.';

  @override
  String get messageCheckSessionAction =>
      'Compruébala en el equipo antes de reintentar.';

  @override
  String get messageStartFailedNoSessionTitle =>
      'Inicio fallido: no se creó ninguna sesión.';

  @override
  String get messageStartOutcomeUnknownTitle =>
      'Resultado del inicio sin confirmar.';

  @override
  String get messageComputerRestartedAction =>
      'Totum en el equipo se reinició antes de entregarlo. No se creó ninguna sesión: vuelve a intentarlo.';

  @override
  String get messageNotTakenInChargeAction =>
      'El equipo no lo tomó a tiempo. No se creó ninguna sesión: vuelve a intentarlo.';

  @override
  String get messageComputerRejectedStartTitle =>
      'El equipo rechazó el inicio.';

  @override
  String get messageNoConnectionTitle => 'Sin conexión con el equipo.';

  @override
  String get messageCommandNotSentAction =>
      'El comando no salió: reinténtalo cuando vuelva la conexión.';

  @override
  String get messageSendFailedTitle => 'Envío fallido.';

  @override
  String get messageSendFailedAction =>
      'El resultado no se conoce: al reconectar, la app pregunta al equipo antes de reenviar.';

  @override
  String get messageStartNotSentAction =>
      'El inicio no salió: reinténtalo cuando vuelva la conexión.';

  @override
  String get messageExpiredInQueueTitle =>
      'Comando caducado antes de enviarse.';

  @override
  String get messageNeverSentAction =>
      'Nunca se envió: si hace falta, decide otra vez.';

  @override
  String get messageDiscardedTitle => 'La app descartó el comando.';

  @override
  String get messageDiscardedAction =>
      'Algo en el comando no es válido. Reinténtalo; si vuelve a pasar, actualiza la app.';

  @override
  String get messageUnlockUnavailableTitle =>
      'Desbloqueo biométrico no disponible.';

  @override
  String get messageUnlockDecideAction =>
      'Configura la huella o el rostro en el teléfono, o decide desde el equipo. La decisión no salió.';

  @override
  String get messageUnlockStartAction =>
      'Configura la huella o el rostro en el teléfono, o inicia la sesión desde el equipo. El inicio no salió.';

  @override
  String get messageRequestClosedTitle => 'Esta solicitud ya no está abierta.';

  @override
  String get messageNothingToDecideAction =>
      'No hay nada que decidir: comprueba en el equipo si sigue siendo necesaria.';

  @override
  String get messageAgentNotWaitingTitle =>
      'El agente ya no espera una respuesta.';

  @override
  String get messageNothingToSendAction => 'No hay nada que enviar.';

  @override
  String get messageReplyFromComputerAction => 'Responde desde el equipo.';

  @override
  String get messageStartInProgressTitle => 'Ya hay un inicio en curso.';

  @override
  String get messageWaitOutcomeAction =>
      'Espera su resultado antes de iniciar otro.';

  @override
  String get messageStartExpiredNoReceiptTitle => 'Inicio caducado sin recibo.';

  @override
  String get messageStoppedFollowingAction =>
      'El cliente dejó de seguirlo. Sin reenvío, sin sesión confirmada: compruébalo en el equipo.';

  @override
  String get messageStartNotRegisteredTitle =>
      'Inicio caducado y no registrado por el equipo.';

  @override
  String get messageNoSessionRetryAction =>
      'No se creó ninguna sesión: vuelve a intentarlo.';

  @override
  String get messageStartLateTitle => 'Inicio sin confirmar.';

  @override
  String messageStartLateAction(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return 'Sin resultado en $_temp0: el inicio no está confirmado. Consúltalo de nuevo o compruébalo en el equipo.';
  }

  @override
  String get sessionStartedToast => 'Sesión iniciada: toca aquí para abrirla.';

  @override
  String get biometricConfirmReason => 'Confirma que eres tú';

  @override
  String get dictationOnDeviceNotice =>
      'El dictado se hace en este teléfono: el audio no sale del dispositivo.';

  @override
  String get dictationServiceNotice =>
      'El dictado usa el servicio de voz del teléfono, que puede enviar el audio a Apple o a Google.';

  @override
  String get dictationAskServiceTitle =>
      'Este teléfono no puede dictar por sí solo';

  @override
  String get dictationAskServiceAction =>
      'Puedes usar su servicio de voz: el audio puede llegar a Apple o a Google.';

  @override
  String get dictationUseService => 'Usar el servicio de voz';

  @override
  String get dictationServiceSettingNote =>
      'Solo hace falta si el teléfono no puede dictar por sí solo. El audio puede llegar a Apple o a Google.';

  @override
  String get dictationNoMicrophoneTitle => 'Totum no puede usar el micrófono.';

  @override
  String get dictationNoMicrophoneAction =>
      'Para dictar, dale a Totum el permiso del micrófono en los ajustes del teléfono (en iPhone también el reconocimiento de voz) y vuelve a intentarlo.';

  @override
  String get dictationNoServiceTitle =>
      'El reconocimiento de voz del teléfono no está disponible.';

  @override
  String get dictationNoServiceAction =>
      'Desde este teléfono no se puede dictar ahora: escribe lo que quieres decir con el teclado.';

  @override
  String get dictationNoSpeechTitle => 'No te he oído.';

  @override
  String get dictationNoSpeechAction =>
      'Acércate al micrófono y dicta de nuevo.';

  @override
  String get dictationNetworkTitle => 'El servicio de voz no respondió.';

  @override
  String get dictationNetworkAction =>
      'Comprueba la conexión y dicta de nuevo.';

  @override
  String get dictationAudioTitle => 'El micrófono no está disponible.';

  @override
  String get dictationAudioAction =>
      'Quizá lo esté usando otra app: ciérrala y dicta de nuevo.';

  @override
  String get dictationBusyTitle => 'El servicio de voz está ocupado.';

  @override
  String get dictationBusyAction => 'Espera un momento y dicta de nuevo.';

  @override
  String get dictationLanguageTitle =>
      'El idioma no está disponible para el dictado.';

  @override
  String get dictationLanguageAction =>
      'Añade el idioma en los ajustes del teléfono, o escribe con el teclado.';

  @override
  String get dictationDisabledTitle =>
      'El reconocimiento de voz está desactivado.';

  @override
  String get dictationDisabledAction =>
      'Actívalo en los ajustes del teléfono, o escribe con el teclado.';

  @override
  String get dictationListenFailedTitle => 'La escucha no empezó.';

  @override
  String get dictationListenFailedAction =>
      'Dicta de nuevo; si no empieza, cierra y vuelve a abrir la app.';

  @override
  String get dictationInterruptedTitle => 'El dictado se interrumpió.';

  @override
  String get dictationInterruptedAction =>
      'Dicta de nuevo; si sigue pasando, escribe con el teclado.';

  @override
  String get voicePreparingMicrophone => 'Preparando el micrófono…';

  @override
  String get voiceListeningPrompt => 'Te escucho: puedes hablar.';

  @override
  String get voiceListeningOrAsk =>
      'Te escucho: dime qué necesitas, o pregunta «¿qué hace Codex?»';

  @override
  String get voiceSettingsFailed =>
      'No puedo abrir los ajustes: ábrelos desde el teléfono.';

  @override
  String get permissionCamera =>
      'La cámara sirve para leer el código QR de vinculación.';

  @override
  String get permissionFaceId =>
      'Face ID sirve para desbloquear Totum en este dispositivo.';

  @override
  String get permissionLocalNetwork =>
      'Totum usa la red local para conectarse al equipo que ejecuta el daemon.';

  @override
  String get permissionMicrophone =>
      'El micrófono sirve para dictar a Totum tus respuestas para los agentes y las instrucciones de las tareas nuevas.';

  @override
  String get permissionSpeechRecognition =>
      'El reconocimiento de voz del teléfono convierte en texto lo que dictas para los agentes. Cuando el teléfono lo permite, tu voz no sale del dispositivo.';

  @override
  String get requestChanged =>
      'La solicitud ha cambiado: vuelve a leerla antes de decidir.';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get timelineTitle => 'Historial';

  @override
  String failureUnknown(String agent) {
    return '$agent no dijo el motivo: míralo en el ordenador.';
  }

  @override
  String get fullMessageLoading => 'Cargando la respuesta completa…';

  @override
  String get fullMessageMissing =>
      'Aquí falta la parte central: la respuesta completa está en el ordenador.';

  @override
  String get conversationLoading => 'Cargando los mensajes anteriores…';

  @override
  String get conversationMissing =>
      'Ahora no puedo leer los mensajes anteriores.';

  @override
  String get conversationPartial =>
      'El agente ha resumido lo anterior: esos mensajes ya no se pueden leer desde aquí.';

  @override
  String noticeAuthorization(String agent) {
    return '$agent pide una autorización';
  }

  @override
  String noticeAnswer(String agent) {
    return '$agent espera una respuesta';
  }

  @override
  String noticeFinished(String agent) {
    return '$agent ha terminado';
  }

  @override
  String noticeFailed(String agent) {
    return '$agent se detuvo por un error';
  }

  @override
  String notificationNewsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Novedades de $count sesiones',
      one: 'Novedades de $count sesión',
    );
    return '$_temp0';
  }

  @override
  String semanticSelectedSession(String row) {
    return 'Seleccionada. $row';
  }

  @override
  String get actionInterrupt => 'Detener';

  @override
  String get verbInterrupt => 'interrumpir';

  @override
  String get verbSendInstruction => 'enviar la instrucción';

  @override
  String interruptTitle(String agent) {
    return '¿Interrumpir $agent?';
  }

  @override
  String get interruptDetail =>
      'El trabajo en curso se detiene donde está. Lo ya hecho se conserva.';

  @override
  String get answerAllFirst => 'Responde antes a todas las preguntas.';

  @override
  String get answerOther => 'Escribe otra respuesta…';

  @override
  String get decideFirst => 'Primero aprueba o rechaza la solicitud abierta.';

  @override
  String get abilityInstruct => 'Puedes darle una instrucción.';

  @override
  String get abilityInterrupt => 'Puedes interrumpirlo.';

  @override
  String suggestToAgent(String agent) {
    return 'Sugerir a $agent';
  }

  @override
  String suggestWhenFinished(String agent) {
    return 'Disponible cuando $agent termine la próxima respuesta.';
  }

  @override
  String suggestOnItsWay(String agent) {
    return 'La sugerencia está en camino: espero a que $agent la retome.';
  }

  @override
  String suggestDetail(String agent) {
    return '$agent la lee como una sugerencia tuya, no como un permiso. Puede hacer enseguida lo que ya tiene permitido en el ordenador.';
  }

  @override
  String autonomyEdits(String agent) {
    return 'En la última señal, $agent modificaba archivos sin preguntarte.';
  }

  @override
  String autonomyAutomatic(String agent) {
    return 'En la última señal, $agent estaba en modo automático: puede actuar sin preguntarte.';
  }

  @override
  String autonomyEverything(String agent) {
    return 'En la última señal, $agent no pedía ningún permiso: puede hacerlo todo sin preguntarte.';
  }

  @override
  String get suggestionSentTitle => 'Sugerencia enviada';

  @override
  String suggestionResumedTitle(String agent) {
    return 'Retomada por $agent';
  }

  @override
  String get suggestionNotDeliveredTitle => 'Sugerencia no entregada';

  @override
  String suggestionNotDeliveredAction(String agent) {
    return '$agent no la ha recibido y no queda nada en cola. Puedes escribirla de nuevo.';
  }

  @override
  String suggestionUnsureTitle(String agent) {
    return 'Enviada, pero no sé si $agent la ha retomado';
  }

  @override
  String get suggestionUnsureAction =>
      'Mira la sesión antes de enviarla de nuevo.';

  @override
  String get verbSendSuggestion => 'enviar la sugerencia';

  @override
  String get abilitySuggest =>
      'Puedes enviarle una sugerencia cuando haya terminado de responder.';

  @override
  String get reasonSessionGone =>
      'Totum ya no ve esta sesión. Vuelve a abrirla en el ordenador para continuar.';

  @override
  String get nothingToInterrupt =>
      'Ya ha terminado: no queda nada que interrumpir.';

  @override
  String get sessionMissing =>
      'Totum ya no ve esta sesión. Si sigue abierta en el ordenador, la encontrarás en la lista.';

  @override
  String get backToList => 'Volver a la lista';

  @override
  String get pairingWrongCode =>
      'El código no coincide. Muestra uno nuevo en el ordenador y escribe ese.';

  @override
  String messageAgentBusyTitle(String agent) {
    return '$agent sigue trabajando: el mensaje no se ha enviado.';
  }

  @override
  String get messageAgentBusyAction =>
      'Vuelve a enviarlo cuando termine, o interrúmpelo.';

  @override
  String agentWaits(String agent) {
    return '$agent te espera';
  }

  @override
  String get actionHandOff => 'Encargar';

  @override
  String get readWhole => 'Leer todo';

  @override
  String get onlyRefuse =>
      'Este comando no se puede mostrar entero con seguridad: es demasiado largo o contiene caracteres que no se ven. Desde aquí solo puedes rechazarlo; para aprobarlo, usa el ordenador.';

  @override
  String get secretsCovered => 'Los secretos aparecen como •••.';

  @override
  String get wantsPermission => 'Pide permiso para esto';

  @override
  String get actionShowAll => 'Mostrar todo';

  @override
  String writeWhenFinished(String agent) {
    return '$agent está trabajando: podrás escribirle cuando termine.';
  }

  @override
  String get handOffTitle => '¿Qué necesitas?';

  @override
  String get handOffHint =>
      'Dilo con tus palabras. Por ejemplo: una app para reservar mesas en mi restaurante';

  @override
  String get handOffWho => '¿A quién se lo encargo?';

  @override
  String get handOffWhere => '¿Dónde trabaja?';

  @override
  String handOffTo(String agent) {
    return 'Encargar a $agent';
  }

  @override
  String othersCount(int count) {
    return '$count más';
  }

  @override
  String allCount(int count) {
    return 'Todos ($count)';
  }

  @override
  String get searchHint => 'Buscar';

  @override
  String get searchNothing => 'Sin resultados.';

  @override
  String get searchWorks => 'Buscar un trabajo';

  @override
  String get searchRecent => 'Recientes';

  @override
  String searchNoWorks(String words) {
    return 'Ningún trabajo con «$words»';
  }

  @override
  String get passOn => 'Pasar a otro agente';

  @override
  String passOnIntro(String agent) {
    return 'Parte de esta respuesta de $agent:';
  }

  @override
  String get interruptedWork =>
      'Se detuvo a medias: el programa se cerró mientras trabajaba.';

  @override
  String get interruptedResume =>
      'Se detuvo a medias: el programa se cerró mientras trabajaba. Escribe para continuar desde aquí.';

  @override
  String messageNotTakenTitle(String agent) {
    return '$agent no puede recibir el mensaje ahora: no se ha enviado.';
  }

  @override
  String get messageNotTakenAction =>
      'Si el chat está abierto en el ordenador, ciérralo allí e inténtalo de nuevo.';

  @override
  String queuedWaiting(String agent) {
    return 'En espera: sale solo en cuanto $agent termine.';
  }

  @override
  String get mayNeedYou => 'Quizá espera una respuesta tuya en el ordenador';

  @override
  String get queuedWithdraw => 'Cancelar el mensaje';

  @override
  String get queuedLost =>
      'Tu mensaje no se envió: el trabajo se detuvo antes.';

  @override
  String queuedTooLate(String agent) {
    return 'Demasiado tarde: $agent ya lo ha tomado.';
  }

  @override
  String get queuedWithdrawn => 'Mensaje cancelado.';

  @override
  String get filterAgent => 'Agente';

  @override
  String get filterStage => 'En qué punto está';

  @override
  String get filterProject => 'Proyecto';

  @override
  String get filterOrder => 'Orden';

  @override
  String get orderRecent => 'Más recientes';

  @override
  String get orderWaiting => 'Quién te espera';

  @override
  String get phaseWaiting => 'Te esperan';

  @override
  String get phaseWorking => 'Trabajando';

  @override
  String get phaseDone => 'Terminados';

  @override
  String get phaseStopped => 'Detenidos';

  @override
  String get filterClear => 'Borrar';

  @override
  String get filterNothing => 'Ningún trabajo con estos filtros.';

  @override
  String get filterApprovals => 'Por aprobar';

  @override
  String get filterQuestions => 'Preguntas';

  @override
  String worksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos',
      one: '$count trabajo',
    );
    return '$_temp0';
  }

  @override
  String showWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count trabajos',
      one: 'Mostrar $count trabajo',
    );
    return '$_temp0';
  }

  @override
  String filterHidesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos más te esperan',
      one: '$count trabajo más te espera',
    );
    return '$_temp0';
  }

  @override
  String get sectionAgents => 'Agentes';

  @override
  String get sectionSecurity => 'Seguridad';

  @override
  String get sectionVoice => 'Voz';

  @override
  String get sectionLook => 'Aspecto';

  @override
  String get sectionInfo => 'Información';

  @override
  String get forgetComputerHint => 'Borra la conexión y las claves';

  @override
  String get tellAuthorization => 'Pide un permiso';

  @override
  String get tellAnswer => 'Te hace una pregunta';

  @override
  String get tellFinished => 'Ha terminado';

  @override
  String get tellFailed => 'Se detiene por un error';

  @override
  String get quietNights => 'Silencio de 22 a 8';

  @override
  String get quietNightsHint => 'Solo llegan los permisos';

  @override
  String get confirmPermissions => 'Aprobar un permiso';

  @override
  String get confirmIfRisky => 'Huella si es arriesgado';

  @override
  String get confirmAlways => 'Siempre huella';

  @override
  String get confirmSends => 'Responder y encargar';

  @override
  String get sendsStart => 'Un toque, huella para encargar';

  @override
  String get sendsNone => 'Un toque para todo';

  @override
  String get sendsAll => 'Huella para todo';

  @override
  String get lockApp => 'Bloquear la app';

  @override
  String get lockAppHint => 'Huella o rostro cada vez que la abres';

  @override
  String get proofUnavailable =>
      'Para elegir esto, configura antes la huella o el rostro en el teléfono.';

  @override
  String get dictationLanguage => 'Idioma del dictado';

  @override
  String get likeTheApp => 'Como la app';

  @override
  String get appLanguageLabel => 'Idioma de la app';

  @override
  String get accentLabel => 'Color de los botones';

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
  String get agentShowWorks => 'Ver sus tareas';

  @override
  String get agentSymbol => 'Símbolo';

  @override
  String get agentColor => 'Color';

  @override
  String get agentOwnLogo => 'Su logo';

  @override
  String get agentLookNote =>
      'Se aplican donde aparezca el agente, también en la pantalla exterior.';

  @override
  String get signTerminal => 'Terminal';

  @override
  String get signCode => 'Código';

  @override
  String get signBinary => 'Ceros y unos';

  @override
  String get signCursor => 'Cursor de texto';

  @override
  String get signBranch => 'Rama';

  @override
  String get signCircuits => 'Circuitos';

  @override
  String get signBraces => 'Llaves';

  @override
  String get signLaptop => 'Portátil';

  @override
  String get signRobot => 'Robot';

  @override
  String get signChip => 'Chip';

  @override
  String get signAt => 'Arroba';

  @override
  String get signNetwork => 'Red';

  @override
  String get signDialog => 'Diálogo';

  @override
  String get signFile => 'Archivo';

  @override
  String get signFolder => 'Carpeta';

  @override
  String get signWindow => 'Ventana';

  @override
  String get signColumns => 'Dos paneles';

  @override
  String get signPullRequest => 'Propuesta';

  @override
  String get signMerge => 'Fusión';

  @override
  String get signSearch => 'Búsqueda';

  @override
  String get signBrackets => 'Corchetes';

  @override
  String get signRegex => 'Punto y asterisco';

  @override
  String get signHash => 'Almohadilla';

  @override
  String get signBug => 'Bug';

  @override
  String get signPackage => 'Paquete';

  @override
  String get signWorkflow => 'Proceso';

  @override
  String get signBlocks => 'Módulos';

  @override
  String get signKeyboard => 'Teclado';

  @override
  String get signMouse => 'Ratón';

  @override
  String get signDatabase => 'Base de datos';

  @override
  String get signServer => 'Servidor';

  @override
  String get signCloud => 'Nube';

  @override
  String get signWifi => 'Wi-Fi';

  @override
  String get signPlug => 'Enchufe';

  @override
  String get signKey => 'Llave';

  @override
  String get signMonitor => 'Monitor';

  @override
  String get signPhone => 'Teléfono';

  @override
  String get signDisk => 'Disco';

  @override
  String get signRouter => 'Router';

  @override
  String get signGamepad => 'Mando';

  @override
  String get signBolt => 'Rayo';

  @override
  String get signCompare => 'Pareja';

  @override
  String get agentLookReset => 'Restablecer';

  @override
  String get tintOrange => 'Naranja';

  @override
  String get tintBrown => 'Marrón';

  @override
  String get tintOlive => 'Oliva';

  @override
  String get tintGreen => 'Verde';

  @override
  String get tintTeal => 'Verde azulado';

  @override
  String get tintSky => 'Celeste';

  @override
  String get tintIndigo => 'Índigo';

  @override
  String get agentPicture => 'Tu propia imagen';

  @override
  String get agentPictureNote =>
      'Úsala en lugar del símbolo. Se queda en este teléfono.';

  @override
  String get agentPicturePick => 'Elegir';

  @override
  String get agentPictureChange => 'Cambiar';

  @override
  String get agentPictureFailed =>
      'No he podido usar esta imagen. Prueba con otra.';

  @override
  String get textSizeLabel => 'Tamaño del texto';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeLargest => 'Máximo';

  @override
  String get privacyTitle => 'Privacidad';

  @override
  String get privacyNote =>
      'Las conversaciones se quedan en el equipo. Aquí solo quedan los mensajes pendientes de envío, cifrados, durante 12 horas como máximo. Las notificaciones solo dicen qué agente.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyRead => 'Leer';

  @override
  String get licenseTitle => 'Licencia';

  @override
  String licenseNote(String source) {
    return '© 2026 Fabio Cantone. Software libre bajo la GNU Affero General Public License, versión 3, sin ninguna garantía. Código: $source';
  }

  @override
  String get lockedTitle => 'Totum está bloqueado';

  @override
  String get actionUnlock => 'Desbloquear';

  @override
  String get lockedHelp =>
      'Usa la huella o el rostro configurado en el teléfono.';

  @override
  String get actionLater => 'Más tarde';

  @override
  String get laterHint => 'Mantén pulsado para un recordatorio';

  @override
  String get actionLeave => 'No responder';

  @override
  String get actionAwait => 'Volver a los que esperan';

  @override
  String get statusUnanswered => 'Sin respuesta';

  @override
  String get leftUnanswered => 'Ya no te espera';

  @override
  String get leaveHint =>
      'Al agente no le llega nada. Vuelve solo si escribe algo nuevo.';

  @override
  String get leftHint =>
      'Vuelve solo si escribe algo nuevo. Aún puedes responder.';

  @override
  String get actionUndo => 'Deshacer';

  @override
  String get actionBackToList => 'Volver a la lista';

  @override
  String get statusSetAside => 'Apartado';

  @override
  String statusReminder(String time) {
    return 'Recordatorio a las $time';
  }

  @override
  String statusReminderTomorrow(String time) {
    return 'Recordatorio mañana a las $time';
  }

  @override
  String get backWaiting => 'De nuevo entre los que te esperan';

  @override
  String get actionRemindMe => 'Recuérdamelo';

  @override
  String reminderSet(String time) {
    return 'Te lo recuerdo a las $time';
  }

  @override
  String reminderSetTomorrow(String time) {
    return 'Te lo recuerdo mañana a las $time';
  }

  @override
  String get remindTitle => '¿Cuándo te lo recuerdo?';

  @override
  String get remindQuarter => 'En 15 minutos';

  @override
  String get remindHour => 'En una hora';

  @override
  String get remindTonight => 'Esta noche';

  @override
  String get remindThreeHours => 'En 3 horas';

  @override
  String get remindMorning => 'Esta mañana';

  @override
  String get remindTomorrow => 'Mañana por la mañana';

  @override
  String remindAt(String time) {
    return 'a las $time';
  }

  @override
  String get remindNoNotices =>
      'Las notificaciones del teléfono están desactivadas: el recordatorio solo se verá en Totum.';

  @override
  String reminderBody(String agent) {
    return 'Recordatorio: retoma el trabajo con $agent';
  }

  @override
  String get newProject => 'Proyecto nuevo';

  @override
  String get newProjectName => 'Nombre del proyecto';

  @override
  String get newProjectHint => 'P. ej. Lista de la compra';

  @override
  String get newProjectNotApproved =>
      'Aún no hay carpeta para los proyectos nuevos.';

  @override
  String get newProjectCreating => 'Creando el proyecto en el ordenador…';

  @override
  String get newProjectOnComputerAction =>
      'Elígela una vez en el ordenador: Totum → Projects.';

  @override
  String get newProjectDenied => 'Este teléfono no puede crear proyectos.';

  @override
  String get newProjectFolderMissing =>
      'La carpeta de los proyectos nuevos ya no está.';

  @override
  String get newProjectInvalidName => 'Este nombre no sirve para una carpeta.';

  @override
  String get newProjectInvalidNameAction =>
      'Prueba con letras, números y espacios.';

  @override
  String get newProjectNameTaken => 'Ya hay una carpeta con este nombre.';

  @override
  String get newProjectNameTakenAction =>
      'Elige otro nombre, o ese proyecto de la lista.';

  @override
  String get newProjectTooMany => 'La lista de proyectos está llena.';

  @override
  String get newProjectTooManyAction =>
      'Quita alguno en el ordenador: Totum → Projects.';

  @override
  String get newProjectFailed => 'El ordenador no ha podido crear la carpeta.';

  @override
  String get newProjectFailedAction =>
      'Inténtalo de nuevo o elige otro nombre.';

  @override
  String get newProjectUnknown =>
      'El ordenador no ha respondido: no sé si el proyecto existe.';

  @override
  String get newProjectUnknownAction =>
      'No se ha iniciado ningún trabajo. Mira la lista antes de volver a intentarlo.';

  @override
  String get messageFolderNotSeenTitle =>
      'Este agente no puede trabajar en esa carpeta.';

  @override
  String get messageFolderNotSeenAction => 'Elige otro agente u otro proyecto.';

  @override
  String get reopenToSee =>
      'Si este chat está abierto en tu ordenador, vuelve a abrirlo allí para ver lo que escribes aquí.';

  @override
  String get statusBackground => 'Trabajando en segundo plano';

  @override
  String backgroundJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Quedan $count tareas en curso: cuando terminen, seguirá por su cuenta. Mientras tanto puedes escribir.',
      one:
          'Queda una tarea en curso: cuando termine, seguirá por su cuenta. Mientras tanto puedes escribir.',
    );
    return '$_temp0';
  }

  @override
  String get backgroundMayStay =>
      'Si es un programa que se dejó encendido a propósito, como un servidor, el trabajo ya ha terminado.';

  @override
  String backgroundLasting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas, como servidores, siguen encendidos.',
      one: 'Un programa, como un servidor, sigue encendido.',
    );
    return '$_temp0';
  }

  @override
  String backgroundScheduled(String agent) {
    return '$agent seguirá por su cuenta a la hora que ha fijado.';
  }

  @override
  String passageStays(String agent) {
    return 'También sigue en la app $agent. En el ordenador, espera a que termine antes de escribir allí.';
  }

  @override
  String linkRefused(String agent) {
    return '$agent no lo muestra también en su app: continúa solo en Totum.';
  }

  @override
  String modeFullAccess(String agent) {
    return 'En el ordenador $agent tiene acceso completo: ese modo no pasa a Totum.';
  }

  @override
  String get interruptThereDetail =>
      'El trabajo en curso se detiene donde está, también en la ventana del ordenador. Lo ya hecho se conserva.';

  @override
  String passageLeaves(String agent) {
    return 'Ya no podrás usarlo desde la app $agent del teléfono: para recuperarlo allí, vuelve a abrirlo en la app del ordenador y activa de nuevo el control remoto.';
  }

  @override
  String get modeOnComputer => 'Modo: el del ordenador';

  @override
  String modeTitle(String agent) {
    return '¿Cuánto puede hacer $agent sin preguntarte?';
  }

  @override
  String get queuedHeld => 'Ya hay un mensaje en espera';

  @override
  String modeNow(String mode) {
    return 'Modo: $mode';
  }

  @override
  String get modePlans => 'Solo planes';

  @override
  String get modePlansDetail => 'Prepara un plan y no cambia nada.';

  @override
  String get modeAsks => 'Pregunta antes';

  @override
  String get modeAsksDetail => 'Pide permisos como siempre.';

  @override
  String get modeEdits => 'Edita archivos';

  @override
  String get modeEditsDetail =>
      'Edita archivos sin preguntarte; para lo demás pregunta.';

  @override
  String get modeAutomatic => 'Automático';

  @override
  String get modeAutomaticDetail =>
      'Sigue por su cuenta y pregunta lo que le parece arriesgado.';

  @override
  String get modeOther => 'Otro';

  @override
  String get modeCodexEdits => 'Pedir aprobación';

  @override
  String get modeCodexEditsDetail =>
      'Escribe en la carpeta del trabajo sin preguntarte; para lo demás pregunta.';

  @override
  String get modeCodexAsks => 'Pregunta antes de cada cambio';

  @override
  String get modeCodexAsksDetail =>
      'Lee por su cuenta; te pregunta antes de modificar archivos.';

  @override
  String get modeUnknown => 'Modo: no reconocido';

  @override
  String get queuedTakeBack => 'Recuperar el texto';

  @override
  String get modeFull => 'Acceso completo';

  @override
  String get modeUncertain =>
      'No sé con certeza qué modo tenía en el ordenador: por prudencia uso el más estricto.';

  @override
  String get modeUnreadable => 'No reconozco el modo elegido en el ordenador.';

  @override
  String get modeUnreadableChoose =>
      'Elige uno aquí o escribe desde el ordenador.';

  @override
  String get modeUnreadableElsewhere => 'Escribe desde el ordenador.';

  @override
  String modeLowered(String agent) {
    return 'En el ordenador $agent no pedía ningún permiso. Ese modo no pasa a Totum: ahora pregunta.';
  }

  @override
  String get modeWider =>
      'Para dejarle hacer más hace falta tu huella o tu cara.';

  @override
  String get passageGo => 'Continuar en Totum';

  @override
  String get passageWait => 'Dejar en espera';

  @override
  String get passageReady =>
      'Abierto en tu ordenador. Si escribes, allí se cierra y sigue aquí: es el mismo chat.';

  @override
  String get passageFirstTime =>
      'Mientras lo uses desde aquí, no escribas también allí. Cuando lo vuelvas a abrir en el ordenador, Totum lo suelta.';

  @override
  String passageBusy(String agent) {
    return 'Sale en cuanto $agent termine en el ordenador.';
  }

  @override
  String get passageOpen =>
      'Abierto en tu ordenador: el mensaje sale solo en cuanto pueda. Mientras siga abierto allí, puede que tengas que dar los permisos o detenerlo en el ordenador.';

  @override
  String get passageWaiting =>
      'En espera: sale solo en cuanto cierres este chat en el ordenador.';

  @override
  String passageFollowed(String agent) {
    return 'Abierta en la app $agent: escribe allí. Desde aquí la sigues y respondes a los permisos.';
  }

  @override
  String openOtherApp(String agent) {
    return 'Abrir $agent';
  }

  @override
  String get passageLost =>
      'Tu mensaje no se envió. Si aún lo necesitas, envíalo de nuevo.';

  @override
  String get passageFailedTitle => 'No pasó a Totum';

  @override
  String get passageFailedAction =>
      'El chat sigue abierto en tu ordenador, como estaba. El mensaje vuelve a estar en el campo: inténtalo de nuevo o cierra el chat allí.';

  @override
  String suggestNotConsent(String agent) {
    return '$agent lo leerá como una sugerencia: no cuenta como tu sí.';
  }

  @override
  String nextStepTitle(String agent) {
    return '$agent propone cómo seguir';
  }

  @override
  String get nextStepPick =>
      'Toca una para ponerla en el mensaje: la relees antes de enviar.';

  @override
  String get nextStepElsewhere => 'Por ahora solo se elige en el ordenador.';

  @override
  String get messageProgramMissingTitle =>
      'El programa de este agente ya no está en el ordenador.';

  @override
  String get messageProgramMissingAction =>
      'Instálalo de nuevo en el ordenador, o elige otro agente.';

  @override
  String signInNeededTitle(String agent) {
    return '$agent no está conectado a tu cuenta en el ordenador.';
  }

  @override
  String signInWithCommand(String command) {
    return 'En el ordenador abre el Terminal, escribe $command y sigue los pasos; luego reintenta. Haber iniciado sesión en su app no sirve aquí.';
  }

  @override
  String get someAgent => 'El agente';

  @override
  String signInAgain(String agent) {
    return 'Parece un problema de acceso: vuelve a iniciar sesión en $agent en el ordenador y reintenta.';
  }

  @override
  String handOffStartsAlone(String agent) {
    return 'Si $agent está cerrado en el ordenador, se inicia solo.';
  }

  @override
  String get hintComputerAsleep =>
      'Si el ordenador está en reposo o apagado, no se puede despertar desde aquí. Lo que has escrito se queda.';

  @override
  String get hintUpdatesItself =>
      'En cuanto lo hagas, esta página se actualiza sola. Lo que has escrito se queda.';

  @override
  String get newDeviceTitle =>
      'Un dispositivo nuevo puede controlar tus agentes';

  @override
  String newDeviceBody(String names) {
    return '$names ya está vinculado a tu ordenador. ¿No has sido tú? Abre Totum en el ordenador y revócalo.';
  }

  @override
  String get newDeviceKnown => 'He sido yo';

  @override
  String outboxAsleep(String computer) {
    return '$computer está en reposo o sin conexión: el mensaje sale en cuanto vuelva, con Totum abierto.';
  }

  @override
  String outboxNext(String agent) {
    return 'Sale en cuanto $agent pueda leerlo.';
  }

  @override
  String outboxUnsure(String computer) {
    return 'Enviado, pero no se sabe si llegó: Totum se lo pregunta a $computer en cuanto vuelva.';
  }

  @override
  String outboxHint(String computer) {
    return '$computer no responde: lo que escribas espera aquí y sale en cuanto vuelva.';
  }

  @override
  String get outboxExpiredTitle => 'Un mensaje esperó demasiado y no se envió.';

  @override
  String get outboxExpiredAction =>
      'El texto está de nuevo en el campo: reléelo y envíalo si aún hace falta.';

  @override
  String get outboxFullTitle => 'Ya hay demasiados mensajes en espera.';

  @override
  String get outboxFullAction =>
      'Cancela uno o espera a que vuelva el ordenador.';

  @override
  String outboxHome(int count, String computer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes esperan a $computer',
      one: 'Un mensaje espera a $computer',
    );
    return '$_temp0';
  }

  @override
  String waitsForYou(int count) {
    return 'Te espera: $count';
  }

  @override
  String waitsForYouMaybe(int count, int maybe) {
    return 'Te espera: $count, quizá $maybe';
  }

  @override
  String maybeWaitsForYou(int maybe) {
    return 'Quizá te espera: $maybe';
  }

  @override
  String get nothingWaits => 'Nada te espera';

  @override
  String get nothingWaitsDetail =>
      'Cuando un agente te necesite, lo verás aquí.';

  @override
  String nothingWaitsAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos están apartados.',
      one: 'Un trabajo está apartado.',
    );
    return '$_temp0';
  }

  @override
  String get sectionOthers => 'En marcha y terminados';

  @override
  String get actionWriteOther => 'Escribir otra cosa';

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
      other: 'Código, $count líneas',
      one: 'Código, $count línea',
    );
    return '$_temp0';
  }

  @override
  String get demoTry => 'Probar sin equipo';

  @override
  String get demoStrip => 'Datos de ejemplo';

  @override
  String get demoExit => 'Salir';

  @override
  String get demoNote =>
      'Aquí nada es real y nada se guarda. Para usar tus agentes, sal y vincula tu equipo.';

  @override
  String get demoComputer => 'Equipo de ejemplo';

  @override
  String get demoDeployTitle => 'Publicar el nuevo horario';

  @override
  String get demoDeployAsk =>
      'Los sábados ahora cerramos a las 13:00. Actualiza el sitio.';

  @override
  String get demoDeploySaid =>
      'He cambiado el horario en la página de contacto y al pie del sitio. Solo falta publicar.';

  @override
  String get demoDeployWhy =>
      'Pone en línea la página actualizada, donde todos pueden verla.';

  @override
  String get demoDeployDone =>
      'Listo: el nuevo horario está en línea. También he revisado la página desde un teléfono.';

  @override
  String get demoDeployRefused =>
      'De acuerdo, no publico. El cambio está listo para cuando quieras.';

  @override
  String get demoSearchTitle => 'Buscar recetas por ingrediente';

  @override
  String get demoSearchAsk =>
      'Permite buscar recetas según lo que haya en la nevera.';

  @override
  String get demoSearchQuestion =>
      '¿Muestro también las recetas a las que les falta un ingrediente?';

  @override
  String get demoSearchYes => 'Sí, al final de la lista';

  @override
  String get demoSearchNo => 'No, solo las completas';

  @override
  String get demoSearchDone =>
      'La búsqueda está lista y sigue tu elección. La he probado con 12 recetas y encuentra las correctas.';

  @override
  String get demoTestsTitle => 'Probar los avisos de riego';

  @override
  String get demoTestsAsk => 'Escribe pruebas para los avisos de riego.';

  @override
  String get demoTestsSaid =>
      'Empiezo por las plantas que se riegan cada día y luego sigo con las semanales.';

  @override
  String get demoPhotosTitle => 'Acelerar la página de fotos';

  @override
  String get demoPhotosAsk =>
      'La página de fotos tarda en abrirse. ¿Puedes arreglarlo?';

  @override
  String get demoPhotosDone =>
      'Ahora la página se abre en menos de un segundo; antes tardaba cuatro. Las fotos eran mucho más grandes de lo necesario y las he reducido. Se ven igual.';

  @override
  String get demoReply =>
      'Esta es una respuesta de ejemplo. Con tu equipo, aquí leerías la de tu agente.';
}
