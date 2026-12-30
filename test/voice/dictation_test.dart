import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/dictation_messages.dart';
import 'package:totum_flutter/voice/dictation.dart';

import '../support/language_harness.dart';

void main() {
  group('lingua della dettatura', () {
    test(
      'la lingua del telefono quando il motore la capisce, nella forma del motore',
      () {
        expect(
          chooseDictationLocale(
            preferredLanguageTags: const <String>['it-IT'],
            supportedLocales: const <String>['de-DE', 'en-US', 'it-IT'],
          ),
          'it-IT',
        );
      },
    );

    test(
      'la stessa lingua di un\'altra regione vale: un telefono in italiano detta in italiano',
      () {
        expect(
          chooseDictationLocale(
            preferredLanguageTags: const <String>['it-CH'],
            supportedLocales: const <String>['en-US', 'it-IT'],
          ),
          'it-IT',
        );
      },
    );

    test(
      'la prima lingua preferita che il motore capisce, nell\'ordine delle impostazioni',
      () {
        expect(
          chooseDictationLocale(
            preferredLanguageTags: const <String>['de-DE', 'it-IT'],
            supportedLocales: const <String>['fr-FR', 'it-IT'],
          ),
          'it-IT',
        );
      },
    );

    test('altrimenti la prima disponibile', () {
      expect(
        chooseDictationLocale(
          preferredLanguageTags: const <String>['de-DE'],
          supportedLocales: const <String>['en-US', 'fr-FR'],
        ),
        'en-US',
      );
    });

    test('senza lingue offerte decide il motore', () {
      expect(
        chooseDictationLocale(
          preferredLanguageTags: const <String>['it-IT'],
          supportedLocales: const <String>[],
        ),
        isNull,
      );
    });

    test(
      'trattini e trattini bassi sono la stessa lingua, maiuscole comprese',
      () {
        expect(
          chooseDictationLocale(
            preferredLanguageTags: const <String>['IT_it'],
            supportedLocales: const <String>['it_IT'],
          ),
          'it_IT',
        );
      },
    );
  });

  group('gli errori del motore in parole', () {
    test('i codici noti diventano il genere di problema', () {
      const cases = <(String, DictationFailureKind)>[
        ('error_no_match', DictationFailureKind.noSpeech),
        ('error_speech_timeout', DictationFailureKind.noSpeech),
        ('error_network', DictationFailureKind.network),
        ('error_audio_error', DictationFailureKind.audio),
        ('error_busy', DictationFailureKind.busy),
        (
          'error_language_not_supported',
          DictationFailureKind.languageNotSupported,
        ),
        (
          'error_speech_recognizer_disabled',
          DictationFailureKind.speechDisabled,
        ),
        ('error_permission', DictationFailureKind.permissionDenied),
      ];
      for (final (code, kind) in cases) {
        final failure = dictationFailureForEngineCode(code);
        expect(failure, isNotNull, reason: code);
        expect(failure!.kind, kind, reason: code);
        expect(failure.code, code);
      }
    });

    test('un annullamento cercato dall\'app non è un problema', () {
      expect(dictationFailureForEngineCode('error_request_cancelled'), isNull);
    });

    test(
      'un codice sconosciuto resta sconosciuto, con il codice per la diagnosi',
      () {
        final failure = dictationFailureForEngineCode('error_unknown (1101)');
        expect(failure!.kind, DictationFailureKind.unknown);
        expect(failure.code, 'error_unknown (1101)');
      },
    );

    test(
      'ogni problema ha un messaggio in parole, e il codice sta solo a parte',
      () {
        for (final kind in DictationFailureKind.values) {
          for (final code in <String?>[null, 'error_x']) {
            final message = dictationFailureMessage(
              DictationFailure(kind, code: code),
            );
            expect(message.title(itL10n), isNotEmpty, reason: kind.name);
            expect(message.action, isNotNull, reason: kind.name);
            expect(message.code, code);
            expect(message.title(itL10n).contains('error_'), isFalse);
            expect(message.action!(itL10n).contains('error_'), isFalse);
          }
        }
      },
    );

    test('i motivi per cui non si può dettare dicono cosa fare', () {
      for (final reason in DictationUnavailableReason.values) {
        final message = dictationBlockedMessage(reason);
        expect(message.title(itL10n), isNotEmpty);
        expect(message.action?.call(itL10n), isNotEmpty);
      }
      expect(
        dictationBlockedMessage(
          DictationUnavailableReason.permissionDenied,
        ).action?.call(itL10n),
        contains('impostazioni'),
      );
      expect(
        dictationBlockedMessage(
          DictationUnavailableReason.speechServiceMissing,
        ).action?.call(itL10n),
        contains('tastiera'),
      );
    });
  });

  group('il testo dettato', () {
    test('ciò che si dice dopo si aggiunge alla bozza, con uno spazio', () {
      expect(joinDictationText('', 'Riassumi'), 'Riassumi');
      expect(joinDictationText('Riassumi', ''), 'Riassumi');
      expect(
        joinDictationText('Riassumi ', ' le modifiche.'),
        'Riassumi le modifiche.',
      );
    });

    test('non entra nei log: la sua descrizione non lo porta con sé', () {
      const secret = 'CANARY-frase-dettau-9c1b';
      final result = DictationResult(secret, isFinal: true);
      expect(result.toString(), isNot(contains(secret)));
      final failure = DictationFailure(
        DictationFailureKind.unknown,
        code: 'error_x',
      );
      expect(failure.toString(), isNot(contains(secret)));
    });

    test('il confine col motore non stampa e non registra nulla (TB-15)', () {
      final sources = <File>[
        ...Directory('lib/voice').listSync(recursive: true).whereType<File>(),
        ...<String>[
          'lib/widgets/voice_lines.dart',
          'lib/widgets/hand_off_page.dart',
          'lib/widgets/work_page.dart',
          'lib/logic/dictation_messages.dart',
        ].map(File.new),
      ].where((file) => file.path.endsWith('.dart'));
      expect(sources, isNotEmpty);
      for (final file in sources) {
        final text = file.readAsStringSync();
        for (final forbidden in const <String>[
          'print(',
          'debugPrint(',
          'developer.log(',
          'log(',
        ]) {
          expect(
            text,
            isNot(contains(forbidden)),
            reason: '${file.path}: $forbidden',
          );
        }
      }
      // Il logging del plugin resta spento: non si accende mai.
      final engine = File(
        'lib/voice/speech_dictation_engine.dart',
      ).readAsStringSync();
      expect(engine, isNot(contains('debugLogging: true')));
    });

    test(
      'la riga sulla privacy è quella decisa, e c\'è soltanto quando serve',
      () {
        expect(
          itL10n.dictationServiceNotice,
          'La dettatura usa il servizio vocale del telefono, che può inviare '
          'l\'audio ad Apple o Google.',
        );
        expect(itL10n.dictationOnDeviceNotice, isNotEmpty);
        expect(itL10n.dictationOnDeviceNotice, isNot(itL10n.dictationServiceNotice));
      },
    );
  });
}
