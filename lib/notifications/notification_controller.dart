// Le notifiche come stato dell'app: che cosa è a schermo, che permesso ha il
// telefono, se il collegamento tiene in vita l'app. La decisione «notificare o
// no» sta in `notification_policy.dart` ed è pura; qui si osserva lo store, il
// ciclo di vita e la custodia, e si parla con il telefono attraverso
// [NotificationCenter].
//
// Ciò che si ricorda delle richieste resta nella memoria del processo (TB-15):
// al tocco sulla notifica l'app porta in vista l'ultima richiesta notificata
// che aspetta ancora, e se il processo è ripartito non ricorda più nulla.
// Di che cosa avvisare lo dicono le impostazioni.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show GestureBinding, PointerEvent;
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/connection_status.dart' show dataNotice;
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/app_settings.dart';
import '../state/channel_binding.dart';
import '../logic/later.dart';
import '../state/new_devices.dart';
import '../state/phone_alerts.dart';
import '../state/quiet_line.dart';
import '../state/totum_store.dart';
import '../state/watch_link.dart';
import 'app_lifecycle.dart';
import 'local_notification_center.dart' show requestsNotificationId;
import 'notification_center.dart';
import 'notification_policy.dart';

@immutable
class NotificationsState {
  const NotificationsState({
    this.enabled = true,
    this.authorization = NotificationAuthorization.unknown,
    this.keepAlive = false,
  });

  /// La persona vuole essere avvisata di qualcosa.
  final bool enabled;

  /// Il permesso delle notifiche come lo conosce il telefono.
  final NotificationAuthorization authorization;

  /// Vero quando il telefono sta tenendo in vita il collegamento in background.
  final bool keepAlive;

  /// Si può avvisare: la persona lo vuole e il telefono lo consente.
  bool get canNotify =>
      enabled && authorization == NotificationAuthorization.granted;

  NotificationsState copyWith({
    bool? enabled,
    NotificationAuthorization? authorization,
    bool? keepAlive,
  }) {
    return NotificationsState(
      enabled: enabled ?? this.enabled,
      authorization: authorization ?? this.authorization,
      keepAlive: keepAlive ?? this.keepAlive,
    );
  }
}

/// Lo stato delle notifiche. Vive quanto la shell: la home lo osserva perché
/// il controllore segua lo store anche con l'app in background.
final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
  NotificationsNotifier.new,
);

/// Il numero dell'avviso di un dispositivo nuovo, fuori da quelli dei
/// promemoria.
const int newDeviceSlot = firstReminderSlot - 1;

/// Quello del computer che va in stop con un agente al lavoro (AD-132).
const int restSlot = firstReminderSlot - 2;

/// La notifica del computer aggiornato senza una copia dei dati (AD-139).
const int dataSlot = firstReminderSlot - 3;

/// Per quanto un tocco vale come «la sta guardando».
const Duration watchedFor = Duration(seconds: 30);

/// Quanto aspetta l'avviso di chi ha finito.
const Duration finishSettle = Duration(seconds: 2);

final class NotificationsNotifier extends Notifier<NotificationsState> {
  /// Ciò che le notifiche ricordano delle richieste: solo in memoria.
  NotificationMemory _memory = const NotificationMemory();

  /// Vero quando la notifica delle richieste è a schermo.
  bool _shown = false;

  /// Vero quando il telefono tiene in vita il collegamento.
  bool _keeping = false;

  /// La fine del silenzio della notte: ciò che si è taciuto si dice allora.
  Timer? _morning;

  /// Le fini appena arrivate: che restino dei lavori in corso il computer può
  /// dirlo un attimo dopo, e allora non è finito nulla. `null` se è passato.
  final Map<String, Timer?> _settling = <String, Timer?>{};

  /// I promemoria che il telefono ha già in programma, per numero.
  final Map<int, (int, String)> _reminders = <int, (int, String)>{};

  /// Finché l'app è viva i promemoria suonano all'ora esatta.
  final Map<int, Timer> _ringers = <int, Timer>{};

