// Le notifiche vere: `flutter_local_notifications` dietro [NotificationCenter].
//
// È l'unico punto dell'app che conosce il plugin. Le scelte che riguardano la
// privacy e il sistema stanno qui:
//
// - il permesso non si chiede mai all'avvio: su iOS l'inizializzazione del
//   plugin lo chiederebbe, e qui è spento;
// - una notifica porta solo il titolo e il corpo che riceve, senza azioni
//   (TB-18): si decide soltanto nell'app, con la conferma e la biometria;
// - su Android il collegamento resta vivo in background con il servizio in
//   primo piano del plugin, tipo `connectedDevice`, sulla notifica fissa
//   «Totum è collegato al computer», senza nome del computer.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' show TZDateTime, UTC;

import '../l10n/l10n.dart';
import '../logic/later.dart' show firstReminderSlot;
import 'notification_center.dart';

/// Canale Android delle richieste: importanza alta, avvisa. L'identificativo
/// è fisso; il nome e la descrizione sono nella lingua dell'app.
const String requestsChannelId = 'totum.richieste';

/// Canale Android del collegamento: importanza bassa, non avvisa. Lo usa la
/// notifica fissa del servizio in primo piano.
const String connectionChannelId = 'totum.connessione';

/// Icona delle notifiche su Android: un disegno con la sola trasparenza,
/// com'è richiesto per l'icona piccola.
const String notificationIcon = '@drawable/ic_notification';

/// Le due notifiche dell'app: la stessa identità ogni volta, così una nuova
/// richiesta aggiorna quella che c'è invece di affiancarne un'altra.
const int requestsNotificationId = 1001;
const int _connectionNotificationId = 1002;

/// Le notifiche del telefono; in produzione il plugin, in prova un finto.
///
/// Le parole sono quelle della lingua dell'app, letta dallo stato e non da un
/// widget: arrivano anche in background. Quando la lingua cambia, i canali
/// prendono il nome nuovo.
final notificationCenterProvider = Provider<NotificationCenter>((ref) {
  final center = LocalNotificationCenter(
    l10n: ref.watch(appLocalizationsProvider),
  );
  // Le due sorgenti della lingua: la scelta nelle impostazioni e il
  // telefono. Le parole si leggono dalle sorgenti, non dal provider derivato:
  // dentro l'ascolto potrebbe dire ancora la lingua vecchia.
  void relocalize() => center.useLocalizations(
        appLocalizationsOf(
          ref.read(appLanguageProvider),
          ref.read(deviceLocalesProvider),
        ),
      );
  ref.listen(appLanguageProvider, (previous, next) => relocalize());
  ref.listen(deviceLocalesProvider, (previous, next) => relocalize());
  ref.onDispose(center.dispose);
  return center;
});

/// Il telefono su cui gira l'app, per le righe oneste delle impostazioni.
NotificationRuntime notificationRuntimeOf(TargetPlatform platform) =>
    switch (platform) {
      TargetPlatform.android => NotificationRuntime.android,
      TargetPlatform.iOS => NotificationRuntime.ios,
      _ => NotificationRuntime.other,
    };

