import 'dart:async';

import 'package:totum_flutter/notifications/notification_center.dart';

/// Le notifiche finte delle prove. Riceve gli stessi comandi del telefono
/// (`showRequests`, `clearRequests`, `keepConnectionAlive`, i permessi, le
/// impostazioni) e ricorda tutto ciò che gli arriva: è la prova che fuori dal
/// processo non vada nulla oltre i testi fissi. Nessuna prova costruisce il
/// [LocalNotificationCenter] vero, che parlerebbe al plugin.
final class FakeNotificationCenter implements NotificationCenter {
  FakeNotificationCenter({
    this.runtime = NotificationRuntime.android,
    this.permission = NotificationAuthorization.granted,
    NotificationAuthorization permissionAfterRequest =
        NotificationAuthorization.granted,
    this.keepsConnectionAlive = true,
    this.holds = true,
    this.opensSettings = true,
  }) : _permissionAfterRequest = permissionAfterRequest;

  @override
  final NotificationRuntime runtime;

  /// Il permesso come lo conosce il telefono. Una prova lo cambia come
  /// farebbero le impostazioni del telefono.
  NotificationAuthorization permission;

  /// Ciò che il telefono risponde alla prossima richiesta di permesso.
  final NotificationAuthorization _permissionAfterRequest;

  @override
  final bool keepsConnectionAlive;

  /// Falso per un telefono che non riesce a tenere in vita il processo. Una
  /// prova lo cambia mentre l'app è aperta.
  bool holds;

  /// Falso per un telefono che non apre le impostazioni.
  bool opensSettings;

  /// Ogni notifica mostrata, nell'ordine: titolo e corpo come sono arrivati
  /// al telefono.
  final List<({String title, String body})> shown =
      <({String title, String body})>[];

  /// La notifica a schermo adesso, se c'è.
  ({String title, String body})? visible;

  int clears = 0;
  int initializations = 0;
  int permissionRequests = 0;
  int settingsRequests = 0;

  /// Ciò che è stato chiesto al telefono sul collegamento, in ordine: vero
  /// per tenere in vita il processo.
  final List<bool> keepAlive = <bool>[];

  final StreamController<void> _taps = StreamController<void>.broadcast();

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Future<void> initialize() async {
    initializations += 1;
  }

  @override
  Future<NotificationAuthorization> authorization() async => permission;

  @override
  Future<NotificationAuthorization> requestAuthorization() async {
    permissionRequests += 1;
    permission = _permissionAfterRequest;
    return permission;
  }

  @override
  Future<void> showRequests({
    required String title,
    required String body,
  }) async {
    final notification = (title: title, body: body);
    shown.add(notification);
    visible = notification;
  }

  /// I promemoria in programma, per numero.
  final Map<int, ({DateTime at, String title, String body})> reminders =
      <int, ({DateTime at, String title, String body})>{};
  final StreamController<int> _reminderTaps = StreamController<int>.broadcast();

  @override
  Stream<int> get reminderTaps => _reminderTaps.stream;

  void tapReminder(int slot) => _reminderTaps.add(slot);

  @override
  Future<void> scheduleReminder({
    required int slot,
    required DateTime at,
    required String title,
    required String body,
  }) async => reminders[slot] = (at: at, title: title, body: body);

  /// I promemoria suonati adesso, per numero.
  final Map<int, String> rung = <int, String>{};

  @override
  Future<void> ringReminder({
    required int slot,
    required String title,
    required String body,
  }) async {
    reminders.remove(slot);
    rung[slot] = body;
  }

  @override
  Future<void> cancelReminder(int slot) async {
    reminders.remove(slot);
    rung.remove(slot);
  }

  @override
  Future<void> clearRequests() async {
    clears += 1;
    visible = null;
  }

  @override
  Future<bool> keepConnectionAlive({required bool keep}) async {
    keepAlive.add(keep);
    return keep ? holds : true;
  }

  @override
  Future<bool> openSystemSettings() async {
    settingsRequests += 1;
    return opensSettings;
  }

  @override
  void dispose() {
    unawaited(_taps.close());
    unawaited(_reminderTaps.close());
  }

  /// La persona tocca la notifica delle richieste.
  void tap() => _taps.add(null);
}