  /// Un promemoria toccato prima che l'elenco fosse pronto.
  int? _reminderTapped;

  /// Il permesso si chiede una volta dopo il primo pairing riuscito, non a
  /// ogni associazione nuova.
  bool _permissionAsked = false;

  /// Che cosa si è detto al polso. Ha una memoria sua: con l'app davanti ma
  /// senza nessuno che la guardi il telefono tace e l'orologio no.
  NotificationMemory _wrist = const NotificationMemory();
  bool _wristShown = false;
  int _touchedAt = 0;

  NotificationCenter get _center => ref.read(notificationCenterProvider);

  bool get _foreground => isForeground(ref.read(appLifecycleProvider));

  /// La persona sta davvero guardando l'app: è davanti e la si è toccata da
  /// poco. Un telefono lasciato aperto sulla scrivania o in carica non basta
  /// per tacere al polso.
  bool get _watched =>
      _foreground &&
      ref.read(commandClockProvider)() - _touchedAt <
          watchedFor.inMilliseconds;

  void _onTouch(PointerEvent _) {
    final away = !_watched;
    _touchedAt = ref.read(commandClockProvider)();
    // Chi torna a guardare non ha più bisogno dell'avviso al polso.
    if (away && _foreground) _onStore(ref.read(totumProvider));
  }

  /// Ciò di cui avvisare secondo lo store, senza contenuti.
  static List<SessionNotice> _noticesOf(TotumState store) =>
      <SessionNotice>[
        for (final session in store.sessions) ...session.notices,
      ];

  @override
  NotificationsState build() {
    _memory = const NotificationMemory();
    _shown = false;
    _wrist = const NotificationMemory();
    _wristShown = false;
    _touchedAt = ref.read(commandClockProvider)();
    final touches = GestureBinding.instance.pointerRouter
      ..addGlobalRoute(_onTouch);
    ref.onDispose(() => touches.removeGlobalRoute(_onTouch));
    _keeping = false;
    _permissionAsked = false;
    final center = ref.watch(notificationCenterProvider);
    final taps = center.taps.listen((_) => _openLatest());
    ref.onDispose(() => unawaited(taps.cancel()));
    _forgetReminders();
    ref.onDispose(_forgetReminders);
    final reminderTaps = center.reminderTaps.listen((slot) {
      _reminderTapped = slot;
      _openReminder(ref.read(totumProvider));
    });
    ref.onDispose(() => unawaited(reminderTaps.cancel()));
    ref.listen(totumProvider, (previous, next) {
      _onStore(next);
      _syncReminders(previous?.later ?? const <String, Later>{}, next);
      _openReminder(next);
      if (previous?.rest != next.rest) _onRest(next);
      if (previous?.dataNotSaved != next.dataNotSaved) _onData(next);
    });
    ref.listen(appLifecycleProvider, (previous, next) => _onLifecycle(next));
    ref.listen(custodyProvider, (previous, next) => _onCustody(next.value));
    // Cambia la lingua dell'app: una notifica già a schermo lo dice nella
    // lingua nuova, senza aspettare la prossima richiesta. Si ascoltano le
    // due sorgenti (la scelta e il telefono): le parole si leggono al
    // momento, così sono sempre quelle della lingua risolta.
    ref.listen(appLanguageProvider, (previous, next) => _onLanguage());
    ref.listen(deviceLocalesProvider, (previous, next) => _onLanguage());
    ref.listen(
      appSettingsProvider.select((settings) => settings.notices.isNotEmpty),
      (previous, wanted) => unawaited(_onWanted(wanted)),
    );
    ref.listen(
      appSettingsProvider.select(
        (settings) => (settings.notices, settings.quietNights),
      ),
      (previous, next) => unawaited(_syncAlertWish()),
    );
    ref.listen(newDevicesProvider, (previous, next) => _onDevices(next));
    ref.onDispose(() => _morning?.cancel());
    _settled(const <SessionNotice>[]);
    ref.onDispose(() => _settled(const <SessionNotice>[]));
    unawaited(_start(center));
    return NotificationsState(
      enabled: ref.read(appSettingsProvider).notices.isNotEmpty,
    );
  }

