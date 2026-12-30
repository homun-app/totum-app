import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// Il nome dell'app: titolo delle notifiche.
  ///
  /// In en, this message translates to:
  /// **'Totum'**
  String get appName;

  /// Titolo dell'applicazione per il sistema (cambia-app): il nome e lo slogan, uguali in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'Totum — All your agents. One place.'**
  String get appTitle;

  /// Tasto: annulla.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Tasto: chiude.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Tasto: riprova.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// Tasto: fatto.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// Tasto: approva una richiesta a rischio basso o medio.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get actionApprove;

  /// Tasto: rifiuta una richiesta.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get actionReject;

  /// Tasto: rispondi all'agente con la dettatura.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get actionReply;

  /// Tasto: invia.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get actionSend;

  /// Tasto: apre il dettaglio della sessione.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get actionDetails;

  /// Tasto: apre.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get actionOpen;

  /// Tasto: indietro.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// Tasto: avvia l'associazione di un computer.
  ///
  /// In en, this message translates to:
  /// **'Pair a computer'**
  String get actionPairComputer;

  /// Tasto: associa di nuovo il computer.
  ///
  /// In en, this message translates to:
  /// **'Pair again'**
  String get actionPairAgain;

  /// Tasto delle impostazioni: dimentica il computer associato.
  ///
  /// In en, this message translates to:
  /// **'Forget this computer'**
  String get actionForgetComputer;

  /// Tasto di conferma di «Dimentica questo computer».
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get actionForget;

  /// Tasto del pairing: rimuove l'associazione precedente (chiavi perdute) e riparte.
  ///
  /// In en, this message translates to:
  /// **'Remove and pair again'**
  String get actionRemoveAndPairAgain;

  /// Tasto della ricevuta di un avvio: apre la sessione nata.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get actionOpenSession;

  /// Tasto della ricevuta di un avvio: chiede di nuovo l'esito al computer.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get actionCheckAgain;

  /// Tasto del foglio voce: apre le impostazioni del telefono.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get actionOpenSettings;

  /// Tasto del foglio voce: scrive il testo con la tastiera.
  ///
  /// In en, this message translates to:
  /// **'Type with the keyboard'**
  String get actionTypeWithKeyboard;

  /// Tasto delle impostazioni: chiede il permesso delle notifiche.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get actionEnableNotifications;

  /// Tasto delle impostazioni: apre le impostazioni di sistema.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get actionOpenSystemSettings;

  /// Nome dello stato di una sessione al lavoro.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get statusWorking;

  /// Nome dello stato di una sessione in attesa di autorizzazione.
  ///
  /// In en, this message translates to:
  /// **'Asks permission'**
  String get statusApproval;

  /// Nome dello stato di una sessione in attesa di risposta.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get statusInput;

  /// Nome dello stato di una sessione conclusa.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get statusCompleted;

  /// Stato di una sessione che ha fatto una domanda alla persona.
  ///
  /// In en, this message translates to:
  /// **'Asks you'**
  String get statusAsks;

  /// Stato di una sessione che ha finito senza un messaggio, non ancora aperta sul telefono.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get statusFinished;

  /// Nome dello stato di una sessione in errore.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get statusError;

  /// Nome dello stato di una sessione in pausa.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// Nome dello stato di una sessione non raggiungibile o di stato ignoto.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusOffline;

  /// Etichetta di una sessione il cui stato l'agente non può verificare.
  ///
  /// In en, this message translates to:
  /// **'Unknown state'**
  String get stateUnknown;

  /// Titolo del pannello dei filtri sulla Cover.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// Conto delle richieste che aspettano la persona, accanto alla mascotte sulla Cover.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 needs you} other {{count} need you}}'**
  String needsYouCount(int count);

  /// Stato vuoto dell'elenco senza filtro.
  ///
  /// In en, this message translates to:
  /// **'No sessions right now.'**
  String get emptyNoSessionsNow;

  /// Dettaglio dello stato vuoto dell'elenco.
  ///
  /// In en, this message translates to:
  /// **'Your agents\' sessions will show up here.'**
  String get emptySessionsWillAppear;

  /// Tasto del dock: apre il foglio voce per rispondere o dettare una nuova attività.
  ///
  /// In en, this message translates to:
  /// **'Reply to a session'**
  String get replyToSession;

  /// Riga dei dati vecchi durante una riconnessione, con l'ora dell'ultimo aggiornamento.
  ///
  /// In en, this message translates to:
  /// **'Updated {time} · {state}'**
  String updatedWithTimeState(String time, String state);

  /// Riga dei dati vecchi durante una riconnessione, senza l'ora dell'ultimo aggiornamento.
  ///
  /// In en, this message translates to:
  /// **'Updated · {state}'**
  String updatedState(String state);

  /// Stato della riconnessione dentro la riga dei dati vecchi, minuscolo.
  ///
  /// In en, this message translates to:
  /// **'reconnecting…'**
  String get reconnectingLower;

  /// Stato del canale dentro la riga dei dati vecchi, minuscolo.
  ///
  /// In en, this message translates to:
  /// **'connection closed'**
  String get connectionClosedLower;

  /// Etichetta per il lettore di schermo delle righe scheletro.
  ///
  /// In en, this message translates to:
  /// **'Loading sessions…'**
  String get loadingSessions;

  /// Etichetta del wordmark di Full, che apre le impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Totum: settings'**
  String get semanticBrandSettings;

  /// Etichetta dei tasti che aprono le impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get semanticSettings;

  /// Etichetta del tasto «+» del dock.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get semanticNewTask;

  /// Etichetta del tasto «Riprova» del collegamento.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get semanticRetryConnection;

  /// Etichetta della mascotte sulla Cover, che apre le impostazioni, col conto delle richieste.
  ///
  /// In en, this message translates to:
  /// **'Settings. {count, plural, =1 {1 request needs you} other {{count} requests need you}}'**
  String semanticSettingsNeedsYou(int count);

  /// Etichetta del tasto della sessione successiva.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get semanticNext;

  /// Etichetta per il lettore di schermo di una riga della sessione: tutto in una frase.
  ///
  /// In en, this message translates to:
  /// **'{agent}, {device}, {project}. {status}. {task}. Updated {updated}'**
  String semanticSessionRow(
    String agent,
    String device,
    String project,
    String status,
    String task,
    String updated,
  );

  /// Etichetta dello sfondo di un foglio, che lo chiude al tocco.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get semanticCloseSheet;

  /// Etichetta del tasto che chiude il foglio dei dettagli.
  ///
  /// In en, this message translates to:
  /// **'Close details'**
  String get semanticCloseDetails;

  /// Etichetta del tasto che chiude il foglio sulla Cover.
  ///
  /// In en, this message translates to:
  /// **'Back to Cover'**
  String get semanticBackToCover;

  /// Etichetta del microfono nel dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Dictate the reply'**
  String get semanticDictateReply;

  /// Etichetta del tasto che invia la risposta.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get semanticSendReply;

  /// Etichetta per il lettore di schermo di una riga della cronologia.
  ///
  /// In en, this message translates to:
  /// **'{time}, {kind}: {text}'**
  String semanticTimelineRow(String time, String kind, String text);

  /// Etichetta del bottone che chiude i dettagli tecnici.
  ///
  /// In en, this message translates to:
  /// **'Hide technical details'**
  String get semanticHideTechnicalDetails;

  /// Etichetta del bottone che apre i dettagli tecnici.
  ///
  /// In en, this message translates to:
  /// **'Show technical details'**
  String get semanticShowTechnicalDetails;

  /// Etichetta del tasto che chiude la ricevuta di un avvio.
  ///
  /// In en, this message translates to:
  /// **'Dismiss the start notice'**
  String get semanticCloseStartNotice;

  /// Etichetta dei tasti della modalità forzata (sviluppo).
  ///
  /// In en, this message translates to:
  /// **'{mode} mode'**
  String semanticMode(String mode);

  /// Etichetta della forma d'onda, che chiude l'ascolto.
  ///
  /// In en, this message translates to:
  /// **'End listening'**
  String get semanticEndListening;

  /// Etichetta del tasto che annulla la conferma a pressione prolungata.
  ///
  /// In en, this message translates to:
  /// **'Cancel confirmation'**
  String get semanticCancelConfirmation;

  /// Etichetta breve del collegamento a stream aperto.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionLive;

  /// Etichetta breve durante la riconnessione.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get connectionReconnecting;

  /// Etichetta breve prima del primo collegamento.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connectionConnecting;

  /// Etichetta breve durante un aggiornamento dopo risincronizzazione.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get connectionUpdating;

  /// Etichetta breve durante la sincronizzazione iniziale.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get connectionSyncing;

  /// Etichetta breve a canale chiuso.
  ///
  /// In en, this message translates to:
  /// **'Connection closed'**
  String get connectionClosedLabel;

  /// Etichetta breve quando il computer ha revocato il telefono.
  ///
  /// In en, this message translates to:
  /// **'Access revoked'**
  String get accessRevokedLabel;

  /// Etichetta breve quando il computer associato ha cambiato identità.
  ///
  /// In en, this message translates to:
  /// **'Computer changed'**
  String get computerChangedLabel;

  /// Etichetta breve quando le versioni non sono compatibili.
  ///
  /// In en, this message translates to:
  /// **'Update needed'**
  String get outdatedLabel;

  /// Etichetta breve con le chiavi del telefono perdute.
  ///
  /// In en, this message translates to:
  /// **'Phone keys lost'**
  String get phoneKeysLostLabel;

  /// Etichetta breve e riga delle impostazioni senza computer associato.
  ///
  /// In en, this message translates to:
  /// **'No computer paired'**
  String get noComputerPaired;

  /// Come si nomina il computer quando il suo nome non si conosce, dentro una frase.
  ///
  /// In en, this message translates to:
  /// **'the computer'**
  String get computerGeneric;

  /// Nome del computer nelle righe quando il nome dell'associazione non si conosce.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computerFallbackName;

  /// Nome breve del computer quando il nome dell'associazione non si conosce.
  ///
  /// In en, this message translates to:
  /// **'computer'**
  String get computerShortGeneric;

  /// Titolo dello stato «computer irraggiungibile».
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach {computer}.'**
  String unreachableTitle(String computer);

  /// Consigli dello stato «computer irraggiungibile».
  ///
  /// In en, this message translates to:
  /// **'Check that the computer is on, that Totum is running and that phone and computer are on the same network.'**
  String get unreachableDetail;

  /// Consiglio breve dello stato «computer irraggiungibile» sulla Cover.
  ///
  /// In en, this message translates to:
  /// **'Check that it\'s on, running Totum and on the same network.'**
  String get unreachableCompactDetail;

  /// Consiglio dell'elenco: il computer è acceso.
  ///
  /// In en, this message translates to:
  /// **'The computer is on'**
  String get unreachableTipOn;

  /// Consiglio dell'elenco: Totum è in esecuzione.
  ///
  /// In en, this message translates to:
  /// **'Totum is running'**
  String get unreachableTipRunning;

  /// Consiglio dell'elenco: stessa rete.
  ///
  /// In en, this message translates to:
  /// **'Phone and computer are on the same network'**
  String get unreachableTipNetwork;

  /// Consiglio quando il computer si raggiunge anche da una VPN.
  ///
  /// In en, this message translates to:
  /// **'Away from home? Turn on the VPN.'**
  String get unreachableAwayDetail;

  /// Consiglio dell'elenco: stessa rete o VPN accesa.
  ///
  /// In en, this message translates to:
  /// **'The phone is on the same network, or has the VPN on'**
  String get unreachableTipVpn;

  /// Etichetta breve: collegato attraverso la strada fuori casa.
  ///
  /// In en, this message translates to:
  /// **'Connected · via bridge'**
  String get connectionLiveAway;

  /// Etichetta breve mentre cerca il computer fuori casa.
  ///
  /// In en, this message translates to:
  /// **'Looking for your computer away from home…'**
  String get connectionSearchingAway;

  /// Il ponte scelto per il fuori casa non risponde.
  ///
  /// In en, this message translates to:
  /// **'The bridge doesn\'t answer: check your internet, or that your server is on.'**
  String get awayUnreachableDetail;

  /// Il ponte non accetta il permesso del telefono.
  ///
  /// In en, this message translates to:
  /// **'The bridge no longer recognises this phone: open Totum at home once, and it renews by itself.'**
  String get awayRefusedDetail;

  /// Fuori casa il computer non risponde.
  ///
  /// In en, this message translates to:
  /// **'No answer away from home: the computer is off, asleep or offline.'**
  String get awayMissingDetail;

  /// Consiglio: computer sveglio e in rete.
  ///
  /// In en, this message translates to:
  /// **'The computer is awake and online'**
  String get unreachableTipAwake;

  /// Consiglio dell'elenco: fuori casa si sceglie sul computer.
  ///
  /// In en, this message translates to:
  /// **'Away from home: choose how in Totum on the computer, then open the app at home'**
  String get unreachableTipAway;

  /// Impostazioni: «Fuori casa».
  ///
  /// In en, this message translates to:
  /// **'Away from home'**
  String get awayTitle;

  /// Da dove passa fuori casa.
  ///
  /// In en, this message translates to:
  /// **'When the phone isn\'t on the same network as the computer it goes through {bridge}, chosen on the computer. On the same network the connection is direct.'**
  String awayDetail(String bridge);

  /// Sul computer non è ancora acceso.
  ///
  /// In en, this message translates to:
  /// **'To use it away from home, choose how in Totum on the computer: Settings, “Away from home”. Then open the app here, at home.'**
  String get awayNeedsComputer;

  /// Tasto che prova il collegamento.
  ///
  /// In en, this message translates to:
  /// **'Test the connection away from home'**
  String get awayTest;

  /// Tasto accanto alla prova fuori casa.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get awayTry;

  /// Che cosa fa la prova.
  ///
  /// In en, this message translates to:
  /// **'Looks for the computer without using your home network.'**
  String get awayTestHint;

  /// Prova in corso.
  ///
  /// In en, this message translates to:
  /// **'Looking for the computer… it can take a minute.'**
  String get awayTesting;

  /// Prova riuscita.
  ///
  /// In en, this message translates to:
  /// **'It works: connected in {seconds} s.'**
  String awayTestWorks(int seconds);

  /// Prova fallita: computer assente.
  ///
  /// In en, this message translates to:
  /// **'The computer doesn\'t answer: check that it\'s awake, online and has “Away from home” on.'**
  String get awayTestMissing;

  /// Titolo del canale chiuso, con il nome del computer.
  ///
  /// In en, this message translates to:
  /// **'The connection with {computer} is closed.'**
  String connectionClosedWithComputer(String computer);

  /// Titolo del canale chiuso, senza nome del computer.
  ///
  /// In en, this message translates to:
  /// **'The connection with the computer is closed.'**
  String get connectionClosedGeneric;

  /// Spiegazione del canale chiuso per dati illeggibili.
  ///
  /// In en, this message translates to:
  /// **'The computer sent data that this version of the app can\'t read. Update the app or Totum on the computer, then try again.'**
  String get connectionClosedDetail;

  /// Titolo della revoca, con il nome del computer.
  ///
  /// In en, this message translates to:
  /// **'{computer} no longer authorizes this phone.'**
  String noLongerAuthorizesWith(String computer);

  /// Titolo della revoca, senza nome del computer.
  ///
  /// In en, this message translates to:
  /// **'The computer no longer authorizes this phone.'**
  String get noLongerAuthorizesGeneric;

  /// Cosa fare dopo una revoca.
  ///
  /// In en, this message translates to:
  /// **'Pair the phone again to keep using it.'**
  String get pairAgainToContinue;

  /// Titolo del computer cambiato, con il nome.
  ///
  /// In en, this message translates to:
  /// **'{computer} has changed identity.'**
  String computerChangedIdentityWith(String computer);

  /// Titolo del computer cambiato, senza nome.
  ///
  /// In en, this message translates to:
  /// **'The paired computer has changed identity.'**
  String get computerChangedIdentityGeneric;

  /// Cosa fare dopo un cambio di computer.
  ///
  /// In en, this message translates to:
  /// **'This can happen after reinstalling Totum. Pair the phone again.'**
  String get computerChangedDetail;

  /// Titolo del protocollo non supportato.
  ///
  /// In en, this message translates to:
  /// **'Incompatible version.'**
  String get versionIncompatibleTitle;

  /// Cosa fare con un protocollo non supportato.
  ///
  /// In en, this message translates to:
  /// **'Update the app on the phone or Totum on the computer, then try again.'**
  String get updateAndRetryDetail;

  /// Consiglio dell'elenco: aggiornare l'app.
  ///
  /// In en, this message translates to:
  /// **'Update the app on the phone'**
  String get outdatedTipApp;

  /// Consiglio dell'elenco: aggiornare Totum.
  ///
  /// In en, this message translates to:
  /// **'Update Totum on the computer'**
  String get outdatedTipTotum;

  /// Titolo con le chiavi del telefono perdute.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s keys have been lost.'**
  String get identityLostTitle;

  /// Spiegazione con le chiavi del telefono perdute.
  ///
  /// In en, this message translates to:
  /// **'This can happen after a restore or erasing the data. Pair the computer again: the previous pairing will be removed.'**
  String get identityLostDetail;

  /// Avviso dopo risincronizzazione per riavvio del computer.
  ///
  /// In en, this message translates to:
  /// **'Computer restarted: list reloaded.'**
  String get resyncComputerRestarted;

  /// Avviso dopo risincronizzazione per permessi cambiati.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s permissions were updated.'**
  String get resyncPermissionsUpdated;

  /// Titolo quando il computer ha detto che andava in stop, con l'ora.
  ///
  /// In en, this message translates to:
  /// **'{computer} went to sleep at {time}'**
  String computerAsleepTitle(String computer, String time);

  /// Sotto computerAsleepTitle.
  ///
  /// In en, this message translates to:
  /// **'The agents are paused until it wakes up. It can\'t be woken from here.'**
  String get computerAsleepDetail;

  /// Il computer si è aggiornato senza copiare i dati, perché il disco è pieno: riga in home e notifica.
  ///
  /// In en, this message translates to:
  /// **'Totum on the computer updated and works, but the disk had no room to back up its data. Free some space: it tries again the next time it starts.'**
  String get computerDataNotSavedNoSpace;

  /// Come computerDataNotSavedNoSpace, per un altro motivo.
  ///
  /// In en, this message translates to:
  /// **'Totum on the computer updated and works, but backing up its data failed. It tries again the next time it starts.'**
  String get computerDataNotSaved;

  /// Il computer ha poca batteria mentre un agente lavora: riga in home e notifica.
  ///
  /// In en, this message translates to:
  /// **'The computer is low on battery: it may go to sleep and stop the agents. Plug it in.'**
  String get computerLowBattery;

  /// Notifica: il computer è andato in stop con un agente al lavoro.
  ///
  /// In en, this message translates to:
  /// **'The computer went to sleep while an agent was working. It resumes when you wake it.'**
  String get computerAsleepWhileWorking;

  /// La riga sobria in cima alla home quando il welcome arriva con grant che non consentono nulla: capita solo con un computer che ha ancora il daemon precedente. Dice la strada nell'app di Totum sul computer, niente comandi.
  ///
  /// In en, this message translates to:
  /// **'The computer hasn\'t given this phone access yet. On the computer: Totum → Connections → Edit permissions.'**
  String get accessNotGranted;

  /// Avviso dopo risincronizzazione per cronologia azzerata.
  ///
  /// In en, this message translates to:
  /// **'History reset: list reloaded.'**
  String get resyncHistoryReset;

  /// Avviso dopo risincronizzazione per collegamento fermo.
  ///
  /// In en, this message translates to:
  /// **'Connection idle for too long: list reloaded.'**
  String get resyncIdleTooLong;

  /// Tempo relativo: aggiornato meno di un minuto fa.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeNow;

  /// Tempo relativo in minuti.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other {{count} min ago}}'**
  String timeMinutesAgo(int count);

  /// Tempo relativo in ore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other {{count} h ago}}'**
  String timeHoursAgo(int count);

  /// Tempo relativo in giorni.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other {{count} d ago}}'**
  String timeDaysAgo(int count);

  /// Tempo relativo oltre una settimana.
  ///
  /// In en, this message translates to:
  /// **'more than a week ago'**
  String get timeOverAWeekAgo;

  /// Etichetta del rischio alto.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get riskHigh;

  /// Etichetta del rischio medio.
  ///
  /// In en, this message translates to:
  /// **'Medium risk'**
  String get riskMedium;

  /// Etichetta del rischio basso.
  ///
  /// In en, this message translates to:
  /// **'Low risk'**
  String get riskLow;

  /// Il rischio alto in parole, minuscolo, dentro una frase.
  ///
  /// In en, this message translates to:
  /// **'high risk'**
  String get riskHighLower;

  /// Il rischio medio in parole, minuscolo, dentro una frase.
  ///
  /// In en, this message translates to:
  /// **'medium risk'**
  String get riskMediumLower;

  /// Il rischio basso in parole, minuscolo, dentro una frase.
  ///
  /// In en, this message translates to:
  /// **'low risk'**
  String get riskLowLower;

  /// Motivo generico quando la decisione non è disponibile.
  ///
  /// In en, this message translates to:
  /// **'You can no longer decide from here: continue on the computer.'**
  String get cannotDecideHere;

  /// Riga del dettaglio quando la sessione non aspetta una risposta.
  ///
  /// In en, this message translates to:
  /// **'The agent isn\'t waiting for a reply right now.'**
  String get agentNotAwaitingReply;

  /// Riga del dettaglio per una sessione al lavoro.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get workingIndicator;

  /// Autore di una riga della cronologia: la persona.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get timelineYou;

  /// Autore di una riga della cronologia: la richiesta.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get timelineRequestKind;

  /// Autore di una riga della cronologia: l'esito.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get timelineResultKind;

  /// Autore di una riga della cronologia: un avviso.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get timelineWarningKind;

  /// Intestazione di una riga della cronologia.
  ///
  /// In en, this message translates to:
  /// **'{time} · {kind}'**
  String timelineRowHeader(String time, String kind);

  /// Riga del compito quando l'agente non può verificare lo stato.
  ///
  /// In en, this message translates to:
  /// **'State can\'t be verified'**
  String get taskStateUnverifiable;

  /// Riga del compito di una sessione non più raggiungibile.
  ///
  /// In en, this message translates to:
  /// **'Session no longer reachable'**
  String get taskSessionUnreachable;

  /// Riga del compito di una sessione annullata.
  ///
  /// In en, this message translates to:
  /// **'Session cancelled'**
  String get taskSessionCancelled;

  /// Riga del compito di una sessione conclusa con errori.
  ///
  /// In en, this message translates to:
  /// **'Session ended with errors'**
  String get taskSessionFailed;

  /// Riga del compito di una sessione conclusa.
  ///
  /// In en, this message translates to:
  /// **'Session ended'**
  String get taskSessionEnded;

  /// Riga del compito di una sessione in errore.
  ///
  /// In en, this message translates to:
  /// **'Stopped by an error'**
  String get taskAgentReportedError;

  /// Riga del compito di una sessione in pausa.
  ///
  /// In en, this message translates to:
  /// **'Session paused'**
  String get taskSessionPaused;

  /// Riga del compito di una sessione al lavoro.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get taskRunning;

  /// Riga del compito di una sessione in attesa di autorizzazione.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get taskAwaitingApproval;

  /// Riga del compito di una sessione in attesa di risposta.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a reply'**
  String get taskAwaitingReply;

  /// Cronologia: stato non verificabile dall'agente.
  ///
  /// In en, this message translates to:
  /// **'State not verifiable by the agent'**
  String get timelineStateUnverifiable;

  /// Cronologia: sessione in esecuzione.
  ///
  /// In en, this message translates to:
  /// **'Session running'**
  String get timelineSessionRunning;

  /// Cronologia: sessione in attesa della decisione.
  ///
  /// In en, this message translates to:
  /// **'Session waiting for your decision'**
  String get timelineAwaitingDecision;

  /// Cronologia: sessione in attesa della risposta.
  ///
  /// In en, this message translates to:
  /// **'Session waiting for your reply'**
  String get timelineAwaitingReply;

  /// Cronologia: richiesta arrivata, con rischio e azione.
  ///
  /// In en, this message translates to:
  /// **'Request · {risk}: {action}'**
  String timelineRequestEntry(String risk, String action);

  /// Cronologia: decisione registrata.
  ///
  /// In en, this message translates to:
  /// **'Decision recorded: {action}'**
  String timelineDecisionRecorded(String action);

  /// Cronologia: decisione applicata.
  ///
  /// In en, this message translates to:
  /// **'Decision applied: {action}'**
  String timelineDecisionApplied(String action);

  /// Cronologia: decisione non consegnata.
  ///
  /// In en, this message translates to:
  /// **'Decision not delivered: {action}'**
  String timelineDecisionNotDelivered(String action);

  /// Cronologia: esito non confermato.
  ///
  /// In en, this message translates to:
  /// **'Outcome unconfirmed: {action}'**
  String timelineOutcomeUnconfirmed(String action);

  /// Cronologia: richiesta scaduta senza decisione.
  ///
  /// In en, this message translates to:
  /// **'Request expired without a decision: {action}'**
  String timelineRequestExpired(String action);

  /// Motivo di una capability assente: sessione non avviata da Totum.
  ///
  /// In en, this message translates to:
  /// **'Totum isn\'t connected to this session yet: continue it on the computer, or reopen it there'**
  String get capabilitySessionNotPrepared;

  /// Motivo di una capability assente: versione dell'agente.
  ///
  /// In en, this message translates to:
  /// **'This agent version doesn\'t support this action: update it on the computer'**
  String get capabilityRuntimeUnsupported;

  /// Motivo di una capability assente: anteprima non attiva.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t enabled from the phone for this agent: do it on the computer'**
  String get capabilityPreviewOff;

  /// Motivo di una capability assente: non implementata.
  ///
  /// In en, this message translates to:
  /// **'This agent doesn\'t allow this action from the phone yet: do it on the computer'**
  String get capabilityNotImplemented;

  /// Perché non si può decidere o rispondere: sessione fuori dai permessi.
  ///
  /// In en, this message translates to:
  /// **'This phone doesn\'t have permission for this session.'**
  String get reasonSessionNotGranted;

  /// Perché non si può rispondere: tipo di richiesta fuori dai permessi.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t answer agents\' questions.'**
  String get reasonCannotReply;

  /// Perché non si può decidere: tipo di richiesta fuori dai permessi.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t authorize agents\' actions.'**
  String get reasonCannotAuthorize;

  /// Perché non si può decidere: rischio sopra la classe massima.
  ///
  /// In en, this message translates to:
  /// **'Risk too high for this phone\'s permissions.'**
  String get reasonRiskTooHigh;

  /// Perché non si può rispondere: capability assente senza motivo dichiarato.
  ///
  /// In en, this message translates to:
  /// **'The agent doesn\'t accept replies from here.'**
  String get reasonAgentNoReplies;

  /// Perché non si può decidere: capability assente senza motivo dichiarato.
  ///
  /// In en, this message translates to:
  /// **'The agent doesn\'t accept decisions from here.'**
  String get reasonAgentNoDecisions;

  /// Decisioni sospese mentre l'app riapre il collegamento da sola.
  ///
  /// In en, this message translates to:
  /// **'Not connected to {computer}: reopening the connection, then you can decide.'**
  String reasonNotConnectedRetrying(String computer);

  /// Decisioni sospese con il canale chiuso che non si riapre da solo.
  ///
  /// In en, this message translates to:
  /// **'Not connected to {computer}: restore the connection to decide.'**
  String reasonNotConnected(String computer);

  /// Titolo del pannello che ospite gli altri fogli.
  ///
  /// In en, this message translates to:
  /// **'Totum'**
  String get sheetFrameTitle;

  /// Origine della sessione: solo osservata.
  ///
  /// In en, this message translates to:
  /// **'Opened on the computer, followed by Totum'**
  String get originObserved;

  /// Origine della sessione: preparata da Totum.
  ///
  /// In en, this message translates to:
  /// **'Prepared by Totum'**
  String get originPrepared;

  /// Origine della sessione: avviata da Totum.
  ///
  /// In en, this message translates to:
  /// **'Started by Totum'**
  String get originManaged;

  /// Origine della sessione: avviata da Totum e conclusa.
  ///
  /// In en, this message translates to:
  /// **'Started by Totum, now ended'**
  String get originEnded;

  /// Cosa si può fare: approvare e rifiutare.
  ///
  /// In en, this message translates to:
  /// **'You can approve and reject.'**
  String get abilityApprove;

  /// Cosa si può fare: rispondere.
  ///
  /// In en, this message translates to:
  /// **'You can reply to questions.'**
  String get abilityReply;

  /// Cosa si può fare: solo osservare, senza motivo.
  ///
  /// In en, this message translates to:
  /// **'You can only watch.'**
  String get abilityOnlyObserve;

  /// Cosa si può fare: solo osservare finché la connessione non torna.
  ///
  /// In en, this message translates to:
  /// **'You can only watch until the connection is back.'**
  String get abilityOnlyObserveUntilConnected;

  /// Domanda dell'agente: da qui si legge, si risponde sul computer.
  ///
  /// In en, this message translates to:
  /// **'Answer on the computer: from here you can only read the question for now.'**
  String get answerOnComputer;

  /// Cosa si può fare: la sessione non chiede nulla.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t asking for anything right now: here you can see where it stands.'**
  String get abilityNothingAsked;

  /// Divisore che apre le sessioni ferme, concluse o di stato ignoto.
  ///
  /// In en, this message translates to:
  /// **'Other work'**
  String get sectionResting;

  /// Titolo del gruppo dei lavori di cui non si sa il progetto.
  ///
  /// In en, this message translates to:
  /// **'No project'**
  String get groupNoProject;

  /// Che cosa sta facendo l'agente: un file letto.
  ///
  /// In en, this message translates to:
  /// **'Reading {target}'**
  String activityRead(String target);

  /// Che cosa sta facendo l'agente: un file modificato.
  ///
  /// In en, this message translates to:
  /// **'Editing {target}'**
  String activityEdit(String target);

  /// Che cosa sta facendo l'agente: un comando eseguito.
  ///
  /// In en, this message translates to:
  /// **'Running {target}'**
  String activityExecute(String target);

  /// Che cosa sta facendo l'agente: un testo cercato.
  ///
  /// In en, this message translates to:
  /// **'Searching for {target}'**
  String activitySearch(String target);

  /// Che cosa sta facendo l'agente: un sito consultato.
  ///
  /// In en, this message translates to:
  /// **'Looking up {target}'**
  String activityFetch(String target);

  /// Che cosa sta facendo l'agente: un compito affidato a un altro agente.
  ///
  /// In en, this message translates to:
  /// **'Handing off to another agent: {target}'**
  String activityDelegate(String target);

  /// Il modello dell'agente non ha risposto e l'agente sta riprovando.
  ///
  /// In en, this message translates to:
  /// **'The model isn’t responding, retrying'**
  String get activityRetry;

  /// Che cosa sta facendo l'agente: il nome di un altro strumento.
  ///
  /// In en, this message translates to:
  /// **'Using {target}'**
  String activityOther(String target);

  /// Sotto una domanda che accetta più risposte.
  ///
  /// In en, this message translates to:
  /// **'You can choose more than one answer.'**
  String get questionMultiSelect;

  /// Cosa si può fare: seguire l'attività.
  ///
  /// In en, this message translates to:
  /// **'You can follow the agent\'s activity.'**
  String get abilityFollow;

  /// Riga «Info» del dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get infoAgent;

  /// Riga «Info» del dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get infoComputer;

  /// Riga «Info» del dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get infoProject;

  /// Riga «Info» del dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get infoStatus;

  /// Riga «Info» del dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get infoOrigin;

  /// Intestazione dell'elenco di cosa si può fare dalla sessione.
  ///
  /// In en, this message translates to:
  /// **'What you can do from here'**
  String get abilitiesHeader;

  /// Sezione chiusa con identificativi e capability.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get technicalDetailsTitle;

  /// Intestazione dell'elenco delle capability presenti.
  ///
  /// In en, this message translates to:
  /// **'Available capabilities'**
  String get capabilitiesPresent;

  /// Intestazione dell'elenco delle capability assenti.
  ///
  /// In en, this message translates to:
  /// **'Missing capabilities'**
  String get capabilitiesMissing;

  /// Dettagli tecnici: identificativo della sessione.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get techSession;

  /// Dettagli tecnici: prodotto dell'agente.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get techProduct;

  /// Dettagli tecnici: identificativo del progetto.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get techProject;

  /// Dettagli tecnici: modalità della sessione.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get techMode;

  /// Dettagli tecnici: stato del contratto.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get techState;

  /// Dettagli tecnici: revisione.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get techRevision;

  /// Dettagli tecnici: riferimento della conversazione.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get techConversation;

  /// Dettagli tecnici: riferimento dell'esecuzione.
  ///
  /// In en, this message translates to:
  /// **'Execution'**
  String get techExecution;

  /// Dettagli tecnici: identificativo della richiesta.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get techRequest;

  /// Dettagli tecnici: revisione della richiesta.
  ///
  /// In en, this message translates to:
  /// **'Request revision'**
  String get techRequestRevision;

  /// Dettagli tecnici: impronta dell'azione.
  ///
  /// In en, this message translates to:
  /// **'Action digest'**
  String get techActionDigest;

  /// Dettagli tecnici: base della classe di rischio.
  ///
  /// In en, this message translates to:
  /// **'Risk basis'**
  String get techRiskBasis;

  /// Dettagli tecnici: riferimento assente.
  ///
  /// In en, this message translates to:
  /// **'not present'**
  String get techNotPresent;

  /// Testo del tasto di conferma a pressione prolungata.
  ///
  /// In en, this message translates to:
  /// **'Hold to {verb}'**
  String holdToVerb(String verb);

  /// Testo del tasto di conferma con un lettore di schermo, armato.
  ///
  /// In en, this message translates to:
  /// **'Tap again to {verb}'**
  String tapAgainToVerb(String verb);

  /// Testo del tasto di conferma con un lettore di schermo.
  ///
  /// In en, this message translates to:
  /// **'Tap twice to {verb}'**
  String tapTwiceToVerb(String verb);

  /// Etichetta del tasto di conferma a pressione prolungata.
  ///
  /// In en, this message translates to:
  /// **'Explicit confirmation for {verb}'**
  String semanticExplicitConfirmFor(String verb);

  /// Suggerimento del tasto di conferma armato.
  ///
  /// In en, this message translates to:
  /// **'Activate again to confirm.'**
  String get semanticActivateAgainToConfirm;

  /// Suggerimento del tasto di conferma con un lettore di schermo.
  ///
  /// In en, this message translates to:
  /// **'Two activations to confirm: the first prepares, the second sends.'**
  String get semanticTwoActivationsHint;

  /// Suggerimento del tasto di conferma senza lettore di schermo.
  ///
  /// In en, this message translates to:
  /// **'Hold to {verb}. With a screen reader, activate twice: the first prepares the confirmation, the second sends it.'**
  String semanticHoldHint(String verb);

  /// Tasto: approva la richiesta e non chiede più per la stessa cosa in questa chat.
  ///
  /// In en, this message translates to:
  /// **'Always allow in this chat'**
  String get alwaysAllow;

  /// Prima delle regole che si stanno per permettere, una per riga.
  ///
  /// In en, this message translates to:
  /// **'You approve this request and, as long as this chat lasts, {agent} will no longer ask you for:'**
  String alwaysAllowFor(String agent);

  /// In «Tieni premuto per {verb}»: approvare anche per le volte dopo.
  ///
  /// In en, this message translates to:
  /// **'always allow'**
  String get verbAlways;

  /// Verbo della conferma: approvare.
  ///
  /// In en, this message translates to:
  /// **'approve'**
  String get verbApprove;

  /// Verbo della conferma: rifiutare.
  ///
  /// In en, this message translates to:
  /// **'reject'**
  String get verbReject;

  /// Verbo della conferma: inviare la risposta.
  ///
  /// In en, this message translates to:
  /// **'send the reply'**
  String get verbSendReply;

  /// Intestazione del foglio di conferma.
  ///
  /// In en, this message translates to:
  /// **'Sensitive operation'**
  String get sensitiveOperation;

  /// Spiegazione del foglio di conferma di un avvio.
  ///
  /// In en, this message translates to:
  /// **'The agent works in the project\'s folder with the default permissions. The session opens on the phone as soon as it\'s created.'**
  String get startConfirmDetail;

  /// «Nuova attività» a stream chiuso, con il nome del computer.
  ///
  /// In en, this message translates to:
  /// **'No connection to {computer}: reopening the connection, then you can start.'**
  String hintNotConnectedToHub(String computer);

  /// L'hub non ha risposto a «listProjects».
  ///
  /// In en, this message translates to:
  /// **'{computer} didn\'t answer the request for projects.'**
  String hintProjectsFailed(String computer);

  /// Elenco dei progetti in arrivo.
  ///
  /// In en, this message translates to:
  /// **'Loading the projects where you can start a session…'**
  String get hintLoadingProjects;

  /// Nessun progetto con un agente pronto: dice dove si aggiunge, senza comandi.
  ///
  /// In en, this message translates to:
  /// **'Totum has no project where an agent can work yet. On the computer, open Totum → Projects and add the ones it suggests.'**
  String get hintEmptyProjectList;

  /// L'hub ha accorciato l'elenco dei progetti.
  ///
  /// In en, this message translates to:
  /// **'The computer shortened the list: some projects are missing.'**
  String get hintTruncatedProjectList;

  /// Nessun progetto offre l'agente scelto.
  ///
  /// In en, this message translates to:
  /// **'No project has {agent} ready to start.'**
  String hintNoProjectForAgent(String agent);

  /// Etichetta del microfono di «Nuova attività».
  ///
  /// In en, this message translates to:
  /// **'Dictate the instruction'**
  String get semanticDictateInstruction;

  /// L'azione startSession non è concessa: dice dove si cambia, senza comandi.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t start sessions. On the computer: Totum → Connections → Edit permissions.'**
  String get cannotStartNoAction;

  /// L'azione startSession è concessa ma la classe massima è troppo bassa per un avvio, che è sempre a rischio alto.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t start high-risk sessions, and every start is one. On the computer: Totum → Connections → Edit permissions.'**
  String get cannotStartClassTooLow;

  /// Corpo della guida e cosa fare quando i permessi non bastano.
  ///
  /// In en, this message translates to:
  /// **'On the computer: Totum → Connections → Edit permissions.'**
  String get grantPermissionsFromComputer;

  /// Frase del benvenuto, sotto il wordmark.
  ///
  /// In en, this message translates to:
  /// **'Approve, reply to and start your computers\' agents from your phone.'**
  String get welcomeSentence;

  /// Passo 1 del benvenuto.
  ///
  /// In en, this message translates to:
  /// **'Install Totum on the computer'**
  String get welcomeStepInstall;

  /// Passo 2 del benvenuto.
  ///
  /// In en, this message translates to:
  /// **'Pair this phone'**
  String get welcomeStepPair;

  /// Titolo del foglio delle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Sezione delle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get sectionComputer;

  /// Sezione delle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get sectionTheme;

  /// Sezione delle impostazioni e nome dell'interruttore.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get sectionNotifications;

  /// Sezione delle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get sectionVersion;

  /// Impostazioni, sotto la versione: a questa app manca il componente del «Fuori casa».
  ///
  /// In en, this message translates to:
  /// **'Away-from-home connection missing: works only on the computer\'s network.'**
  String get versionNoAway;

  /// Sezione delle impostazioni, solo nelle build di debug.
  ///
  /// In en, this message translates to:
  /// **'Development'**
  String get sectionDevelopment;

  /// Impronta del computer, accorciata a gruppi.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint {fingerprint}'**
  String fingerprintLabel(String fingerprint);

  /// Dettagli tecnici delle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Channel state'**
  String get techChannelState;

  /// Dettagli tecnici: valore assente, minuscolo.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get techNone;

  /// Dettagli tecnici delle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Computer fingerprint'**
  String get techComputerFingerprint;

  /// Dettagli tecnici: valore non disponibile.
  ///
  /// In en, this message translates to:
  /// **'not available'**
  String get techNotAvailable;

  /// Dettagli tecnici delle impostazioni: identificativo del controller.
  ///
  /// In en, this message translates to:
  /// **'Phone ID'**
  String get techPhoneId;

  /// Dettagli tecnici: valore non noto.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get techUnknownValue;

  /// Dettagli tecnici delle impostazioni: i grant del telefono.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get techPermissions;

  /// Dettagli tecnici: come si leggono i grant; i valori sono nomi del contratto.
  ///
  /// In en, this message translates to:
  /// **'destinations {destinations} · max class {maxClass} · kinds {kinds} · actions {actions}'**
  String techPermissionsValue(
    String destinations,
    String maxClass,
    String kinds,
    String actions,
  );

  /// Dettagli tecnici delle impostazioni: lo stato della custodia.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get techCustody;

  /// Dettagli tecnici: custodia non leggibile.
  ///
  /// In en, this message translates to:
  /// **'unreadable'**
  String get techCustodyUnreadable;

  /// Dettagli tecnici: custodia con computer associato.
  ///
  /// In en, this message translates to:
  /// **'computer paired, phone identity present'**
  String get techCustodyPaired;

  /// Dettagli tecnici: identità del telefono perduta.
  ///
  /// In en, this message translates to:
  /// **'phone identity lost'**
  String get techCustodyIdentityLost;

  /// Dettagli tecnici: custodia in lettura.
  ///
  /// In en, this message translates to:
  /// **'reading'**
  String get techCustodyReading;

  /// Dettagli tecnici delle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get techChannel;

  /// Dettagli tecnici: com'è fatto il canale.
  ///
  /// In en, this message translates to:
  /// **'TLS 1.3 with the computer\'s certificate verified (pinning)'**
  String get techChannelValue;

  /// Avviso della sezione di sviluppo.
  ///
  /// In en, this message translates to:
  /// **'Debug builds only: never in release builds.'**
  String get devOnlyInDebug;

  /// Modalità forzata (sviluppo): la modalità normale.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get devModeNormal;

  /// Tasto di sviluppo.
  ///
  /// In en, this message translates to:
  /// **'Simulate new request'**
  String get devSimulateRequest;

  /// Tasto di sviluppo.
  ///
  /// In en, this message translates to:
  /// **'Test biometric unlock'**
  String get devTestUnlock;

  /// Motivo mostrato dal telefono per la prova di sblocco (sviluppo).
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock test'**
  String get devUnlockTestReason;

  /// Esito della prova di sblocco.
  ///
  /// In en, this message translates to:
  /// **'Unlock successful'**
  String get devUnlockSuccess;

  /// Esito della prova di sblocco.
  ///
  /// In en, this message translates to:
  /// **'Unlock cancelled'**
  String get devUnlockCancelled;

  /// Esito della prova di sblocco.
  ///
  /// In en, this message translates to:
  /// **'Biometrics unavailable'**
  String get devUnlockUnavailable;

  /// Esito della prova di sblocco.
  ///
  /// In en, this message translates to:
  /// **'Unlock failed'**
  String get devUnlockFailed;

  /// Titolo della conferma nelle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Forget this computer?'**
  String get forgetComputerTitle;

  /// Corpo della conferma di «Dimentica questo computer»: il telefono dimentica anche le proprie chiavi, e per toglierlo dal computer si revoca da lì.
  ///
  /// In en, this message translates to:
  /// **'The phone stops receiving {computer}\'s sessions and forgets its own keys: at the next pairing it will show up as a new phone. To remove it from the computer too, revoke the phone in Totum → Connections.'**
  String forgetComputerDetail(Object computer);

  /// Opzione del tema: segue il sistema.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Opzione del tema: chiaro.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Opzione del tema: scuro.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Opzione della lingua: segue quella del telefono.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// Riga sotto la scelta della lingua con «Sistema»: la lingua che risulta.
  ///
  /// In en, this message translates to:
  /// **'System language: {name}'**
  String languageSystemInUse(String name);

  /// Riga sotto la scelta della lingua quando quella del telefono non è tradotta.
  ///
  /// In en, this message translates to:
  /// **'Totum isn\'t available in your system language yet: English is used.'**
  String get languageSystemMissing;

  /// Nome dell'inglese in inglese: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEn;

  /// Nome dell'italiano in italiano: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get languageNameIt;

  /// Nome dello spagnolo in spagnolo: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageNameEs;

  /// Nome del francese in francese: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageNameFr;

  /// Nome del tedesco in tedesco: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageNameDe;

  /// Nome del portoghese brasiliano in portoghese: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'Português (Brasil)'**
  String get languageNamePtBr;

  /// Nome del giapponese in giapponese: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageNameJa;

  /// Nome del cinese semplificato in cinese: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageNameZhHans;

  /// Nome del coreano in coreano: lo stesso in ogni lingua.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageNameKo;

  /// Impostazioni: il telefono non ha le notifiche.
  ///
  /// In en, this message translates to:
  /// **'Notifications aren\'t available on this phone.'**
  String get notificationUnsupportedHere;

  /// Impostazioni: il telefono non ha ancora risposto sul permesso.
  ///
  /// In en, this message translates to:
  /// **'Permission not checked.'**
  String get notificationPermissionUnknown;

  /// Impostazioni: permesso mai chiesto, con un computer associato.
  ///
  /// In en, this message translates to:
  /// **'The permission hasn\'t been asked yet.'**
  String get notificationNotAskedYet;

  /// Impostazioni: permesso mai chiesto, senza computer.
  ///
  /// In en, this message translates to:
  /// **'The permission is asked when you pair your first computer.'**
  String get notificationAskedAtFirstPairing;

  /// Impostazioni: permesso negato.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Totum in the phone\'s settings.'**
  String get notificationDeniedForTotum;

  /// Impostazioni: su Android, senza computer, il permesso si chiede al pairing.
  ///
  /// In en, this message translates to:
  /// **'The permission is asked when you pair a computer.'**
  String get notificationAskedWhenPairing;

  /// Impostazioni: la riga onesta sulla notifica fissa di Android.
  ///
  /// In en, this message translates to:
  /// **'With a paired computer a persistent notification stays, “Totum is connected to the computer”: it keeps the connection open while the app is in the background.'**
  String get notificationAndroidNote;

  /// Impostazioni: la riga onesta sul limite di iPhone.
  ///
  /// In en, this message translates to:
  /// **'On iPhone the alert arrives only while the app is still active in the background: after a while iOS suspends it and from then on Totum can\'t alert you until you reopen it.'**
  String get notificationIosNote;

  /// Impostazioni: l'avviso con l'app chiusa, se il computer sa farlo.
  ///
  /// In en, this message translates to:
  /// **'With the app closed the alert goes through Totum\'s own service and Apple, and only says there\'s news: not which agent, nor about what. If you turn alerts off, the service isn\'t used.'**
  String get notificationIosClosedNote;

  /// Impostazioni: le impostazioni di sistema non si aprono.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s settings won\'t open.'**
  String get notificationSettingsFailed;

  /// Corpo fisso della notifica: più sessioni aspettano la persona.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} session is waiting for you} other {{count} sessions are waiting for you}}'**
  String notificationGroupedBody(int count);

  /// Nome del canale Android delle richieste (importanza alta).
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get channelRequestsName;

  /// Descrizione del canale Android delle richieste, nelle impostazioni di sistema.
  ///
  /// In en, this message translates to:
  /// **'Sessions waiting for your decision.'**
  String get channelRequestsDescription;

  /// Nome del canale Android del collegamento (importanza bassa).
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get channelConnectionName;

  /// Descrizione del canale Android del collegamento, nelle impostazioni di sistema.
  ///
  /// In en, this message translates to:
  /// **'The persistent notification that keeps the connection to the computer open in the background.'**
  String get channelConnectionDescription;

  /// Corpo della notifica fissa del servizio in primo piano, senza nome del computer.
  ///
  /// In en, this message translates to:
  /// **'Totum is connected to the computer'**
  String get connectionNotificationBody;

  /// Sotto il titolo della schermata di associazione.
  ///
  /// In en, this message translates to:
  /// **'Open Totum on the computer and start pairing: it will show you a code to scan or type.'**
  String get pairingIntro;

  /// Tasto della schermata di associazione.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code'**
  String get pairingScanQr;

  /// Tasto e titolo del percorso con indirizzo e codice breve.
  ///
  /// In en, this message translates to:
  /// **'Enter the short code'**
  String get pairingEnterShortCode;

  /// Istruzione sopra la scansione.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code shown by the computer.'**
  String get pairingScanPrompt;

  /// Istruzione del percorso manuale.
  ///
  /// In en, this message translates to:
  /// **'The computer shows an address and a six-digit code.'**
  String get pairingManualIntro;

  /// Etichetta del campo indirizzo del computer.
  ///
  /// In en, this message translates to:
  /// **'Computer address'**
  String get pairingAddressLabel;

  /// Etichetta del campo del codice breve.
  ///
  /// In en, this message translates to:
  /// **'Short code'**
  String get pairingCodeLabel;

  /// Tasto che avvia l'associazione con indirizzo e codice.
  ///
  /// In en, this message translates to:
  /// **'Start pairing'**
  String get pairingStart;

  /// Etichetta sopra le otto cifre da confrontare.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get pairingVerificationCode;

  /// Istruzione sotto il codice di verifica.
  ///
  /// In en, this message translates to:
  /// **'Compare this code with the one shown on the computer.'**
  String get pairingCompareCode;

  /// Tentativi già usati nella finestra di associazione.
  ///
  /// In en, this message translates to:
  /// **'Attempts used: {used} of {total}.'**
  String pairingAttemptsUsed(int used, int total);

  /// Stato della cerimonia: in attesa della finestra.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the computer…'**
  String get pairingAwaitingComputer;

  /// Stato della cerimonia: invio della richiesta.
  ///
  /// In en, this message translates to:
  /// **'Sending the request to the computer…'**
  String get pairingSendingRequest;

  /// Stato della cerimonia: verifica del computer.
  ///
  /// In en, this message translates to:
  /// **'Verifying the computer…'**
  String get pairingVerifyingComputer;

  /// Stato della cerimonia: attesa della conferma sul computer.
  ///
  /// In en, this message translates to:
  /// **'Confirm on the computer: wait for the outcome.'**
  String get pairingConfirmOnComputer;

  /// Stato della cerimonia conclusa senza successo.
  ///
  /// In en, this message translates to:
  /// **'Pairing interrupted.'**
  String get pairingInterrupted;

  /// Esito: conferma ricevuta ma salvataggio fallito.
  ///
  /// In en, this message translates to:
  /// **'The computer confirmed, but the pairing wasn\'t saved: try again.'**
  String get pairingConfirmedNotSaved;

  /// Dopo l'esito confermato, finché il computer non accetta il canale del telefono (primo contatto): la riga con l'indicatore.
  ///
  /// In en, this message translates to:
  /// **'Paired, waiting for the computer to confirm…'**
  String get pairingWaitingForComputer;

  /// Il computer ha accettato il canale del telefono: l'associazione è riuscita e si passa alla lista delle sessioni.
  ///
  /// In en, this message translates to:
  /// **'Connected to {computer}.'**
  String pairingConnectedTo(String computer);

  /// Il computer non ha accettato il canale entro il tempo: titolo dell'esito, con Riprova.
  ///
  /// In en, this message translates to:
  /// **'The computer hasn\'t answered yet.'**
  String get pairingFirstContactFailedTitle;

  /// Corpo dell'esito «il computer non ha ancora risposto»: l'associazione è salva, cosa controllare.
  ///
  /// In en, this message translates to:
  /// **'The pairing is saved. Check that {computer} is on and on the same network, then try again.'**
  String pairingFirstContactFailedDetail(String computer);

  /// Titolo della conferma con le chiavi del telefono perdute.
  ///
  /// In en, this message translates to:
  /// **'Remove the previous pairing?'**
  String get removePreviousPairingTitle;

  /// Corpo della conferma con le chiavi del telefono perdute.
  ///
  /// In en, this message translates to:
  /// **'To pair the computer again you need to remove the previous pairing: its keys are no longer needed.'**
  String get pairingIdentityLostDetail;

  /// Errore del pairing: codice non valido.
  ///
  /// In en, this message translates to:
  /// **'The code isn\'t valid: check it on the computer.'**
  String get pairingInvalidCode;

  /// Errore del pairing: QR non valido o di un altro computer.
  ///
  /// In en, this message translates to:
  /// **'The QR code isn\'t valid or belongs to another computer.'**
  String get pairingInvalidQr;

  /// Errore del pairing: indirizzo non valido.
  ///
  /// In en, this message translates to:
  /// **'The computer\'s address isn\'t valid.'**
  String get pairingInvalidAddress;

  /// Errore del pairing: finestra o sale del codice non validi.
  ///
  /// In en, this message translates to:
  /// **'The code isn\'t valid: ask the computer for a new one.'**
  String get pairingAskNewCode;

  /// Errore del pairing: codice scaduto.
  ///
  /// In en, this message translates to:
  /// **'The code expired: ask the computer for a new one and try again.'**
  String get pairingExpired;

  /// Errore del pairing: annullato dal computer.
  ///
  /// In en, this message translates to:
  /// **'The computer cancelled the pairing. No computer was paired: you can try again.'**
  String get pairingCancelled;

  /// Errore del pairing: tentativi esauriti.
  ///
  /// In en, this message translates to:
  /// **'Out of attempts: ask the computer for a new code.'**
  String get pairingAttemptsExhausted;

  /// Errore del pairing: messaggio non valido.
  ///
  /// In en, this message translates to:
  /// **'The computer sent an invalid message: try pairing again.'**
  String get pairingInvalidMessage;

  /// Errore del pairing: messaggio inatteso.
  ///
  /// In en, this message translates to:
  /// **'The computer sent an unexpected message: try pairing again.'**
  String get pairingUnexpectedMessage;

  /// Errore del pairing: schema non supportato.
  ///
  /// In en, this message translates to:
  /// **'Incompatible version: update the app or Totum on the computer.'**
  String get pairingUnsupportedSchema;

  /// Errore del pairing: conferma non valida.
  ///
  /// In en, this message translates to:
  /// **'The computer\'s confirmation isn\'t valid: try pairing again.'**
  String get pairingConfirmationFailed;

  /// Errore del pairing: canale provvisorio che rifiuta.
  ///
  /// In en, this message translates to:
  /// **'The secure channel rejected a message: try pairing again.'**
  String get pairingChannelRejected;

  /// Errore del pairing: dati o chiave pubblica non validi.
  ///
  /// In en, this message translates to:
  /// **'The data received from the computer isn\'t valid: try pairing again.'**
  String get pairingInvalidData;

  /// Errore del pairing: codice di verifica diverso.
  ///
  /// In en, this message translates to:
  /// **'The verification code doesn\'t match: compare it with the one shown on the computer.'**
  String get pairingVerificationMismatch;

  /// Errore del pairing: esito non verificabile.
  ///
  /// In en, this message translates to:
  /// **'The pairing outcome can\'t be verified: try again.'**
  String get pairingOutcomeMismatch;

  /// Errore del pairing: stato inatteso.
  ///
  /// In en, this message translates to:
  /// **'Pairing is in an unexpected state: try again.'**
  String get pairingInvalidState;

  /// Errore del pairing: il computer non ha detto come raggiungere il canale.
  ///
  /// In en, this message translates to:
  /// **'The computer didn\'t tell the phone how to connect. Update and reopen Totum on the computer, then show a new code.'**
  String get pairingChannelUnavailable;

  /// Errore del pairing: collegamento caduto.
  ///
  /// In en, this message translates to:
  /// **'The connection with the computer dropped: try pairing again.'**
  String get pairingConnectionLost;

  /// Errore del pairing: riga oltre il limite.
  ///
  /// In en, this message translates to:
  /// **'The computer sent a message that\'s too large: try pairing again.'**
  String get pairingMessageTooLarge;

  /// Errore del pairing: computer non raggiungibile.
  ///
  /// In en, this message translates to:
  /// **'The computer can\'t be reached. Check that phone and computer are on the same network, such as the same Wi-Fi, and try again.'**
  String get pairingUnreachable;

  /// Errore dell'identità: schema futuro.
  ///
  /// In en, this message translates to:
  /// **'The saved data uses a newer version than this app: update it.'**
  String get pairingIdentityNewerApp;

  /// Errore dell'identità: dati illeggibili.
  ///
  /// In en, this message translates to:
  /// **'The data saved on this phone can\'t be read.'**
  String get pairingIdentityUnreadable;

  /// Errore del pairing non classificato.
  ///
  /// In en, this message translates to:
  /// **'Pairing failed: try again.'**
  String get pairingFailed;

  /// Il collegamento con il computer cade dopo il verify, cioè quando il computer aspettava solo la conferma: la voce di questo telefono è stata rifiutata al commit perché la sua chiave è già associata (il daemon chiude senza dire perché).
  ///
  /// In en, this message translates to:
  /// **'This phone is already paired with {computer}. Revoke it in Totum → Connections and try again.'**
  String pairingAlreadyAssociated(String computer);

  /// Rifiuto dell'hub confirmationRequired per un avvio: titolo.
  ///
  /// In en, this message translates to:
  /// **'This start requires an explicit confirmation.'**
  String get messageStartNeedsConfirmationTitle;

  /// Rifiuto dell'hub confirmationRequired per una decisione: titolo.
  ///
  /// In en, this message translates to:
  /// **'This action requires an explicit confirmation.'**
  String get messageActionNeedsConfirmationTitle;

  /// Cosa fare dopo confirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Hold the confirm button all the way to the end.'**
  String get messageHoldConfirmAction;

  /// Rifiuto staleRevision con digestMismatch: titolo.
  ///
  /// In en, this message translates to:
  /// **'The request has changed in the meantime.'**
  String get messageRequestChangedTitle;

  /// Cosa fare dopo staleRevision con digestMismatch.
  ///
  /// In en, this message translates to:
  /// **'Read the updated version and decide again.'**
  String get messageRequestChangedAction;

  /// Rifiuto staleRevision: titolo.
  ///
  /// In en, this message translates to:
  /// **'The request was updated.'**
  String get messageRequestUpdatedTitle;

  /// Cosa fare dopo staleRevision.
  ///
  /// In en, this message translates to:
  /// **'Wait for the update and decide again.'**
  String get messageRequestUpdatedAction;

  /// Rifiuto alreadyResolved: titolo.
  ///
  /// In en, this message translates to:
  /// **'Request already closed.'**
  String get messageAlreadyResolvedTitle;

  /// Cosa fare dopo alreadyResolved.
  ///
  /// In en, this message translates to:
  /// **'It was decided elsewhere, for example from the computer. There\'s nothing to do.'**
  String get messageAlreadyResolvedAction;

  /// Rifiuto requestExpired: titolo.
  ///
  /// In en, this message translates to:
  /// **'Request expired.'**
  String get messageRequestExpiredTitle;

  /// Cosa fare dopo requestExpired.
  ///
  /// In en, this message translates to:
  /// **'It can no longer be decided from here: check on the computer if it\'s still needed.'**
  String get messageRequestExpiredAction;

  /// Rifiuto unsupportedCapability per un avvio: titolo.
  ///
  /// In en, this message translates to:
  /// **'The agent can\'t start sessions remotely.'**
  String get messageStartUnsupportedTitle;

  /// Rifiuto unsupportedCapability per una decisione: titolo.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t available for this session.'**
  String get messageActionUnsupportedTitle;

  /// Cosa fare: avviare dal computer.
  ///
  /// In en, this message translates to:
  /// **'Start the session from the computer.'**
  String get messageStartFromComputerAction;

  /// Cosa fare: procedere dal computer.
  ///
  /// In en, this message translates to:
  /// **'Continue from the computer.'**
  String get messageContinueFromComputerAction;

  /// Rifiuto targetUnavailable per un avvio: titolo.
  ///
  /// In en, this message translates to:
  /// **'No agent is ready to start.'**
  String get messageNoAgentReadyTitle;

  /// Cosa fare dopo targetUnavailable per un avvio.
  ///
  /// In en, this message translates to:
  /// **'Try again later or check the agent on the computer.'**
  String get messageNoAgentReadyAction;

  /// Rifiuto targetUnavailable per una decisione: titolo.
  ///
  /// In en, this message translates to:
  /// **'Session or request can\'t be reached right now.'**
  String get messageTargetUnavailableTitle;

  /// Cosa fare dopo targetUnavailable per una decisione.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment; if it doesn\'t come back, check on the computer.'**
  String get messageTargetUnavailableAction;

  /// Rifiuto invalidPayload projectNotListed: titolo.
  ///
  /// In en, this message translates to:
  /// **'The project is no longer in the computer\'s list.'**
  String get messageProjectNotListedTitle;

  /// Cosa fare dopo projectNotListed.
  ///
  /// In en, this message translates to:
  /// **'Reopen “New task” to refresh the list, or check on the computer.'**
  String get messageProjectNotListedAction;

  /// Rifiuto invalidPayload productAmbiguous: titolo.
  ///
  /// In en, this message translates to:
  /// **'Which agent to start can\'t be chosen from here.'**
  String get messageProductAmbiguousTitle;

  /// Rifiuto invalidPayload operationRejected: titolo.
  ///
  /// In en, this message translates to:
  /// **'The agent didn\'t accept the folder or the instruction.'**
  String get messageOperationRejectedTitle;

  /// Cosa fare dopo operationRejected.
  ///
  /// In en, this message translates to:
  /// **'Check the project on the computer and try again.'**
  String get messageCheckProjectAction;

  /// Rifiuto invalidPayload generico per un avvio: titolo.
  ///
  /// In en, this message translates to:
  /// **'The start wasn\'t accepted.'**
  String get messageStartRejectedTitle;

  /// Cosa fare dopo il rifiuto generico di un avvio.
  ///
  /// In en, this message translates to:
  /// **'Check the agent and project on the computer and try again.'**
  String get messageStartRejectedAction;

  /// Rifiuto invalidPayload generico per una decisione: titolo.
  ///
  /// In en, this message translates to:
  /// **'The command isn\'t valid for this request.'**
  String get messageCommandInvalidTitle;

  /// Cosa fare dopo il rifiuto generico di un comando.
  ///
  /// In en, this message translates to:
  /// **'Read the request again and try again.'**
  String get messageCommandInvalidAction;

  /// Rifiuto rateLimited per un avvio: titolo.
  ///
  /// In en, this message translates to:
  /// **'Another start is still in progress.'**
  String get messageAnotherStartTitle;

  /// Cosa fare dopo rateLimited per un avvio.
  ///
  /// In en, this message translates to:
  /// **'Wait for its outcome and try again.'**
  String get messageAnotherStartAction;

  /// Rifiuto rateLimited per una decisione: titolo.
  ///
  /// In en, this message translates to:
  /// **'Too many commands in a row.'**
  String get messageTooManyCommandsTitle;

  /// Cosa fare dopo rateLimited per una decisione.
  ///
  /// In en, this message translates to:
  /// **'Wait a moment and try again.'**
  String get messageWaitAndRetryAction;

  /// Rifiuto adapterFailure per un avvio: titolo.
  ///
  /// In en, this message translates to:
  /// **'The agent couldn\'t start the session.'**
  String get messageAgentStartFailedTitle;

  /// Rifiuto adapterFailure per una decisione: titolo.
  ///
  /// In en, this message translates to:
  /// **'The agent didn\'t accept the command.'**
  String get messageAgentRejectedTitle;

  /// Cosa fare dopo adapterFailure e decisione fallita.
  ///
  /// In en, this message translates to:
  /// **'Check the agent on the computer and try again.'**
  String get messageCheckAgentAction;

  /// Rifiuto protocolIncompatible: titolo.
  ///
  /// In en, this message translates to:
  /// **'Incompatible protocol version.'**
  String get messageProtocolTitle;

  /// Cosa fare dopo protocolIncompatible.
  ///
  /// In en, this message translates to:
  /// **'Update the app or Totum on the computer.'**
  String get messageUpdateAction;

  /// Rifiuto permissionDenied classAboveGrant o actionNotGranted per un avvio: titolo.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t start sessions.'**
  String get messageCannotStartTitle;

  /// Rifiuto permissionDenied classAboveGrant per una decisione: titolo.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t decide actions with such a high risk.'**
  String get messageCannotDecideHighRiskTitle;

  /// Cosa fare dopo classAboveGrant per un avvio.
  ///
  /// In en, this message translates to:
  /// **'On the computer: Totum → Connections → Edit permissions, or start it there.'**
  String get messageAllowStartAction;

  /// Cosa fare dopo classAboveGrant per una decisione.
  ///
  /// In en, this message translates to:
  /// **'On the computer: Totum → Connections → Edit permissions, or decide there.'**
  String get messageRaiseClassAction;

  /// Rifiuto permissionDenied sessionNotGranted: titolo.
  ///
  /// In en, this message translates to:
  /// **'This phone doesn\'t have permission for this session.'**
  String get messageNoSessionPermissionTitle;

  /// Rifiuto permissionDenied projectNotGranted: titolo.
  ///
  /// In en, this message translates to:
  /// **'This phone doesn\'t have permission for this project.'**
  String get messageNoProjectPermissionTitle;

  /// Rifiuto permissionDenied kindNotGranted: titolo.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t handle this kind of request.'**
  String get messageNoKindPermissionTitle;

  /// Rifiuto permissionDenied suspended: titolo.
  ///
  /// In en, this message translates to:
  /// **'Remote decisions are suspended for this agent.'**
  String get messageDecisionsSuspendedTitle;

  /// Cosa fare con le decisioni sospese.
  ///
  /// In en, this message translates to:
  /// **'Decide from the computer.'**
  String get messageDecideFromComputerAction;

  /// Rifiuto permissionDenied senza dettaglio noto: titolo.
  ///
  /// In en, this message translates to:
  /// **'This phone doesn\'t have permission to do this.'**
  String get messageNoPermissionTitle;

  /// Ricevuta di una decisione riuscita.
  ///
  /// In en, this message translates to:
  /// **'Decision applied.'**
  String get messageDecisionAppliedTitle;

  /// Ricevuta di un comando annullato.
  ///
  /// In en, this message translates to:
  /// **'Command cancelled.'**
  String get messageCommandCancelledTitle;

  /// Cosa fare dopo un comando annullato o scaduto.
  ///
  /// In en, this message translates to:
  /// **'It had no effect: if needed, decide again.'**
  String get messageNoEffectDecideAgainAction;

  /// Ricevuta outcomeUnknown di una decisione.
  ///
  /// In en, this message translates to:
  /// **'Outcome unconfirmed.'**
  String get messageOutcomeUnknownTitle;

  /// Ricevuta expired di una decisione.
  ///
  /// In en, this message translates to:
  /// **'Command expired.'**
  String get messageCommandExpiredTitle;

  /// Ricevuta failed di una decisione.
  ///
  /// In en, this message translates to:
  /// **'The agent couldn\'t apply the decision.'**
  String get messageAgentCouldNotApplyTitle;

  /// Ricevuta rejected senza errore.
  ///
  /// In en, this message translates to:
  /// **'The computer rejected the command.'**
  String get messageComputerRejectedTitle;

  /// Cosa fare dopo un rifiuto generico.
  ///
  /// In en, this message translates to:
  /// **'Try again; if it\'s still rejected, check the permissions on the computer.'**
  String get messageRetryOrCheckPermissionsAction;

  /// Ricevuta in corso: comando di avvio inviato.
  ///
  /// In en, this message translates to:
  /// **'Start sent…'**
  String get messageStartSentTitle;

  /// Ricevuta in corso: decisione inviata.
  ///
  /// In en, this message translates to:
  /// **'Command sent…'**
  String get messageCommandSentTitle;

  /// Ricevuta in corso: avvio accettato dal computer.
  ///
  /// In en, this message translates to:
  /// **'Start registered by the computer…'**
  String get messageStartRegisteredTitle;

  /// Ricevuta in corso: decisione accettata dal computer.
  ///
  /// In en, this message translates to:
  /// **'Command registered by the computer…'**
  String get messageCommandRegisteredTitle;

  /// Ricevuta in corso: avvio consegnato all'agente.
  ///
  /// In en, this message translates to:
  /// **'The agent is creating the session…'**
  String get messageAgentCreatingSessionTitle;

  /// Ricevuta di una decisione arrivata all'agente, di cui non si vede ancora l'effetto.
  ///
  /// In en, this message translates to:
  /// **'Delivered to the agent.'**
  String get messageDecisionDeliveredTitle;

  /// Ricevuta in corso: decisione consegnata all'agente.
  ///
  /// In en, this message translates to:
  /// **'Command delivered to the agent…'**
  String get messageCommandDeliveredTitle;

  /// Ricevuta di un avvio riuscito.
  ///
  /// In en, this message translates to:
  /// **'Session started.'**
  String get messageSessionStartedTitle;

  /// Stato in corso o finale di un avvio annullato.
  ///
  /// In en, this message translates to:
  /// **'Start cancelled.'**
  String get messageStartCancelledTitle;

  /// Stato in corso o finale di un avvio scaduto.
  ///
  /// In en, this message translates to:
  /// **'Start expired.'**
  String get messageStartExpiredTitle;

  /// Stato failed senza dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Operation failed by the agent.'**
  String get messageAgentFailedTitle;

  /// Stato rejected di un avvio senza dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Start rejected by the computer.'**
  String get messageStartRejectedByComputerTitle;

  /// Stato rejected di una decisione senza dettaglio.
  ///
  /// In en, this message translates to:
  /// **'Command rejected by the computer.'**
  String get messageCommandRejectedByComputerTitle;

  /// Motivo di un esito sconosciuto, con l'iniziale maiuscola, davanti a «ma una sessione risulta creata».
  ///
  /// In en, this message translates to:
  /// **'The agent didn\'t confirm the outcome'**
  String get outcomeAgentNoAckCap;

  /// Motivo di un esito sconosciuto, con l'iniziale maiuscola.
  ///
  /// In en, this message translates to:
  /// **'The connection with the agent dropped'**
  String get outcomeConnectionLostCap;

  /// Motivo di un esito sconosciuto, con l'iniziale maiuscola.
  ///
  /// In en, this message translates to:
  /// **'The agent gave no sign before the deadline'**
  String get outcomeNoSignCap;

  /// Motivo di un esito sconosciuto senza motivo dichiarato, con l'iniziale maiuscola.
  ///
  /// In en, this message translates to:
  /// **'The outcome can\'t be verified'**
  String get outcomeUnverifiableCap;

  /// Motivo di un esito sconosciuto, minuscolo, dopo «non assumere né successo né fallimento».
  ///
  /// In en, this message translates to:
  /// **'the agent didn\'t confirm the outcome'**
  String get outcomeAgentNoAck;

  /// Motivo di un esito sconosciuto, minuscolo.
  ///
  /// In en, this message translates to:
  /// **'the connection with the agent dropped'**
  String get outcomeConnectionLost;

  /// Motivo di un esito sconosciuto, minuscolo.
  ///
  /// In en, this message translates to:
  /// **'the agent gave no sign before the deadline'**
  String get outcomeNoSign;

  /// Motivo di un esito sconosciuto senza motivo dichiarato, minuscolo.
  ///
  /// In en, this message translates to:
  /// **'the outcome can\'t be verified'**
  String get outcomeUnverifiable;

  /// Cosa fare con un esito sconosciuto quando la ricevuta nomina una sessione.
  ///
  /// In en, this message translates to:
  /// **'{cause}, but a session shows as created: check it on the computer before retrying, it may already be working.'**
  String outcomeWithSessionAction(String cause);

  /// Cosa fare con un esito sconosciuto senza sessione.
  ///
  /// In en, this message translates to:
  /// **'Assume neither success nor failure: {reason}, check on the computer before retrying.'**
  String outcomeNoSessionAction(String reason);

  /// Avvio riuscito senza sessione nominata nella ricevuta.
  ///
  /// In en, this message translates to:
  /// **'It shows up in the list in a moment: if you don\'t see it, reopen the app.'**
  String get messageSessionWillAppearAction;

  /// Avvio fallito con sessione nominata.
  ///
  /// In en, this message translates to:
  /// **'Start failed: the session exists but didn\'t get going.'**
  String get messageStartFailedWithSessionTitle;

  /// Cosa fare dopo un avvio fallito con sessione.
  ///
  /// In en, this message translates to:
  /// **'Check it on the computer before retrying.'**
  String get messageCheckSessionAction;

  /// Avvio fallito senza sessione.
  ///
  /// In en, this message translates to:
  /// **'Start failed: no session was created.'**
  String get messageStartFailedNoSessionTitle;

  /// Avvio con esito non confermato.
  ///
  /// In en, this message translates to:
  /// **'Start outcome unconfirmed.'**
  String get messageStartOutcomeUnknownTitle;

  /// Cosa fare dopo un avvio annullato.
  ///
  /// In en, this message translates to:
  /// **'Totum on the computer restarted before delivering it. No session was created: try again.'**
  String get messageComputerRestartedAction;

  /// Cosa fare dopo un avvio scaduto.
  ///
  /// In en, this message translates to:
  /// **'The computer didn\'t pick it up in time. No session was created: try again.'**
  String get messageNotTakenInChargeAction;

  /// Avvio rifiutato senza dettaglio.
  ///
  /// In en, this message translates to:
  /// **'The computer rejected the start.'**
  String get messageComputerRejectedStartTitle;

  /// Rifiuto locale prima dell'invio: senza collegamento.
  ///
  /// In en, this message translates to:
  /// **'No connection to the computer.'**
  String get messageNoConnectionTitle;

  /// Cosa fare dopo un rifiuto locale senza collegamento.
  ///
  /// In en, this message translates to:
  /// **'The command didn\'t go out: try again when the connection is back.'**
  String get messageCommandNotSentAction;

  /// Invio non riuscito sul canale.
  ///
  /// In en, this message translates to:
  /// **'Send failed.'**
  String get messageSendFailedTitle;

  /// Cosa fare dopo un invio non riuscito.
  ///
  /// In en, this message translates to:
  /// **'The outcome isn\'t known: on reconnection the app asks the computer before resending.'**
  String get messageSendFailedAction;

  /// Cosa fare dopo un avvio non partito per mancanza di collegamento.
  ///
  /// In en, this message translates to:
  /// **'The start didn\'t go out: try again when the connection is back.'**
  String get messageStartNotSentAction;

  /// Comando scaduto in coda.
  ///
  /// In en, this message translates to:
  /// **'Command expired before it was sent.'**
  String get messageExpiredInQueueTitle;

  /// Cosa fare dopo un comando scaduto prima di partire.
  ///
  /// In en, this message translates to:
  /// **'It was never sent: if needed, decide again.'**
  String get messageNeverSentAction;

  /// Comando malformato scartato dal client.
  ///
  /// In en, this message translates to:
  /// **'The app discarded the command.'**
  String get messageDiscardedTitle;

  /// Cosa fare dopo un comando scartato.
  ///
  /// In en, this message translates to:
  /// **'Something in the command isn\'t valid. Try again; if it happens again, update the app.'**
  String get messageDiscardedAction;

  /// Biometria non disponibile prima di un'azione a rischio alto.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock unavailable.'**
  String get messageUnlockUnavailableTitle;

  /// Cosa fare quando la biometria manca per una decisione.
  ///
  /// In en, this message translates to:
  /// **'Set up fingerprint or face unlock on the phone, or decide from the computer. The decision didn\'t go out.'**
  String get messageUnlockDecideAction;

  /// Cosa fare quando la biometria manca per un avvio.
  ///
  /// In en, this message translates to:
  /// **'Set up fingerprint or face unlock on the phone, or start the session from the computer. The start didn\'t go out.'**
  String get messageUnlockStartAction;

  /// Decisione su una richiesta che non è più aperta.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer open.'**
  String get messageRequestClosedTitle;

  /// Cosa fare quando non c'è nulla da decidere.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to decide: check on the computer if it\'s still needed.'**
  String get messageNothingToDecideAction;

  /// Risposta senza una richiesta di input aperta.
  ///
  /// In en, this message translates to:
  /// **'The agent is no longer waiting for a reply.'**
  String get messageAgentNotWaitingTitle;

  /// Cosa fare quando non c'è nulla da inviare.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to send.'**
  String get messageNothingToSendAction;

  /// Cosa fare quando una risposta è impedita da un permesso.
  ///
  /// In en, this message translates to:
  /// **'Reply from the computer.'**
  String get messageReplyFromComputerAction;

  /// Secondo avvio mentre uno è in corso.
  ///
  /// In en, this message translates to:
  /// **'A start is already in progress.'**
  String get messageStartInProgressTitle;

  /// Cosa fare mentre un avvio è in corso.
  ///
  /// In en, this message translates to:
  /// **'Wait for its outcome before starting another.'**
  String get messageWaitOutcomeAction;

  /// Avvio scaduto in coda.
  ///
  /// In en, this message translates to:
  /// **'Start expired without a receipt.'**
  String get messageStartExpiredNoReceiptTitle;

  /// Cosa fare dopo un avvio scaduto in coda.
  ///
  /// In en, this message translates to:
  /// **'The client stopped following it. No resend, no session confirmed: check on the computer.'**
  String get messageStoppedFollowingAction;

  /// Avvio scaduto e sconosciuto all'hub.
  ///
  /// In en, this message translates to:
  /// **'Start expired and not registered by the computer.'**
  String get messageStartNotRegisteredTitle;

  /// Cosa fare dopo un avvio non registrato.
  ///
  /// In en, this message translates to:
  /// **'No session was created: try again.'**
  String get messageNoSessionRetryAction;

  /// Avvio seguito oltre la scadenza senza esito.
  ///
  /// In en, this message translates to:
  /// **'Start unconfirmed.'**
  String get messageStartLateTitle;

  /// Cosa fare dopo un avvio senza esito entro la scadenza.
  ///
  /// In en, this message translates to:
  /// **'No outcome within {seconds, plural, =1 {1 second} other {{seconds} seconds}}: the start isn\'t confirmed. Look it up again or check on the computer.'**
  String messageStartLateAction(int seconds);

  /// Avviso quando la sessione nata si apre mentre era aperto un altro foglio.
  ///
  /// In en, this message translates to:
  /// **'Session started: tap here to open it.'**
  String get sessionStartedToast;

  /// Motivo mostrato dal telefono nella domanda di sblocco biometrico.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get biometricConfirmReason;

  /// Riga onesta quando il riconoscimento avviene sul dispositivo.
  ///
  /// In en, this message translates to:
  /// **'Dictation happens on this phone: the audio never leaves the device.'**
  String get dictationOnDeviceNotice;

  /// Riga onesta quando il riconoscimento passa dal servizio vocale.
  ///
  /// In en, this message translates to:
  /// **'Dictation uses the phone\'s speech service, which may send the audio to Apple or Google.'**
  String get dictationServiceNotice;

  /// La dettatura sul posto non c'è: titolo della domanda.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t take dictation on its own'**
  String get dictationAskServiceTitle;

  /// Che cosa comporta il servizio vocale di Apple o Google.
  ///
  /// In en, this message translates to:
  /// **'You can use its speech service: the audio may reach Apple or Google.'**
  String get dictationAskServiceAction;

  /// Tasto e interruttore: usa il servizio vocale.
  ///
  /// In en, this message translates to:
  /// **'Use the speech service'**
  String get dictationUseService;

  /// Nota sotto l'interruttore nelle impostazioni.
  ///
  /// In en, this message translates to:
  /// **'Only needed where the phone can\'t take dictation on its own. The audio may reach Apple or Google.'**
  String get dictationServiceSettingNote;

  /// Dettatura bloccata: permesso del microfono negato.
  ///
  /// In en, this message translates to:
  /// **'Totum can\'t use the microphone.'**
  String get dictationNoMicrophoneTitle;

  /// Cosa fare senza il permesso del microfono.
  ///
  /// In en, this message translates to:
  /// **'To dictate, give Totum the microphone in the phone\'s settings (on iPhone also speech recognition), then try again.'**
  String get dictationNoMicrophoneAction;

  /// Dettatura bloccata: nessun servizio vocale.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s speech recognition isn\'t available.'**
  String get dictationNoServiceTitle;

  /// Cosa fare senza servizio vocale.
  ///
  /// In en, this message translates to:
  /// **'You can\'t dictate from this phone right now: type what you want to say with the keyboard.'**
  String get dictationNoServiceAction;

  /// Giro di dettatura senza parole: non è un errore.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t hear you.'**
  String get dictationNoSpeechTitle;

  /// Cosa fare dopo un giro senza parole.
  ///
  /// In en, this message translates to:
  /// **'Move closer to the microphone and dictate again.'**
  String get dictationNoSpeechAction;

  /// Errore di rete del servizio vocale.
  ///
  /// In en, this message translates to:
  /// **'The speech service didn\'t answer.'**
  String get dictationNetworkTitle;

  /// Cosa fare dopo un errore di rete.
  ///
  /// In en, this message translates to:
  /// **'Check the connection and dictate again.'**
  String get dictationNetworkAction;

  /// Errore del microfono.
  ///
  /// In en, this message translates to:
  /// **'The microphone isn\'t available.'**
  String get dictationAudioTitle;

  /// Cosa fare quando il microfono non è disponibile.
  ///
  /// In en, this message translates to:
  /// **'Another app may be using it: close it and dictate again.'**
  String get dictationAudioAction;

  /// Servizio vocale occupato.
  ///
  /// In en, this message translates to:
  /// **'The speech service is busy.'**
  String get dictationBusyTitle;

  /// Cosa fare quando il servizio è occupato.
  ///
  /// In en, this message translates to:
  /// **'Wait a moment and dictate again.'**
  String get dictationBusyAction;

  /// Lingua della dettatura non supportata dal telefono.
  ///
  /// In en, this message translates to:
  /// **'The language isn\'t available for dictation.'**
  String get dictationLanguageTitle;

  /// Cosa fare senza la lingua della dettatura.
  ///
  /// In en, this message translates to:
  /// **'Add the language in the phone\'s settings, or type with the keyboard.'**
  String get dictationLanguageAction;

  /// Riconoscimento vocale spento nelle impostazioni del telefono.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is off.'**
  String get dictationDisabledTitle;

  /// Cosa fare con il riconoscimento spento.
  ///
  /// In en, this message translates to:
  /// **'Turn it on in the phone\'s settings, or type with the keyboard.'**
  String get dictationDisabledAction;

  /// L'ascolto non è partito.
  ///
  /// In en, this message translates to:
  /// **'Listening didn\'t start.'**
  String get dictationListenFailedTitle;

  /// Cosa fare quando l'ascolto non parte.
  ///
  /// In en, this message translates to:
  /// **'Dictate again; if it doesn\'t start, close and reopen the app.'**
  String get dictationListenFailedAction;

  /// Interruzione non classificata.
  ///
  /// In en, this message translates to:
  /// **'Dictation was interrupted.'**
  String get dictationInterruptedTitle;

  /// Cosa fare dopo un'interruzione.
  ///
  /// In en, this message translates to:
  /// **'Dictate again; if it keeps happening, type with the keyboard.'**
  String get dictationInterruptedAction;

  /// Testo mentre il motore si prepara.
  ///
  /// In en, this message translates to:
  /// **'Preparing the microphone…'**
  String get voicePreparingMicrophone;

  /// Testo mentre il telefono ascolta, senza parole.
  ///
  /// In en, this message translates to:
  /// **'Listening: go ahead.'**
  String get voiceListeningPrompt;

  /// Mentre il telefono ascolta e a voce si può anche chiedere di vedere dei lavori.
  ///
  /// In en, this message translates to:
  /// **'Listening: tell me what you need, or ask “what is Codex doing?”'**
  String get voiceListeningOrAsk;

  /// Foglio voce: le impostazioni del telefono non si aprono.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open the settings: open them from the phone.'**
  String get voiceSettingsFailed;

  /// iOS, NSCameraUsageDescription: la domanda della fotocamera. La prova di piattaforma la confronta con InfoPlist.strings.
  ///
  /// In en, this message translates to:
  /// **'The camera is used to read the pairing QR code.'**
  String get permissionCamera;

  /// iOS, NSFaceIDUsageDescription.
  ///
  /// In en, this message translates to:
  /// **'Face ID is used to unlock Totum on this device.'**
  String get permissionFaceId;

  /// iOS, NSLocalNetworkUsageDescription.
  ///
  /// In en, this message translates to:
  /// **'Totum uses the local network to connect to the computer running the daemon.'**
  String get permissionLocalNetwork;

  /// iOS, NSMicrophoneUsageDescription.
  ///
  /// In en, this message translates to:
  /// **'The microphone is used to dictate to Totum your replies to agents and the instructions for new tasks.'**
  String get permissionMicrophone;

  /// iOS, NSSpeechRecognitionUsageDescription.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s speech recognition turns what you dictate for the agents into text. When the phone allows it, your voice never leaves the device.'**
  String get permissionSpeechRecognition;

  /// La richiesta mostrata quando si è premuto non è più quella aperta.
  ///
  /// In en, this message translates to:
  /// **'The request has changed: read it again before deciding.'**
  String get requestChanged;

  /// Copia la risposta dell'agente.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// Il testo è stato copiato.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// Titolo della cronologia nel dettaglio.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get timelineTitle;

  /// Lo strumento non ha detto il motivo dell'errore.
  ///
  /// In en, this message translates to:
  /// **'{agent} didn\'t say why: check on the computer.'**
  String failureUnknown(String agent);

  /// La risposta intera sta arrivando dal computer.
  ///
  /// In en, this message translates to:
  /// **'Loading the full answer…'**
  String get fullMessageLoading;

  /// La risposta mostrata è accorciata e quella intera non è arrivata.
  ///
  /// In en, this message translates to:
  /// **'The middle part is missing here: the full answer is on the computer.'**
  String get fullMessageMissing;

  /// I messaggi precedenti stanno arrivando dal computer.
  ///
  /// In en, this message translates to:
  /// **'Loading earlier messages…'**
  String get conversationLoading;

  /// I messaggi precedenti non si leggono; sotto c'è «Riprova».
  ///
  /// In en, this message translates to:
  /// **'I can\'t read the earlier messages right now.'**
  String get conversationMissing;

  /// In cima alla conversazione: l'agente non dà più i messaggi precedenti.
  ///
  /// In en, this message translates to:
  /// **'The agent has summarised what came before: those messages can no longer be read from here.'**
  String get conversationPartial;

  /// Notifica e avviso: lo strumento chiede un'autorizzazione.
  ///
  /// In en, this message translates to:
  /// **'{agent} asks for permission'**
  String noticeAuthorization(String agent);

  /// Notifica e avviso: lo strumento aspetta una risposta.
  ///
  /// In en, this message translates to:
  /// **'{agent} is waiting for an answer'**
  String noticeAnswer(String agent);

  /// Notifica e avviso: lo strumento ha finito.
  ///
  /// In en, this message translates to:
  /// **'{agent} has finished'**
  String noticeFinished(String agent);

  /// Notifica e avviso: lo strumento si è fermato per un errore.
  ///
  /// In en, this message translates to:
  /// **'{agent} stopped because of an error'**
  String noticeFailed(String agent);

  /// Notifica: più sessioni con novità, non tutte in attesa.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {News from {count} session} other {News from {count} sessions}}'**
  String notificationNewsBody(int count);

  /// Lettore di schermo: la riga su cui agisce la barra dei comandi.
  ///
  /// In en, this message translates to:
  /// **'Selected. {row}'**
  String semanticSelectedSession(String row);

  /// Tasto: ferma il lavoro in corso di un agente.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get actionInterrupt;

  /// Verbo della conferma: interrompere.
  ///
  /// In en, this message translates to:
  /// **'interrupt'**
  String get verbInterrupt;

  /// Verbo della conferma: inviare l'istruzione.
  ///
  /// In en, this message translates to:
  /// **'send the instruction'**
  String get verbSendInstruction;

  /// Foglio di conferma: che cosa si interrompe.
  ///
  /// In en, this message translates to:
  /// **'Interrupt {agent}?'**
  String interruptTitle(String agent);

  /// Foglio di conferma: che cosa succede interrompendo.
  ///
  /// In en, this message translates to:
  /// **'The work in progress stops where it is. What is already done stays.'**
  String get interruptDetail;

  /// Perché «Invia» è spento: manca la risposta a una domanda.
  ///
  /// In en, this message translates to:
  /// **'Answer every question first.'**
  String get answerAllFirst;

  /// Suggerimento del campo per una risposta diversa da quelle proposte.
  ///
  /// In en, this message translates to:
  /// **'Write another answer…'**
  String get answerOther;

  /// Perché non si può scrivere: c'è un permesso aperto.
  ///
  /// In en, this message translates to:
  /// **'First approve or reject the open request.'**
  String get decideFirst;

  /// Cosa si può fare: dare un'istruzione.
  ///
  /// In en, this message translates to:
  /// **'You can give it an instruction.'**
  String get abilityInstruct;

  /// Cosa si può fare: interrompere.
  ///
  /// In en, this message translates to:
  /// **'You can interrupt it.'**
  String get abilityInterrupt;

  /// Campo e titolo di un suggerimento a una sessione aperta sul computer.
  ///
  /// In en, this message translates to:
  /// **'Suggest to {agent}'**
  String suggestToAgent(String agent);

  /// Perché non si può suggerire: nessuno lo attende adesso.
  ///
  /// In en, this message translates to:
  /// **'Available when {agent} finishes its next reply.'**
  String suggestWhenFinished(String agent);

  /// Perché non si può suggerire: un altro suggerimento è appena partito.
  ///
  /// In en, this message translates to:
  /// **'The suggestion is on its way: waiting for {agent} to pick it up.'**
  String suggestOnItsWay(String agent);

  /// Conferma di un suggerimento: che cosa ne farà l'agente.
  ///
  /// In en, this message translates to:
  /// **'{agent} reads it as a suggestion from you, not as a permission. It can immediately do whatever is already allowed on the computer.'**
  String suggestDetail(String agent);

  /// Avviso: l'agente modificava i file senza chiedere.
  ///
  /// In en, this message translates to:
  /// **'At last check, {agent} was editing files without asking you.'**
  String autonomyEdits(String agent);

  /// Avviso: l'agente era in modalità automatica.
  ///
  /// In en, this message translates to:
  /// **'At last check, {agent} was in automatic mode: it can act without asking you.'**
  String autonomyAutomatic(String agent);

  /// Avviso: l'agente non chiedeva alcun permesso.
  ///
  /// In en, this message translates to:
  /// **'At last check, {agent} asked for no permission at all: it can do anything without asking you.'**
  String autonomyEverything(String agent);

  /// Stato: suggerimento inviato, ripresa non ancora nota.
  ///
  /// In en, this message translates to:
  /// **'Suggestion sent'**
  String get suggestionSentTitle;

  /// Stato: l'agente ha ripreso il suggerimento.
  ///
  /// In en, this message translates to:
  /// **'Picked up by {agent}'**
  String suggestionResumedTitle(String agent);

  /// Stato: il suggerimento non è arrivato.
  ///
  /// In en, this message translates to:
  /// **'Suggestion not delivered'**
  String get suggestionNotDeliveredTitle;

  /// Che cosa vuol dire che non è arrivato.
  ///
  /// In en, this message translates to:
  /// **'{agent} didn\'t receive it and nothing is left in the queue. You can write it again.'**
  String suggestionNotDeliveredAction(String agent);

  /// Stato: inviato, senza prova della ripresa.
  ///
  /// In en, this message translates to:
  /// **'Sent, but I can\'t tell if {agent} picked it up'**
  String suggestionUnsureTitle(String agent);

  /// Che cosa fare quando la ripresa non è provata.
  ///
  /// In en, this message translates to:
  /// **'Check the session before sending it again.'**
  String get suggestionUnsureAction;

  /// Verbo della conferma: inviare il suggerimento.
  ///
  /// In en, this message translates to:
  /// **'send the suggestion'**
  String get verbSendSuggestion;

  /// Cosa si può fare: mandare un suggerimento.
  ///
  /// In en, this message translates to:
  /// **'You can send it a suggestion when it has finished replying.'**
  String get abilitySuggest;

  /// Perché non si può scrivere: la sessione è stata chiusa o non risponde.
  ///
  /// In en, this message translates to:
  /// **'Totum can\'t see this session anymore. Reopen it on the computer to continue.'**
  String get reasonSessionGone;

  /// Conferma aperta su una sessione che ha già finito.
  ///
  /// In en, this message translates to:
  /// **'It has already finished: there\'s nothing left to interrupt.'**
  String get nothingToInterrupt;

  /// Dettaglio aperto su una sessione che non c'è più.
  ///
  /// In en, this message translates to:
  /// **'Totum can\'t see this session anymore. If it\'s still open on the computer, you\'ll find it in the list.'**
  String get sessionMissing;

  /// Chiude il dettaglio e torna all'elenco.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get backToList;

  /// Errore del pairing: il codice scritto a mano non è quello del computer.
  ///
  /// In en, this message translates to:
  /// **'The code doesn\'t match. Show a new one on the computer and type that.'**
  String get pairingWrongCode;

  /// An instruction refused because the agent is working: title.
  ///
  /// In en, this message translates to:
  /// **'{agent} is still working: the message wasn\'t sent.'**
  String messageAgentBusyTitle(String agent);

  /// What to do when the agent is still working.
  ///
  /// In en, this message translates to:
  /// **'Send it again when it finishes, or interrupt it.'**
  String get messageAgentBusyAction;

  /// Notice: another agent is waiting for the person. The Open button sits next to it.
  ///
  /// In en, this message translates to:
  /// **'{agent} is waiting for you'**
  String agentWaits(String agent);

  /// Button that opens the page to give an agent a new job.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get actionHandOff;

  /// Tasto: apre il testo intero di un comando lungo.
  ///
  /// In en, this message translates to:
  /// **'Read it all'**
  String get readWhole;

  /// Al posto del tasto Approva, quando il comando non si può mostrare tutto.
  ///
  /// In en, this message translates to:
  /// **'This command can\'t be shown to you in full with certainty: it is too long or contains characters you can\'t see. From here you can only reject it; to approve it, use the computer.'**
  String get onlyRefuse;

  /// Sotto un comando in cui i segreti sono coperti.
  ///
  /// In en, this message translates to:
  /// **'Secrets are replaced with •••.'**
  String get secretsCovered;

  /// Above the command an agent asks permission for.
  ///
  /// In en, this message translates to:
  /// **'Asks permission for this'**
  String get wantsPermission;

  /// Clears the list filter.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get actionShowAll;

  /// Perché non c'è il campo per scrivere: l'agente lavora e non mette in coda.
  ///
  /// In en, this message translates to:
  /// **'{agent} is working: you can write to it when it\'s done.'**
  String writeWhenFinished(String agent);

  /// Titolo della pagina «Affida».
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get handOffTitle;

  /// Suggerimento nel campo di «Affida».
  ///
  /// In en, this message translates to:
  /// **'Say it in your own words. For example: an app to book tables at my restaurant'**
  String get handOffHint;

  /// Titolo della scelta dell'agente.
  ///
  /// In en, this message translates to:
  /// **'Who should do it?'**
  String get handOffWho;

  /// Titolo della scelta del progetto.
  ///
  /// In en, this message translates to:
  /// **'Where does it work?'**
  String get handOffWhere;

  /// Tasto che avvia il lavoro.
  ///
  /// In en, this message translates to:
  /// **'Hand off to {agent}'**
  String handOffTo(String agent);

  /// Riquadro che apre l'elenco degli altri agenti.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String othersCount(int count);

  /// Tasto che apre l'elenco intero.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String allCount(int count);

  /// Suggerimento del campo di ricerca.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// La ricerca non trova nulla.
  ///
  /// In en, this message translates to:
  /// **'No results.'**
  String get searchNothing;

  /// Tasto e campo che cercano fra i lavori.
  ///
  /// In en, this message translates to:
  /// **'Search your work'**
  String get searchWorks;

  /// Titolo dei lavori recenti, prima di scrivere che cosa si cerca.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// La ricerca fra i lavori non trova nulla.
  ///
  /// In en, this message translates to:
  /// **'No work with “{words}”'**
  String searchNoWorks(String words);

  /// Apre «Affida» con la risposta già dentro.
  ///
  /// In en, this message translates to:
  /// **'Pass to another agent'**
  String get passOn;

  /// Prima riga del testo passato a un altro agente; sotto c'è la risposta.
  ///
  /// In en, this message translates to:
  /// **'Start from this reply by {agent}:'**
  String passOnIntro(String agent);

  /// Un lavoro fermato a metà dalla chiusura del suo programma.
  ///
  /// In en, this message translates to:
  /// **'It stopped partway: the program closed while it was working.'**
  String get interruptedWork;

  /// Come interruptedWork, quando dal telefono si può scrivere.
  ///
  /// In en, this message translates to:
  /// **'It stopped partway: the program closed while it was working. Write to pick up from here.'**
  String get interruptedResume;

  /// Istruzione che l'agente non può prendere adesso: titolo.
  ///
  /// In en, this message translates to:
  /// **'{agent} can\'t take the message right now: it wasn\'t sent.'**
  String messageNotTakenTitle(String agent);

  /// Cosa fare quando l'agente non può prendere il messaggio.
  ///
  /// In en, this message translates to:
  /// **'If the chat is open on the computer, close it there and try again.'**
  String get messageNotTakenAction;

  /// Messaggio mandato mentre l'agente lavora, che lo prenderà da sé.
  ///
  /// In en, this message translates to:
  /// **'Waiting: it goes by itself as soon as {agent} finishes.'**
  String queuedWaiting(String agent);

  /// L'agente è fermo e non si sa perché (AD-123).
  ///
  /// In en, this message translates to:
  /// **'It may be waiting for your answer on the computer'**
  String get mayNeedYou;

  /// Tasto che annulla il messaggio in attesa.
  ///
  /// In en, this message translates to:
  /// **'Cancel the message'**
  String get queuedWithdraw;

  /// Il messaggio in attesa non è partito.
  ///
  /// In en, this message translates to:
  /// **'Your message was not sent: the work stopped first.'**
  String get queuedLost;

  /// Il messaggio in attesa è già stato preso e non si annulla.
  ///
  /// In en, this message translates to:
  /// **'Too late: {agent} already took it.'**
  String queuedTooLate(String agent);

  /// Esito di un messaggio in attesa annullato.
  ///
  /// In en, this message translates to:
  /// **'Message cancelled.'**
  String get queuedWithdrawn;

  /// Titolo del gruppo dei filtri per agente.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get filterAgent;

  /// Titolo del gruppo dei filtri per stato.
  ///
  /// In en, this message translates to:
  /// **'Where it stands'**
  String get filterStage;

  /// Titolo del gruppo dei filtri per progetto.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get filterProject;

  /// Titolo del gruppo che sceglie l'ordine.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get filterOrder;

  /// Ordine: dal lavoro più recente.
  ///
  /// In en, this message translates to:
  /// **'Most recent'**
  String get orderRecent;

  /// Ordine: prima i lavori che aspettano la persona.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get orderWaiting;

  /// Riquadro dei lavori che aspettano la persona.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get phaseWaiting;

  /// Riquadro dei lavori in corso.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get phaseWorking;

  /// Riquadro dei lavori finiti.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get phaseDone;

  /// Riquadro dei lavori fermi.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get phaseStopped;

  /// Tasto che toglie ogni filtro.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filterClear;

  /// Elenco vuoto con un filtro attivo.
  ///
  /// In en, this message translates to:
  /// **'No jobs match these filters.'**
  String get filterNothing;

  /// Filtro chiesto a voce: solo i lavori che chiedono un permesso.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get filterApprovals;

  /// Filtro chiesto a voce: solo i lavori che hanno fatto una domanda.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get filterQuestions;

  /// Quanti lavori.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {{count} job} other {{count} jobs}}'**
  String worksCount(int count);

  /// Tasto che chiude i filtri e mostra i lavori.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {Show {count} job} other {Show {count} jobs}}'**
  String showWorksCount(int count);

  /// Quanti lavori in attesa il filtro nasconde.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {{count} other job is waiting for you} other {{count} other jobs are waiting for you}}'**
  String filterHidesWaiting(int count);

  /// Impostazioni e blocco: «Agenti».
  ///
  /// In en, this message translates to:
  /// **'Agents'**
  String get sectionAgents;

  /// Impostazioni e blocco: «Sicurezza».
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get sectionSecurity;

  /// Impostazioni e blocco: «Voce».
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get sectionVoice;

  /// Impostazioni e blocco: «Aspetto».
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionLook;

  /// Impostazioni e blocco: «Informazioni».
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionInfo;

  /// Impostazioni e blocco: «Cancella collegamento e chiavi».
  ///
  /// In en, this message translates to:
  /// **'Deletes the connection and the keys'**
  String get forgetComputerHint;

  /// Impostazioni e blocco: «Chiede un permesso».
  ///
  /// In en, this message translates to:
  /// **'Asks for permission'**
  String get tellAuthorization;

  /// Impostazioni e blocco: «Ti fa una domanda».
  ///
  /// In en, this message translates to:
  /// **'Asks you a question'**
  String get tellAnswer;

  /// Impostazioni e blocco: «Ha finito».
  ///
  /// In en, this message translates to:
  /// **'Has finished'**
  String get tellFinished;

  /// Impostazioni e blocco: «Si ferma per un errore».
  ///
  /// In en, this message translates to:
  /// **'Stops because of an error'**
  String get tellFailed;

  /// Impostazioni e blocco: «Silenzio dalle 22 alle 8».
  ///
  /// In en, this message translates to:
  /// **'Quiet from 10 pm to 8 am'**
  String get quietNights;

  /// Impostazioni e blocco: «Arrivano solo i permessi».
  ///
  /// In en, this message translates to:
  /// **'Only permission requests come through'**
  String get quietNightsHint;

  /// Impostazioni e blocco: «Approvare un permesso».
  ///
  /// In en, this message translates to:
  /// **'Approving a permission'**
  String get confirmPermissions;

  /// Impostazioni e blocco: «Impronta se rischioso».
  ///
  /// In en, this message translates to:
  /// **'Fingerprint if risky'**
  String get confirmIfRisky;

  /// Impostazioni e blocco: «Sempre impronta».
  ///
  /// In en, this message translates to:
  /// **'Always fingerprint'**
  String get confirmAlways;

  /// Impostazioni e blocco: «Rispondere e affidare».
  ///
  /// In en, this message translates to:
  /// **'Replying and assigning'**
  String get confirmSends;

  /// Impostazioni e blocco: «Un tocco, impronta per Affida».
  ///
  /// In en, this message translates to:
  /// **'One tap, fingerprint for Assign'**
  String get sendsStart;

  /// Impostazioni e blocco: «Un tocco per tutto».
  ///
  /// In en, this message translates to:
  /// **'One tap for everything'**
  String get sendsNone;

  /// Impostazioni e blocco: «Impronta per tutto».
  ///
  /// In en, this message translates to:
  /// **'Fingerprint for everything'**
  String get sendsAll;

  /// Impostazioni e blocco: «Blocca l'app».
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get lockApp;

  /// Impostazioni e blocco: «Impronta o volto a ogni apertura».
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face every time you open it'**
  String get lockAppHint;

  /// Impostazioni e blocco: «Per questa scelta configura prima impronta o volto sul telefono».
  ///
  /// In en, this message translates to:
  /// **'To choose this, first set up a fingerprint or face on the phone.'**
  String get proofUnavailable;

  /// Impostazioni e blocco: «Lingua della dettatura».
  ///
  /// In en, this message translates to:
  /// **'Dictation language'**
  String get dictationLanguage;

  /// Impostazioni e blocco: «Come l'app».
  ///
  /// In en, this message translates to:
  /// **'Same as the app'**
  String get likeTheApp;

  /// Impostazioni e blocco: «Lingua dell'app».
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguageLabel;

  /// Impostazioni e blocco: «Colore dei pulsanti».
  ///
  /// In en, this message translates to:
  /// **'Button color'**
  String get accentLabel;

  /// Impostazioni e blocco: «Verde Totum».
  ///
  /// In en, this message translates to:
  /// **'Totum green'**
  String get accentLime;

  /// Impostazioni e blocco: «Blu».
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// Impostazioni e blocco: «Viola».
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// Impostazioni e blocco: «Menta».
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get accentMint;

  /// Impostazioni e blocco: «Corallo».
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get accentCoral;

  /// Impostazioni e blocco: «Rosa».
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get accentPink;

  /// Impostazioni e blocco: «Neutro».
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get accentNeutral;

  /// Impostazioni, il segno di un agente: «Vedi i suoi lavori».
  ///
  /// In en, this message translates to:
  /// **'See its tasks'**
  String get agentShowWorks;

  /// Impostazioni, il segno di un agente: «Simbolo».
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get agentSymbol;

  /// Impostazioni, il segno di un agente: «Colore».
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get agentColor;

  /// Impostazioni, il segno di un agente: «Il suo logo».
  ///
  /// In en, this message translates to:
  /// **'Its logo'**
  String get agentOwnLogo;

  /// Impostazioni, il segno di un agente: «Valgono ovunque compare l'agente, anche sullo schermo esterno.».
  ///
  /// In en, this message translates to:
  /// **'They apply wherever the agent appears, including the cover screen.'**
  String get agentLookNote;

  /// Impostazioni, il simbolo di un agente: terminale.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get signTerminal;

  /// Impostazioni, il simbolo di un agente: codice.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get signCode;

  /// Impostazioni, il simbolo di un agente: zero e uno.
  ///
  /// In en, this message translates to:
  /// **'Zeros and ones'**
  String get signBinary;

  /// Impostazioni, il simbolo di un agente: cursore.
  ///
  /// In en, this message translates to:
  /// **'Text cursor'**
  String get signCursor;

  /// Impostazioni, il simbolo di un agente: ramo.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get signBranch;

  /// Impostazioni, il simbolo di un agente: circuiti.
  ///
  /// In en, this message translates to:
  /// **'Circuits'**
  String get signCircuits;

  /// Impostazioni, il simbolo di un agente: parentesi graffe.
  ///
  /// In en, this message translates to:
  /// **'Braces'**
  String get signBraces;

  /// Impostazioni, il simbolo di un agente: portatile.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get signLaptop;

  /// Impostazioni, il simbolo di un agente: robot.
  ///
  /// In en, this message translates to:
  /// **'Robot'**
  String get signRobot;

  /// Impostazioni, il simbolo di un agente: chip.
  ///
  /// In en, this message translates to:
  /// **'Chip'**
  String get signChip;

  /// Impostazioni, il simbolo di un agente: chiocciola.
  ///
  /// In en, this message translates to:
  /// **'At sign'**
  String get signAt;

  /// Impostazioni, il simbolo di un agente: rete.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get signNetwork;

  /// Impostazioni, il simbolo di un agente: dialogo.
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get signDialog;

  /// Impostazioni, il simbolo di un agente: file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get signFile;

  /// Impostazioni, il simbolo di un agente: cartella.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get signFolder;

  /// Impostazioni, il simbolo di un agente: finestra.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get signWindow;

  /// Impostazioni, il simbolo di un agente: due riquadri.
  ///
  /// In en, this message translates to:
  /// **'Two panes'**
  String get signColumns;

  /// Impostazioni, il simbolo di un agente: proposta.
  ///
  /// In en, this message translates to:
  /// **'Pull request'**
  String get signPullRequest;

  /// Impostazioni, il simbolo di un agente: unione.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get signMerge;

  /// Impostazioni, il simbolo di un agente: ricerca.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get signSearch;

  /// Impostazioni, il simbolo di un agente: parentesi quadre.
  ///
  /// In en, this message translates to:
  /// **'Square brackets'**
  String get signBrackets;

  /// Impostazioni, il simbolo di un agente: asterisco e punto.
  ///
  /// In en, this message translates to:
  /// **'Dot and asterisk'**
  String get signRegex;

  /// Impostazioni, il simbolo di un agente: cancelletto.
  ///
  /// In en, this message translates to:
  /// **'Hash'**
  String get signHash;

  /// Impostazioni, il simbolo di un agente: bug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get signBug;

  /// Impostazioni, il simbolo di un agente: pacchetto.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get signPackage;

  /// Impostazioni, il simbolo di un agente: processo.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get signWorkflow;

  /// Impostazioni, il simbolo di un agente: moduli.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get signBlocks;

  /// Impostazioni, il simbolo di un agente: tastiera.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get signKeyboard;

  /// Impostazioni, il simbolo di un agente: mouse.
  ///
  /// In en, this message translates to:
  /// **'Mouse'**
  String get signMouse;

  /// Impostazioni, il simbolo di un agente: database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get signDatabase;

  /// Impostazioni, il simbolo di un agente: server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get signServer;

  /// Impostazioni, il simbolo di un agente: cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get signCloud;

  /// Impostazioni, il simbolo di un agente: wi-fi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get signWifi;

  /// Impostazioni, il simbolo di un agente: spina.
  ///
  /// In en, this message translates to:
  /// **'Plug'**
  String get signPlug;

  /// Impostazioni, il simbolo di un agente: chiave.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get signKey;

  /// Impostazioni, il simbolo di un agente: schermo.
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get signMonitor;

  /// Impostazioni, il simbolo di un agente: telefono.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get signPhone;

  /// Impostazioni, il simbolo di un agente: disco.
  ///
  /// In en, this message translates to:
  /// **'Drive'**
  String get signDisk;

  /// Impostazioni, il simbolo di un agente: router.
  ///
  /// In en, this message translates to:
  /// **'Router'**
  String get signRouter;

  /// Impostazioni, il simbolo di un agente: gamepad.
  ///
  /// In en, this message translates to:
  /// **'Gamepad'**
  String get signGamepad;

  /// Impostazioni, il simbolo di un agente: fulmine.
  ///
  /// In en, this message translates to:
  /// **'Lightning'**
  String get signBolt;

  /// Impostazioni, il simbolo di un agente: coppia.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get signCompare;

  /// Impostazioni, il segno di un agente: «Torna all'inizio».
  ///
  /// In en, this message translates to:
  /// **'Restore original'**
  String get agentLookReset;

  /// Impostazioni, il segno di un agente: «Arancione».
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get tintOrange;

  /// Impostazioni, il segno di un agente: «Marrone».
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get tintBrown;

  /// Impostazioni, il segno di un agente: «Oliva».
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get tintOlive;

  /// Impostazioni, il segno di un agente: «Verde».
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get tintGreen;

  /// Impostazioni, il segno di un agente: «Verde acqua».
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get tintTeal;

  /// Impostazioni, il segno di un agente: «Celeste».
  ///
  /// In en, this message translates to:
  /// **'Sky blue'**
  String get tintSky;

  /// Impostazioni, il segno di un agente: «Indaco».
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get tintIndigo;

  /// Impostazioni, il segno di un agente: «Una tua immagine».
  ///
  /// In en, this message translates to:
  /// **'Your own picture'**
  String get agentPicture;

  /// Impostazioni, il segno di un agente: «Usala al posto del simbolo. Resta su questo telefono.».
  ///
  /// In en, this message translates to:
  /// **'Use it instead of the symbol. It stays on this phone.'**
  String get agentPictureNote;

  /// Impostazioni, il segno di un agente: «Scegli».
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get agentPicturePick;

  /// Impostazioni, il segno di un agente: «Cambia».
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get agentPictureChange;

  /// Impostazioni, il segno di un agente: «Non sono riuscito a usare questa immagine. Provane un'altra.».
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t use this picture. Try another one.'**
  String get agentPictureFailed;

  /// Impostazioni e blocco: «Grandezza del testo».
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeLabel;

  /// Impostazioni e blocco: «Normale».
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// Impostazioni e blocco: «Grande».
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// Impostazioni e blocco: «Massima».
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get textSizeLargest;

  /// Impostazioni e blocco: «Privacy».
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// Impostazioni: che cosa resta sul telefono e che cosa dicono le notifiche.
  ///
  /// In en, this message translates to:
  /// **'Conversations stay on the computer. Only messages waiting to be sent stay here, encrypted, for 12 hours at most. Notifications only name the agent.'**
  String get privacyNote;

  /// Impostazioni: la riga che porta alla pagina web sulla privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// Tasto che apre la pagina sulla privacy, o le licenze.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get privacyRead;

  /// Impostazioni: la riga che apre le licenze.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get licenseTitle;

  /// Impostazioni: di chi è l'app, con quale licenza, senza garanzia, e dove sta il codice.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Fabio Cantone. Free software under the GNU Affero General Public License, version 3, with absolutely no warranty. Source code: {source}'**
  String licenseNote(String source);

  /// Impostazioni e blocco: «Totum è bloccato».
  ///
  /// In en, this message translates to:
  /// **'Totum is locked'**
  String get lockedTitle;

  /// Impostazioni e blocco: «Sblocca».
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get actionUnlock;

  /// Impostazioni e blocco: «Serve l'impronta o il volto configurato sul telefono».
  ///
  /// In en, this message translates to:
  /// **'Use the fingerprint or face set up on the phone.'**
  String get lockedHelp;

  /// «Più tardi»: «Più tardi».
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get actionLater;

  /// «Più tardi»: «Tieni premuto per un promemoria».
  ///
  /// In en, this message translates to:
  /// **'Press and hold for a reminder'**
  String get laterHint;

  /// «Non rispondere»: «Non rispondere».
  ///
  /// In en, this message translates to:
  /// **'Don\'t answer'**
  String get actionLeave;

  /// «Non rispondere»: «Rimetti fra chi aspetta».
  ///
  /// In en, this message translates to:
  /// **'Put it back to waiting'**
  String get actionAwait;

  /// «Non rispondere»: «Senza risposta».
  ///
  /// In en, this message translates to:
  /// **'Left unanswered'**
  String get statusUnanswered;

  /// «Non rispondere»: «Non ti aspetta più».
  ///
  /// In en, this message translates to:
  /// **'No longer waiting for you'**
  String get leftUnanswered;

  /// «Non rispondere»: «All'agente non arriva niente. Torna solo se scrive qualcosa di nuovo.».
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent to the agent. It comes back only if it writes something new.'**
  String get leaveHint;

  /// «Non rispondere»: «Torna solo se scrive qualcosa di nuovo. Puoi ancora rispondere.».
  ///
  /// In en, this message translates to:
  /// **'It comes back only if it writes something new. You can still answer.'**
  String get leftHint;

  /// «Non rispondere»: «Annulla».
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// «Più tardi»: «Rimetti in lista».
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get actionBackToList;

  /// «Più tardi»: «Messo da parte».
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get statusSetAside;

  /// «Più tardi»: «Promemoria alle {time}».
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String statusReminder(String time);

  /// «Più tardi»: «Promemoria domani alle {time}».
  ///
  /// In en, this message translates to:
  /// **'Reminder tomorrow at {time}'**
  String statusReminderTomorrow(String time);

  /// «Più tardi»: «Rimesso tra quelli che ti aspettano».
  ///
  /// In en, this message translates to:
  /// **'Back among those waiting for you'**
  String get backWaiting;

  /// «Più tardi»: «Ricordamelo».
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get actionRemindMe;

  /// «Più tardi»: «Te lo ricordo alle {time}».
  ///
  /// In en, this message translates to:
  /// **'I\'ll remind you at {time}'**
  String reminderSet(String time);

  /// «Più tardi»: «Te lo ricordo domani alle {time}».
  ///
  /// In en, this message translates to:
  /// **'I\'ll remind you tomorrow at {time}'**
  String reminderSetTomorrow(String time);

  /// «Più tardi»: «Quando te lo ricordo?».
  ///
  /// In en, this message translates to:
  /// **'When should I remind you?'**
  String get remindTitle;

  /// «Più tardi»: «Tra 15 minuti».
  ///
  /// In en, this message translates to:
  /// **'In 15 minutes'**
  String get remindQuarter;

  /// «Più tardi»: «Tra un'ora».
  ///
  /// In en, this message translates to:
  /// **'In an hour'**
  String get remindHour;

  /// «Più tardi»: «Stasera».
  ///
  /// In en, this message translates to:
  /// **'This evening'**
  String get remindTonight;

  /// «Più tardi»: «Tra 3 ore».
  ///
  /// In en, this message translates to:
  /// **'In 3 hours'**
  String get remindThreeHours;

  /// «Più tardi»: «Stamattina».
  ///
  /// In en, this message translates to:
  /// **'This morning'**
  String get remindMorning;

  /// «Più tardi»: «Domani mattina».
  ///
  /// In en, this message translates to:
  /// **'Tomorrow morning'**
  String get remindTomorrow;

  /// «Più tardi»: «alle {time}».
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String remindAt(String time);

  /// «Più tardi»: «Le notifiche del telefono sono spente: il promemoria si vedrà solo dentro Totum».
  ///
  /// In en, this message translates to:
  /// **'Phone notifications are off: you\'ll only see the reminder inside Totum.'**
  String get remindNoNotices;

  /// «Più tardi»: «Promemoria: riprendi il lavoro con {agent}».
  ///
  /// In en, this message translates to:
  /// **'Reminder: get back to your work with {agent}'**
  String reminderBody(String agent);

  /// «Progetto nuovo» (AD-093): «Progetto nuovo».
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get newProject;

  /// «Progetto nuovo» (AD-093): «Nome del progetto».
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get newProjectName;

  /// «Progetto nuovo» (AD-093): «Es. Lista della spesa».
  ///
  /// In en, this message translates to:
  /// **'E.g. Shopping list'**
  String get newProjectHint;

  /// «Progetto nuovo» (AD-093): «Manca la cartella dei progetti nuovi».
  ///
  /// In en, this message translates to:
  /// **'There\'s no folder for new projects yet.'**
  String get newProjectNotApproved;

  /// «Progetto nuovo» (AD-093): «Creo il progetto sul computer…».
  ///
  /// In en, this message translates to:
  /// **'Creating the project on the computer…'**
  String get newProjectCreating;

  /// «Progetto nuovo» (AD-093): «Sceglila una volta sul computer: Totum → Progetti».
  ///
  /// In en, this message translates to:
  /// **'Choose it once on the computer: Totum → Projects.'**
  String get newProjectOnComputerAction;

  /// «Progetto nuovo» (AD-093): «Questo telefono non può creare progetti».
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t create projects.'**
  String get newProjectDenied;

  /// «Progetto nuovo» (AD-093): «La cartella dei progetti nuovi non c'è più».
  ///
  /// In en, this message translates to:
  /// **'The folder for new projects is gone.'**
  String get newProjectFolderMissing;

  /// «Progetto nuovo» (AD-093): «Questo nome non va bene per una cartella».
  ///
  /// In en, this message translates to:
  /// **'This name doesn\'t work for a folder.'**
  String get newProjectInvalidName;

  /// «Progetto nuovo» (AD-093): «Prova con lettere, numeri e spazi».
  ///
  /// In en, this message translates to:
  /// **'Try letters, numbers and spaces.'**
  String get newProjectInvalidNameAction;

  /// «Progetto nuovo» (AD-093): «C'è già una cartella con questo nome».
  ///
  /// In en, this message translates to:
  /// **'There\'s already a folder with this name.'**
  String get newProjectNameTaken;

  /// «Progetto nuovo» (AD-093): «Scegli un altro nome, o quel progetto dall'elenco».
  ///
  /// In en, this message translates to:
  /// **'Choose another name, or pick that project from the list.'**
  String get newProjectNameTakenAction;

  /// «Progetto nuovo» (AD-093): «L'elenco dei progetti è pieno».
  ///
  /// In en, this message translates to:
  /// **'The project list is full.'**
  String get newProjectTooMany;

  /// «Progetto nuovo» (AD-093): «Togline qualcuno sul computer: Totum → Progetti».
  ///
  /// In en, this message translates to:
  /// **'Remove some on the computer: Totum → Projects.'**
  String get newProjectTooManyAction;

  /// «Progetto nuovo» (AD-093): «Il computer non è riuscito a creare la cartella».
  ///
  /// In en, this message translates to:
  /// **'The computer couldn\'t create the folder.'**
  String get newProjectFailed;

  /// «Progetto nuovo» (AD-093): «Riprova, o scegli un altro nome».
  ///
  /// In en, this message translates to:
  /// **'Try again, or choose another name.'**
  String get newProjectFailedAction;

  /// «Progetto nuovo» (AD-093): «Il computer non ha risposto: non so se il progetto è nato».
  ///
  /// In en, this message translates to:
  /// **'The computer didn\'t answer: the project may or may not exist.'**
  String get newProjectUnknown;

  /// «Progetto nuovo» (AD-093): «Nessun lavoro è partito. Guarda se è nell'elenco prima di riprovare».
  ///
  /// In en, this message translates to:
  /// **'No work was started. Check the list before trying again.'**
  String get newProjectUnknownAction;

  /// Avvio rifiutato: «Questo agente non può lavorare in quella cartella».
  ///
  /// In en, this message translates to:
  /// **'This agent can\'t work in that folder.'**
  String get messageFolderNotSeenTitle;

  /// Avvio rifiutato: «Scegli un altro agente o un altro progetto».
  ///
  /// In en, this message translates to:
  /// **'Choose another agent or another project.'**
  String get messageFolderNotSeenAction;

  /// Nota: la finestra dell'agente sul computer non si aggiorna da sola.
  ///
  /// In en, this message translates to:
  /// **'If this chat is open on your computer, reopen it there to see what you write here.'**
  String get reopenToSee;

  /// Stato: il turno è finito, ma l'agente ha lavori ancora in corso e riparte da solo.
  ///
  /// In en, this message translates to:
  /// **'Working in the background'**
  String get statusBackground;

  /// Nota: quanti lavori restano a turno finito. Intanto si può scrivere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {One job is still running: when it ends, work resumes on its own. You can write in the meantime.} other {{count} jobs are still running: when they end, work resumes on its own. You can write in the meantime.}}'**
  String backgroundJobs(int count);

  /// Nota: i lavori rimasti sono comandi e possono essere programmi lasciati accesi apposta.
  ///
  /// In en, this message translates to:
  /// **'If it is a program left on deliberately, like a server, the work is already done.'**
  String get backgroundMayStay;

  /// Nota: il lavoro è finito, ma uno o più programmi fatti per restare accesi lo sono ancora.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {One program, such as a server, was left running.} other {{count} programs, such as servers, were left running.}}'**
  String backgroundLasting(int count);

  /// Nota: l'agente ripartirà da solo a un'ora che ha stabilito.
  ///
  /// In en, this message translates to:
  /// **'{agent} will resume on its own at the time it set.'**
  String backgroundScheduled(String agent);

  /// Al posto di passageLeaves, se la chat resta anche nell'app dell'agente.
  ///
  /// In en, this message translates to:
  /// **'It stays in the {agent} app too. On your computer, wait until it has finished before writing there.'**
  String passageStays(String agent);

  /// Nella chat: l'agente non ha accettato di tenerla anche nella sua app.
  ///
  /// In en, this message translates to:
  /// **'{agent} isn\'t showing it in its own app too: it continues only in Totum.'**
  String linkRefused(String agent);

  /// Prima di scrivere e dopo un messaggio non partito: l'accesso completo del computer non passa. Segue modeUnreadableChoose o modeUnreadableElsewhere.
  ///
  /// In en, this message translates to:
  /// **'On your computer {agent} has full access: that mode doesn\'t carry over to Totum.'**
  String modeFullAccess(String agent);

  /// Conferma di interrompere una chat che lavora nella finestra del computer.
  ///
  /// In en, this message translates to:
  /// **'The work in progress stops where it is, in the window on your computer too. What is already done stays.'**
  String get interruptThereDetail;

  /// Dopo passageReady, passageBusy o passageOpen: la chat esce dall'app dell'agente sul telefono, e come riaverla.
  ///
  /// In en, this message translates to:
  /// **'You will no longer be able to use it from the {agent} app on your phone: to get it back there, reopen it in the app on your computer and turn remote control on again.'**
  String passageLeaves(String agent);

  /// La chat è aperta sul computer: vale la modalità scelta là.
  ///
  /// In en, this message translates to:
  /// **'Mode: the computer\'s'**
  String get modeOnComputer;

  /// Titolo del foglio delle modalità.
  ///
  /// In en, this message translates to:
  /// **'How much can {agent} do without asking you?'**
  String modeTitle(String agent);

  /// Al posto del campo, mentre un messaggio attende.
  ///
  /// In en, this message translates to:
  /// **'A message is already waiting'**
  String get queuedHeld;

  /// Tasto: la modalità dei permessi della chat; aprendolo si cambia.
  ///
  /// In en, this message translates to:
  /// **'Mode: {mode}'**
  String modeNow(String mode);

  /// Modalità: prepara soltanto piani.
  ///
  /// In en, this message translates to:
  /// **'Plans only'**
  String get modePlans;

  /// Che cosa fa la modalità solo piani.
  ///
  /// In en, this message translates to:
  /// **'Prepares a plan and changes nothing.'**
  String get modePlansDetail;

  /// Modalità: chiede i permessi.
  ///
  /// In en, this message translates to:
  /// **'Asks first'**
  String get modeAsks;

  /// Che cosa fa la modalità che chiede.
  ///
  /// In en, this message translates to:
  /// **'Asks for permissions as usual.'**
  String get modeAsksDetail;

  /// Modalità: modifica i file senza chiedere.
  ///
  /// In en, this message translates to:
  /// **'Edits files'**
  String get modeEdits;

  /// Che cosa fa la modalità che modifica i file.
  ///
  /// In en, this message translates to:
  /// **'Edits files without asking you; asks for the rest.'**
  String get modeEditsDetail;

  /// Modalità automatica.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get modeAutomatic;

  /// Che cosa fa la modalità automatica.
  ///
  /// In en, this message translates to:
  /// **'Goes on by itself, and asks about what looks risky.'**
  String get modeAutomaticDetail;

  /// Una modalità che questa versione non conosce.
  ///
  /// In en, this message translates to:
  /// **'Another one'**
  String get modeOther;

  /// Solo per Codex: come ChatGPT chiama la modalità che scrive nella cartella e chiede per il resto.
  ///
  /// In en, this message translates to:
  /// **'Ask for approval'**
  String get modeCodexEdits;

  /// Che cosa fa modeCodexEdits.
  ///
  /// In en, this message translates to:
  /// **'Writes in the work folder without asking you; asks for the rest.'**
  String get modeCodexEditsDetail;

  /// Solo per Codex: la modalità più stretta, con un nome che non si confonda con modeCodexEdits.
  ///
  /// In en, this message translates to:
  /// **'Asks before every change'**
  String get modeCodexAsks;

  /// Che cosa fa modeCodexAsks.
  ///
  /// In en, this message translates to:
  /// **'Reads by itself; asks you before changing files.'**
  String get modeCodexAsksDetail;

  /// La riga della modalità, quando il computer non la riconosce.
  ///
  /// In en, this message translates to:
  /// **'Mode: not recognized'**
  String get modeUnknown;

  /// Tasto: rimette nel campo il messaggio che non è partito.
  ///
  /// In en, this message translates to:
  /// **'Take the text back'**
  String get queuedTakeBack;

  /// Nome della modalità che non chiede nulla: si mostra soltanto, da qui non si sceglie.
  ///
  /// In en, this message translates to:
  /// **'Full access'**
  String get modeFull;

  /// Nella chat: la modalità mostrata è la più stretta, scelta perché quella del computer non si legge con certezza.
  ///
  /// In en, this message translates to:
  /// **'I can\'t tell for sure which mode it had on the computer, so I\'m using the strictest one.'**
  String get modeUncertain;

  /// Sopra la modalità e nella scheda: il messaggio non è partito perché la modalità del computer non si riconosce.
  ///
  /// In en, this message translates to:
  /// **'I don\'t recognize the mode chosen on your computer.'**
  String get modeUnreadable;

  /// Dopo modeUnreadable, se la modalità si sceglie da qui.
  ///
  /// In en, this message translates to:
  /// **'Choose one here, or write from your computer.'**
  String get modeUnreadableChoose;

  /// Dopo modeUnreadable, se da qui la modalità non si sceglie.
  ///
  /// In en, this message translates to:
  /// **'Write from your computer.'**
  String get modeUnreadableElsewhere;

  /// Avviso: la modalità senza permessi del computer non è passata in Totum.
  ///
  /// In en, this message translates to:
  /// **'On your computer {agent} was not asking for any permission. That mode does not carry over to Totum: now it asks.'**
  String modeLowered(String agent);

  /// Sotto le modalità: per scegliere quella che fa di più serve lo sblocco.
  ///
  /// In en, this message translates to:
  /// **'Letting it do more needs your fingerprint or face.'**
  String get modeWider;

  /// Tasto: chiude la chat sul computer e la continua in Totum con il messaggio.
  ///
  /// In en, this message translates to:
  /// **'Continue in Totum'**
  String get passageGo;

  /// Tasto: manda il messaggio, che attende finché la chat è libera.
  ///
  /// In en, this message translates to:
  /// **'Hold until free'**
  String get passageWait;

  /// Sopra il campo: che cosa succede se si scrive in una chat aperta e ferma sul computer.
  ///
  /// In en, this message translates to:
  /// **'Open on your computer. If you write, it closes there and goes on here: it is the same chat.'**
  String get passageReady;

  /// Below passageReady or passageBusy, until the person has brought a first chat into Totum: what has not been tested yet.
  ///
  /// In en, this message translates to:
  /// **'While you use it from here, do not write there too. When you reopen it on your computer, Totum lets it go.'**
  String get passageFirstTime;

  /// Sopra il campo: l'agente lavora sul computer.
  ///
  /// In en, this message translates to:
  /// **'Goes as soon as {agent} finishes on your computer.'**
  String passageBusy(String agent);

  /// Sopra il campo: Totum non può chiudere la chat, deve farlo la persona.
  ///
  /// In en, this message translates to:
  /// **'Open on your computer: the message goes by itself as soon as it can. While it stays open there, you may need to give permissions or stop it on the computer.'**
  String get passageOpen;

  /// Un messaggio attende che la persona chiuda la chat sul computer.
  ///
  /// In en, this message translates to:
  /// **'Waiting: it goes by itself as soon as you close this chat on your computer.'**
  String get passageWaiting;

  /// Al posto del campo: la chat è collegata alla sua applicazione, e Totum la segue soltanto.
  ///
  /// In en, this message translates to:
  /// **'Open in the {agent} app: write there. From here you follow it and answer permissions.'**
  String passageFollowed(String agent);

  /// Tasto accanto a passageFollowed: apre l'app dell'agente su questo telefono.
  ///
  /// In en, this message translates to:
  /// **'Open {agent}'**
  String openOtherApp(String agent);

  /// Un messaggio in attesa non è partito.
  ///
  /// In en, this message translates to:
  /// **'Your message was not sent. If you still need it, send it again.'**
  String get passageLost;

  /// La chat non è passata in Totum.
  ///
  /// In en, this message translates to:
  /// **'It did not move to Totum'**
  String get passageFailedTitle;

  /// Che cosa fare se la chat non è passata in Totum.
  ///
  /// In en, this message translates to:
  /// **'The chat is still open on your computer, as it was. The message is back in the field: try again, or close the chat there.'**
  String get passageFailedAction;

  /// Avviso prima dell'invio, in una chat aperta in una finestra del computer.
  ///
  /// In en, this message translates to:
  /// **'{agent} will read it as a suggestion: it does not count as your yes.'**
  String suggestNotConsent(String agent);

  /// Titolo sopra le scelte che l'agente propone a turno finito.
  ///
  /// In en, this message translates to:
  /// **'{agent} suggests how to go on'**
  String nextStepTitle(String agent);

  /// Sotto le scelte: toccandone una non parte nulla.
  ///
  /// In en, this message translates to:
  /// **'Tap one to put it in the message: you can read it again before sending.'**
  String get nextStepPick;

  /// Sotto le scelte, se da qui non si può scrivere.
  ///
  /// In en, this message translates to:
  /// **'For now you can only choose on the computer.'**
  String get nextStepElsewhere;

  /// Avvio rifiutato: il programma dell'agente non è sul computer.
  ///
  /// In en, this message translates to:
  /// **'This agent\'s program is no longer on the computer.'**
  String get messageProgramMissingTitle;

  /// Che cosa fare se il programma dell'agente manca.
  ///
  /// In en, this message translates to:
  /// **'Install it again on the computer, or choose another agent.'**
  String get messageProgramMissingAction;

  /// Rifiutato: sul computer l'agente non ha un accesso valido.
  ///
  /// In en, this message translates to:
  /// **'{agent} is not signed in to your account on the computer.'**
  String signInNeededTitle(String agent);

  /// Come rientrare nell'agente dal Terminale del computer.
  ///
  /// In en, this message translates to:
  /// **'On the computer, open Terminal, type {command} and follow the steps, then try again. Being signed in to its app does not count here.'**
  String signInWithCommand(String command);

  /// All'inizio di una frase, quando non si sa quale agente sia.
  ///
  /// In en, this message translates to:
  /// **'The agent'**
  String get someAgent;

  /// Sotto un errore di accesso dell'agente: si rimedia solo sul computer.
  ///
  /// In en, this message translates to:
  /// **'This looks like a sign-in problem: sign in to {agent} again on the computer, then retry.'**
  String signInAgain(String agent);

  /// Affida: l'agente può essere chiuso sul computer.
  ///
  /// In en, this message translates to:
  /// **'If {agent} is closed on the computer, it starts on its own.'**
  String handOffStartsAlone(String agent);

  /// Senza collegamento: il computer può essere in stop.
  ///
  /// In en, this message translates to:
  /// **'If the computer is asleep or off, it cannot be woken from here. What you wrote stays.'**
  String get hintComputerAsleep;

  /// Sotto ciò che si deve fare sul computer.
  ///
  /// In en, this message translates to:
  /// **'As soon as you do, this page updates on its own. What you wrote stays.'**
  String get hintUpdatesItself;

  /// Avviso e notifica: un dispositivo mai visto è associato al computer.
  ///
  /// In en, this message translates to:
  /// **'A new device can control your agents'**
  String get newDeviceTitle;

  /// Chi è il dispositivo nuovo e che cosa fare se non lo si riconosce.
  ///
  /// In en, this message translates to:
  /// **'{names} is now paired with your computer. Not you? Open Totum on the computer and revoke it.'**
  String newDeviceBody(String names);

  /// Tasto: la persona riconosce il dispositivo nuovo.
  ///
  /// In en, this message translates to:
  /// **'It was me'**
  String get newDeviceKnown;

  /// Sotto un messaggio in attesa, con il computer irraggiungibile.
  ///
  /// In en, this message translates to:
  /// **'{computer} is asleep or offline: the message leaves as soon as it\'s back, with Totum open.'**
  String outboxAsleep(String computer);

  /// Sotto un messaggio in attesa, a computer collegato.
  ///
  /// In en, this message translates to:
  /// **'It leaves as soon as {agent} can read it.'**
  String outboxNext(String agent);

  /// Sotto un messaggio mandato di cui non si sa se è arrivato.
  ///
  /// In en, this message translates to:
  /// **'Sent, but it may not have arrived: Totum asks {computer} as soon as it\'s back.'**
  String outboxUnsure(String computer);

  /// Sopra il campo, con il computer irraggiungibile.
  ///
  /// In en, this message translates to:
  /// **'{computer} isn\'t answering: what you write waits here and leaves as soon as it\'s back.'**
  String outboxHint(String computer);

  /// Un messaggio in attesa è scaduto.
  ///
  /// In en, this message translates to:
  /// **'A message waited too long and was not sent.'**
  String get outboxExpiredTitle;

  /// Che cosa fare del messaggio scaduto.
  ///
  /// In en, this message translates to:
  /// **'The text is back in the field: read it again, and send it if you still need to.'**
  String get outboxExpiredAction;

  /// Troppi messaggi in attesa.
  ///
  /// In en, this message translates to:
  /// **'Too many messages are already waiting.'**
  String get outboxFullTitle;

  /// Che cosa fare con troppi messaggi in attesa.
  ///
  /// In en, this message translates to:
  /// **'Cancel one, or wait for the computer to come back.'**
  String get outboxFullAction;

  /// In testa all'elenco: quanti messaggi attendono il computer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One message is waiting for {computer}} other{{count} messages are waiting for {computer}}}'**
  String outboxHome(int count, String computer);

  /// Titolo dell'elenco: quanti lavori aspettano la persona.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you: {count}'**
  String waitsForYou(int count);

  /// Titolo: quanti aspettano di sicuro e quanti forse; lo spazio prima del numero non si spezza.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you: {count}, maybe {maybe}'**
  String waitsForYouMaybe(int count, int maybe);

  /// Titolo: nessuno aspetta di sicuro, qualcuno forse.
  ///
  /// In en, this message translates to:
  /// **'Maybe waiting for you: {maybe}'**
  String maybeWaitsForYou(int maybe);

  /// Titolo quando nessun lavoro aspetta la persona.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting for you'**
  String get nothingWaits;

  /// Sotto «Niente ti aspetta».
  ///
  /// In en, this message translates to:
  /// **'When an agent needs you, you will find it here.'**
  String get nothingWaitsDetail;

  /// Sotto «Niente ti aspetta»: quanti lavori la persona ha messo da parte.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One job is set aside.} other{{count} jobs are set aside.}}'**
  String nothingWaitsAside(int count);

  /// Titolo degli altri lavori, sotto chi aspetta la persona.
  ///
  /// In en, this message translates to:
  /// **'Working and finished'**
  String get sectionOthers;

  /// Tasto: apre la chat per una risposta diversa da quelle proposte.
  ///
  /// In en, this message translates to:
  /// **'Write something else'**
  String get actionWriteOther;

  /// Tasto: apre la chat con tutte le risposte proposte.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String actionSeeAnswers(int count);

  /// Nella scheda: la risposta appena mandata.
  ///
  /// In en, this message translates to:
  /// **'Sent: {answer}'**
  String answerSent(String answer);

  /// Schermo esterno: un blocco di codice ripiegato, da toccare per leggerlo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {Code, {count} line} other {Code, {count} lines}}'**
  String codeLines(int count);

  /// Tasto del benvenuto: apre l'app con dati di esempio, senza un computer.
  ///
  /// In en, this message translates to:
  /// **'Try without a computer'**
  String get demoTry;

  /// Striscia sempre visibile nella prova: ciò che si vede è inventato.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get demoStrip;

  /// Tasto: esce dalla prova.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get demoExit;

  /// Impostazioni, durante la prova: che cosa sono i dati e come usare i propri.
  ///
  /// In en, this message translates to:
  /// **'Nothing here is real, and nothing is saved. To use your own agents, exit and pair your computer.'**
  String get demoNote;

  /// Nome del computer finto della prova.
  ///
  /// In en, this message translates to:
  /// **'Sample computer'**
  String get demoComputer;

  /// Prova: titolo del lavoro che aspetta un permesso.
  ///
  /// In en, this message translates to:
  /// **'Publish the new opening hours'**
  String get demoDeployTitle;

  /// Prova: ciò che la persona ha chiesto.
  ///
  /// In en, this message translates to:
  /// **'On Saturdays we now close at 1 pm. Update the site.'**
  String get demoDeployAsk;

  /// Prova: l'agente, prima di chiedere il permesso.
  ///
  /// In en, this message translates to:
  /// **'I changed the hours on the contact page and in the footer. All that\'s left is to publish.'**
  String get demoDeploySaid;

  /// Prova: a che cosa serve il permesso.
  ///
  /// In en, this message translates to:
  /// **'Puts the updated page online, where everyone can see it.'**
  String get demoDeployWhy;

  /// Prova: l'agente, dopo il permesso.
  ///
  /// In en, this message translates to:
  /// **'Done: the new hours are online. I checked the page from a phone too.'**
  String get demoDeployDone;

  /// Prova: l'agente, dopo il rifiuto.
  ///
  /// In en, this message translates to:
  /// **'All right, I won\'t publish. The change is ready whenever you want it.'**
  String get demoDeployRefused;

  /// Prova: titolo del lavoro che fa una domanda.
  ///
  /// In en, this message translates to:
  /// **'Search recipes by ingredient'**
  String get demoSearchTitle;

  /// Prova: ciò che la persona ha chiesto.
  ///
  /// In en, this message translates to:
  /// **'Let people search recipes by what they have in the fridge.'**
  String get demoSearchAsk;

  /// Prova: la domanda dell'agente.
  ///
  /// In en, this message translates to:
  /// **'Should I also show recipes that are missing one ingredient?'**
  String get demoSearchQuestion;

  /// Prova: prima risposta possibile.
  ///
  /// In en, this message translates to:
  /// **'Yes, at the end of the list'**
  String get demoSearchYes;

  /// Prova: seconda risposta possibile.
  ///
  /// In en, this message translates to:
  /// **'No, only complete ones'**
  String get demoSearchNo;

  /// Prova: l'agente, dopo la risposta.
  ///
  /// In en, this message translates to:
  /// **'Search is ready and follows your choice. I tried it with 12 recipes and it finds the right ones.'**
  String get demoSearchDone;

  /// Prova: titolo del lavoro in corso.
  ///
  /// In en, this message translates to:
  /// **'Test the watering reminders'**
  String get demoTestsTitle;

  /// Prova: ciò che la persona ha chiesto.
  ///
  /// In en, this message translates to:
  /// **'Write tests for the watering reminders.'**
  String get demoTestsAsk;

  /// Prova: l'agente, mentre lavora.
  ///
  /// In en, this message translates to:
  /// **'I\'m starting with the plants that need water every day, then the weekly ones.'**
  String get demoTestsSaid;

  /// Prova: titolo del lavoro finito.
  ///
  /// In en, this message translates to:
  /// **'Speed up the photo page'**
  String get demoPhotosTitle;

  /// Prova: ciò che la persona ha chiesto.
  ///
  /// In en, this message translates to:
  /// **'The photo page is slow to open. Can you fix it?'**
  String get demoPhotosAsk;

  /// Prova: l'agente, a lavoro finito.
  ///
  /// In en, this message translates to:
  /// **'The page now opens in under a second; it used to take four. The photos were much larger than needed, so I resized them. They look the same.'**
  String get demoPhotosDone;

  /// Prova: risposta a qualunque messaggio scritto dalla persona.
  ///
  /// In en, this message translates to:
  /// **'This is a sample reply. With your own computer, you would read your agent\'s answer here.'**
  String get demoReply;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
