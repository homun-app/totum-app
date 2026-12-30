// La lingua come stato dell'app: da dove viene, come cambia e come si
// ricorda. Le prove guardano i provider da un contenitore, senza widget:
// è la stessa strada che fanno le notifiche in background e la domanda
// biometrica, che non hanno un `BuildContext` da cui leggere la lingua.

import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';

import '../support/language_harness.dart';

/// Chiude il contenitore alla fine della prova, una volta sola.
ProviderContainer _container(List<Override> overrides) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

/// Un negozio lento: risponde solo quando la prova glielo dice.
final class _SlowStore implements LanguagePreferenceStore {
  final Completer<AppLanguage?> loaded = Completer<AppLanguage?>();

  @override
  Future<AppLanguage?> load() => loaded.future;

  @override
  Future<void> save(AppLanguage language) async {}
}

/// Fa girare il ciclo di eventi finché [ready] non è vero, con un tetto.
Future<void> _until(bool Function() ready, String because) async {
  for (var i = 0; i < 200; i++) {
    await pumpEventQueue();
    if (ready()) return;
  }
  fail('condizione non raggiunta: $because');
}

void main() {
  group('con «Sistema»', () {
    test('l’app parla la lingua del telefono, e cambia con lei', () {
      final container = _container(<Override>[
        languageStore(FakeLanguagePreferenceStore()),
      ]);
      expect(container.read(appLanguageProvider), AppLanguage.system);
      container.read(deviceLocalesProvider.notifier).update(italianLocales);
      expect(container.read(appLocaleProvider), const Locale('it'));
      expect(container.read(resolvedAppLanguageProvider), AppLanguage.it);
      expect(container.read(systemAppLanguageProvider), AppLanguage.it);
      expect(
        container.read(appLocalizationsProvider).settingsTitle,
        'Impostazioni',
      );

      // Il telefono cambia lingua (o la persona sceglie la lingua di questa
      // app nelle impostazioni del telefono): l'app segue.
      container
          .read(deviceLocalesProvider.notifier)
          .update(const <Locale>[Locale('de', 'DE')]);
      expect(container.read(appLocaleProvider), const Locale('de'));
      expect(
        container.read(appLocalizationsProvider).settingsTitle,
        'Einstellungen',
      );
      expect(container.read(systemAppLanguageProvider), AppLanguage.de);
    });

    test('un telefono che parla una lingua sconosciuta vale inglese', () {
      final container = _container(<Override>[
        languageStore(FakeLanguagePreferenceStore()),
        deviceSpeaks(const <Locale>[Locale('nl', 'NL')]),
      ]);
      expect(container.read(appLocaleProvider), const Locale('en'));
      expect(container.read(systemAppLanguageProvider), isNull);
      expect(container.read(resolvedAppLanguageProvider), AppLanguage.en);
    });
  });

  group('la lingua scelta', () {
    test('cambia subito, senza riavvio, e si conserva nella custodia', () async {
      final store = FakeLanguagePreferenceStore();
      final container = _container(<Override>[
        languageStore(store),
        deviceSpeaks(italianLocales),
      ]);
      await container.read(savedLanguageProvider.future);

      final l10n = container.read(appLocalizationsProvider);
      expect(l10n.settingsTitle, 'Impostazioni');

      await container.read(appLanguageProvider.notifier).select(AppLanguage.ja);
      // Subito: chi legge lo stato da quel momento ha la lingua nuova.
      expect(container.read(appLanguageProvider), AppLanguage.ja);
      expect(container.read(appLocaleProvider), const Locale('ja'));
      expect(
        container.read(appLocalizationsProvider).settingsTitle,
        '設定',
      );
      expect(store.saved, AppLanguage.ja);
      expect(store.writes, 1);

      // Si può tornare al telefono: non resta nulla nella custodia.
      await container
          .read(appLanguageProvider.notifier)
          .select(AppLanguage.system);
      expect(container.read(appLocaleProvider), const Locale('it'));
      expect(store.saved, isNull);
      expect(store.writes, 2);
    });

    test('una lingua scelta in passato si ritrova all’avvio, prima di ogni widget', () async {
      final store = FakeLanguagePreferenceStore(AppLanguage.de);
      final container = _container(<Override>[
        languageStore(store),
        deviceSpeaks(italianLocales),
      ]);
      // Come fa `main`: si attende la preferenza prima del primo fotogramma.
      await loadLanguageBeforeFirstFrame(container);
      expect(container.read(appLanguageProvider), AppLanguage.de);
      expect(
        container.read(appLocalizationsProvider).welcomeSentence,
        deL10n.welcomeSentence,
      );
      // E niente è stato riscritto per leggerlo.
      expect(store.writes, 0);
    });

    test('la scelta di questa esecuzione vince su una preferenza letta in ritardo', () async {
      final store = _SlowStore();
      final container = _container(<Override>[
        languagePreferenceStoreProvider.overrideWithValue(store),
        deviceSpeaks(italianLocales),
      ]);
      // La custodia non ha ancora risposto: vale il telefono.
      expect(container.read(appLanguageProvider), AppLanguage.system);

      await container.read(appLanguageProvider.notifier).select(AppLanguage.ko);
      expect(container.read(appLocaleProvider), const Locale('ko'));

      // Arriva la preferenza di un'esecuzione precedente (il tedesco): non
      // sovrascrive ciò che la persona ha appena scelto.
      store.loaded.complete(AppLanguage.de);
      await _until(
        () => container.read(savedLanguageProvider).isLoading == false,
        'preferenza letta',
      );
      expect(container.read(appLanguageProvider), AppLanguage.ko);
    });

    test('una preferenza letta in ritardo si adotta se nessuno ha scelto', () async {
      final store = _SlowStore();
      final container = _container(<Override>[
        languagePreferenceStoreProvider.overrideWithValue(store),
        deviceSpeaks(italianLocales),
      ]);
      expect(container.read(appLocaleProvider), const Locale('it'));
      store.loaded.complete(AppLanguage.fr);
      await _until(
        () => container.read(appLanguageProvider) == AppLanguage.fr,
        'la preferenza letta adottata',
      );
      expect(container.read(appLocaleProvider), const Locale('fr'));
    });

    test('una custodia che non risponde non blocca il cambio di lingua', () async {
      final store = FakeLanguagePreferenceStore()
        ..failOnSave = true;
      final container = _container(<Override>[
        languageStore(store),
        deviceSpeaks(italianLocales),
      ]);
      await expectLater(
        container.read(appLanguageProvider.notifier).select(AppLanguage.es),
        completes,
      );
      expect(container.read(appLanguageProvider), AppLanguage.es);
      // Per questa esecuzione vale lo stesso; alla prossima si riparte dal
      // telefono, perché niente è stato conservato.
      expect(store.saved, isNull);
    });

    test('l’avvio non resta appeso su una custodia muta', () async {
      final container = _container(<Override>[
        languagePreferenceStoreProvider.overrideWithValue(_SlowStore()),
        deviceSpeaks(italianLocales),
      ]);
      await loadLanguageBeforeFirstFrame(container);
      expect(container.read(appLanguageProvider), AppLanguage.system);
    });

    test('una custodia che lancia in lettura vale come assente', () async {
      final container = _container(<Override>[
        languagePreferenceStoreProvider.overrideWithValue(_BrokenStore()),
        deviceSpeaks(italianLocales),
      ]);
      await loadLanguageBeforeFirstFrame(container);
      expect(container.read(appLanguageProvider), AppLanguage.system);
      expect(container.read(savedLanguageProvider).value, isNull);
    });
  });

  test('le parole fuori dai widget sono quelle della lingua risolta', () async {
    final container = _container(<Override>[
      languageStore(FakeLanguagePreferenceStore(AppLanguage.ptBr)),
      deviceSpeaks(const <Locale>[Locale('ko', 'KR')]),
    ]);
    await container.read(savedLanguageProvider.future);
    final l10n = container.read(appLocalizationsProvider);
    // La lingua scelta vince sul telefono: portoghese del Brasile.
    expect(l10n.localeName, startsWith('pt'));
    expect(l10n.noticeAnswer('ZCode'), contains('resposta'));

    // Un telefono in coreano senza preferenza parla coreano.
    final korean = _container(<Override>[
      languageStore(FakeLanguagePreferenceStore()),
      deviceSpeaks(const <Locale>[Locale('ko', 'KR')]),
    ]);
    await korean.read(savedLanguageProvider.future);
    expect(korean.read(appLocalizationsProvider).settingsTitle, '설정');
    // E ogni lingua risolta è una delle dieci classi generate, mai quella
    // «base» del portoghese o del cinese.
    expect(korean.read(appLocalizationsProvider).runtimeType.toString(),
        'AppLocalizationsKo');
  });
}

/// Un negozio che lancia leggendo: la custodia è illeggibile.
final class _BrokenStore implements LanguagePreferenceStore {
  @override
  Future<AppLanguage?> load() async => throw StateError('illegibile');

  @override
  Future<void> save(AppLanguage language) async => throw StateError('guasto');
}
