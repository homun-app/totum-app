// La lingua dell'app come stato: quale sia adesso, da dove viene e come si
// ricorda.
//
// In automatico è quella del telefono, ridotta alle nove lingue dell'app
// (`app_language.dart`); nelle impostazioni si può scegliere un'altra e la
// scelta sopravvive al processo. La lingua risolta è uno stato come gli altri
// (`appLocaleProvider`): da qui la derivano il `MaterialApp`, le parole che
// nascono fuori dai widget (`appLocalizationsProvider`: le notifiche, la
// domanda biometrica) e la lingua con cui il telefono ascolta la dettatura.

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/language_preference_store.dart';
import 'app_language.dart';
import 'generated/app_localizations.dart';

/// Le lingue preferite sul telefono, nell'ordine delle impostazioni.
///
/// Possono cambiare mentre l'app è aperta (lingua di sistema cambiata, o la
/// lingua scelta per questa app nelle impostazioni di Android 13 e iOS):
/// `TotumApp` le aggiorna quando il telefono lo dice, e chi segue la lingua si
/// rifà. In prova si sostituisce: la finestra di prova non ha una lingua
/// affidabile.
final deviceLocalesProvider =
    NotifierProvider<DeviceLocalesNotifier, List<Locale>>(
      DeviceLocalesNotifier.new,
    );

final class DeviceLocalesNotifier extends Notifier<List<Locale>> {
  @override
  List<Locale> build() => PlatformDispatcher.instance.locales;

  /// Il telefono ha cambiato lingua.
  void update(List<Locale>? locales) {
    if (locales == null) return;
    state = List<Locale>.unmodifiable(locales);
  }
}

/// La lingua salvata al termine dell'esecuzione precedente: `null` quando
/// l'app seguiva il telefono, oppure quando la custodia non si è potuta leggere
/// (in quel caso vale il telefono e non si cancella nulla).
final savedLanguageProvider = FutureProvider<AppLanguage?>((ref) async {
  try {
    return await ref.watch(languagePreferenceStoreProvider).load();
  } on Object {
    return null;
  }
});

/// La lingua dell'app scelta dalla persona: [AppLanguage.system] finché non
/// sceglie, e cambiata subito da `select`, senza riavvio.
final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

final class AppLanguageNotifier extends Notifier<AppLanguage> {
  /// Vero da quando la persona ha scelto in questa esecuzione: una preferenza
  /// letta in ritardo non la sovrascrive.
  bool _chosen = false;

  @override
  AppLanguage build() {
    // `main()` legge la preferenza prima del primo fotogramma; se arrivasse
    // dopo (una custodia lenta), la si adotta comunque.
    ref.listen(savedLanguageProvider, (previous, next) {
      final loaded = next.value;
      if (_chosen || loaded == null || loaded == state) return;
      state = loaded;
    });
    final saved = ref.read(savedLanguageProvider).value;
    return _chosen ? state : (saved ?? AppLanguage.system);
  }

  /// La persona ha scelto una lingua nelle impostazioni.
  Future<void> select(AppLanguage language) async {
    _chosen = true;
    if (state != language) state = language;
    try {
      await ref.read(languagePreferenceStoreProvider).save(language);
    } on Object {
      // La custodia non ha risposto: per questa esecuzione vale lo stesso.
    }
  }
}

/// La lingua del telefono fra quelle dell'app, oppure `null` se non c'è: con
/// «Sistema» l'app parla questa, altrimenti l'inglese. Lo dicono le
/// impostazioni accanto alla scelta.
final systemAppLanguageProvider = Provider<AppLanguage?>(
  (ref) => appLanguageForSystemLocales(ref.watch(deviceLocalesProvider)),
);

/// La lingua in cui l'app parla adesso.
final appLocaleProvider = Provider<Locale>(
  (ref) => resolveAppLocale(
    preference: ref.watch(appLanguageProvider),
    systemLocales: ref.watch(deviceLocalesProvider),
  ),
);

/// La lingua dell'app come la conoscono le impostazioni: mai
/// [AppLanguage.system]. È quella che segue la dettatura.
final resolvedAppLanguageProvider = Provider<AppLanguage>(
  (ref) => appLanguageOfLocale(ref.watch(appLocaleProvider)) ?? AppLanguage.en,
);

/// Le parole dell'app per una scelta e un telefono: la regola dietro
/// [appLocalizationsProvider]. Chi la legge da dentro l'ascolto di una delle
/// due sorgenti (le notifiche, che cambiano lingua anche in background) la
/// usa direttamente: in quel momento un provider derivato dalla sorgente
/// può non essere ancora aggiornato, perché Riverpod lo aggiorna dopo.
AppLocalizations appLocalizationsOf(
  AppLanguage preference,
  List<Locale> systemLocales,
) =>
    lookupAppLocalizations(
      resolveAppLocale(preference: preference, systemLocales: systemLocales),
    );

/// Le parole dell'app nella lingua corrente, anche senza un `BuildContext`:
/// le notifiche che arrivano in background e la domanda biometrica le leggono
/// da qui, con la stessa preferenza dell'interfaccia.
final appLocalizationsProvider = Provider<AppLocalizations>(
  (ref) => appLocalizationsOf(
    ref.watch(appLanguageProvider),
    ref.watch(deviceLocalesProvider),
  ),
);

/// Legge la lingua salvata prima del primo fotogramma, così l'app non lampeggia
/// nella lingua sbagliata. Una custodia che non risponde non blocca l'avvio:
/// si parte con la lingua del telefono e la preferenza, se arriva, vince.
Future<void> loadLanguageBeforeFirstFrame(ProviderContainer container) async {
  await container
      .read(savedLanguageProvider.future)
      .timeout(const Duration(seconds: 2), onTimeout: () => null);
}
