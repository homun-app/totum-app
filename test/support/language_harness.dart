// Le lingue nelle prove: il telefono che parla italiano (come l'app di
// oggi), la custodia della preferenza in memoria e le parole già risolte per
// le prove e le golden.
//
// Le prove che cercano testi italiani dichiarano il telefono italiano con
// [italianLocales]: non si affidano alla lingua della finestra di prova, che
// è inglese.

import 'dart:ui' show Locale;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';

export 'package:totum_flutter/l10n/l10n.dart'
    show AppLanguage, AppLocalizations;

/// Un telefono in italiano.
const List<Locale> italianLocales = <Locale>[Locale('it', 'IT')];

/// Gli override di lingua per un contenitore costruito a mano in una prova:
/// l'app parla italiano, come l'app di oggi, e la preferenza sta in memoria
/// (il telefono non c'è). Le prove che cercano testi italiani li dichiarano
/// così.
List<Override> italianLanguage() => <Override>[
      languagePreferenceStoreProvider.overrideWithValue(
        FakeLanguagePreferenceStore(),
      ),
      deviceSpeaks(italianLocales),
    ];

/// Gli override di lingua per una prova in un'altra delle nove: il telefono
/// parla [language] e l'app lo segue.
List<Override> speakingLanguage(AppLanguage language) => <Override>[
      languagePreferenceStoreProvider.overrideWithValue(
        FakeLanguagePreferenceStore(),
      ),
      deviceSpeaksLanguage(language),
    ];

/// Il telefono che parla [locales], nell'ordine delle sue preferenze.
Override deviceSpeaks(List<Locale> locales) =>
    deviceLocalesProvider.overrideWithBuild((ref, _) => locales);

/// Il telefono che parla la lingua di una delle nove.
Override deviceSpeaksLanguage(AppLanguage language) =>
    deviceSpeaks(<Locale>[language.locale!]);

/// La custodia della preferenza in memoria: ricorda la scelta senza toccare
/// il telefono. [saved] è la lingua scelta in un'esecuzione precedente.
final class FakeLanguagePreferenceStore implements LanguagePreferenceStore {
  FakeLanguagePreferenceStore([this.saved]);

  AppLanguage? saved;

  /// Quante volte la scelta è stata scritta.
  int writes = 0;

  /// Se l'ultima scrittura ha fallito: la custodia non ha risposto.
  bool failOnSave = false;

  @override
  Future<AppLanguage?> load() async => saved;

  @override
  Future<void> save(AppLanguage language) async {
    writes += 1;
    if (failOnSave) throw StateError('custodia non disponibile');
    saved = language == AppLanguage.system ? null : language;
  }
}

/// L'override che dà alla prova una custodia della lingua in memoria.
Override languageStore(FakeLanguagePreferenceStore store) =>
    languagePreferenceStoreProvider.overrideWithValue(store);

/// Le parole di una lingua, risolte una volta fuori dai widget: per le prove
/// che confrontano i testi e per le golden.
final AppLocalizations itL10n = lookupAppLocalizations(const Locale('it'));
final AppLocalizations enL10n = lookupAppLocalizations(const Locale('en'));
final AppLocalizations deL10n = lookupAppLocalizations(const Locale('de'));
final AppLocalizations jaL10n = lookupAppLocalizations(const Locale('ja'));

/// I tre passi del benvenuto, in una lingua.
List<String> welcomeStepsIn(AppLocalizations l10n) => <String>[
      l10n.welcomeStepInstall,
      l10n.welcomeStepPair,
    ];