/// `flutter_local_notifications` visto dall'app. Senza il plugin nativo (in
/// prova, o su un sistema che l'app non dice di supportare) ogni chiamata non
/// ha effetto e il permesso risulta `unsupported`.
final class LocalNotificationCenter implements NotificationCenter {
  LocalNotificationCenter({
    FlutterLocalNotificationsPlugin? plugin,
    NotificationRuntime? runtime,
    required AppLocalizations l10n,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _runtime = runtime ?? notificationRuntimeOf(defaultTargetPlatform),
        _l10n = l10n;

  final FlutterLocalNotificationsPlugin _plugin;
  final NotificationRuntime _runtime;

  AppLocalizations _l10n;

  /// Vero dopo che i canali sono stati creati almeno una volta.
  bool _channelsCreated = false;

  /// L'app ha cambiato lingua: da ora le parole sono quelle nuove. Android
  /// aggiorna il nome di un canale che esiste già (il resto del canale resta
  /// com'è); la notifica fissa dice il testo nuovo al prossimo avvio del
  /// servizio.
  void useLocalizations(AppLocalizations l10n) {
    _l10n = l10n;
    if (_channelsCreated) unawaited(_createChannels());
  }

  final StreamController<void> _taps = StreamController<void>.broadcast();

  /// Tiene il tocco che ha aperto l'app finché qualcuno non ascolta.
  final StreamController<int> _reminderTaps = StreamController<int>();

  @override
  Stream<int> get reminderTaps => _reminderTaps.stream;

  @override
  NotificationRuntime get runtime => _runtime;

  /// Un processo in background sopravvive soltanto con un servizio in primo
  /// piano, che per un collegamento come questo su iOS non c'è.
  @override
  bool get keepsConnectionAlive => _runtime == NotificationRuntime.android;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Future<void> initialize() async {
    if (_runtime == NotificationRuntime.other) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(notificationIcon),
          // Il permesso si chiede dopo il primo pairing riuscito, mai al
          // primo avvio: l'inizializzazione non lo chiede.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _onResponse,
      );
    } on Object {
      // Il telefono non ha risposto: le notifiche restano spente.
      return;
    }
    await _createChannels();
    try {
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
        _onResponse(response);
      }
    } on Object {
      // Come se l'avesse aperta l'icona.
    }
  }

  /// I due canali con il nome e la descrizione nella lingua corrente.
  Future<void> _createChannels() async {
    final android = _android;
    if (android == null) return;
    try {
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          requestsChannelId,
          _l10n.channelRequestsName,
          description: _l10n.channelRequestsDescription,
          importance: Importance.high,
          showBadge: false,
        ),
      );
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          connectionChannelId,
          _l10n.channelConnectionName,
          description: _l10n.channelConnectionDescription,
          importance: Importance.low,
          playSound: false,
          enableVibration: false,
          showBadge: false,
        ),
      );
      _channelsCreated = true;
    } on Object {
      // I canali c'erano già, oppure il telefono non li ha.
    }
  }

  /// Il tocco sulla notifica delle richieste. Quella del collegamento apre
  /// soltanto l'app, come farebbe l'icona.
  void _onResponse(NotificationResponse response) {
    final id = response.id;
    if (id == null || _taps.isClosed) return;
    if (id == requestsNotificationId) _taps.add(null);
    if (id >= firstReminderSlot) _reminderTaps.add(id);
  }

  @override
  Future<void> scheduleReminder({
    required int slot,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    if (_runtime == NotificationRuntime.other) return;
    await _plugin.zonedSchedule(
      id: slot,
      title: title,
      body: body,
      // Un istante preciso: il fuso del telefono non serve.
      scheduledDate: TZDateTime.from(at, UTC),
      // Può tardare di qualche minuto, ma non serve il permesso delle sveglie
      // esatte. Finché l'app è viva l'ora giusta la tiene lei.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: _requestDetails(),
    );
  }

  @override
  Future<void> ringReminder({
    required int slot,
    required String title,
    required String body,
  }) async {
    if (_runtime == NotificationRuntime.other) return;
    await _plugin.cancel(id: slot);
    await _plugin.show(
      id: slot,
      title: title,
      body: body,
      notificationDetails: _requestDetails(),
    );
  }

  @override
  Future<void> cancelReminder(int slot) async {
    if (_runtime == NotificationRuntime.other) return;
    await _plugin.cancel(id: slot);
  }

  NotificationDetails _requestDetails() => NotificationDetails(
    android: AndroidNotificationDetails(
      requestsChannelId,
      _l10n.channelRequestsName,
      importance: Importance.high,
      channelShowBadge: false,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  @override
  Future<NotificationAuthorization> authorization() async {
    switch (_runtime) {
      case NotificationRuntime.other:
        return NotificationAuthorization.unsupported;
      case NotificationRuntime.android:
        try {
          final enabled = await _android?.areNotificationsEnabled();
          // Android non dice se il permesso è mai stato chiesto: finché le
          // notifiche dell'app sono spente, per lui è `denied`.
          return enabled ?? false
              ? NotificationAuthorization.granted
              : NotificationAuthorization.denied;
        } on Object {
          return NotificationAuthorization.unknown;
        }
      case NotificationRuntime.ios:
        try {
          final options = await _ios?.checkPermissions();
          // Nullo finché il permesso non è stato chiesto.
          if (options == null) {
            return NotificationAuthorization.notDetermined;
          }
          return options.isEnabled || options.isProvisionalEnabled
              ? NotificationAuthorization.granted
              : NotificationAuthorization.denied;
        } on Object {
          return NotificationAuthorization.unknown;
        }
    }
  }

  @override
  Future<NotificationAuthorization> requestAuthorization() async {
    try {
      switch (_runtime) {
        case NotificationRuntime.android:
          await _android?.requestNotificationsPermission();
        case NotificationRuntime.ios:
          await _ios?.requestPermissions(
            alert: true,
            badge: false,
            sound: true,
          );
        case NotificationRuntime.other:
          break;
      }
    } on Object {
      // Il telefono non ha mostrato la domanda: vale il permesso che ha.
    }
    return authorization();
  }

  @override
  Future<void> showRequests({
    required String title,
    required String body,
  }) async {
    if (_runtime == NotificationRuntime.other) return;
    // Nessuna azione (TB-18): la notifica apre l'app e basta.
    await _plugin.show(
      id: requestsNotificationId,
      title: title,
      body: body,
      notificationDetails: _requestDetails(),
    );
  }

  @override
  Future<void> clearRequests() async {
    if (_runtime == NotificationRuntime.other) return;
    await _plugin.cancel(id: requestsNotificationId);
  }

  @override
  Future<bool> keepConnectionAlive({required bool keep}) async {
    final android = _android;
    if (android == null) return false;
    try {
      if (!keep) {
        await android.stopForegroundService();
        return true;
      }
      // Da Android 12 il servizio si parte soltanto con l'app in primo
      // piano: chi chiama lo sa e riprova al ritorno.
      await android.startForegroundService(
        id: _connectionNotificationId,
        title: _l10n.appName,
        body: _l10n.connectionNotificationBody,
        notificationDetails: AndroidNotificationDetails(
          connectionChannelId,
          _l10n.channelConnectionName,
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          showWhen: false,
          silent: true,
        ),
        payload: '',
        // Il processo che possiede il canale, una volta morto, non torna:
        // un servizio che si riavvia da solo mostrerebbe «collegato» senza
        // esserlo.
        startType: AndroidServiceStartType.startNotSticky,
        // Il collegamento di rete al computer è un dispositivo connesso. Non
        // `dataSync`: da Android 15 ha un tetto di sei ore su ventiquattro.
        foregroundServiceTypes: const <AndroidServiceForegroundType>{
          AndroidServiceForegroundType.foregroundServiceTypeConnectedDevice,
        },
      );
      return true;
    } on Object {
      // Il telefono ha detto di no, per esempio perché l'app non era in primo
      // piano.
      return false;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    if (_runtime == NotificationRuntime.other) return false;
    try {
      return await _plugin.openAppNotificationSettings() ?? false;
    } on Object {
      return false;
    }
  }

  @override
  void dispose() {
    unawaited(_taps.close());
    unawaited(_reminderTaps.close());
  }
}