  Future<void> _start(NotificationCenter center) async {
    try {
      await center.initialize();
    } on Object {
      // Il telefono non ha risposto: il permesso resta come lo conosce.
    }
    if (!ref.mounted) return;
    if (_foreground) _clearRung();
    await _refreshAuthorization();
  }

  // --- Cosa succede intorno ---------------------------------------------------

  /// Lo store è cambiato: si decide che fare della notifica e se il
  /// collegamento va ancora tenuto in vita.
  void _onStore(TotumState store) {
    if (!ref.mounted) return;
    final settings = ref.read(appSettingsProvider);
    final now = DateTime.fromMillisecondsSinceEpoch(
      ref.read(commandClockProvider)(),
    );
    final morning = settings.quietNights ? quietEnd(now) : null;
    _morning?.cancel();
    _morning = morning == null || _foreground
        ? null
        : Timer(
            morning.difference(now),
            () => _onStore(ref.read(totumProvider)),
          );
    final foreground = _foreground;
    final watched = _watched;
    final all = _noticesOf(store);
    final settled = watched ? all : _settled(all);
    NotificationStep decide(NotificationMemory memory, {required bool seen}) =>
        decideNotification(
          memory,
          notices: noticesToSay(
            seen ? all : settled,
            memory: memory,
            foreground: seen,
            kinds: settings.notices,
            quietNights: settings.quietNights,
            now: now,
          ),
          complete: store.connectionState == ConnectionLifecycleState.streaming,
          withoutTexts: <String>{
            for (final session in store.sessions)
              if (!session.hasTexts) session.id,
          },
          foreground: seen,
        );
    _applyToWrist(decide(_wrist, seen: watched));
    _apply(decide(_memory, seen: foreground));
    _syncKeepAlive(store.connectionState);
  }

  /// [notices] senza le fini troppo fresche per essere certe.
  List<SessionNotice> _settled(List<SessionNotice> notices) {
    final finished = <String>{
      for (final notice in notices)
        if (notice.kind == NoticeKind.finished) notice.id,
    };
    _settling.removeWhere((id, timer) {
      if (finished.contains(id)) return false;
      timer?.cancel();
      return true;
    });
    final waiting = _settling.length;
    for (final id in finished) {
      if (_memory.seen.contains(id)) continue;
      _settling.putIfAbsent(
        id,
        () => Timer(finishSettle, () {
          _settling[id] = null;
          _onStore(ref.read(totumProvider));
        }),
      );
    }
    if (_settling.length > waiting && !_foreground) {
      // Anche il tempo di mostrarlo, qui e al polso.
      ref.read(lineAlarmProvider).awake(finishSettle * 2);
    }
    return <SessionNotice>[
      for (final notice in notices)
        if (_settling[notice.id] == null) notice,
    ];
  }

  /// Il telefono ha cambiato lo stato dell'app. Al ritorno in primo piano si
  /// rilegge il permesso: la persona può averlo cambiato nelle impostazioni.
  void _onLifecycle(AppLifecycleState next) {
    if (!ref.mounted) return;
    if (isForeground(next)) {
      _touchedAt = ref.read(commandClockProvider)();
      _clearRung();
      unawaited(_refreshAuthorization());
      // Con l'app davanti un dispositivo nuovo lo dice lei.
      _onDevices(ref.read(newDevicesProvider));
      _onRest(ref.read(totumProvider));
    }
    _onStore(ref.read(totumProvider));
  }

  /// La custodia è cambiata: senza un computer associato non c'è più nulla da
  /// notificare né da tenere in vita.
  void _onCustody(Custody? custody) {
    if (!ref.mounted) return;
    if (custody is CustodyPaired) {
      _syncKeepAlive();
      return;
    }
    _applyToWrist(forgetNotifications());
    _apply(forgetNotifications());
    _syncKeepAlive();
  }

