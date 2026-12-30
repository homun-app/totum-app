import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/voice/voice_platform.dart';

import '../support/language_harness.dart';

String _read(String path) => File(path).readAsStringSync();


void main() {
  group('la dettatura con il motore del telefono', () {
    test(
      'iOS dichiara microfono e riconoscimento vocale, in ogni lingua dell’app',
      () {
        // In `Info.plist` le domande sono in inglese, la lingua di
        // sviluppo; nelle altre lingue stanno in `<lingua>.lproj/InfoPlist.strings`.
        // Qui l'italiano, come prova che le due strade portano alle stesse
        // parole dell'interfaccia (il resto lo prova `l10n_platform_test.dart`).
        final plist = _read('ios/Runner/Info.plist');
        final italian = _read('ios/Runner/it.lproj/InfoPlist.strings');
        final entries = <(String, String, String)>[
          (
            'NSMicrophoneUsageDescription',
            enL10n.permissionMicrophone,
            itL10n.permissionMicrophone,
          ),
          (
            'NSSpeechRecognitionUsageDescription',
            enL10n.permissionSpeechRecognition,
            itL10n.permissionSpeechRecognition,
          ),
        ];
        for (final (key, english, text) in entries) {
          // Il testo sta nella riga subito dopo la chiave.
          expect(
            plist,
            contains('<key>$key</key>\n\t<string>$english</string>'),
            reason: key,
          );
          expect(italian, contains('"$key" = "$text";'), reason: key);
          expect(text, matches(RegExp(r'^[A-ZÀ-Ü].+\.$')));
        }
      },
    );

    test(
      'Android chiede il microfono e dichiara il servizio di riconoscimento vocale',
      () {
        final manifest = _read('android/app/src/main/AndroidManifest.xml');
        expect(
          manifest,
          contains(
            '<uses-permission android:name="android.permission.RECORD_AUDIO"/>',
          ),
        );
        expect(
          manifest,
          contains(
            '<action android:name="android.speech.RecognitionService"/>',
          ),
        );
        // La dichiarazione sta nel blocco `<queries>`, come chiede il plugin
        // da Android 11.
        final queries = manifest.substring(
          manifest.indexOf('<queries>'),
          manifest.indexOf('</queries>'),
        );
        expect(queries, contains('android.speech.RecognitionService'));
        // Il plugin non chiede i dispositivi vicini per gli auricolari: qui
        // non servono, e il permesso non si dichiara.
        expect(manifest, isNot(contains('BLUETOOTH')));
      },
    );

    test(
      'il canale nativo dei servizi vocali ha lo stesso nome su iOS e Android',
      () {
        final name = voicePlatformChannel.name;
        expect(name, 'app.totum.totum_flutter/voice');
        expect(_read('ios/Runner/AppDelegate.swift'), contains('"$name"'));
        expect(
          _read(
            'android/app/src/main/kotlin/app/totum/totum_flutter/MainActivity.kt',
          ),
          contains('"$name"'),
        );
        // I due metodi che il canale espone.
        for (final method in <String>['speechSupport', 'openAppSettings']) {
          expect(_read('ios/Runner/AppDelegate.swift'), contains('"$method"'));
          expect(
            _read(
              'android/app/src/main/kotlin/app/totum/totum_flutter/'
              'MainActivity.kt',
            ),
            contains('"$method"'),
          );
        }
      },
    );

    test(
      'il plugin è fissato all\'ultima stabile che questo SDK risolve, senza altri pacchetti attorno',
      () {
        final pubspec = _read('pubspec.yaml');
        final start = pubspec.indexOf('\ndependencies:');
        final end = pubspec.indexOf('\ndev_dependencies:');
        final dependencies = pubspec.substring(start, end);
        // Fissata, come gli altri plugin del progetto: non un intervallo che un
        // `pub upgrade` potrebbe portare oltre.
        expect(
          dependencies,
          contains(
            RegExp(r'^\s+speech_to_text: \d+\.\d+\.\d+$', multiLine: true),
          ),
        );
        // Non si aggiungono gestori di permessi o di impostazioni: li dà il
        // canale nativo dell'app.
        for (final forbidden in const <String>[
          'permission_handler:',
          'app_settings:',
          'url_launcher:',
        ]) {
          expect(dependencies, isNot(contains(forbidden)), reason: forbidden);
        }
      },
    );

    test('Android parte da un SDK che il plugin accetta (almeno il 21)', () {
      final gradle = _read('android/app/build.gradle.kts');
      expect(gradle, contains('minSdk = flutter.minSdkVersion'));
    });
  });
}
