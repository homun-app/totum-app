// Il confine fra l'app e le notifiche del telefono.
//
// Tutto ciò che passa da qui arriva al sistema operativo, dunque fuori dal
// processo: l'interfaccia non ha modo di portare un identificativo o un
// contenuto in una notifica. Si può mostrare una notifica delle richieste con
// un titolo e un corpo, toglierla, chiedere e leggere il permesso, tenere
// in vita il collegamento in background e aprire le impostazioni del telefono.
//
// In produzione c'è [LocalNotificationCenter] e in prova un finto: nessuna
// prova tocca il plugin vero.

export 'local_notification_center.dart' show notificationCenterProvider;

/// Come il telefono tratta l'app in background. Decide quali righe oneste
/// mostrano le impostazioni.
enum NotificationRuntime {
  /// Un servizio in primo piano tiene vivo il processo, finché l'app non
  /// viene chiusa davvero.
  android,

  /// Senza push remoto l'avviso arriva soltanto finché il processo è ancora
  /// attivo in background: poi iOS lo sospende.
  ios,

  /// Un sistema che l'app non dice di supportare: niente notifiche.
  other,
}

/// Il permesso delle notifiche come lo conosce il telefono.
enum NotificationAuthorization {
  /// La persona ha concesso le notifiche all'app.
  granted,

  /// Le notifiche dell'app sono spente: negate dalla persona o di sistema.
  denied,

  /// Mai chiesto. Lo sa iOS dallo stato del permesso; Android non lo
  /// distingue dal negato.
  notDetermined,

  /// Il telefono non ha ancora risposto.
  unknown,

  /// Questo telefono non ha notifiche per l'app.
  unsupported,
}

/// Le notifiche del telefono, dietro un'interfaccia dell'app.
///
/// Nessun metodo lancia: quello che non riesce lo dice con il valore di
/// ritorno, oppure resta senza effetto.
abstract interface class NotificationCenter {
  NotificationRuntime get runtime;

  /// Vero se questo telefono può tenere in vita il collegamento in background.
  bool get keepsConnectionAlive;

  /// Un evento per ogni tocco sulla notifica delle richieste. Non porta nulla:
  /// la richiesta su cui portare l'app la decide chi ricorda.
  Stream<void> get taps;

  /// Prepara il telefono (su Android crea i canali). Non chiede permessi: il
  /// permesso si chiede dopo il primo pairing riuscito.
  Future<void> initialize();

  /// Il permesso, senza chiedere nulla.
  Future<NotificationAuthorization> authorization();

  /// Chiede il permesso: il sistema mostra la sua domanda, se può ancora.
  Future<NotificationAuthorization> requestAuthorization();

  /// Mostra la notifica delle richieste. [title] e [body] sono testi
  /// dell'app, al più con il nome dello strumento;
  /// nessuna azione viaggia con la notifica (TB-18).
  Future<void> showRequests({required String title, required String body});

  /// Un evento per ogni tocco su un promemoria, con il suo numero.
  Stream<int> get reminderTaps;

  /// Mostra un promemoria all'ora [at], anche se nel frattempo l'app è chiusa.
  /// [slot] è un numero del telefono, non dice di che lavoro si tratta; lo
  /// stesso numero sostituisce quello di prima.
  Future<void> scheduleReminder({
    required int slot,
    required DateTime at,
    required String title,
    required String body,
  });

  /// Mostra subito il promemoria [slot], al posto di quello in programma: il
  /// telefono, da solo, può tardare di diversi minuti.
  Future<void> ringReminder({
    required int slot,
    required String title,
    required String body,
  });

  /// Annulla il promemoria [slot], o lo toglie se è già a schermo.
  Future<void> cancelReminder(int slot);

  /// Toglie la notifica delle richieste.
  Future<void> clearRequests();

  /// Tieni in vita il processo in background con una notifica fissa su
  /// Android; sugli altri telefoni non c'è nulla da fare. Vero se il telefono
  /// ha fatto ciò che gli è stato chiesto.
  Future<bool> keepConnectionAlive({required bool keep});

  /// Apre le impostazioni delle notifiche del telefono. Vero se le ha aperte.
  Future<bool> openSystemSettings();

  /// Chiude il confine: i tocchi non arrivano più.
  void dispose();
}