  /// Rilegge il permesso dal telefono, senza chiedere nulla.
  Future<void> _refreshAuthorization() async {
    final authorization = await _center.authorization();
    if (!ref.mounted) return;
    if (authorization != state.authorization) {
      state = state.copyWith(authorization: authorization);
      _syncKeepAlive();
    }
    // Anche se il permesso è lo stesso: l'indirizzo e l'ora possono cambiare.
    await _syncAlertWish();
  }

  /// Dove suona il computer con l'app chiusa (AD-155), secondo il permesso e le
  /// impostazioni di adesso.
  Future<void> _syncAlertWish() async {
    final read = ref.read(alertAddressProvider);
    if (read == null || state.authorization == NotificationAuthorization.unknown) {
      return;
    }
    AlertAddress? address;
    if (state.authorization == NotificationAuthorization.granted &&
        ref.read(appSettingsProvider).notices.isNotEmpty) {
      address = await read();
      // Il telefono non l'ha detto: resta quello di prima, e si richiede al
      // prossimo ritorno.
      if (!ref.mounted || address == null) return;
    }
    // Rilette dopo l'attesa: possono essere cambiate.
    final settings = ref.read(appSettingsProvider);
    final wanted = address != null &&
        state.authorization == NotificationAuthorization.granted &&
        settings.notices.isNotEmpty;
    ref.read(alertWishProvider.notifier).note(
          AlertWish(
            !wanted
                ? null
                : AlertPhone(
                    token: address.token,
                    environment: address.environment,
                    kinds: <String>[
                      for (final kind in NoticeKind.values)
                        if (settings.notices.contains(kind)) kind.name,
                    ],
                    quietNightsOffsetMinutes: settings.quietNights
                        ? DateTime.now().timeZoneOffset.inMinutes
                        : null,
                  ),
          ),
        );
  }

  /// Chi apre l'app vede da sé che cosa c'è: l'avviso arrivato da Apple, che
  /// l'app non ha mostrato lei, si toglie.
  void _clearRung() {
    if (ref.read(alertAddressProvider) == null) return;
    unawaited(_center.clearRequests().catchError((Object _) {}));
  }

  // --- La notifica delle richieste --------------------------------------------

  void _apply(NotificationStep step) {
    _memory = step.memory;
    switch (step.effect) {
      case ShowRequests(:final body):
        if (!state.canNotify) return;
        _shown = true;
        unawaited(_show(body));
      case ClearRequests():
        if (!_shown) return;
        _shown = false;
        unawaited(_center.clearRequests().catchError((Object _) {}));
      case KeepRequests():
        break;
    }
  }

  void _applyToWrist(NotificationStep step) {
    _wrist = step.memory;
    switch (step.effect) {
      case ShowRequests(:final body):
        if (!state.canNotify) return;
        _wristShown = true;
        _tellWrist(body);
      case ClearRequests():
        if (!_wristShown) return;
        _wristShown = false;
        unawaited(ref.read(tellWatchProvider)(slot: requestsNotificationId));
      case KeepRequests():
        break;
    }
  }

  void _tellWrist(LocalizedText body) => unawaited(
    ref.read(tellWatchProvider)(
      slot: requestsNotificationId,
      body: body(
        appLocalizationsOf(
          ref.read(appLanguageProvider),
          ref.read(deviceLocalesProvider),
        ),
      ),
      sessionId: notificationTapTarget(
        _wrist,
        _noticesOf(ref.read(totumProvider)),
      ),
    ),
  );

