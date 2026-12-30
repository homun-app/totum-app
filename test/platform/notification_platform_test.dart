import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/notifications/local_notification_center.dart';

import '../support/language_harness.dart';

String _read(String path) => File(path).readAsStringSync();

const _mainActivity =
    'android/app/src/main/kotlin/app/totum/totum_flutter/MainActivity.kt';

void main() {
  group('Android: permessi e servizio in primo piano', () {
    test('dichiara le notifiche e il servizio, di tipo connectedDevice', () {
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      // Da Android 13 il permesso delle notifiche si chiede al telefono.
      expect(
        manifest,
        contains(
          '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>',
        ),
      );
      // Il servizio in primo piano e il permesso del suo tipo (Android 14+).
      expect(
        manifest,
        contains(
          '<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>',
        ),
      );
      expect(
        manifest,
        contains(
          '<uses-permission android:name="android.permission.FOREGROUND_SERVICE_CONNECTED_DEVICE"/>',
        ),
      );
      // Il prerequisito in manifest del tipo `connectedDevice`, come lo
      // elenca la documentazione: una dichiarazione, non un permesso a runtime.
      expect(
        manifest,
        contains(
          '<uses-permission android:name="android.permission.CHANGE_NETWORK_STATE"/>',
        ),
      );

      // Il servizio del plugin, non esportato, acceso anche quando l'app esce
      // dalle recenti, del tipo giusto. È l'ultimo `<service` del file: prima c'è
      // soltanto il commento che lo nomina.
      final service = manifest.substring(
        manifest.lastIndexOf('<service'),
        manifest.indexOf('/>', manifest.lastIndexOf('<service')),
      );
      expect(
        service,
        contains(
          'android:name="com.dexterous.flutterlocalnotifications.ForegroundService"',
        ),
      );
      expect(service, contains('android:exported="false"'));
      expect(service, contains('android:stopWithTask="false"'));
      expect(service, contains('android:foregroundServiceType="connectedDevice"'));
    });

    test('non chiede ciò che non serve: dataSync, sveglie, azioni', () {
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      // `dataSync` da Android 15 ha un tetto di sei ore su ventiquattro.
      expect(manifest, isNot(contains('dataSync')));
      expect(manifest, isNot(contains('FOREGROUND_SERVICE_DATA_SYNC')));
      // Nessuna azione (TB-18) e nessuna sveglia esatta: per un promemoria
      // qualche minuto di scarto va bene.
      for (final absent in const <String>[
        'SCHEDULE_EXACT_ALARM',
        'USE_EXACT_ALARM',
        'ActionBroadcastReceiver',
        'REQUEST_IGNORE_BATTERY_OPTIMIZATIONS',
        'USE_FULL_SCREEN_INTENT',
      ]) {
        expect(manifest, isNot(contains(absent)), reason: absent);
      }
    });

    test('un promemoria suona a app chiusa e resta dopo un riavvio', () {
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      for (final needed in const <String>[
        'RECEIVE_BOOT_COMPLETED',
        '.ScheduledNotificationReceiver',
        '.ScheduledNotificationBootReceiver',
      ]) {
        expect(manifest, contains(needed), reason: needed);
      }
    });

    test('il plugin richiede il desugaring: Gradle lo attiva', () {
      final gradle = _read('android/app/build.gradle.kts');
      expect(gradle, contains('isCoreLibraryDesugaringEnabled = true'));
      expect(
        gradle,
        contains('coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'),
      );
      expect(gradle, contains('multiDexEnabled = true'));
      // Il plugin chiede almeno AGP 8.11.1.
      expect(
        _read('android/settings.gradle.kts'),
        contains('id("com.android.application") version "8.11.1"'),
      );
    });

    test('il motore e il servizio restano quando la schermata va via', () {
      final activity = _read(_mainActivity);
      expect(activity, contains('override fun provideFlutterEngine('));
      expect(activity, contains('FlutterEngineCache.getInstance()'));
      // Il motore non tiene la schermata, che può andare via.
      expect(activity, contains('FlutterEngine(app)'));
      expect(
        activity,
        contains('putBoolean("destroy_engine_with_fragment", false)'),
      );
      // Se va via lo stesso, la notifica «collegato» non resta.
      expect(activity, contains('override fun onEngineWillDestroy()'));
      expect(
        activity,
        contains('stopService(Intent(app, ForegroundService::class.java))'),
      );
      // Il canale dei servizi vocali di prima resta com'era.
      expect(activity, contains('"app.totum.totum_flutter/voice"'));
    });

    test('l\'icona piccola è un disegno nella cartella drawable', () {
      final icon = _read('android/app/src/main/res/drawable/ic_notification.xml');
      expect(icon, contains('<vector'));
      // Solo trasparenza: il telefono la tinge.
      expect(icon, contains('android:fillColor="@android:color/white"'));
      expect(notificationIcon, '@drawable/ic_notification');
    });
  });

  group('il confine con il plugin', () {
    test('il plugin è fissato all\'ultima stabile che questo SDK risolve, senza altri', () {
      final pubspec = _read('pubspec.yaml');
      final start = pubspec.indexOf('\ndependencies:');
      final end = pubspec.indexOf('\ndev_dependencies:');
      final dependencies = pubspec.substring(start, end);
      expect(
        dependencies,
        contains(
          RegExp(r'^\s+flutter_local_notifications: \d+\.\d+\.\d+$', multiLine: true),
        ),
      );
      // Niente servizi in primo piano di terze parti (portano un motore Dart
      // in più e le preferenze condivise), né gestori di permessi.
      for (final forbidden in const <String>[
        'flutter_foreground_task:',
        'permission_handler:',
        'app_settings:',
        'shared_preferences:',
        'firebase_messaging:',
        'awesome_notifications:',
        'workmanager:',
        'home_widget:',
        'url_launcher:',
      ]) {
        expect(dependencies, isNot(contains(forbidden)), reason: forbidden);
      }
    });

    test('all\'avvio non si chiede alcun permesso', () {
      final center = _read('lib/notifications/local_notification_center.dart');
      // L'inizializzazione del plugin su iOS chiederebbe il permesso: spento.
      expect(center, contains('requestAlertPermission: false'));
      expect(center, contains('requestBadgePermission: false'));
      expect(center, contains('requestSoundPermission: false'));
    });

    test('nessuna azione viaggia con una notifica (TB-18)', () {
      for (final file in Directory('lib/notifications').listSync()) {
        final source = (file as File).readAsStringSync();
        expect(source, isNot(contains('AndroidNotificationAction(')));
        expect(source, isNot(contains('DarwinNotificationAction')));
        expect(source, isNot(contains('notificationCategories:')));
        expect(source, isNot(contains('setActions(')));
      }
    });

    test('nessun contenuto può lasciare il processo: niente payload, niente isolate, niente log', () {
      final boundary = _read('lib/notifications/notification_center.dart');
      // L'interfaccia non ha un payload: si passa soltanto un titolo e un corpo.
      expect(boundary, isNot(contains('payload')));
      for (final file in Directory('lib/notifications').listSync()) {
        final source = (file as File).readAsStringSync();
        // Nessun callback in un isolate di background: il plugin ne salverebbe
        // l'identificativo nelle impostazioni dell'app.
        expect(
          source,
          isNot(contains('onDidReceiveBackgroundNotificationResponse')),
          reason: file.path,
        );
        expect(source, isNot(contains('@pragma')), reason: file.path);
        // Mai stampato (TB-15).
        for (final forbidden in const <String>[
          'print(',
          'debugPrint(',
          'developer.log(',
          'Logger(',
        ]) {
          expect(source, isNot(contains(forbidden)), reason: '${file.path}: $forbidden');
        }
      }
    });

    test('il servizio non torna da solo, e il suo tipo è quello giusto', () {
      final center = _read('lib/notifications/local_notification_center.dart');
      expect(center, contains('AndroidServiceStartType.startNotSticky'));
      expect(
        center,
        contains('AndroidServiceForegroundType.foregroundServiceTypeConnectedDevice'),
      );
      expect(center, isNot(contains('foregroundServiceTypeDataSync')));
      // La notifica fissa è un testo fisso negli ARB, nella lingua dell'app,
      // e non ha parametri: non può nominare il computer.
      expect(center, contains('_l10n.connectionNotificationBody'));
      expect(itL10n.connectionNotificationBody, 'Totum è collegato al computer');
      for (final l10n in <AppLocalizations>[
        enL10n,
        deL10n,
        jaL10n,
      ]) {
        expect(
          l10n.connectionNotificationBody,
          isNot(contains('{')),
          reason: l10n.localeName,
        );
      }
      expect(itL10n.appName, 'Totum');
    });

    test('i canali si chiamano come la persona li vede', () {
      expect(itL10n.channelRequestsName, 'Richieste');
      expect(itL10n.channelConnectionName, 'Connessione');
      expect(requestsChannelId, isNot(connectionChannelId));
      expect(
        _read('lib/notifications/local_notification_center.dart'),
        contains('importance: Importance.high'),
      );
    });
  });

  group('iOS', () {
    test('senza push remoto: niente modalità in background, niente entitlement', () {
      final plist = _read('ios/Runner/Info.plist');
      expect(plist, isNot(contains('UIBackgroundModes')));
      expect(plist, isNot(contains('aps-environment')));
      // Il permesso si chiede dal telefono, dopo il pairing: nessuna chiave
      // d'uso da dichiarare per le notifiche locali.
      expect(plist, isNot(contains('NSUserNotification')));
    });
  });
}
