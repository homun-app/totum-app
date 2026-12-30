// Come l'app sceglie la lingua e come se la ricorda: regole pure, senza
// widget. Con «Sistema» conta la lingua di base della prima lingua preferita
// del telefono che l'app conosce (ogni portoghese è `pt-BR`, ogni cinese è
// quello semplificato); tutto il resto è inglese. La preferenza sta in un
// record versionato nella custodia, e un record che non si lascia leggere non
// cancella nulla.

import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';
import 'package:totum_flutter/storage/secure_records.dart';

import '../support/fake_secure_records.dart';
import '../support/language_harness.dart';

const Locale _zhHans = Locale.fromSubtags(
  languageCode: 'zh',
  scriptCode: 'Hans',
);

void main() {
  group('resolveAppLocale', () {
    test('la lingua scelta nelle impostazioni vince sempre', () {
      for (final language in AppLanguage.values.where(
        (l) => l != AppLanguage.system,
      )) {
        for (final system in <List<Locale>>[
          const <Locale>[],
          const <Locale>[Locale('it', 'IT')],
          const <Locale>[Locale('ja', 'JP')],
        ]) {
          expect(
            resolveAppLocale(preference: language, systemLocales: system),
            language.locale,
            reason: language.name,
          );
        }
      }
    });

    test('il telefono parla una delle nove: l’app lo segue per lingua di base', () {
      final cases = <Locale, Locale>{
        const Locale('it', 'IT'): const Locale('it'),
        const Locale('it', 'CH'): const Locale('it'),
        const Locale('it'): const Locale('it'),
        const Locale('es', 'MX'): const Locale('es'),
        const Locale('fr', 'CA'): const Locale('fr'),
        const Locale('de', 'DE'): const Locale('de'),
        const Locale('de', 'AT'): const Locale('de'),
        const Locale('en', 'GB'): const Locale('en'),
        const Locale('en', 'US'): const Locale('en'),
        const Locale('ja', 'JP'): const Locale('ja'),
        const Locale('ko', 'KR'): const Locale('ko'),
      };
      for (final entry in cases.entries) {
        final resolved = resolveAppLocale(
          preference: AppLanguage.system,
          systemLocales: <Locale>[entry.key],
        );
        expect(resolved, entry.value, reason: '${entry.key}');
      }
    });

    test('ogni portoghese è quello del Brasile', () {
      for (final locale in const <Locale>[
        Locale('pt'),
        Locale('pt', 'BR'),
        Locale('pt', 'PT'),
        Locale('pt', 'AO'),
      ]) {
        expect(
          resolveAppLocale(
            preference: AppLanguage.system,
            systemLocales: <Locale>[locale],
          ),
          AppLanguage.ptBr.locale,
          reason: '$locale',
        );
      }
    });

    test('ogni cinese, anche tradizionale, è quello semplificato', () {
      for (final locale in const <Locale>[
        Locale('zh'),
        Locale('zh', 'CN'),
        Locale('zh', 'TW'),
        Locale('zh', 'HK'),
        Locale('zh', 'SG'),
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
          countryCode: 'TW',
        ),
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      ]) {
        expect(
          resolveAppLocale(
            preference: AppLanguage.system,
            systemLocales: <Locale>[locale],
          ),
          _zhHans,
          reason: '$locale',
        );
      }
    });

    test('tutto il resto è inglese', () {
      for (final locales in <List<Locale>>[
        const <Locale>[],
        const <Locale>[Locale('nl', 'NL')],
        const <Locale>[Locale('tr', 'TR')],
        const <Locale>[Locale('ru', 'RU')],
        const <Locale>[Locale('yue', 'HK')],
      ]) {
        expect(
          resolveAppLocale(preference: AppLanguage.system, systemLocales: locales),
          const Locale('en'),
          reason: '$locales',
        );
      }
    });

    test('conta la prima lingua preferita che l’app conosce', () {
      // Un telefono olandese con il francese come seconda lingua: l'app
      // parla francese, come fanno iOS e Android.
      expect(
        resolveAppLocale(
          preference: AppLanguage.system,
          systemLocales: const <Locale>[
            Locale('nl', 'NL'),
            Locale('fr', 'BE'),
            Locale('en', 'GB'),
          ],
        ),
        const Locale('fr'),
      );
      // Un telefono cinese tradizionale che preferisce l'inglese: inglese.
      expect(
        resolveAppLocale(
          preference: AppLanguage.system,
          systemLocales: const <Locale>[
            Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
          ],
        ),
        _zhHans,
      );
    });

    test('il locale delle nove è quello che gen-l10n conosce', () {
      // Il locale risolto deve stare fra quelli supportati, altrimenti
      // `lookupAppLocalizations` lancerebbe.
      for (final language in AppLanguage.values.where(
        (l) => l != AppLanguage.system,
      )) {
        final locale = language.locale!;
        expect(AppLocalizations.supportedLocales, contains(locale));
        expect(lookupAppLocalizations(locale).localeName, isNotEmpty);
      }
      // Ogni lingua del telefono risolve su un locale supportato.
      for (final locale in const <Locale>[
        Locale('pt', 'PT'),
        Locale('zh', 'TW'),
        Locale('it', 'IT'),
        Locale('xx', 'YY'),
      ]) {
        final resolved = resolveAppLocale(
          preference: AppLanguage.system,
          systemLocales: <Locale>[locale],
        );
        expect(AppLocalizations.supportedLocales, contains(resolved));
      }
    });
  });

  group('AppLanguage', () {
    test('il nome nel record e i tag di dettatura', () {
      for (final language in AppLanguage.values) {
        expect(AppLanguage.byName(language.name), language);
        expect(AppLanguage.byName('${language.name}x'), isNull);
      }
      expect(AppLanguage.byName(null), isNull);
      expect(AppLanguage.system.dictationTag, isNull);
      expect(AppLanguage.en.dictationTag, 'en-US');
      expect(AppLanguage.it.dictationTag, 'it-IT');
      expect(AppLanguage.de.dictationTag, 'de-DE');
      expect(AppLanguage.ptBr.dictationTag, 'pt-BR');
      expect(AppLanguage.ja.dictationTag, 'ja-JP');
      expect(AppLanguage.zhHans.dictationTag, 'zh-CN');
      expect(AppLanguage.ko.dictationTag, 'ko-KR');
    });

    test('ogni lingua si scrive nel suo nome in ogni lingua dell’app', () {
      final all = <AppLocalizations>[
        itL10n,
        enL10n,
        deL10n,
        jaL10n,
        lookupAppLocalizations(const Locale('es')),
        lookupAppLocalizations(const Locale('fr')),
        lookupAppLocalizations(const Locale('pt', 'BR')),
        lookupAppLocalizations(_zhHans),
        lookupAppLocalizations(const Locale('ko')),
      ];
      const names = <AppLanguage, String>{
        AppLanguage.en: 'English',
        AppLanguage.it: 'Italiano',
        AppLanguage.es: 'Español',
        AppLanguage.fr: 'Français',
        AppLanguage.de: 'Deutsch',
        AppLanguage.ptBr: 'Português (Brasil)',
        AppLanguage.ja: '日本語',
        AppLanguage.zhHans: '简体中文',
        AppLanguage.ko: '한국어',
      };
      for (final l10n in all) {
        for (final entry in names.entries) {
          expect(entry.key.nativeName(l10n), entry.value);
        }
        // «Sistema» invece si traduce.
        expect(AppLanguage.system.nativeName(l10n), l10n.languageSystem);
      }
      expect(AppLanguage.system.nativeName(itL10n), 'Sistema');
      expect(AppLanguage.system.nativeName(enL10n), 'System');
      expect(AppLanguage.system.nativeName(deL10n), 'System');
      expect(AppLanguage.system.nativeName(jaL10n), 'システム');
    });

    test('le lingue dell’impostazione sono nove più «Sistema»', () {
      expect(AppLanguage.values, hasLength(10));
      expect(AppLanguage.values.first, AppLanguage.system);
      expect(AppLocalizations.supportedLocales, hasLength(11));
    });
  });

  group('il record della preferenza', () {
    test('si scrive e si rilegge', () {
      for (final language in AppLanguage.values.where(
        (l) => l != AppLanguage.system,
      )) {
        final raw = encodeLanguagePreference(language)!;
        expect(
          jsonDecode(raw),
          <String, Object?>{'schemaVersion': 1, 'language': language.name},
        );
        expect(decodeLanguagePreference(raw), language);
      }
    });

    test('con «Sistema» non resta nulla', () {
      expect(encodeLanguagePreference(AppLanguage.system), isNull);
      expect(decodeLanguagePreference(null), isNull);
      expect(decodeLanguagePreference(''), isNull);
    });

    test('un record illeggibile vale come assente e non cancella nulla', () {
      for (final raw in <String>[
        'non è JSON',
        '[]',
        '"italiano"',
        '{"schemaVersion":1}',
        '{"schemaVersion":1,"language":"klingon"}',
        '{"schemaVersion":1,"language":"de","extra":true}',
        '{"schemaVersion":2,"language":"de"}',
        '{"schemaVersion":0,"language":"de"}',
        '{"language":"de"}',
        '{"schemaVersion":"1","language":"de"}',
      ]) {
        expect(decodeLanguagePreference(raw), isNull, reason: raw);
      }
    });
  });

  group('la custodia della preferenza', () {
    test('ricorda la lingua scelta, e «Sistema» la toglie', () async {
      final records = FakeSecureRecords();
      final store = CustodyLanguagePreferenceStore(records: records);
      expect(await store.load(), isNull);

      await store.save(AppLanguage.ja);
      expect(await store.load(), AppLanguage.ja);
      expect(records.values.keys, <String>[preferencesRecordKey]);
      expect(records.values[preferencesRecordKey], contains('"ja"'));

      await store.save(AppLanguage.system);
      expect(await store.load(), isNull);
      expect(records.values, isEmpty);
      expect(records.deletes, 1);
    });

    test('una custodia che non risponde vale come assente', () async {
      final store = CustodyLanguagePreferenceStore(
        records: _BrokenRecords(),
      );
      expect(await store.load(), isNull);
    });
  });
}

/// Un archivio che non risponde: né in lettura né in scrittura.
final class _BrokenRecords implements SecureRecords {
  @override
  Future<String?> read(String key) async => throw StateError('guasto');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('guasto');

  @override
  Future<void> delete(String key) async => throw StateError('guasto');
}