  Future<void> _show(LocalizedText body) async {
    // Dalle due sorgenti, non da `appLocalizationsProvider`: si arriva qui
    // anche da `_onLanguage`, dentro l'ascolto di una sorgente, dove il
    // provider derivato potrebbe dire ancora la lingua vecchia.
    final l10n = appLocalizationsOf(
      ref.read(appLanguageProvider),
      ref.read(deviceLocalesProvider),
    );
    try {
      // Il titolo è il nome dell'app e il corpo uno dei testi dell'app con
      // il nome dello strumento, nella sua lingua: anche in background, senza un widget che l'ascolti.
      await _center.showRequests(title: l10n.appName, body: body(l10n));
    } on Object {
      // Il telefono non ha mostrato nulla: al prossimo cambiamento si ritenta.
      _shown = false;
    }
  }

  /// L'app ha cambiato lingua con la notifica a schermo: si ripubblica con i
  /// testi nuovi.
  void _onLanguage() {
    if (ref.mounted) {
      _forgetReminders();
      _syncReminders(const <String, Later>{}, ref.read(totumProvider));
    }
    if (!ref.mounted) return;
    if (_wristShown) _tellWrist(notificationBodyFor(_wrist.notified.values));
    if (!_shown) return;
    unawaited(_show(notificationBodyFor(_memory.notified.values)));
  }

  /// Il tocco sulla notifica: l'app va sull'ultima richiesta notificata che
  /// aspetta ancora. Se non ce n'è, non fa nulla.
  void _openLatest() {
    if (!ref.mounted) return;
    final sessionId = notificationTapTarget(
      _memory,
      _noticesOf(ref.read(totumProvider)),
    );
    if (sessionId == null) return;
    ref.read(totumProvider.notifier).openRequest(sessionId);
  }

  // --- I promemoria -----------------------------------------------------------

  /// Il telefono suona da solo, anche con l'app chiusa: qui gli si dice quando,
  /// e che non serve più. Il testo nomina soltanto lo strumento.
  void _syncReminders(Map<String, Later> before, TotumState store) {
    if (!ref.mounted) return;
    if (!identical(before, store.later)) {
      final kept = <int>{for (final later in store.later.values) later.slot};
      for (final Later(:slot) in before.values) {
        if (kept.contains(slot)) continue;
        _reminders.remove(slot);
        _ringers.remove(slot)?.cancel();
        unawaited(_center.cancelReminder(slot).catchError((Object _) {}));
      }
    }
    if (store.later.isEmpty) return;
    final now = ref.read(commandClockProvider)();
    for (final session in store.sessions) {
      final later = store.later[session.id];
      final at = later?.remindAtMs;
      if (later == null || at == null || at <= now) continue;
      final wanted = (at, session.sessionName);
      if (_reminders[later.slot] == wanted) continue;
      _reminders[later.slot] = wanted;
      final l10n = appLocalizationsOf(
        ref.read(appLanguageProvider),
        ref.read(deviceLocalesProvider),
      );
      final body = l10n.reminderBody(session.sessionName);
      _ringers[later.slot]?.cancel();
      _ringers[later.slot] = Timer(Duration(milliseconds: at - now), () {
        _ringers.remove(later.slot);
        if (!ref.mounted) return;
        // A chi guarda l'app lo dice lei.
        if (!_watched) {
          unawaited(
            ref.read(tellWatchProvider)(
              slot: later.slot,
              body: body,
              sessionId: session.id,
            ),
          );
        }
        unawaited(
          (_foreground
                  ? _center.cancelReminder(later.slot)
                  : _center.ringReminder(
                      slot: later.slot,
                      title: l10n.appName,
                      body: body,
                    ))
              .catchError((Object _) {}),
        );
      });
      unawaited(
        _center
            .scheduleReminder(
              slot: later.slot,
              at: DateTime.fromMillisecondsSinceEpoch(at),
              title: l10n.appName,
              body: body,
            )
            .catchError((Object _) {
              _reminders.remove(later.slot);
            }),
      );
    }
  }

