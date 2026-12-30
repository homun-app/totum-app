// Le lingue dell'app: quali sono e come si sceglie quella da parlare.
//
// In automatico è quella del telefono, ridotta alle nove lingue dell'app;
// nelle impostazioni si può scegliere un'altra e la scelta sopravvive al
// processo (lo stato vive in `language_state.dart`).
//
// Per aggiungere una lingua: un file ARB in `lib/l10n/`, un valore qui, una
// cartella `InfoPlist.strings` e la sua riga in `locales_config.xml`; le prove
// `test/l10n/` e `test/platform/` controllano che stiano insieme.

import 'dart:ui' show Locale;

import 'generated/app_localizations.dart';

/// Le lingue dell'app, nell'ordine in cui compaiono nelle impostazioni.
enum AppLanguage {
  /// La lingua del telefono: la prima fra le sue preferite che l'app conosce.
  system,
  en,
  it,
  es,
  fr,
  de,
  ptBr,
  ja,
  zhHans,
  ko;

  /// Il `Locale` dell'app per questa lingua; `null` per [system].
  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.en => const Locale('en'),
    AppLanguage.it => const Locale('it'),
    AppLanguage.es => const Locale('es'),
    AppLanguage.fr => const Locale('fr'),
    AppLanguage.de => const Locale('de'),
    AppLanguage.ptBr => const Locale('pt', 'BR'),
    AppLanguage.ja => const Locale('ja'),
    AppLanguage.zhHans => const Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hans',
    ),
    AppLanguage.ko => const Locale('ko'),
  };

  /// La lingua con cui il telefono ascolta la dettatura: la regione che il
  /// motore di solito dichiara di capire per questa lingua dell'app.
  String? get dictationTag => switch (this) {
    AppLanguage.system => null,
    AppLanguage.en => 'en-US',
    AppLanguage.it => 'it-IT',
    AppLanguage.es => 'es-ES',
    AppLanguage.fr => 'fr-FR',
    AppLanguage.de => 'de-DE',
    AppLanguage.ptBr => 'pt-BR',
    AppLanguage.ja => 'ja-JP',
    AppLanguage.zhHans => 'zh-CN',
    AppLanguage.ko => 'ko-KR',
  };

  /// Il nome della lingua scritto nella lingua stessa, come nelle impostazioni.
  String nativeName(AppLocalizations l10n) => switch (this) {
    AppLanguage.system => l10n.languageSystem,
    AppLanguage.en => l10n.languageNameEn,
    AppLanguage.it => l10n.languageNameIt,
    AppLanguage.es => l10n.languageNameEs,
    AppLanguage.fr => l10n.languageNameFr,
    AppLanguage.de => l10n.languageNameDe,
    AppLanguage.ptBr => l10n.languageNamePtBr,
    AppLanguage.ja => l10n.languageNameJa,
    AppLanguage.zhHans => l10n.languageNameZhHans,
    AppLanguage.ko => l10n.languageNameKo,
  };

  /// La lingua dal nome conservato nel record delle preferenze; `null` per un
  /// nome che questa versione non conosce.
  static AppLanguage? byName(String? name) {
    for (final language in AppLanguage.values) {
      if (language.name == name) return language;
    }
    return null;
  }
}

/// Le lingue dell'app per lingua di base: qualunque portoghese è il
/// portoghese del Brasile, qualunque cinese (anche tradizionale) è il cinese
/// semplificato.
const Map<String, AppLanguage> _byLanguage = <String, AppLanguage>{
  'en': AppLanguage.en,
  'it': AppLanguage.it,
  'es': AppLanguage.es,
  'fr': AppLanguage.fr,
  'de': AppLanguage.de,
  'pt': AppLanguage.ptBr,
  'ja': AppLanguage.ja,
  'zh': AppLanguage.zhHans,
  'ko': AppLanguage.ko,
};

/// La lingua dell'app per una preferenza e le lingue preferite del telefono.
///
/// Una lingua scelta nelle impostazioni vince sempre. Con «Sistema» vale la
/// prima lingua preferita del telefono che l'app conosce, per lingua di base
/// (`pt-PT` diventa `pt-BR`, `zh-Hant` diventa `zh-Hans`); se non ce n'è
/// nessuna, l'inglese.
Locale resolveAppLocale({
  required AppLanguage preference,
  required List<Locale> systemLocales,
}) {
  final chosen = preference.locale;
  if (chosen != null) return chosen;
  return (appLanguageForSystemLocales(systemLocales) ?? AppLanguage.en).locale!;
}

/// La prima fra le lingue preferite del telefono che l'app conosce, oppure
/// `null` se non ce n'è nessuna e l'app parla inglese.
AppLanguage? appLanguageForSystemLocales(List<Locale> systemLocales) {
  for (final locale in systemLocales) {
    final match = appLanguageForSystemLocale(locale);
    if (match != null) return match;
  }
  return null;
}

/// La lingua dell'app che una lingua del telefono fa parlare, o `null` se non
/// ne fa parlare nessuna: dice se una lingua scelta per questa app nelle
/// impostazioni del telefono è una delle nove.
AppLanguage? appLanguageForSystemLocale(Locale locale) =>
    _byLanguage[locale.languageCode.toLowerCase()];

/// La lingua delle nove che un `Locale` dell'app nomina.
AppLanguage? appLanguageOfLocale(Locale locale) =>
    _byLanguage[locale.languageCode.toLowerCase()];