  /// Un dispositivo nuovo può comandare gli agenti (AD-098). Si dice sempre,
  /// anche di notte e con gli altri avvisi spenti; il nome resta nell'app.
  void _onDevices(List<AssociatedDevice> devices) {
    if (!ref.mounted) return;
    if (devices.isEmpty || _foreground) {
      unawaited(
        _center.cancelReminder(newDeviceSlot).catchError((Object _) {}),
      );
      return;
    }
    final l10n = appLocalizationsOf(
      ref.read(appLanguageProvider),
      ref.read(deviceLocalesProvider),
    );
    unawaited(
      ref.read(tellWatchProvider)(
        slot: newDeviceSlot,
        body: l10n.newDeviceTitle,
      ),
    );
    unawaited(
      _center
          .ringReminder(
            slot: newDeviceSlot,
            title: l10n.appName,
            body: l10n.newDeviceTitle,
          )
          .catchError((Object _) {}),
    );
  }

  /// Il computer va in stop, o può farlo per la batteria, mentre un agente
  /// lavora o aspetta: con l'app davanti lo dice lei, e se non c'era niente in
  /// corso non è una notizia.
  void _onRest(TotumState store) {
    if (!ref.mounted) return;
    if (store.rest == HubRest.awake || _foreground) {
      unawaited(_center.cancelReminder(restSlot).catchError((Object _) {}));
      return;
    }
    final settings = ref.read(appSettingsProvider);
    final now = DateTime.fromMillisecondsSinceEpoch(
      ref.read(commandClockProvider)(),
    );
    final busy = store.sessions.any(
      (session) =>
          session.status == Status.working || session.status == Status.approval,
    );
    if (!busy ||
        !state.canNotify ||
        (settings.quietNights && quietEnd(now) != null)) {
      return;
    }
    final l10n = appLocalizationsOf(
      ref.read(appLanguageProvider),
      ref.read(deviceLocalesProvider),
    );
    final body = store.rest == HubRest.sleeping
        ? l10n.computerAsleepWhileWorking
        : l10n.computerLowBattery;
    unawaited(ref.read(tellWatchProvider)(slot: restSlot, body: body));
    unawaited(
      _center
          .ringReminder(slot: restSlot, title: l10n.appName, body: body)
          .catchError((Object _) {}),
    );
  }

  /// Il computer si è aggiornato senza copiare i dati (AD-139): con l'app
  /// davanti lo dice lei. Nulla si ferma, quindi di notte non suona e l'orologio
  /// non lo dice.
  void _onData(TotumState store) {
    if (!ref.mounted) return;
    final l10n = appLocalizationsOf(
      ref.read(appLanguageProvider),
      ref.read(deviceLocalesProvider),
    );
    final body = dataNotice(l10n, store);
    if (body == null || _foreground) {
      unawaited(_center.cancelReminder(dataSlot).catchError((Object _) {}));
      return;
    }
    final now = DateTime.fromMillisecondsSinceEpoch(
      ref.read(commandClockProvider)(),
    );
    if (!state.canNotify ||
        (ref.read(appSettingsProvider).quietNights && quietEnd(now) != null)) {
      return;
    }
    unawaited(
      _center
          .ringReminder(slot: dataSlot, title: l10n.appName, body: body)
          .catchError((Object _) {}),
    );
  }

  void _forgetReminders() {
    for (final ringer in _ringers.values) {
      ringer.cancel();
    }
    _ringers.clear();
    _reminders.clear();
  }

  /// Il tocco su un promemoria apre il suo lavoro, appena l'elenco c'è.
  void _openReminder(TotumState store) {
    final slot = _reminderTapped;
    if (slot == null || !ref.mounted) return;
    final id = store.later.entries
        .where((entry) => entry.value.slot == slot)
        .firstOrNull
        ?.key;
    if (id == null || !store.sessions.any((s) => s.id == id)) return;
    _reminderTapped = null;
    // Si arriva qui anche da un cambiamento dello store: lo si lascia finire.
    scheduleMicrotask(() {
      if (ref.mounted) ref.read(totumProvider.notifier).openRequest(id);
    });
  }

  // --- Il collegamento in background ------------------------------------------

  /// Il telefono tiene in vita il processo soltanto se c'è un computer
  /// collegabile, il permesso c'è e lo store sta mantenendo il canale. Il
  /// servizio si parte soltanto con l'app in primo piano: da Android 12 il
  /// telefono non lo lascia partire altrimenti, e si riprova al ritorno.
  void _syncKeepAlive([ConnectionLifecycleState? connection]) {
    if (!ref.mounted) return;
    final center = _center;
    final custody = ref.read(custodyProvider).value;
    final wanted = center.keepsConnectionAlive &&
        state.canNotify &&
        custody is CustodyPaired &&
        custody.channelReady &&
        _connectionWanted(
          connection ?? ref.read(totumProvider).connectionState,
        );
    if (!wanted) {
      if (!_keeping) return;
      _keeping = false;
      state = state.copyWith(keepAlive: false);
      unawaited(
        center.keepConnectionAlive(keep: false).catchError((Object _) => false),
      );
      return;
    }
    if (_keeping || !_foreground) return;
    _keeping = true;
    state = state.copyWith(keepAlive: true);
    unawaited(_hold(center));
  }

  Future<void> _hold(NotificationCenter center) async {
    var held = false;
    try {
      held = await center.keepConnectionAlive(keep: true);
    } on Object {
      // Il telefono ha detto di no.
    }
    if (held || !ref.mounted || !_keeping) return;
    // Non è partito, per esempio perché l'app non era più in primo piano:
    // al prossimo cambiamento, se l'app lo è, si riprova.
    _keeping = false;
    state = state.copyWith(keepAlive: false);
  }

  /// Il collegamento va tenuto in vita finché lo store lo mantiene. Con un
  /// motivo chiuso (revoca, computer cambiato, protocollo non supportato) o
  /// con il canale chiuso che non si riapre da solo, in background l'app non
  /// ha più nulla da fare.
  static bool _connectionWanted(ConnectionLifecycleState state) =>
      switch (state) {
        ConnectionLifecycleState.connecting ||
        ConnectionLifecycleState.syncingSnapshot ||
        ConnectionLifecycleState.streaming ||
        ConnectionLifecycleState.resyncing ||
        ConnectionLifecycleState.reconnecting =>
          true,
        _ => false,
      };

  // --- Le impostazioni --------------------------------------------------------

  /// Senza nulla di cui avvisare la notifica si toglie e il collegamento smette
  /// di tenere in vita l'app.
  Future<void> _onWanted(bool enabled) async {
    if (!ref.mounted || state.enabled == enabled) return;
    state = state.copyWith(enabled: enabled);
    if (enabled) {
      _syncKeepAlive();
      return;
    }
    if (_shown) {
      _shown = false;
      try {
        unawaited(ref.read(tellWatchProvider)(slot: requestsNotificationId));
        await _center.clearRequests();
      } on Object {
        // Non c'era nulla da togliere.
      }
    }
    if (ref.mounted) _syncKeepAlive();
  }

  /// Dopo un pairing riuscito si chiede il permesso, la prima volta: mai al
  /// primo avvio, e non a ogni associazione nuova (il sistema, del resto, non
  /// mostrerebbe più la domanda).
  Future<void> requestPermissionAfterPairing() async {
    if (!ref.mounted || _permissionAsked) return;
    _permissionAsked = true;
    await requestPermission();
  }

  /// «Attiva le notifiche» nelle impostazioni: chiede il permesso adesso.
  Future<void> requestPermission() async {
    final authorization = await _center.requestAuthorization();
    if (!ref.mounted || authorization == state.authorization) return;
    state = state.copyWith(authorization: authorization);
    _syncKeepAlive();
    unawaited(_syncAlertWish());
  }

  /// «Apri impostazioni di sistema»: le impostazioni delle notifiche del
  /// telefono. Vero se le ha aperte.
  Future<bool> openSystemSettings() async {
    try {
      return await _center.openSystemSettings();
    } on Object {
      return false;
    }
  }
}
