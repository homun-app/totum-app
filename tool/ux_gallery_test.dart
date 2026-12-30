// Galleria di schermate per la revisione UX di totum-client.
//
// Rende le schermate e gli stati principali dell'app come li vede un utente —
// con i font veri dell'app e il font delle icone Material, così le icone non
// sono quadrati — e li salva in PNG, uno per stato, vista e tema.
//
// Non fa parte della suite in `test/`: si lancia a mano con
//
//   flutter test --no-pub tool/ux_gallery_test.dart
//
// Le immagini finiscono in `$UX_GALLERY_DIR` (predefinita
// `/Volumes/Esterno/dev-cache/ux-gallery-notifiche`), numerate nell'ordine in cui gli
// stati sono dichiarati in [_shots], insieme a `manifest.json` che riporta per
// ciascuna come ci si arriva e quali stati non si possono rendere.
//
// Dalle lingue la galleria parla la lingua di `UX_GALLERY_LANG` (un tag delle
// nove, predefinito `it`), come se il telefono la parlasse: l'app è quella
// vera (`TotumApp`), i tocchi cercano le etichette della lingua, e le immagini
// vanno in `ux-gallery-notifiche` per l'italiano e in
// `/Volumes/Esterno/dev-cache/ux-gallery-<lingua>` per le altre. La galleria
// inglese, per chi non parla italiano:
//
//   UX_GALLERY_LANG=en flutter test --no-pub tool/ux_gallery_test.dart
//
// I contenuti dell'hub sintetico (i compiti delle sessioni) restano quelli
// degli scenari, misti come lo sarebbero quelli di un agente vero.
//
// Dopo la tornata UX-1 la galleria copre anche gli stati nuovi: benvenuto,
// guida dei permessi, scheletri, computer irraggiungibile, riconnessione con
// dati vecchi, impostazioni e dettagli tecnici.
//
// Dalla dettatura col motore del telefono il foglio voce è quello vero e la
// galleria ne mostra gli stati (ascolto, modifica, errore, permesso negato,
// telefono senza servizio vocale, riconoscimento non sul dispositivo, inviato)
// guidati da un motore finto, come le prove.
//
// Dalle notifiche minime la sezione «Notifiche» delle impostazioni mostra
// l'interruttore, il permesso del telefono e le righe oneste sui limiti di
// Android e di iPhone, col centro notifiche finto: le notifiche vere, la
// domanda di sistema e la notifica fissa del servizio appartengono al
// telefono e non si possono rendere.
//
// Lo stato si ottiene con `ScenarioHub`, `FixtureTransport` e gli override dei
// provider già usati dalle prove in `test/`; `lib/` non si tocca.
//
// In uscita compare più volte l'avviso di google_fonts su «GeistMono-SemiBold
// non trovato»: viene dall'app, che usa il monospazio a peso 600 senza averlo
// incluso fra i file (sul telefono lo scarica a runtime). La galleria lo
// sostituisce con il Regular incluso, vedi [_loadFonts].

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/pairing/flow.dart' show PairingFlowState;
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_link.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/main.dart' show TotumApp;
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/transport/totum_transport.dart';
import 'package:totum_flutter/views/mobile_home.dart';
import 'package:totum_flutter/views/pairing/pairing_screen.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/voice/dictation_controller.dart';
import 'package:totum_flutter/voice/voice_platform.dart';

import '../test/pairing/support/simulated_hub.dart';
import '../test/support/fake_dictation_engine.dart';
import '../test/support/fake_notification_center.dart';
import '../test/support/cjk_font.dart';
import '../test/support/custody_channel.dart';
import '../test/support/fake_secure_records.dart';
import '../test/support/fixture_channel.dart';
import '../test/support/home_harness.dart' show pairedRecords;
import '../test/support/language_harness.dart';

// ---- Costanti della galleria ------------------------------------------------

const String _defaultGalleryDir =
    '/Volumes/Esterno/dev-cache/ux-gallery-notifiche';

/// La lingua della galleria, da `UX_GALLERY_LANG` (predefinita `it`).
final AppLanguage _language = _languageOf(
  Platform.environment['UX_GALLERY_LANG'] ?? 'it',
);

AppLanguage _languageOf(String tag) {
  for (final language in AppLanguage.values) {
    final locale = language.locale;
    if (locale == null) continue;
    if (tag.toLowerCase() == locale.toLanguageTag().toLowerCase() ||
        tag == language.name) {
      return language;
    }
  }
  fail(
    'UX_GALLERY_LANG=$tag non è una delle lingue dell’app: '
    '${AppLanguage.values.where((language) => language.locale != null).map((language) => language.locale!.toLanguageTag()).join(', ')}',
  );
}

/// Le parole della galleria: è con loro che si toccano i tasti.
final AppLocalizations _l10n = lookupAppLocalizations(_language.locale!);

/// Il telefono della galleria parla la lingua scelta.
final List<Locale> _deviceLocales = <Locale>[_language.locale!];

/// Le parole dei segnaposto della galleria (tastiera, fotocamera), che non
/// sono dell'app: in italiano e in inglese, e in inglese per le altre.
String _standIn(String italian, String english) =>
    _language == AppLanguage.it ? italian : english;

/// Telefono 390×844 (Full, Flex e pairing) e display esterno 360×360 (Cover),
/// come nelle prove di parità visiva.
const Size _phone = Size(390, 844);
const Size _cover = Size(360, 360);

/// Piega orizzontale socchiusa che attiva Flex, come in `visual_parity_test`.
const ui.DisplayFeature _tabletopFold = ui.DisplayFeature(
  bounds: Rect.fromLTWH(0, 380, 390, 36),
  type: ui.DisplayFeatureType.hinge,
  state: ui.DisplayFeatureState.postureHalfOpened,
);

/// Altezza logica della tastiera di sistema su un telefono 390×844. Dove c'è
/// un campo con il fuoco si mostra: senza, il composer resterebbe attaccato al
/// bordo inferiore come su un desktop.
const EdgeInsets _keyboardInset = EdgeInsets.only(bottom: 336);

/// Altezza logica della tastiera sul display esterno 360×360.
const double _coverKeyboardInset = 150;

/// Un telefono 390×844 a 3×, cioè 1170×2532 pixel come lo schermo di un
/// iPhone 13.
const double _pixelRatio = 3;

const List<TotumColors> _themes = <TotumColors>[
  TotumColors.light,
  TotumColors.dark,
];

const String _controllerId = '00112233445566778899aabbccddeeff';

const Key _screenKey = Key('ux-gallery.screen');
const Key _cameraKey = Key('ux-gallery.camera');

const String _digest =
    'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';

// ---- Cerimonia di pairing: finestra fissa -----------------------------------

const int _now = 1790000000000;
const int _expiresAt = _now + 60000;
const String _pairingId = '00112233445566778899aabbccddeeff';
const String _longCode =
    '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
const String _salt = 'f0e1d2c3b4a5968778695a4b3c2d1e0f';
const String _address = '192.168.1.10:7777';

const Widget _mobileHome = MobileHome();

// ---- Stati che non si possono rendere ---------------------------------------

/// Stati che la galleria non mostra, con il motivo: finiscono nel manifest.
const List<(String state, String reason)> _skipped = <(String, String)>[
  (
    'Richiesta del microfono e del riconoscimento vocale',
    'È la schermata di sistema di iOS e Android: non appartiene a Flutter e '
        'non si può rendere in prova. Si mostra ciò che l\'app fa prima '
        '(«Preparo il microfono…») e dopo: l\'ascolto, oppure il permesso '
        'negato con «Apri impostazioni».',
  ),
  (
    'Prompt di Face ID / Touch ID',
    'È la schermata di sistema di local_auth: non appartiene a Flutter e non '
        'si può rendere in prova. Si mostra ciò che l\'app fa dopo l\'esito '
        '(riuscito, annullato, non disponibile).',
  ),
  (
    'Anteprima della fotocamera e tastiera di sistema',
    'Fotocamera e tastiera non esistono in prova: al loro posto c\'è un '
        'segnaposto neutro che lo dichiara. Il layout attorno è quello vero.',
  ),
  (
    'StatusBar, tacca e area sicura',
    'La finestra di prova non ha inset di sistema: il contenuto parte dal '
        'bordo superiore. Su un telefono vero SafeArea lo abbassa.',
  ),
  (
    'Tema di sistema',
    'Il tema «Sistema» segue l\'impostazione del telefono, che la finestra di '
        'prova non ha: le riprese sono in tema chiaro o scuro, come se '
        'fossero scelti nelle impostazioni.',
  ),
  (
    'Sessione `offline`, richiesta `deliveryFailed`, `decided`',
    'Stati previsti dal protocollo che gli scenari di `ScenarioHub` non '
        'producono. I loro testi ci sono comunque nell\'elenco del manifest.',
  ),
  (
    'Scadenza di un comando o di un avvio',
    'Richiedono 60 secondi di tempo finto con un avvio in corso: non '
    'raggiunti in questa passata. I testi sono nell\'elenco.',
  ),
  (
    'Il permesso delle notifiche e le notifiche vere',
    'La domanda di sistema («Consenti a Totum di inviarti notifiche»), la '
        'notifica nell\'ombra («Una sessione chiede un\'autorizzazione») e '
        'quella fissa «Totum è collegato al computer» appartengono al '
        'telefono: in prova il centro notifiche è finto. Si mostra ciò che '
        'l\'app fa intorno: la sezione «Notifiche» delle impostazioni, con '
        'il permesso concesso, negato e mai chiesto.',
  ),
  (
    'L\'app in background e il tocco sulla notifica',
    'Il ciclo di vita del telefono (app lasciata, riaperta dal tocco su una '
        'notifica) non esiste in prova: gli stati si rivedono in '
        '`test/notifications/`.',
  ),
];

// ---- Font -------------------------------------------------------------------

/// Carica i font veri dell'app (come `test/visual_parity_test.dart`) e il font
/// delle icone dalla cache di Flutter: senza di lui ogni `Icon` è un quadrato.
Future<void> _loadFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  for (final weight in <FontWeight>[
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
  ]) {
    TotumFonts.sans(fontWeight: weight);
  }
  // Il monospazio a peso 600 (il codice di verifica del pairing) è fra i
  // file dell'app dal 22 dicembre 2026: prima c'era solo il Regular e in
  // prova si sostituiva con quello.
  TotumFonts.mono();
  TotumFonts.mono(fontWeight: FontWeight.w600);
  TotumFonts.brand();
  GoogleFonts.geistTextTheme();
  await GoogleFonts.pendingFonts();

  const font = 'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final root = _flutterRoot(font);
  await (FontLoader(
    'MaterialIcons',
  )..addFont(_readFont(File('${root.path}/$font')))).load();

  // `lib/` oggi non usa CupertinoIcons; il font si carica solo se il pacchetto
  // è fra le dipendenze, così un uso futuro non mostra quadrati.
  final cupertino = _packageFile(
    'cupertino_icons',
    'assets/CupertinoIcons.ttf',
  );
  if (cupertino != null) {
    await (FontLoader('CupertinoIcons')..addFont(_readFont(cupertino))).load();
  }

  // I nomi di alcune lingue si scrivono in cinese, giapponese e coreano, e
  // stanno nelle impostazioni di ogni lingua; una galleria in una di quelle
  // lingue ne ha bisogno ovunque. Senza un font ogni carattere è un quadrato:
  // per una galleria asiatica è un errore, per le altre un avviso (i tre nomi
  // nelle impostazioni sarebbero quadrati).
  if (!await loadCjkFont()) {
    if (const <String>['ja', 'zh', 'ko'].contains(_language.locale!.languageCode)) {
      fail('galleria in ${_language.locale}: $noCjkFont');
    }
    // ignore: avoid_print
    print('avviso: $noCjkFont: i nomi asiatici delle lingue saranno quadrati');
  }
}

Future<ByteData> _readFont(File file) async =>
    ByteData.sublistView(await file.readAsBytes());

/// Radice dell'SDK che sta compilando questa prova: dalla configurazione dei
/// pacchetti, poi dall'ambiente, poi dall'eseguibile di prova.
Directory _flutterRoot(String font) {
  final candidates = <Directory>[];

  final flutterTest = _packageRoot('flutter_test');
  if (flutterTest != null) candidates.add(flutterTest.parent.parent);
  for (final variable in const <String>['UX_FLUTTER_ROOT', 'FLUTTER_ROOT']) {
    final value = Platform.environment[variable];
    if (value != null && value.isNotEmpty) candidates.add(Directory(value));
  }
  // <radice>/bin/cache/artifacts/engine/<piattaforma>/flutter_tester
  var executable = File(Platform.resolvedExecutable).parent;
  for (var level = 0; level < 5; level++) {
    executable = executable.parent;
  }
  candidates.add(executable);

  for (final candidate in candidates) {
    if (File('${candidate.path}/$font').existsSync()) return candidate;
  }
  fail(
    'font delle icone non trovato ($font): cercato in '
    '${candidates.map((directory) => directory.path).join(', ')}',
  );
}

/// Radice di un pacchetto da `.dart_tool/package_config.json`, oppure `null`.
Directory? _packageRoot(String name) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final packages =
      (jsonDecode(config.readAsStringSync())
          as Map<String, Object?>)['packages'];
  if (packages is! List<Object?>) return null;
  for (final raw in packages) {
    final package = raw as Map<String, Object?>;
    if (package['name'] != name) continue;
    final rootUri = package['rootUri'];
    if (rootUri is String) return Directory.fromUri(Uri.parse(rootUri));
  }
  return null;
}

File? _packageFile(String name, String relative) {
  final root = _packageRoot(name);
  if (root == null) return null;
  final file = File('${root.path}/$relative');
  return file.existsSync() ? file : null;
}

// ---- Cartella di destinazione e manifest ------------------------------------

final Directory _gallery = Directory(
  Platform.environment['UX_GALLERY_DIR'] ??
      (_language == AppLanguage.it
          ? _defaultGalleryDir
          : '/Volumes/Esterno/dev-cache/ux-gallery-${_language.locale!.toLanguageTag().toLowerCase()}'),
);

final List<Map<String, Object?>> _manifest = <Map<String, Object?>>[];

/// Custodia dopo un pairing riuscito a cui manca l'identità del telefono:
/// associazioni presenti, chiavi perdute (ripristino o Keystore cancellato).
Map<String, String> _lostIdentityRecords = const <String, String>{};

/// File di una ripresa precedente: si cancellano, così la cartella non
/// conserva stati che non esistono più.
final RegExp _galleryFile = RegExp(
  r'^\d+-[a-z0-9-]+-(full|cover|flex|pairing)-(light|dark)\.png$',
);

void _openGallery() {
  _gallery.createSync(recursive: true);
  for (final entity in _gallery.listSync()) {
    final name = entity.uri.pathSegments.where((part) => part.isNotEmpty).last;
    if (entity is File &&
        (_galleryFile.hasMatch(name) || name == 'manifest.json')) {
      entity.deleteSync();
    }
  }
}

void _writeManifest() {
  File('${_gallery.path}/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
      'directory': _gallery.path,
      'language': _language.locale!.toLanguageTag(),
      'pixelRatio': _pixelRatio,
      'windows': <String, String>{'full': '390×844', 'flex': '390×844 con piega orizzontale socchiusa a 380', 'cover': '360×360', 'pairing': '390×844'},
      'shots': _manifest,
      'skipped': <Map<String, String>>[
        for (final (state, reason) in _skipped) <String, String>{'state': state, 'reason': reason},
      ],
    })}\n',
  );
}

// ---- Palcoscenico -----------------------------------------------------------

enum _View { full, cover, flex, pairing }

Size _windowOf(_View view) => view == _View.cover ? _cover : _phone;

/// Una ripresa: monta la shell dell'app, tiene i trasporti da chiudere e
/// salva la PNG della finestra.
final class _Stage {
  _Stage({
    required this.number,
    required this.name,
    required this.view,
    required this.colors,
    required this.how,
  });

  final String number;
  final String name;
  final _View view;
  final TotumColors colors;

  /// Come si arriva allo stato: finisce nel manifest accanto al file.
  final String how;

  late final String fileName =
      '$number-$name-${view.name}-${colors.isDark ? 'dark' : 'light'}.png';

  ProviderContainer? _container;
  Widget? _home;
  EdgeInsets _viewInsets = EdgeInsets.zero;
  bool _animations = false;
  final List<FixtureTransport> _transports = <FixtureTransport>[];
  Future<void> Function()? _beforeUnmount;
  bool _tornDown = false;

  TotumState get state => _container!.read(totumProvider);
  TotumNotifier get notifier => _container!.read(totumProvider.notifier);

  /// Lo stato della dettatura, quando la ripresa ha un motore finto.
  DictationState get dictation => _container!.read(dictationProvider);

  /// Trasporto da chiudere al termine della ripresa.
  void keep(FixtureTransport transport) => _transports.add(transport);

  /// Azione da compiere prima di smontare l'albero, per esempio rilasciare
  /// una pressione ancora attiva o far scadere uno SnackBar.
  void beforeUnmount(Future<void> Function() action) => _beforeUnmount = action;

  /// Monte la shell: tema, finestra della vista e `MaterialApp` come in
  /// `main.dart`, con gli override dei provider dati.
  Future<void> pumpApp(
    WidgetTester tester, {
    required Widget home,
    required List<Override> overrides,
    bool animations = false,
  }) async {
    _home = home;
    _animations = animations;
    _container = ProviderContainer(
      overrides: <Override>[
        // Il tema della ripresa, come se fosse scelto nelle impostazioni:
        // l'app di default segue il sistema.
        appThemeProvider.overrideWithBuild(
          (ref, _) => colors.isDark ? AppTheme.dark : AppTheme.light,
        ),
        // La lingua della galleria: il telefono la parla e nessuno ha scelto
        // nelle impostazioni. La custodia della preferenza sta in memoria.
        languagePreferenceStoreProvider.overrideWithValue(
          FakeLanguagePreferenceStore(),
        ),
        deviceSpeaks(_deviceLocales),
        ...overrides,
      ],
    );
    tester.view.physicalSize = _windowOf(view);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(_buildApp());
  }

  /// Rimonta lo stesso albero con la tastiera a schermo: fuoco, testo e fogli
  /// aperti restano, come quando la tastiera sale su un telefono.
  Future<void> showKeyboard(WidgetTester tester) async {
    // Sul display esterno la tastiera copre meno pixel, ma la finestra è
    // bassa: l'inset segue la finestra come sul telefono chiuso.
    _viewInsets = EdgeInsets.only(
      bottom: view == _View.cover ? _coverKeyboardInset : _keyboardInset.bottom,
    );
    await tester.pumpWidget(_buildApp());
    await tester.pump();
  }

  /// Rimonta lo stesso albero dopo che il campo ha perso il fuoco.
  Future<void> hideKeyboard(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    _viewInsets = EdgeInsets.zero;
    await tester.pumpWidget(_buildApp());
    await tester.pump();
  }

  Widget _buildApp() {
    final platformView = WidgetsBinding.instance.platformDispatcher.views.first;
    final media = MediaQueryData.fromView(platformView).copyWith(
      displayFeatures: view == _View.flex
          ? const <ui.DisplayFeature>[_tabletopFold]
          : const <ui.DisplayFeature>[],
      viewInsets: _viewInsets,
      disableAnimations: !_animations,
    );
    return RepaintBoundary(
      key: _screenKey,
      child: UncontrolledProviderScope(
        container: _container!,
        // L'app vera: tema, lingua e `MaterialApp` come in `main.dart`, con le
        // stesse deleghe delle parole.
        child: TotumApp(
          // La tastiera sta sopra il navigator, dentro la direzione del testo.
          builder: (BuildContext context, Widget? navigator) => MediaQuery(
            data: media,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                navigator!,
                if (_viewInsets.bottom > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: _viewInsets.bottom,
                    child: _KeyboardStandIn(dark: colors.isDark),
                  ),
              ],
            ),
          ),
          home: _home!,
        ),
      ),
    );
  }

  /// Salva la finestra come PNG nella cartella della galleria.
  Future<void> capture(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_screenKey),
    );
    final encoded = await tester.runAsync<ByteData?>(() async {
      final image = await boundary.toImage(pixelRatio: _pixelRatio);
      try {
        return await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
    });
    final png = encoded?.buffer.asUint8List(
      encoded.offsetInBytes,
      encoded.lengthInBytes,
    );
    expect(png, isNotNull, reason: 'PNG non codificata');
    expect(png!.length, greaterThan(1024), reason: 'PNG vuota');
    expect(png.sublist(0, 8), <int>[
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
    ], reason: 'firma PNG assente');
    File('${_gallery.path}/$fileName').writeAsBytesSync(png, flush: true);
    final pixels =
        '${(boundary.size.width * _pixelRatio).round()}×'
        '${(boundary.size.height * _pixelRatio).round()}';
    _manifest.add(<String, Object?>{
      'number': number,
      'name': name,
      'view': view.name,
      'theme': colors.isDark ? 'dark' : 'light',
      'file': fileName,
      'pixels': pixels,
      'bytes': png.length,
      'how': how,
    });
    // ignore: avoid_print
    print('$fileName  $pixels  ${png.length} byte');
  }

  /// Smonta l'albero e rilascia provider e trasporti: i timer pendenti (per
  /// esempio il backoff di riconnessione) non devono arrivare alla fine della
  /// prova.
  Future<void> teardown(WidgetTester tester) async {
    if (_tornDown) return;
    _tornDown = true;
    try {
      await _beforeUnmount?.call();
    } on Object {
      // La ripresa è finita: un rilascio tardivo non cambia nulla.
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    _container?.dispose();
    for (final transport in _transports) {
      // Senza `await`: `FixtureTransport.close()` aspetta il future di
      // `StreamController.close()`, che per una sottoscrizione già annullata è
      // un future condiviso creato fuori dalla zona del tempo finto. Attenderlo
      // nel corpo di una prova ne lascia la chiusura appesa per sempre: per
      // questo le prove in `test/` chiudono il trasporto con `addTearDown`.
      unawaited(transport.close());
    }
    await tester.pump();
  }
}

/// Segnaposto della tastiera di sistema, dell'altezza dell'inset dichiarato.
class _KeyboardStandIn extends StatelessWidget {
  const _KeyboardStandIn({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: dark ? const Color(0xFF2B2B2D) : const Color(0xFFD1D4D9),
      child: Center(
        child: Text(
          _standIn('tastiera (segnaposto)', 'keyboard (stand-in)'),
          // Sta fuori da Scaffold e Material: il font va detto.
          style: TotumFonts.sans(
            fontSize: 12,
            color: dark ? const Color(0xFF8D8C87) : const Color(0xFF64635E),
          ),
        ),
      ),
    );
  }
}

/// Segnaposto dell'anteprima della fotocamera: un tocco vale un QR rilevato.
class _CameraStandIn extends StatelessWidget {
  const _CameraStandIn({required this.onCapture});

  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: _cameraKey,
      behavior: HitTestBehavior.opaque,
      onTap: onCapture,
      child: Container(
        color: const Color(0xFF1C1C1E),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.qr_code_scanner,
                size: 40,
                color: Color(0x8DFFFFFF),
              ),
              const SizedBox(height: 8),
              Text(
                _standIn(
                  'anteprima fotocamera\n(segnaposto)',
                  'camera preview\n(stand-in)',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0x8DFFFFFF)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Trasporti di scena -----------------------------------------------------

/// L'hub sintetico visto come canale reale, con due comandi di scena: la rete
/// che cade (ogni collegamento fallisce finché non torna) e il trattenimento
/// dei documenti in arrivo, che fissa gli stati transitori del ciclo di vita
/// (sincronizzazione, riconnessione, risincronizzazione).
final class _StageChannel
    implements
        TotumTransport,
        ChannelGrantSource,
        ChannelControllerIdentity,
        SyntheticRequestSource {
  _StageChannel(this.inner);

  final FixtureChannel inner;

  @override
  bool pushSyntheticApprovalRequest() =>
      inner.pushSyntheticApprovalRequest();

  /// Vero quando la rete è caduta: `connect()` fallisce finché non torna.
  bool offline = false;

  int _delivered = 0;
  int? _holdFrom;
  final List<Map<String, Object?>> _held = <Map<String, Object?>>[];
  Completer<void>? _gate;

  /// La rete cade: chiude il canale e fa fallire i collegamenti successivi.
  /// Non restituisce un future da attendere: lo stato si osserva nello store.
  void drop() {
    offline = true;
    unawaited(inner.close());
  }

  /// Il canale cade ma la rete resta: la ripresa dopo il backoff riesce.
  void interrupt() => unawaited(inner.close());

  /// Trattiene da questo momento i documenti dell'hub, fino al termine
  /// della ripresa.
  void holdFromNow() => _holdFrom = _delivered;

  /// Trattiene i documenti dell'hub dopo i primi [documents].
  void holdAfter(int documents) => _holdFrom = documents;

  @override
  bool get isConnected => inner.isConnected;

  @override
  ControllerGrantConfig get grants => inner.grants;

  @override
  int get grantRevision => inner.grantRevision;

  @override
  String get hubName => inner.hubName;

  @override
  String? get controllerId => inner.controllerId;

  @override
  Future<void> connect() async {
    if (offline) {
      throw const ChannelTransportException(
        ChannelCloseReason.connectionFailed,
        'indirizzo non raggiungibile',
      );
    }
    await inner.connect();
  }

  @override
  Future<void> send(Map<String, Object?> document) => inner.send(document);

  @override
  Future<Map<String, Object?>?> receive() async {
    if (_held.isNotEmpty) return _held.removeAt(0);
    final document = await inner.receive();
    final holdFrom = _holdFrom;
    if (document != null && holdFrom != null && _delivered >= holdFrom) {
      _held.add(document);
      await (_gate ??= Completer<void>()).future;
      return _held.isEmpty ? null : _held.removeAt(0);
    }
    _delivered += 1;
    return document;
  }

  @override
  Future<void> close() {
    // Una ricezione già trattenuta si sblocca, ma il trattenimento resta
    // armato: lo store chiude il trasporto anche subito prima di ricollegarsi.
    final gate = _gate;
    _gate = null;
    if (gate != null && !gate.isCompleted) gate.complete();
    return inner.close();
  }
}

/// Colloquio di pairing che trattiene i messaggi del computer: fissa gli stadi
/// che in un flusso vero durano pochi millisecondi.
final class _GatedPairingLink implements PairingLink {
  _GatedPairingLink(this._inner, {bool gated = false}) : _gated = gated {
    _subscription = _inner.incoming.listen(
      _receive,
      onError: (Object error) {
        if (!_out.isClosed) _out.addError(error);
      },
      onDone: () {
        if (!_out.isClosed) unawaited(_out.close());
      },
    );
  }

  final PairingLink _inner;
  final StreamController<Map<String, Object?>> _out =
      StreamController<Map<String, Object?>>();
  final List<Map<String, Object?>> _held = <Map<String, Object?>>[];
  late final StreamSubscription<Map<String, Object?>> _subscription;
  bool _gated;

  /// Il prossimo messaggio passa anche a collegamento trattenuto.
  bool _nextPasses = false;

  /// Lascia passare il prossimo messaggio e trattiene di nuovo i seguenti.
  void passOne() {
    if (_held.isNotEmpty) {
      _out.add(_held.removeAt(0));
      return;
    }
    _nextPasses = true;
  }

  /// Lascia passare tutto.
  void release() {
    _gated = false;
    _nextPasses = false;
    for (final message in _held) {
      _out.add(message);
    }
    _held.clear();
  }

  void _receive(Map<String, Object?> message) {
    if (_held.isNotEmpty || (_gated && !_nextPasses)) {
      _held.add(message);
      return;
    }
    _nextPasses = false;
    _out.add(message);
  }

  @override
  Stream<Map<String, Object?>> get incoming => _out.stream;

  @override
  Future<void> open() => _inner.open();

  @override
  void send(Map<String, Object?> message) => _inner.send(message);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    if (!_out.isClosed) await _out.close();
    await _inner.close();
  }
}

/// Canale che non si collega mai: lo store resta in «Connessione in corso…».
final class _NeverConnects implements TotumTransport {
  Completer<void>? _gate;

  @override
  bool get isConnected => false;

  @override
  Future<void> connect() => (_gate ??= Completer<void>()).future;

  @override
  Future<void> send(Map<String, Object?> document) async =>
      throw const NotConnectedException();

  @override
  Future<Map<String, Object?>?> receive() async =>
      throw const NotConnectedException();

  @override
  Future<void> close() async {
    final gate = _gate;
    _gate = null;
    if (gate != null && !gate.isCompleted) gate.complete();
  }
}

/// Canale che rifiuta ogni collegamento con un motivo chiuso.
final class _AlwaysFails implements TotumTransport {
  _AlwaysFails(this.error);

  final ChannelTransportException error;

  @override
  bool get isConnected => false;

  @override
  Future<void> connect() async => throw error;

  @override
  Future<void> send(Map<String, Object?> document) async => throw error;

  @override
  Future<Map<String, Object?>?> receive() async => throw error;

  @override
  Future<void> close() async {}
}

/// Computer che non risponde sul percorso manuale: `Socket.connect` fallisce.
final class _UnreachableLink implements PairingLink {
  @override
  Stream<Map<String, Object?>> get incoming =>
      const Stream<Map<String, Object?>>.empty();

  @override
  Future<void> open() async =>
      throw const PairingLinkException(PairingLinkFailure.unreachable);

  @override
  void send(Map<String, Object?> message) {}

  @override
  Future<void> close() async {}
}

// ---- Arnesi di scena --------------------------------------------------------

/// Uno stato da rendere: il nome del file, la vista, come raggiungerlo e
/// come riportarlo nel manifest.
final class _Shot {
  const _Shot(this.name, this.view, this.reach, {required this.how});

  final String name;
  final _View view;
  final Future<void> Function(WidgetTester tester, _Stage stage) reach;
  final String how;
}

/// L'hub sintetico di una schermata e il suo canale di scena.
final class _Home {
  const _Home(this.hub, this.channel);

  final ScenarioHub hub;
  final _StageChannel channel;
}

/// La cerimonia di pairing montata a schermo.
final class _Pairing {
  _Pairing({
    required this.hub,
    required this.repository,
    required this.link,
    required this.clock,
  });

  final SimulatedPairingHub hub;
  final DeviceIdentityRepository repository;
  final _GatedPairingLink link;
  final int Function() clock;
}

DeviceIdentityRepository _repositoryOn(FakeSecureRecords records) =>
    DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.fromMillisecondsSinceEpoch(_now),
      random: Random(2),
    );

/// La custodia locale con [stored] dentro, al posto dell'archivio di
/// piattaforma.
Override _withRecords(Map<String, String> stored) =>
    channelRepositoryProvider.overrideWithValue(
      _repositoryOn(FakeSecureRecords()..values.addAll(stored)),
    );

/// Associazioni presenti senza l'identità del telefono, ottenute con una
/// cerimonia vera a cui poi si tolgono le chiavi.
Future<Map<String, String>> _pairOnceForLostIdentity() async {
  final records = FakeSecureRecords();
  final hub = SimulatedPairingHub.manual(
    pairingId: _pairingId,
    longCode: _longCode,
    salt: _salt,
    expiresAtMs: _expiresAt,
    address: _address,
    hubName: 'Mac di casa',
  );
  final coordinator = PairingCoordinator(
    repository: _repositoryOn(records),
    linkFactory: (_) => hub,
    clock: () => _now,
    random: Random(5),
  );
  await coordinator.startManual(address: _address, code: hub.shortCode);
  for (var i = 0; i < 1000 && coordinator.flow?.isTerminal != true; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  if (coordinator.flow?.state != PairingFlowState.confirmed) {
    throw StateError('pairing di preparazione non confermato');
  }
  await coordinator.dispose();
  return Map<String, String>.of(records.values)
    ..remove(DeviceIdentityRepository.deviceRecordKey);
}

DeviceUnlock _gate() => DeviceUnlock(
  authenticate:
      ({required String localizedReason, required bool biometricOnly}) async =>
          true,
);

/// Biometria assente sul telefono: è ciò che `local_auth` riferisce senza
/// hardware (`noBiometricHardware`).
DeviceUnlock _noBiometrics() => DeviceUnlock(
  authenticate:
      ({required String localizedReason, required bool biometricOnly}) async =>
          throw const LocalAuthException(
            code: LocalAuthExceptionCode.noBiometricHardware,
          ),
);

Envelope _envelope(String type) => Envelope(
  surface: ApiSurface.controller,
  version: ProtocolVersion.v1_0,
  id: 'totum.gallery.$type',
  type: type,
);

/// Pubblica dal vivo una richiesta di approvazione pendente su [view], come
/// farebbe il runtime: è la strada del banner di notifica e di una richiesta
/// ad alto rischio con classe riportata `high` (quelle del journal hanno la
/// classe riportata più bassa di quella effettiva, quindi non passano dallo
/// sblocco biometrico).
void _raiseRequest(
  ScenarioHub hub,
  SessionView view, {
  required String action,
  required String explanation,
  RiskClass risk = RiskClass.medium,
}) {
  hub.publishSession(_movingTo(view, ProtocolSessionState.approval));
  hub.publishRequest(
    RequestUpdateMessage(
      envelope: _envelope('requestUpdate'),
      request: RequestDescriptor(
        requestId: 'req.gallery.1',
        sessionId: view.sessionId,
        sessionRevision: view.revision + 1,
        kind: RequestKind.approval,
        action: StructuredAction(description: action, digest: _digest),
        explanation: explanation,
        risk: risk,
        riskBasis: RiskBasis.reported,
        reportedRisk: risk,
      ),
      state: RequestState.pending,
      revision: 1,
    ),
  );
}

/// La stessa sessione che passa a un altro stato, con una revisione in più.
SessionView _movingTo(SessionView view, ProtocolSessionState state) =>
    SessionView(
      sessionId: view.sessionId,
      productId: view.productId,
      projectId: view.projectId,
      revision: view.revision + 1,
      mode: view.mode,
      state: state,
      capabilities: view.capabilities,
      unavailableCapabilities: view.unavailableCapabilities,
      conversation: view.conversation,
      execution: view.execution,
    );

SessionView _viewOf(_Stage stage, String sessionId) =>
    stage.state.sessions.firstWhere((s) => s.id == sessionId).view!;

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

/// Fa compiere qualche giro al ciclo di eventi vero e poi svuota quello finto.
///
/// Serve dopo una chiusura del canale: `StreamController.cancel()` e `close()`
/// completano con un future condiviso creato fuori dalla zona del tempo finto,
/// quindi la continuazione di chi li attende (lo store che chiude il
/// trasporto, `FixtureTransport.close()`) riparte soltanto con un giro vero.
Future<void> _turnEventLoop(WidgetTester tester, {int turns = 3}) async {
  for (var i = 0; i < turns; i++) {
    await tester.runAsync<void>(
      () => Future<void>.delayed(const Duration(milliseconds: 1)),
    );
    await tester.pump();
  }
}

Future<void> _until(
  WidgetTester tester,
  bool Function() ready, {
  required String because,
}) async {
  for (var i = 0; i < 400; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (ready()) return;
  }
  fail('non raggiunto: $because');
}

bool _shows(String text) => find.text(text).evaluate().isNotEmpty;

bool _showsPart(String text) =>
    find.textContaining(text, findRichText: true).evaluate().isNotEmpty;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await _settle(tester);
}

/// Tieni premuto il tasto di conferma: la pressione resta attiva finché non
/// si chiama [TestGesture.up].
Future<TestGesture> _press(
  WidgetTester tester,
  String label, {
  Duration held = const Duration(milliseconds: 950),
}) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pump();
  final gesture = await tester.startGesture(tester.getCenter(target));
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(held);
  return gesture;
}

Future<void> _release(WidgetTester tester, TestGesture gesture) async {
  await gesture.up();
  await _settle(tester);
}

// ---- Home -------------------------------------------------------------------

/// Monte l'app sulla finestra di [stage] sopra l'hub sintetico visto come
/// canale reale: nome del computer, grant del `welcome` e gate biometrico
/// come in produzione.
Future<_Home> _openHome(
  WidgetTester tester,
  _Stage stage, {
  ScenarioHub? hub,
  TotumTransport? transport,
  DeviceUnlock? unlock,
  bool bindChannel = true,
  bool animations = false,
  void Function(_StageChannel channel)? tune,
  DictationEngine? dictation,
  VoicePlatform? voicePlatform,
  NotificationCenter? notifications,
  List<Override> extraOverrides = const <Override>[],
  ConnectionLifecycleState expected = ConnectionLifecycleState.streaming,
}) async {
  final scenario = hub ?? ScenarioHub();
  stage.keep(scenario.transport);
  final channel = _StageChannel(
    FixtureChannel(scenario.transport, controllerId: _controllerId),
  );
  tune?.call(channel);
  await stage.pumpApp(
    tester,
    home: _mobileHome,
    overrides: <Override>[
      if (bindChannel)
        totumTransportProvider.overrideWithValue(transport ?? channel),
      deviceUnlockProvider.overrideWithValue(unlock ?? _gate()),
      // Le notifiche passano da un centro finto: il plugin non c'è in prova.
      notificationCenterProvider.overrideWithValue(
        notifications ?? FakeNotificationCenter(),
      ),
      // La dettatura, quando la ripresa la usa: un motore finto e le lingue
      // di una finestra di prova. Il canale nativo non esiste in prova.
      if (dictation != null)
        dictationEngineProvider.overrideWithValue(dictation),
      voicePlatformProvider.overrideWithValue(
        voicePlatform ?? FakeVoicePlatform(),
      ),
      ...extraOverrides,
    ],
    animations: animations,
  );
  await _until(
    tester,
    () => stage.state.connectionState == expected,
    because: 'canale in ${expected.name}',
  );
  await _settle(tester);
  return _Home(scenario, channel);
}

/// Primo avvio o identità persa: la custodia locale al posto dell'archivio di
/// piattaforma e il canale vero, che non trova nulla di collegabile.
Future<void> _openWithoutHub(
  WidgetTester tester,
  _Stage stage, {
  Map<String, String> stored = const <String, String>{},
}) async {
  await stage.pumpApp(
    tester,
    home: _mobileHome,
    overrides: <Override>[_withRecords(stored)],
  );
  await _until(
    tester,
    () => stage.state.hubMissing,
    because: 'nessun computer associato',
  );
  await _settle(tester);
}

/// Sulla Cover, portati alla sessione [position]-esima con «Successiva».
Future<void> _openAt(
  WidgetTester tester,
  _Stage stage,
  int position, {
  bool animations = false,
  DictationEngine? dictation,
}) async {
  await _openHome(
    tester,
    stage,
    animations: animations,
    dictation: dictation,
  );
  for (var i = 0; i < position; i++) {
    await _tap(tester, find.bySemanticsLabel(_l10n.semanticNext));
  }
}

// ---- Benvenuto --------------------------------------------------------------

/// Prima esecuzione: custodia vuota, il canale vero non trova nulla.
Future<void> _welcome(WidgetTester tester, _Stage stage) =>
    _openWithoutHub(tester, stage);

Future<void> _welcomeSettings(WidgetTester tester, _Stage stage) async {
  await _openWithoutHub(tester, stage);
  await _tap(tester, find.bySemanticsLabel(_l10n.semanticSettings));
}

/// Identità del telefono perduta con un computer ancora associato: non è la
/// prima esecuzione e la schermata lo dice.
Future<void> _identityLostHome(WidgetTester tester, _Stage stage) =>
    _openWithoutHub(tester, stage, stored: _lostIdentityRecords);

// ---- Pairing ----------------------------------------------------------------

_Pairing _pairing({
  bool manual = false,
  bool autoConfirm = false,
  bool refuseFirstConfirm = false,
  bool gated = false,
  Map<String, String> stored = const <String, String>{},
  int Function()? clock,
}) {
  final hub = manual
      ? SimulatedPairingHub.manual(
          pairingId: _pairingId,
          longCode: _longCode,
          salt: _salt,
          expiresAtMs: _expiresAt,
          address: _address,
          hubName: 'Mac di casa',
          autoConfirm: autoConfirm,
        )
      : SimulatedPairingHub.qr(
          pairingId: _pairingId,
          longCode: _longCode,
          salt: _salt,
          expiresAtMs: _expiresAt,
          hubName: 'Mac di casa',
          addresses: const <String>[_address],
          autoConfirm: autoConfirm,
          refuseFirstConfirm: refuseFirstConfirm,
        );
  return _Pairing(
    hub: hub,
    repository: _repositoryOn(FakeSecureRecords()..values.addAll(stored)),
    link: _GatedPairingLink(hub, gated: gated),
    clock: clock ?? () => _now,
  );
}

Future<_Pairing> _openPairing(
  WidgetTester tester,
  _Stage stage, {
  _Pairing? rig,
  PairingLinkFactory? linkFactory,
  String? qrText,
  int failNextContact = 0,
  Duration? contactBudget,
}) async {
  final pairing = rig ?? _pairing();
  // Il canale dopo il pairing rilegga l'associazione dalla stessa custodia
  // della cerimonia, come in produzione; può anche non rispondere.
  final channel = CustodyChannel(pairing.repository)
    ..failNext = failNextContact;
  await stage.pumpApp(
    tester,
    home: PairingScreen(
      repository: pairing.repository,
      clock: pairing.clock,
      random: Random(11),
      linkFactory: linkFactory ?? (_) => pairing.link,
      scannerBuilder: (context, onDetect) => _CameraStandIn(
        onCapture: () => onDetect(qrText ?? pairing.hub.qrText),
      ),
    ),
    overrides: <Override>[
      channelRepositoryProvider.overrideWithValue(pairing.repository),
      totumTransportProvider.overrideWithValue(channel),
      if (contactBudget != null)
        firstContactBudgetProvider.overrideWithValue(contactBudget),
    ],
  );
  await _settle(tester);
  return pairing;
}

Future<void> _scan(WidgetTester tester) async {
  await _tap(tester, find.text(_l10n.pairingScanQr));
  await _tap(tester, find.byKey(_cameraKey));
}

Future<void> _typeManualCode(WidgetTester tester, _Pairing pairing) async {
  await _tap(tester, find.text(_l10n.pairingEnterShortCode));
  await tester.enterText(
    find.byKey(const Key('pairing-address-input')),
    _address,
  );
  await tester.enterText(
    find.byKey(const Key('pairing-code-input')),
    pairing.hub.shortCode,
  );
  await tester.pump();
}

Future<_Pairing> _scanToCode(
  WidgetTester tester,
  _Stage stage, {
  _Pairing? rig,
}) async {
  final pairing = await _openPairing(tester, stage, rig: rig);
  await _scan(tester);
  await _until(
    tester,
    () => find.byKey(const Key('pairing-code')).evaluate().isNotEmpty,
    because: 'codice di verifica',
  );
  await _settle(tester);
  return pairing;
}

Future<void> _pairingChoice(WidgetTester tester, _Stage stage) =>
    _openPairing(tester, stage);

Future<void> _pairingScanning(WidgetTester tester, _Stage stage) async {
  await _openPairing(tester, stage);
  await _tap(tester, find.text(_l10n.pairingScanQr));
}

Future<void> _pairingManualEmpty(WidgetTester tester, _Stage stage) async {
  await _openPairing(tester, stage, rig: _pairing(manual: true));
  await _tap(tester, find.text(_l10n.pairingEnterShortCode));
}

Future<void> _pairingManualTyped(WidgetTester tester, _Stage stage) async {
  final pairing = await _openPairing(
    tester,
    stage,
    rig: _pairing(manual: true),
  );
  await _typeManualCode(tester, pairing);
  await stage.showKeyboard(tester);
  await _settle(tester);
}

Future<void> _pairingSending(WidgetTester tester, _Stage stage) async {
  final pairing = await _openPairing(tester, stage, rig: _pairing(gated: true));
  await _scan(tester);
  await _until(
    tester,
    () => _shows(_l10n.pairingSendingRequest),
    because: 'invio della richiesta',
  );
  await _settle(tester);
  stage.beforeUnmount(() async => pairing.link.release());
}

Future<void> _pairingVerifying(WidgetTester tester, _Stage stage) async {
  final pairing = await _openPairing(tester, stage, rig: _pairing(gated: true));
  await _scan(tester);
  await _until(
    tester,
    () => _shows(_l10n.pairingSendingRequest),
    because: 'invio della richiesta',
  );
  pairing.link.passOne();
  await _until(
    tester,
    () => _shows(_l10n.pairingVerifyingComputer),
    because: 'verifica del computer',
  );
  await _settle(tester);
  stage.beforeUnmount(() async => pairing.link.release());
}

Future<void> _pairingCode(WidgetTester tester, _Stage stage) =>
    _scanToCode(tester, stage);

Future<void> _pairingManualCode(WidgetTester tester, _Stage stage) async {
  final pairing = await _openPairing(
    tester,
    stage,
    rig: _pairing(manual: true),
  );
  await _typeManualCode(tester, pairing);
  await _tap(tester, find.text(_l10n.pairingStart));
  await _until(
    tester,
    () => find.byKey(const Key('pairing-code')).evaluate().isNotEmpty,
    because: 'codice di verifica',
  );
  await _settle(tester);
}

Future<void> _pairingRefusedAttempt(WidgetTester tester, _Stage stage) async {
  await _scanToCode(tester, stage, rig: _pairing(refuseFirstConfirm: true));
  await _until(
    tester,
    () => _shows(_l10n.pairingAttemptsUsed(1, 5)),
    because: 'tentativo rifiutato',
  );
  await _settle(tester);
}

/// L'esito confermato e il computer che accetta subito il canale: «Collegato
/// a …», e da lì si passa alla lista delle sessioni.
Future<void> _pairingSucceeded(WidgetTester tester, _Stage stage) async {
  final pairing = await _scanToCode(tester, stage);
  pairing.hub.confirm();
  await _until(
    tester,
    () => _showsPart(_l10n.pairingConnectedTo(pairing.hub.hubName)),
    because: 'primo contatto col computer',
  );
  await _settle(tester);
}

/// L'esito confermato, e il computer che non accetta il canale: «Associato,
/// in attesa di conferma dal computer…» con l'indicatore.
Future<void> _pairingWaitingForComputer(
  WidgetTester tester,
  _Stage stage,
) async {
  final pairing = await _openPairing(tester, stage, failNextContact: 1);
  await _scanToCodeMounted(tester, pairing);
  await _until(
    tester,
    () => find.byKey(const Key('pairing.waiting')).evaluate().isNotEmpty,
    because: 'in attesa del computer',
  );
  await _settle(tester);
}

/// Come `_scanToCode`, sulla schermata già montata da `_openPairing` (che
/// qui porta un canale che non risponde).
Future<void> _scanToCodeMounted(WidgetTester tester, _Pairing pairing) async {
  await _scan(tester);
  await _until(
    tester,
    () => find.byKey(const Key('pairing-code')).evaluate().isNotEmpty,
    because: 'codice di verifica',
  );
  await _settle(tester);
  pairing.hub.confirm();
}

/// Il computer non ha accettato il canale entro il tempo: lo si dice, con
/// «Riprova» (qui il tempo è accorciato per la ripresa).
Future<void> _pairingComputerSilent(
  WidgetTester tester,
  _Stage stage,
) async {
  final pairing = await _openPairing(
    tester,
    stage,
    failNextContact: 1,
    contactBudget: const Duration(milliseconds: 300),
  );
  await _scanToCodeMounted(tester, pairing);
  await _until(
    tester,
    () => find.byKey(const Key('pairing.contact-failed')).evaluate().isNotEmpty,
    because: 'tempo scaduto senza risposta',
  );
  await _settle(tester);
}

Future<void> _pairingCancelled(WidgetTester tester, _Stage stage) async {
  final pairing = await _scanToCode(tester, stage);
  pairing.hub.cancel();
  await _until(
    tester,
    () => _showsPart(_l10n.pairingCancelled),
    because: 'annullamento dal computer',
  );
  await _settle(tester);
}

Future<void> _pairingExpired(WidgetTester tester, _Stage stage) async {
  var now = _now;
  await _scanToCode(tester, stage, rig: _pairing(clock: () => now));
  // L'orologio passa la scadenza della finestra; il timer del runner scatta
  // dopo i 60 secondi per cui era stato armato.
  now = _expiresAt + 1;
  await tester.pump(const Duration(seconds: 61));
  await _until(
    tester,
    () => _showsPart(_l10n.pairingExpired),
    because: 'finestra scaduta',
  );
  await _settle(tester);
}

Future<void> _pairingInvalidQr(WidgetTester tester, _Stage stage) async {
  await _openPairing(tester, stage, qrText: 'totum://pair/2?id=$_pairingId');
  await _scan(tester);
  await _until(
    tester,
    () => _showsPart(_l10n.pairingInvalidQr),
    because: 'QR rifiutato',
  );
  await _settle(tester);
}

Future<void> _pairingUnreachable(WidgetTester tester, _Stage stage) async {
  final pairing = await _openPairing(
    tester,
    stage,
    rig: _pairing(manual: true),
    linkFactory: (_) => _UnreachableLink(),
  );
  await _typeManualCode(tester, pairing);
  await _tap(tester, find.text(_l10n.pairingStart));
  await _until(
    tester,
    () => _showsPart(_l10n.pairingUnreachable),
    because: 'computer non raggiungibile',
  );
  await _settle(tester);
}

Future<void> _pairingIdentityLost(WidgetTester tester, _Stage stage) async {
  await _openPairing(
    tester,
    stage,
    rig: _pairing(stored: _lostIdentityRecords),
  );
  await _scan(tester);
  await _until(
    tester,
    () => _showsPart(_l10n.identityLostTitle),
    because: 'identità persa',
  );
  await _settle(tester);
}

/// La conferma esplicita prima di rimuovere l'associazione precedente.
Future<void> _pairingIdentityLostConfirm(WidgetTester tester, _Stage stage) async {
  await _pairingIdentityLost(tester, stage);
  await _tap(tester, find.byKey(const Key('pairing.repair')));
}

// ---- Connessione ------------------------------------------------------------

Future<void> _connecting(WidgetTester tester, _Stage stage) => _openHome(
      tester,
      stage,
      transport: _NeverConnects(),
      expected: ConnectionLifecycleState.connecting,
    );

Future<void> _syncingSnapshot(WidgetTester tester, _Stage stage) async {
  await _openHome(
    tester,
    stage,
    hub: ScenarioHub(snapshotChunkSize: 1),
    tune: (channel) => channel.holdAfter(3),
    expected: ConnectionLifecycleState.syncingSnapshot,
  );
  await _until(
    tester,
    () => stage.state.sessions.length == 2,
    because: 'prima parte dello snapshot',
  );
  await _settle(tester);
}

/// La rete cade durante lo stream e non torna: l'elenco resta, attenuato, con
/// l'età dei dati e le decisioni sospese.
Future<void> _connectionLost(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage);
  home.channel.drop();
  await _settle(tester);
  await _turnEventLoop(tester);
  await _until(
    tester,
    () => stage.state.connectionState == ConnectionLifecycleState.reconnecting,
    because: 'riconnessione',
  );
  await _settle(tester);
}

/// Come sopra, poi il tocco sulla richiesta: i tasti di decisione sono
/// spenti, con il motivo, finché lo stream non torna.
Future<void> _connectionLostDecision(WidgetTester tester, _Stage stage) async {
  await _connectionLost(tester, stage);
  await _tap(tester, find.text(_firstRequest));
}

Future<void> _reconnecting(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage);
  home.channel.holdFromNow();
  home.channel.interrupt();
  await _settle(tester);
  await _turnEventLoop(tester);
  await _until(
    tester,
    () => stage.state.connectionState == ConnectionLifecycleState.connecting,
    because: 'riapertura dello stream dopo il backoff',
  );
  await _settle(tester);
}

Future<void> _hubUnreachable(WidgetTester tester, _Stage stage) => _openHome(
      tester,
      stage,
      transport: _AlwaysFails(
        const ChannelTransportException(
          ChannelCloseReason.connectionFailed,
          'nessun indirizzo raggiungibile',
        ),
      ),
      expected: ConnectionLifecycleState.reconnecting,
    );

Future<void> _channelClosed(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage);
  home.hub.transport.emitRawDocument(<String, Object?>{
    'schemaVersion': 1,
    'surface': 'controller',
    'version': <String, Object?>{'major': 1, 'minor': 0},
    'id': 'hub.gallery.sconosciuto',
    'type': 'unTipoCheIlClientNonConosce',
  });
  await _settle(tester);
  await _turnEventLoop(tester);
  await _until(
    tester,
    () => stage.state.connectionState == ConnectionLifecycleState.disconnected,
    because: 'documento illeggibile',
  );
  await _settle(tester);
}

Future<void> _revoked(WidgetTester tester, _Stage stage) => _openHome(
      tester,
      stage,
      transport: _AlwaysFails(
        const ChannelTransportException(
          ChannelCloseReason.revoked,
          'controller revocato',
        ),
      ),
      expected: ConnectionLifecycleState.revoked,
    );

Future<void> _pinMismatch(WidgetTester tester, _Stage stage) => _openHome(
      tester,
      stage,
      transport: _AlwaysFails(
        const ChannelTransportException(
          ChannelCloseReason.pinMismatch,
          'il certificato dell\'hub non coincide con il pin',
        ),
      ),
      expected: ConnectionLifecycleState.pinMismatch,
    );

Future<void> _unsupportedProtocol(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage);
  home.hub.transport.emitRawDocument(<String, Object?>{
    'schemaVersion': 1,
    'surface': 'controller',
    'version': <String, Object?>{'major': 2, 'minor': 0},
    'id': 'hub.gallery.futuro',
    'type': 'streamDelivery',
    'seq': 1,
    'cursor': 'c1.g1.s13',
    'message': <String, Object?>{},
  });
  await _settle(tester);
  await _turnEventLoop(tester);
  await _until(
    tester,
    () =>
        stage.state.connectionState ==
        ConnectionLifecycleState.unsupportedProtocol,
    because: 'protocollo non supportato',
  );
  await _settle(tester);
}

/// Grant ridotti dall'amministrazione locale: la classe massima scende a
/// `medium`, dunque una richiesta `high` non si decide più da questo telefono.
const ControllerGrantConfig _reducedGrants = ControllerGrantConfig(
  destinations: <String>{'hub'},
  allowedKinds: <RequestKind>{RequestKind.approval, RequestKind.input},
  maxClass: RiskClass.medium,
);

/// L'amministrazione cambia i grant mentre lo stream è aperto. Sul canale
/// reale `resyncRequired(grantsChanged)` chiude e riapre il canale (nuovo
/// `welcome`): per la durata della chiusura lo store è `resyncing`.
Future<_Home> _resync(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage);
  home.hub.updateGrants(_reducedGrants);
  await _until(
    tester,
    () => stage.state.connectionState == ConnectionLifecycleState.resyncing,
    because: 'risincronizzazione',
  );
  await _settle(tester);
  return home;
}

Future<void> _resyncing(WidgetTester tester, _Stage stage) =>
    _resync(tester, stage);

Future<void> _afterResyncHighRisk(WidgetTester tester, _Stage stage) async {
  await _afterResync(tester, stage);
  await _tap(
    tester,
    find.text('Reload production reverse proxy configuration'),
  );
}

Future<void> _afterResync(WidgetTester tester, _Stage stage) async {
  await _resync(tester, stage);
  // Il canale si riapre e arriva lo snapshot con i grant nuovi.
  await _turnEventLoop(tester);
  await _until(
    tester,
    () => stage.state.connectionState == ConnectionLifecycleState.streaming,
    because: 'stream riaperto',
  );
  await _settle(tester);
}

// ---- Accesso non concesso ---------------------------------------------------

/// Telefono appena associato a un computer che ha ancora il daemon precedente:
/// il `welcome` arriva con grant vuoti e la home lo dice in una riga sobria,
/// senza comandi.
Future<void> _accessNotGranted(WidgetTester tester, _Stage stage) => _openHome(
      tester,
      stage,
      hub: ScenarioHub(grants: ControllerGrantConfig.none),
    );

// ---- Home Full --------------------------------------------------------------

const String _firstRequest = 'Run the project test suite';

Future<void> _homeSessions(WidgetTester tester, _Stage stage) =>
    _openHome(tester, stage);

Future<void> _homeBottom(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  await tester.ensureVisible(find.text(_l10n.taskStateUnverifiable));
  await _settle(tester);
}

Future<void> _homeExpanded(
  WidgetTester tester,
  _Stage stage,
  String row,
) async {
  await _openHome(tester, stage);
  await _tap(tester, find.text(row));
}

Future<void> _homeExpandedFirst(WidgetTester tester, _Stage stage) =>
    _homeExpanded(tester, stage, _firstRequest);

Future<void> _homeExpandedHigh(WidgetTester tester, _Stage stage) =>
    _homeExpanded(
      tester,
      stage,
      'Reload production reverse proxy configuration',
    );

Future<void> _homeExpandedReadOnly(WidgetTester tester, _Stage stage) =>
    _homeExpanded(tester, stage, 'Write generated API reference files');

Future<void> _homeExpandedError(WidgetTester tester, _Stage stage) =>
    _homeExpanded(tester, stage, _l10n.taskAgentReportedError);

Future<void> _homeInlineComposer(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  await _tap(
    tester,
    find.text('Use a modal sheet or a dedicated settings screen?'),
  );
  await tester.enterText(find.byType(TextField).first, 'Usa una schermata dedicata.');
  await stage.showKeyboard(tester);
  // Con la tastiera la lista è bassa: la riga si porta in cima.
  await tester.ensureVisible(
    find.text('Use a modal sheet or a dedicated settings screen?'),
  );
  await _settle(tester);
}

Future<void> _homeFilters(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  await _tap(
    tester,
    find.byKey(const Key('home.filters')),
  );
}

Future<void> _homeFilterActive(WidgetTester tester, _Stage stage) async {
  await _homeFilters(tester, stage);
  await _tap(
    tester,
    find.byKey(const Key('filters.phase.waiting')),
  );
}

Future<void> _homeFilterActiveClosed(WidgetTester tester, _Stage stage) async {
  await _homeFilterActive(tester, stage);
  await _tap(
    tester,
    find.byKey(const Key('filters.show')),
  );
}

Future<void> _homeFilterEmpty(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage);
  await _tap(
    tester,
    find.byKey(const Key('home.filters')),
  );
  await _tap(
    tester,
    find.byKey(const Key('filters.phase.stopped')),
  );
  home.hub.publishSession(
    _movingTo(_viewOf(stage, 'totum.session.6'), ProtocolSessionState.working),
  );
  await _until(
    tester,
    () => stage.state.visible.isEmpty,
    because: 'la lista sotto il filtro si svuota',
  );
  await _settle(tester);
}

Future<void> _homeNoSessions(WidgetTester tester, _Stage stage) => _openHome(
      tester,
      stage,
      hub: ScenarioHub(journal: const <ProtocolMessage>[]),
    );

// ---- Cover ------------------------------------------------------------------

Future<void> _coverRequest(WidgetTester tester, _Stage stage) =>
    _openHome(tester, stage);

Future<void> _coverWorking(WidgetTester tester, _Stage stage) =>
    _openAt(tester, stage, 5);

Future<void> _coverFilters(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  await _tap(
    tester,
    find.byKey(const Key('home.filters')),
  );
}

Future<void> _coverConnectionLost(WidgetTester tester, _Stage stage) =>
    _connectionLost(tester, stage);

Future<void> _coverRevoked(WidgetTester tester, _Stage stage) =>
    _revoked(tester, stage);

/// Dalla Cover, «Rispondi» apre il foglio voce compatto e il telefono ascolta.
Future<void> _coverVoiceListening(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openAt(tester, stage, 4, dictation: voice);
  await _tap(tester, find.byKey(const Key('cover.reply')));
  await _voiceSays(voice, tester, stage);
}

/// Come sopra, l'ascolto è finito: il testo si corregge e si invia.
Future<void> _coverVoiceReady(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openAt(tester, stage, 4, dictation: voice);
  await _tap(tester, find.byKey(const Key('cover.reply')));
  await _voiceSays(voice, tester, stage);
  await _voiceFinishes(voice, tester, stage);
}

/// Sulla Cover, «Parla» detta l'istruzione di una nuova attività con l'agente
/// della carta (telefono che può avviare sessioni).
Future<void> _coverTalk(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  final home = await _openHome(
    tester,
    stage,
    hub: ScenarioHub.sessionStart(journal: const <ProtocolMessage>[]),
    dictation: voice,
  );
  home.hub.publishSession(
    _movingTo(
      const SessionView(
        sessionId: 'totum.session.cover.working',
        productId: 'gemini-cli',
        projectId: 'prj.5e1d9c4b7a3028f6',
        revision: 0,
        mode: SessionMode.managed,
        state: ProtocolSessionState.working,
        capabilities: <String>['readStatus'],
      ),
      ProtocolSessionState.working,
    ),
  );
  await _until(
    tester,
    () => stage.state.sessions.any((s) => s.id == 'totum.session.cover.working'),
    because: 'sessione in lavorazione sulla Cover',
  );
  await _settle(tester);
  await _tap(tester, find.byKey(const Key('cover.talk')));
  await _until(
    tester,
    () => stage.state.projects.status == ProjectCatalogStatus.ready,
    because: 'elenco dei progetti',
  );
  await _voiceSays(voice, tester, stage);
}

// ---- Flex -------------------------------------------------------------------

Future<void> _flex(WidgetTester tester, _Stage stage) =>
    _openHome(tester, stage);

Future<void> _flexDetail(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  await _tap(
    tester,
    find
        .descendant(
          of: find.byKey(const Key('flex.top')),
          matching: find.byType(InkWell),
        )
        .first,
  );
}

Future<void> _flexFilters(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  await _tap(
    tester,
    find.byKey(const Key('home.filters')),
  );
}

Future<void> _flexConnectionLost(WidgetTester tester, _Stage stage) =>
    _connectionLost(tester, stage);

/// Con la piega, il foglio voce dal microfono del dock.
Future<void> _flexVoiceListening(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _voiceSays(voice, tester, stage);
}

// ---- Dettaglio, conferma e ricevute -----------------------------------------

Future<void> _detailActivity(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  stage.notifier.setSheet(const DetailSheet('totum.session.2'));
  await _settle(tester);
}

Future<void> _detailInfo(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  stage.notifier.setSheet(const DetailSheet('totum.session.2'));
  await _settle(tester);
  await _tap(tester, find.byKey(const Key('detail.tab.info')));
}

Future<void> _detailTechnical(WidgetTester tester, _Stage stage) async {
  await _detailInfo(tester, stage);
  await _tap(tester, find.byKey(const Key('technical.toggle')));
}

Future<void> _detailComposer(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  stage.notifier.setSheet(const DetailSheet('totum.session.3'));
  await _settle(tester);
  await tester.enterText(find.byKey(const Key('detail.reply')), 'Usa una schermata dedicata.');
  await stage.showKeyboard(tester);
  await _settle(tester);
}

/// Decide la prima richiesta (rischio medio, nessuna conferma) con l'esito
/// dell'hub fissato da [behavior].
Future<void> _decideFirstRequest(
  WidgetTester tester,
  _Stage stage, {
  SimulatedReceiptBehavior? behavior,
}) async {
  final home = await _openHome(tester, stage);
  if (behavior != null) home.hub.transport.nextCommandBehavior = behavior;
  await _tap(tester, find.text(_firstRequest));
  await _tap(tester, find.text(_l10n.actionApprove));
}

Future<void> _detailAfterDecision(WidgetTester tester, _Stage stage) async {
  await _decideFirstRequest(tester, stage);
  await _until(
    tester,
    () =>
        _viewOf(stage, 'totum.session.1').state == ProtocolSessionState.working,
    because: 'decisione applicata dal runtime',
  );
  await _settle(tester);
  // La sessione non chiede più nulla: il tocco apre il dettaglio.
  await _tap(tester, find.text(_firstRequest));
}

Future<void> _receipt(
  WidgetTester tester,
  _Stage stage,
  SimulatedReceiptBehavior behavior,
) async {
  await _decideFirstRequest(tester, stage, behavior: behavior);
  await _until(
    tester,
    () =>
        stage.state.sessions
            .firstWhere((s) => s.id == 'totum.session.1')
            .lastCommandNotice !=
        null,
    because: 'ricevuta dell\'hub',
  );
  await _settle(tester);
  // La richiesta è ancora aperta: il tocco riapre la riga e mostra la ricevuta.
  await _tap(tester, find.text(_firstRequest));
}

Future<void> _receiptRejected(WidgetTester tester, _Stage stage) =>
    _receipt(tester, stage, SimulatedReceiptBehavior.permissionDenied);

Future<void> _receiptUnknown(WidgetTester tester, _Stage stage) =>
    _receipt(tester, stage, SimulatedReceiptBehavior.outcomeUnknown);

Future<void> _receiptAlreadyResolved(WidgetTester tester, _Stage stage) =>
    _receipt(tester, stage, SimulatedReceiptBehavior.alreadyResolved);

Future<void> _confirmHighRisk(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  stage.notifier.setSheet(const ConfirmSheet('totum.session.2'));
  await _settle(tester);
}

Future<void> _confirmHighRiskHolding(WidgetTester tester, _Stage stage) async {
  await _confirmHighRisk(tester, stage);
  final gesture = await _press(
    tester,
    _l10n.holdToVerb(_l10n.verbApprove),
    held: const Duration(milliseconds: 450),
  );
  stage.beforeUnmount(() => gesture.up());
}

/// Richiesta ad alto rischio con classe riportata `high`, confermata con la
/// pressione prolungata, su un telefono senza biometria: l'hub non riceve
/// nulla e l'app dice perché.
Future<void> _biometricUnavailable(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage, unlock: _noBiometrics());
  _raiseRequest(
    home.hub,
    _viewOf(stage, 'totum.session.5'),
    action: 'Installare la dipendenza yaml@2.6 nel workspace',
    explanation:
        'Il runtime chiede il permesso di aggiornare le dipendenze del '
        'progetto.',
    risk: RiskClass.high,
  );
  await _until(
    tester,
    () =>
        _viewOf(stage, 'totum.session.5').state ==
        ProtocolSessionState.approval,
    because: 'richiesta ad alto rischio',
  );
  await _settle(tester);
  stage.notifier
    ..dismissToast()
    ..setSheet(const ConfirmSheet('totum.session.5'));
  await _settle(tester);
  await _release(
    tester,
    await _press(tester, _l10n.holdToVerb(_l10n.verbApprove)),
  );
  await _until(
    tester,
    () =>
        stage.state.toast?.text(_l10n).startsWith(
              _l10n.messageUnlockUnavailableTitle,
            ) ==
            true,
    because: 'sblocco non disponibile',
  );
  await _settle(tester);
  stage.notifier.setSheet(const DetailSheet('totum.session.5'));
  await _settle(tester);
}

Future<void> _biometricUnavailableDetail(
  WidgetTester tester,
  _Stage stage,
) async {
  await _biometricUnavailable(tester, stage);
  stage.notifier.setSheet(const DetailSheet('totum.session.5'));
  await _settle(tester);
}

// ---- Fogli ------------------------------------------------------------------

// ---- Dettatura ----------------------------------------------------------------
//
// Il foglio voce è quello vero, guidato da un motore finto: ascolta quando la
// ripresa glielo chiede e dice ciò che la ripresa decide.

/// Il motore finto di una ripresa.
FakeDictationEngine _voice({bool onDevice = true}) =>
    FakeDictationEngine(onDevice: onDevice);

/// Il telefono sente: livello sonoro e un testo parziale che cresce.
Future<void> _voiceSays(FakeDictationEngine voice, WidgetTester tester, _Stage stage) async {
  await _until(
    tester,
    () => stage.dictation.phase == DictationPhase.listening,
    because: 'telefono in ascolto',
  );
  voice.emitPartial('Usa una schermata');
  await _settle(tester);
}

/// L'ascolto finisce con un testo finale: si passa alla modifica.
Future<void> _voiceFinishes(FakeDictationEngine voice, WidgetTester tester, _Stage stage) async {
  voice.emitFinal('Usa una schermata dedicata.');
  await _settle(tester);
  expect(
    stage.dictation.phase,
    DictationPhase.edit,
    reason: 'il testo è pronto da correggere',
  );
}

/// Dal microfono del dock: il foglio voce in ascolto, testo che cresce e
/// forma d'onda guidata dal livello del telefono.
Future<void> _voiceListening(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _voiceSays(voice, tester, stage);
}

/// Come sopra, l'ascolto è finito: testo riconosciuto, «Ridetta» e invio.
Future<void> _voiceEdit(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _voiceSays(voice, tester, stage);
  await _voiceFinishes(voice, tester, stage);
}

/// Il servizio vocale non risponde: resta il testo sentito e si può riprovare.
Future<void> _voiceNetworkError(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _voiceSays(voice, tester, stage);
  voice.fail(
    const DictationFailure(DictationFailureKind.network, code: 'error_network'),
  );
  await _settle(tester);
}

/// Permesso negato: perché, «Apri impostazioni», «Riprova» e la tastiera.
Future<void> _voicePermissionDenied(WidgetTester tester, _Stage stage) async {
  final voice = _voice()
    ..availability = const DictationAvailability.unavailable(
      DictationUnavailableReason.permissionDenied,
    );
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _until(
    tester,
    () => stage.dictation.phase == DictationPhase.blocked,
    because: 'permesso negato',
  );
  await _settle(tester);
}

/// Telefono senza riconoscimento vocale: niente impostazioni, resta la tastiera.
Future<void> _voiceNoService(WidgetTester tester, _Stage stage) async {
  final voice = _voice()
    ..availability = const DictationAvailability.unavailable(
      DictationUnavailableReason.speechServiceMissing,
    );
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _until(
    tester,
    () => stage.dictation.phase == DictationPhase.blocked,
    because: 'telefono senza servizio vocale',
  );
  await _settle(tester);
}

/// Il telefono non riconosce sul posto: riconoscitore standard e riga onesta.
Future<void> _voiceServiceNotice(WidgetTester tester, _Stage stage) async {
  final voice = _voice(onDevice: false);
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _voiceSays(voice, tester, stage);
}

/// Dalla dettatura al permesso negato, poi «Scrivi con la tastiera»: il
/// composer di testo, con la tastiera a schermo (inset simulato).
Future<void> _composer(WidgetTester tester, _Stage stage) async {
  await _voicePermissionDenied(tester, stage);
  await _tap(tester, find.bySemanticsLabel(_l10n.actionTypeWithKeyboard));
  await stage.showKeyboard(tester);
  await _settle(tester);
}

/// «Rispondi» senza alcuna sessione che aspetta una risposta: il foglio lo
/// dice e il microfono resta spento.
Future<void> _voiceEmpty(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openHome(
    tester,
    stage,
    hub: ScenarioHub(journal: const <ProtocolMessage>[]),
    dictation: voice,
  );
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _until(
    tester,
    () => stage.dictation.phase == DictationPhase.idle,
    because: 'nessuna destinazione',
  );
  await _settle(tester);
  expect(voice.listens, isEmpty);
}

/// Dalla dettatura all'invio di una risposta a rischio basso: il foglio
/// mostra l'esito con la ricevuta vera dell'hub.
Future<void> _voiceSent(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openHome(tester, stage, dictation: voice);
  await _tap(tester, find.bySemanticsLabel(_l10n.replyToSession));
  await _voiceSays(voice, tester, stage);
  await _voiceFinishes(voice, tester, stage);
  await _tap(tester, find.byKey(const Key('voice.send')));
  await _until(
    tester,
    () => stage.dictation.phase == DictationPhase.idle,
    because: 'risposta partita',
  );
  await _settle(tester);
}

/// Nel foglio «Nuova attività», tocco sul microfono: si detta l'istruzione
/// con agente e progetto già scelti (telefono che può avviare sessioni).
Future<void> _voiceNewTask(WidgetTester tester, _Stage stage) async {
  final voice = _voice();
  await _openHome(
    tester,
    stage,
    hub: ScenarioHub.sessionStart(),
    dictation: voice,
  );
  await _tap(tester, find.bySemanticsLabel(_l10n.semanticNewTask));
  await _until(
    tester,
    () => stage.state.projects.status == ProjectCatalogStatus.ready,
    because: 'elenco dei progetti',
  );
  await _settle(tester);
  await _tap(tester, find.byKey(const Key('new-task.agent.gemini-cli')));
  await _tap(tester, find.byKey(const Key('new-task.dictate')));
  await _until(
    tester,
    () => stage.state.projects.status == ProjectCatalogStatus.ready,
    because: 'elenco dei progetti per il foglio voce',
  );
  await _voiceSays(voice, tester, stage);
}

Future<_Home> _openNewTask(
  WidgetTester tester,
  _Stage stage, {
  ScenarioHub? hub,
}) async {
  final home = await _openHome(
    tester,
    stage,
    hub: hub ?? ScenarioHub.sessionStart(),
  );
  await _tap(tester, find.bySemanticsLabel(_l10n.semanticNewTask));
  await _until(
    tester,
    () => stage.state.projects.status == ProjectCatalogStatus.ready,
    because: 'elenco dei progetti',
  );
  await _settle(tester);
  return home;
}

Future<void> _newTaskList(WidgetTester tester, _Stage stage) async {
  await _openNewTask(tester, stage);
  await tester.enterText(
    find.byKey(const Key('new-task.prompt')),
    'Spiega cosa cambia in questa branch.',
  );
  await stage.showKeyboard(tester);
  await _settle(tester);
}

Future<void> _newTaskNotGranted(WidgetTester tester, _Stage stage) async {
  // Il `local-test` del daemon non ha l'azione `startSession`.
  await _openNewTask(tester, stage, hub: ScenarioHub());
}

Future<void> _startConfirm(WidgetTester tester, _Stage stage) async {
  await _openNewTask(tester, stage);
  await tester.enterText(
    find.byKey(const Key('new-task.prompt')),
    'Spiega cosa cambia in questa branch.',
  );
  await stage.hideKeyboard(tester);
  await _settle(tester);
  await _tap(tester, find.byKey(const Key('new-task.start')));
}

Future<void> _settings(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  // In Full è il tasto dispositivi del dock; sulla Cover l'intestazione.
  await _tap(
    tester,
    find.bySemanticsLabel(
      RegExp('^${RegExp.escape(_l10n.semanticSettings)}'),
    ),
  );
}

Future<void> _settingsTechnical(WidgetTester tester, _Stage stage) async {
  await _settings(tester, stage);
  // Sta sotto la sezione della lingua, fuori dalla finestra bassa della Cover:
  // lo si porta in vista prima di toccarlo.
  await tester.ensureVisible(find.byKey(const Key('technical.toggle')));
  await _settle(tester);
  await _tap(tester, find.byKey(const Key('technical.toggle')));
  await tester.ensureVisible(find.byKey(const Key('technical.body')));
  await _settle(tester);
}

/// Dagli strumenti di sviluppo, la prova dello sblocco: l'esito compare nel
/// foglio, non più dietro di lui.
Future<void> _settingsDevUnlock(WidgetTester tester, _Stage stage) async {
  await _settings(tester, stage);
  // Sta in fondo al foglio, dopo le notifiche: lo si porta in vista.
  await tester.ensureVisible(find.byKey(const Key('dev.unlock')));
  await _settle(tester);
  await _tap(tester, find.byKey(const Key('dev.unlock')));
  // L'esito arriva dal canale di piattaforma: serve un giro vero.
  await _turnEventLoop(tester);
  await tester.ensureVisible(find.byKey(const Key('dev.unlock.result')));
  await _settle(tester);
}

/// Il tocco sul wordmark apre le stesse impostazioni del tasto dispositivi.
Future<void> _settingsFromWordmark(WidgetTester tester, _Stage stage) async {
  await _openHome(tester, stage);
  await _tap(tester, find.bySemanticsLabel(_l10n.semanticBrandSettings));
  await _until(
    tester,
    () => find.byKey(const Key('settings.computer')).evaluate().isNotEmpty,
    because: 'impostazioni',
  );
  await _settle(tester);
}

// ---- Notifiche: la sezione delle impostazioni --------------------------------
//
// Il centro notifiche è finto, come nelle prove: dice quale permesso ha il
// telefono e a quale sistema assomiglia. La custodia ha un computer associato,
// così la sezione parla del permesso e non del pairing.

/// Dalle impostazioni, la sezione «Notifiche» portata in vista.
Future<void> _settingsNotifications(
  WidgetTester tester,
  _Stage stage, {
  FakeNotificationCenter? phone,
}) async {
  await _openHome(
    tester,
    stage,
    notifications: phone ?? FakeNotificationCenter(),
    extraOverrides: <Override>[
      _withRecords(pairedRecords(computer: 'Mac di casa').values),
    ],
  );
  // In Full è il tasto dispositivi del dock; sulla Cover l'intestazione.
  await _tap(
    tester,
    find
        .bySemanticsLabel(RegExp('^${RegExp.escape(_l10n.semanticSettings)}'))
        .first,
  );
  await tester.ensureVisible(find.byKey(const Key('settings.notifications')));
  await _settle(tester);
}

/// Il telefono ha le notifiche spente per l'app: «Attiva le notifiche» e
/// «Apri impostazioni di sistema».
Future<void> _settingsNotificationsDenied(WidgetTester tester, _Stage stage) =>
    _settingsNotifications(
      tester,
      stage,
      phone: FakeNotificationCenter(
        permission: NotificationAuthorization.denied,
      ),
    );

/// Su iPhone, permesso mai chiesto: la riga onesta sul limite e «Attiva le
/// notifiche».
Future<void> _settingsNotificationsIos(WidgetTester tester, _Stage stage) =>
    _settingsNotifications(
      tester,
      stage,
      phone: FakeNotificationCenter(
        runtime: NotificationRuntime.ios,
        keepsConnectionAlive: false,
        permission: NotificationAuthorization.notDetermined,
      ),
    );

// ---- Banner di notifica -----------------------------------------------------

Future<void> _notificationBanner(WidgetTester tester, _Stage stage) async {
  final home = await _openHome(tester, stage);
  _raiseRequest(
    home.hub,
    _viewOf(stage, 'totum.session.5'),
    action: 'Installare la dipendenza yaml@2.6 nel workspace',
    explanation:
        'Il runtime chiede il permesso di aggiornare le dipendenze del '
        'progetto.',
  );
  await _until(tester, () => stage.state.toast != null, because: 'banner');
  await _settle(tester);
}

// ---- Indice degli stati -----------------------------------------------------
//
// L'ordine qui è l'ordine dei file: `NN-nome-vista-tema.png`.

List<_Shot> _shots() => const <_Shot>[
  // Benvenuto: la custodia è vuota e il canale vero non trova nulla.
  _Shot(
    'benvenuto',
    _View.full,
    _welcome,
    how:
        'Custodia vuota (`channelRepositoryProvider` su `FakeSecureRecords` '
        'vuoto) e canale vero: `unconfigured`, `hubMissing`. Il dock non '
        'c\'è: un solo tasto per associare il computer.',
  ),
  _Shot(
    'benvenuto-cover',
    _View.cover,
    _welcome,
    how: 'Come sopra sulla finestra 360×360: versione compatta.',
  ),
  _Shot(
    'benvenuto-flex',
    _View.flex,
    _welcome,
    how:
        'Come sopra con la piega orizzontale socchiusa: frase e passi sopra '
        'la cerniera, il tasto sotto.',
  ),
  _Shot(
    'benvenuto-impostazioni',
    _View.full,
    _welcomeSettings,
    how:
        'Dal benvenuto, tocco sull\'ingranaggio in alto a destra: tema e '
        'versione anche prima di associare un computer.',
  ),

  // Pairing.
  _Shot(
    'pairing-scelta-qr-o-codice',
    _View.pairing,
    _pairingChoice,
    how:
        '`PairingScreen` appena aperta dal benvenuto: scelta fra QR e codice '
        'breve.',
  ),
  _Shot(
    'pairing-scansione-qr',
    _View.pairing,
    _pairingScanning,
    how:
        'Tocco su «Scansiona il codice QR»: al posto della fotocamera un '
        'segnaposto (`scannerBuilder`).',
  ),
  _Shot(
    'pairing-codice-breve-vuoto',
    _View.pairing,
    _pairingManualEmpty,
    how: 'Tocco su «Inserisci il codice breve»: indirizzo e codice vuoti.',
  ),
  _Shot(
    'pairing-codice-breve-compilato',
    _View.pairing,
    _pairingManualTyped,
    how:
        'Percorso manuale con indirizzo e codice di sei cifre digitati, '
        'tastiera a schermo (inset simulato).',
  ),
  _Shot(
    'pairing-invio-richiesta',
    _View.pairing,
    _pairingSending,
    how:
        'Dopo il QR: `share` inviato, la risposta del computer trattenuta '
        '(`_GatedPairingLink`): stato `awaitingShareV`.',
  ),
  _Shot(
    'pairing-verifica-computer',
    _View.pairing,
    _pairingVerifying,
    how:
        'Come sopra, poi `shareV` lasciato passare e `verify` trattenuto: '
        'stato `awaitingVerify`.',
  ),
  _Shot(
    'pairing-codice-verifica-attesa-conferma',
    _View.pairing,
    _pairingCode,
    how:
        'Percorso QR con hub che non conferma da solo (`autoConfirm: '
        'false`): stato `awaitingConfirmed`, codice a schermo.',
  ),
  _Shot(
    'pairing-codice-breve-codice-verifica',
    _View.pairing,
    _pairingManualCode,
    how:
        'Percorso manuale fino al codice di verifica: il titolo è '
        'l\'indirizzo digitato, senza impronta.',
  ),
  _Shot(
    'pairing-tentativo-rifiutato',
    _View.pairing,
    _pairingRefusedAttempt,
    how:
        'Hub che rifiuta la prima conferma (`refuseFirstConfirm`): il '
        'client riprova e mostra «Tentativi usati: 1 di 5».',
  ),
  _Shot(
    'pairing-in-attesa-del-computer',
    _View.pairing,
    _pairingWaitingForComputer,
    how:
        'Esito confermato e computer che non accetta ancora il canale: '
        '«Associato, in attesa di conferma dal computer…» con l\'indicatore.',
  ),
  _Shot(
    'pairing-computer-non-risponde',
    _View.pairing,
    _pairingComputerSilent,
    how:
        'Il computer non ha accettato il canale entro il tempo (qui accorciato): '
        'lo si dice, l\'associazione è salva, «Riprova».',
  ),
  _Shot(
    'pairing-collegato',
    _View.pairing,
    _pairingSucceeded,
    how:
        'Conferma dal computer (`hub.confirm()`) dopo il codice, e il computer '
        'che accetta subito il canale (primo contatto): «Collegato a …», e da '
        'lì la schermata si chiude e lascia il posto alla lista delle sessioni.',
  ),
  _Shot(
    'pairing-annullato-dal-computer',
    _View.pairing,
    _pairingCancelled,
    how:
        'Il computer annulla (`hub.cancel()`) durante l\'attesa: stato '
        '`cancelled`.',
  ),
  _Shot(
    'pairing-scaduto',
    _View.pairing,
    _pairingExpired,
    how:
        'Orologio oltre la scadenza della finestra e scatto del timer '
        'del runner: stato `expired`.',
  ),
  _Shot(
    'pairing-qr-non-valido',
    _View.pairing,
    _pairingInvalidQr,
    how:
        'QR con versione non supportata: errore di avvio, nessuna '
        'cerimonia aperta.',
  ),
  _Shot(
    'pairing-computer-non-raggiungibile',
    _View.pairing,
    _pairingUnreachable,
    how:
        'Percorso manuale con collegamento che non si apre, come '
        '`Socket.connect` fallito: errore di avvio.',
  ),
  _Shot(
    'pairing-identita-persa',
    _View.pairing,
    _pairingIdentityLost,
    how:
        'Custodia con associazioni ma senza identità (pairing vero a cui '
        'si tolgono le chiavi): `initialize()` lancia `identityLost`, con '
        'l\'azione per rimuovere l\'associazione precedente.',
  ),
  _Shot(
    'pairing-identita-persa-conferma',
    _View.pairing,
    _pairingIdentityLostConfirm,
    how:
        'Come sopra, poi tocco su «Rimuovi e associa di nuovo»: la conferma '
        'esplicita prima di cancellare l\'associazione precedente.',
  ),

  // Ciclo di vita della connessione.
  _Shot(
    'connessione-in-corso-scheletro',
    _View.full,
    _connecting,
    how:
        'Canale il cui `connect()` non completa mai: righe scheletro al '
        'posto di una lista vuota, «Connessione…» nell\'intestazione.',
  ),
  _Shot(
    'sincronizzazione-snapshot-parziale',
    _View.full,
    _syncingSnapshot,
    how:
        'Snapshot a un evento per parte (`snapshotChunkSize: 1`) con i '
        'documenti trattenuti dopo il terzo: stato `syncingSnapshot` con '
        'lista incompleta e decisioni sospese.',
  ),
  _Shot(
    'riconnessione-dati-vecchi',
    _View.full,
    _connectionLost,
    how:
        'La rete cade durante lo stream e i collegamenti successivi '
        'falliscono: stato `reconnecting`, elenco attenuato con «Aggiornato '
        '… · riconnessione…» e «Riprova».',
  ),
  _Shot(
    'riconnessione-decisione-sospesa',
    _View.full,
    _connectionLostDecision,
    how:
        'Come sopra, poi tocco sulla prima richiesta: niente tasti di '
        'decisione, il motivo al loro posto.',
  ),
  _Shot(
    'riconnessione-riapertura-stream',
    _View.full,
    _reconnecting,
    how:
        'Caduta breve con la rete che torna e `streamResumed` trattenuto: '
        'dopo il backoff lo store è `connecting` con il cursore e la lista '
        'conservata.',
  ),
  _Shot(
    'hub-irraggiungibile',
    _View.full,
    _hubUnreachable,
    how:
        'Canale che fallisce sempre con `connectionFailed` fin dal primo '
        'collegamento: stato vuoto con il titolo, i consigli e «Riprova».',
  ),
  _Shot(
    'hub-irraggiungibile-cover',
    _View.cover,
    _hubUnreachable,
    how: 'Come sopra sulla finestra 360×360: versione compatta.',
  ),
  _Shot(
    'hub-irraggiungibile-flex',
    _View.flex,
    _hubUnreachable,
    how: 'Come sopra con la piega orizzontale socchiusa.',
  ),
  _Shot(
    'canale-chiuso-documento-illeggibile',
    _View.full,
    _channelClosed,
    how:
        'L\'hub invia un documento con tipo sconosciuto: il client '
        'chiude ed è `disconnected` con la lista vecchia attenuata.',
  ),
  _Shot(
    'controller-revocato',
    _View.full,
    _revoked,
    how:
        'Canale che chiude con `revoked` alla connessione: messaggio e '
        'tasto «Associa di nuovo».',
  ),
  _Shot(
    'controller-revocato-cover',
    _View.cover,
    _revoked,
    how: 'Come sopra sulla finestra 360×360.',
  ),
  _Shot(
    'computer-cambiato',
    _View.full,
    _pinMismatch,
    how: 'Canale che chiude con `pinMismatch` alla connessione.',
  ),
  _Shot(
    'protocollo-non-supportato',
    _View.full,
    _unsupportedProtocol,
    how:
        'L\'hub invia un documento con `version.major` 2: stato '
        '`unsupportedProtocol`, con l\'avviso da aggiornare sopra la lista.',
  ),
  _Shot(
    'risincronizzazione-in-corso',
    _View.full,
    _resyncing,
    how:
        'L\'amministrazione abbassa i grant mentre lo stream è aperto '
        '(`updateGrants`): `resyncRequired(grantsChanged)`, stato `resyncing` '
        'con le righe scheletro.',
  ),
  _Shot(
    'dopo-risincronizzazione',
    _View.full,
    _afterResync,
    how:
        'Come sopra, a canale riaperto con il nuovo `welcome`: stream '
        'attivo, avviso dei permessi aggiornati ancora visibile.',
  ),
  _Shot(
    'home-alto-rischio-dopo-grant-ridotti',
    _View.full,
    _afterResyncHighRisk,
    how:
        'Come sopra, poi tocco sulla richiesta `high`: con la classe massima '
        'scesa a `medium` non si decide più da questo telefono.',
  ),
  _Shot(
    'identita-persa',
    _View.full,
    _identityLostHome,
    how:
        'Custodia con associazioni ma senza identità: non è il benvenuto, '
        'dice che le chiavi sono perdute e offre «Associa di nuovo».',
  ),

  // Accesso non concesso.
  _Shot(
    'accesso-non-concesso',
    _View.full,
    _accessNotGranted,
    how:
        'Telefono appena associato a un computer col daemon precedente: il '
        '`welcome` porta grant vuoti e la home lo dice in una riga sobria, '
        'senza comandi né «Copia».',
  ),
  _Shot(
    'accesso-non-concesso-cover',
    _View.cover,
    _accessNotGranted,
    how: 'Come sopra sulla Cover: la riga sotto l\'intestazione.',
  ),
  _Shot(
    'accesso-non-concesso-flex',
    _View.flex,
    _accessNotGranted,
    how: 'Come sopra in Flex: la riga nella metà superiore, sopra la cerniera.',
  ),

  // Home Full.
  _Shot(
    'home-sessioni',
    _View.full,
    _homeSessions,
    how:
        'Journal predefinito di `ScenarioHub` (nove sessioni, quattro '
        'richieste) visto come canale con nome «Mac di casa»: tempo '
        'relativo al posto della revisione.',
  ),
  _Shot(
    'home-sessioni-in-fondo',
    _View.full,
    _homeBottom,
    how: 'Come sopra, lista scorsa fino all\'ultima sessione.',
  ),
  _Shot(
    'home-richiesta-espansa',
    _View.full,
    _homeExpandedFirst,
    how:
        'Tocco sulla riga di `totum.session.1` (approvazione, rischio '
        'medio): espansione inline con «Rifiuta», «Approva» e «Rischio '
        'medio».',
  ),
  _Shot(
    'home-richiesta-alto-rischio-espansa',
    _View.full,
    _homeExpandedHigh,
    how:
        'Tocco sulla riga di `totum.session.2` (classe `high` per '
        'policy): espansione con «Verifica», scudo e «Rischio alto».',
  ),
  _Shot(
    'home-risposta-espansa-composer',
    _View.full,
    _homeInlineComposer,
    how:
        'Tocco sulla riga di `totum.session.3` (input), risposta digitata, '
        'tastiera a schermo (inset simulato).',
  ),
  _Shot(
    'home-capability-assente-espansa',
    _View.full,
    _homeExpandedReadOnly,
    how:
        'Tocco sulla riga di `totum.session.4` (senza `decideApproval`): '
        'motivo chiuso al posto dei pulsanti.',
  ),
  _Shot(
    'home-errore-espanso',
    _View.full,
    _homeExpandedError,
    how: 'Tocco sulla riga di `totum.session.6` (stato `error`).',
  ),
  _Shot(
    'home-filtri-aperti',
    _View.full,
    _homeFilters,
    how:
        'Tocco sul filtro in alto a destra: contatori per stato, ciascuno '
        'con il nome dello stato.',
  ),
  _Shot(
    'home-filtro-autorizza-attivo',
    _View.full,
    _homeFilterActive,
    how: 'Filtri aperti e tocco su «Autorizza: 3 sessioni».',
  ),
  _Shot(
    'home-filtro-attivo-chiuso',
    _View.full,
    _homeFilterActiveClosed,
    how:
        'Come sopra, poi i filtri richiusi: resta il solo contatore '
        'attivo, con il nome.',
  ),
  _Shot(
    'home-filtro-attivo-lista-vuota',
    _View.full,
    _homeFilterEmpty,
    how:
        'Filtro «Errore» attivo, poi la sessione in errore passa a '
        '`working`: contatore a zero e lista vuota sotto il filtro.',
  ),
  _Shot(
    'home-zero-sessioni',
    _View.full,
    _homeNoSessions,
    how: 'Journal vuoto: connesso, senza sessioni.',
  ),

  // Cover.
  _Shot(
    'cover-richiesta',
    _View.cover,
    _coverRequest,
    how: 'Finestra 360×360: prima carta, approvazione a rischio medio.',
  ),
  _Shot(
    'cover-in-lavorazione',
    _View.cover,
    _coverWorking,
    how: 'Cinque tocchi su «Successiva»: la sessione in `working`.',
  ),
  _Shot(
    'cover-pannello-filtri',
    _View.cover,
    _coverFilters,
    how:
        'Tocco sull\'icona del filtro: pannello a griglia con glifo, numero '
        'e nome dello stato.',
  ),
  _Shot(
    'cover-connessione-persa',
    _View.cover,
    _coverConnectionLost,
    how:
        'Come «riconnessione-dati-vecchi» sulla finestra 360×360: riga '
        'dell\'età dei dati, carta attenuata, «Sola lettura».',
  ),
  _Shot(
    'cover-controller-revocato',
    _View.cover,
    _coverRevoked,
    how:
        'Canale che chiude con `revoked`, sulla finestra 360×360: messaggio '
        'e «Associa di nuovo».',
  ),
  _Shot(
    'cover-voce-risposta-in-ascolto',
    _View.cover,
    _coverVoiceListening,
    how:
        'Sessione in input, tocco su «Rispondi»: il foglio voce compatto, '
        'con la forma d\'onda che segue il livello del telefono e il testo che '
        'cresce; «Annulla» e «Invia a Cursor» spento finché ascolta.',
  ),
  _Shot(
    'cover-voce-risposta-pronta',
    _View.cover,
    _coverVoiceReady,
    how:
        'Come sopra, dopo il testo finale: il testo si corregge, «Ridetta», '
        '«Invia a Cursor» acceso.',
  ),
  _Shot(
    'cover-voce-parla',
    _View.cover,
    _coverTalk,
    how:
        'Telefono che può avviare sessioni, carta di una sessione in '
        'lavorazione: «Parla» detta l\'istruzione di una nuova attività con '
        'l\'agente della carta, nello stesso progetto.',
  ),

  // Flex.
  _Shot(
    'flex-lista-sopra-richiesta-sotto',
    _View.flex,
    _flex,
    how:
        'Piega orizzontale socchiusa a 380: elenco sopra, richiesta in '
        'approvazione sotto, con «Rischio medio».',
  ),
  _Shot(
    'flex-dettaglio-sopra',
    _View.flex,
    _flexDetail,
    how:
        'Tocco sulla prima riga dell\'elenco: dettaglio contenuto nella '
        'metà superiore.',
  ),
  _Shot(
    'flex-filtri',
    _View.flex,
    _flexFilters,
    how: 'Tocco sul filtro: contatori con il nome dello stato, sopra la piega.',
  ),
  _Shot(
    'flex-connessione-persa',
    _View.flex,
    _flexConnectionLost,
    how:
        'Come «riconnessione-dati-vecchi» con la piega orizzontale: riga '
        'dell\'età dei dati e decisioni sospese.',
  ),
  _Shot(
    'flex-voce-ascolto',
    _View.flex,
    _flexVoiceListening,
    how:
        'Con la piega orizzontale, tocco sul microfono «Rispondi a una '
        'sessione»: il foglio voce in ascolto sopra le due regioni.',
  ),

  // Dettaglio, conferma e ricevute.
  _Shot(
    'dettaglio-attivita',
    _View.full,
    _detailActivity,
    how:
        '`DetailSheet` su `totum.session.2`, scheda «Attività»: richiesta, '
        'rischio in parole e cronologia con l\'ora.',
  ),
  _Shot(
    'dettaglio-info',
    _View.full,
    _detailInfo,
    how:
        '`DetailSheet` su `totum.session.2`, scheda «Info»: agente, '
        'computer, progetto, origine e cosa si può fare da qui.',
  ),
  _Shot(
    'dettaglio-info-dettagli-tecnici',
    _View.full,
    _detailTechnical,
    how:
        'Come sopra, poi tocco su «Dettagli tecnici»: identificativi, stati '
        'del contratto e capability (chiusi per default).',
  ),
  _Shot(
    'dettaglio-input-composer',
    _View.full,
    _detailComposer,
    how:
        '`DetailSheet` sulla sessione in input, risposta digitata, '
        'tastiera a schermo (inset simulato).',
  ),
  _Shot(
    'dettaglio-dopo-decisione-confermata',
    _View.full,
    _detailAfterDecision,
    how:
        '«Approva» sulla prima richiesta, ricevuta `succeeded`, poi tocco '
        'sulla riga: dettaglio con ricevuta e cronologia.',
  ),
  _Shot(
    'conferma-alto-rischio',
    _View.full,
    _confirmHighRisk,
    how:
        '`ConfirmSheet` su `totum.session.2`: «Operazione sensibile» e '
        'pressione prolungata per approvare.',
  ),
  _Shot(
    'conferma-alto-rischio-pressione-in-corso',
    _View.full,
    _confirmHighRiskHolding,
    how:
        'Come sopra con la pressione tenuta a metà: barra di riempimento '
        'a circa metà.',
  ),
  _Shot(
    'sblocco-biometrico-non-disponibile',
    _View.full,
    _biometricUnavailable,
    how:
        'Richiesta `high` con classe riportata `high` pubblicata dal '
        'vivo, conferma tenuta, `local_auth` senza biometria: avviso in '
        'alto e ricevuta nella riga, con il codice in piccolo.',
  ),
  _Shot(
    'sblocco-biometrico-non-disponibile-dettaglio',
    _View.full,
    _biometricUnavailableDetail,
    how: 'Come sopra, poi `DetailSheet` sulla sessione: scheda dell\'avviso.',
  ),
  _Shot(
    'ricevuta-rifiutata',
    _View.full,
    _receiptRejected,
    how:
        '«Approva» con l\'hub che risponde `permissionDenied` '
        '(`classAboveGrant`): avviso in alto e ricevuta nella riga.',
  ),
  _Shot(
    'ricevuta-esito-ignoto',
    _View.full,
    _receiptUnknown,
    how: '«Approva» con l\'hub che risponde `outcomeUnknown`.',
  ),
  _Shot(
    'ricevuta-gia-chiusa',
    _View.full,
    _receiptAlreadyResolved,
    how:
        '«Approva» su una richiesta già decisa altrove: `alreadyResolved` '
        'spiegato senza errore.',
  ),

  // Fogli.
  _Shot(
    'foglio-voce-ascolto',
    _View.full,
    _voiceListening,
    how:
        'Tocco sul microfono «Rispondi» in basso: il foglio voce in ascolto, '
        'con la fascia degli agenti, i chip delle destinazioni, il testo che '
        'cresce e la forma d\'onda guidata dal livello del telefono (motore '
        'finto in prova).',
  ),
  _Shot(
    'foglio-voce-modifica',
    _View.full,
    _voiceEdit,
    how:
        'Come sopra, dopo il testo finale: il testo riconosciuto si corregge, '
        '«Tastiera», «Ridetta» e l\'invio acceso. Nulla parte senza il tocco.',
  ),
  _Shot(
    'foglio-voce-errore-rete',
    _View.full,
    _voiceNetworkError,
    how:
        'Il servizio vocale non risponde durante l\'ascolto: resta il testo '
        'sentito, un avviso dice cosa fare e il codice sta in piccolo.',
  ),
  _Shot(
    'foglio-voce-permesso-negato',
    _View.full,
    _voicePermissionDenied,
    how:
        'Microfono non concesso (prompt di sistema rifiutato): il foglio dice '
        'perché e offre «Apri impostazioni», «Riprova» e «Scrivi con la '
        'tastiera».',
  ),
  _Shot(
    'foglio-voce-senza-servizio',
    _View.full,
    _voiceNoService,
    how:
        'Telefono senza riconoscimento vocale: il foglio lo dice, non offre '
        'impostazioni e lascia la tastiera.',
  ),
  _Shot(
    'foglio-voce-servizio-vocale',
    _View.full,
    _voiceServiceNotice,
    how:
        'Telefono che non riconosce sul posto: si usa il servizio vocale e la '
        'riga onesta lo dichiara, in piccolo sotto il testo.',
  ),
  _Shot(
    'foglio-voce-inviato',
    _View.full,
    _voiceSent,
    how:
        'Dalla modifica, tocco su «Invia»: la risposta a rischio basso parte e '
        'il foglio mostra l\'esito con la ricevuta vera dell\'hub (mai una '
        'risposta inventata dell\'agente).',
  ),
  _Shot(
    'foglio-voce-nuova-attivita',
    _View.full,
    _voiceNewTask,
    how:
        'Nel foglio «Nuova attività» (grant `startSession`), scelta di Gemini '
        'CLI e tocco sul microfono: si detta l\'istruzione con agente e '
        'progetto già scelti; chiudendo si torna lì.',
  ),
  _Shot(
    'foglio-voce-nessuna-sessione',
    _View.full,
    _voiceEmpty,
    how:
        '«Rispondi» su un hub senza sessioni e senza azione concessa: il '
        'foglio lo dice e il microfono resta spento.',
  ),
  _Shot(
    'foglio-composer',
    _View.full,
    _composer,
    how:
        'Dal permesso negato, tocco su «Scrivi con la tastiera»: il composer '
        'di testo, con la tastiera a schermo (inset simulato).',
  ),
  _Shot(
    'foglio-nuova-attivita-elenco',
    _View.full,
    _newTaskList,
    how:
        '«+» con grant `startSession`: elenco dei progetti, istruzione '
        'digitata, tastiera a schermo (inset simulato).',
  ),
  _Shot(
    'foglio-nuova-attivita-non-concesso',
    _View.full,
    _newTaskNotGranted,
    how:
        '«+» con grant `local-test` (senza `startSession`): comando da '
        'eseguire sul computer.',
  ),
  _Shot(
    'foglio-conferma-avvio-sessione',
    _View.full,
    _startConfirm,
    how: 'Nel foglio «Nuova attività», tocco su «Avvia su Mac».',
  ),
  _Shot(
    'impostazioni',
    _View.full,
    _settings,
    how:
        'Tocco sul tasto dispositivi del dock: computer associato, tema, '
        'sblocco biometrico, notifiche, versione; «Dettagli tecnici» chiusi; '
        'in fondo la sezione «Sviluppo», che esiste solo nelle build di debug.',
  ),
  _Shot(
    'impostazioni-dettagli-tecnici',
    _View.full,
    _settingsTechnical,
    how:
        'Come sopra, poi tocco su «Dettagli tecnici»: stato del canale, '
        'permessi, custodia.',
  ),
  _Shot(
    'impostazioni-dal-wordmark',
    _View.full,
    _settingsFromWordmark,
    how: 'Tocco sul wordmark: apre le stesse impostazioni.',
  ),
  _Shot(
    'impostazioni-sblocco-di-prova',
    _View.full,
    _settingsDevUnlock,
    how:
        'Dalla sezione «Sviluppo», tocco su «Sblocco biometrico di prova»: '
        'in prova il plugin non risponde e l\'esito compare nel foglio.',
  ),
  _Shot(
    'impostazioni-notifiche',
    _View.full,
    _settingsNotifications,
    how:
        'Dalle impostazioni, la sezione «Notifiche» in vista con un computer '
        'associato e il permesso concesso: interruttore acceso, cosa avvisa '
        'e la riga sulla notifica fissa che tiene aperto il collegamento in '
        'background su Android (telefono finto, che non chiede nulla).',
  ),
  _Shot(
    'impostazioni-notifiche-permesso-negato',
    _View.full,
    _settingsNotificationsDenied,
    how:
        'Come sopra con le notifiche spente per Totum nelle impostazioni del '
        'telefono: lo dice e offre «Attiva le notifiche» e «Apri impostazioni '
        'di sistema».',
  ),
  _Shot(
    'impostazioni-notifiche-iphone',
    _View.full,
    _settingsNotificationsIos,
    how:
        'Come sopra su iPhone, permesso mai chiesto: la riga onesta sul '
        'limite (l\'avviso arriva soltanto se l\'app è ancora attiva in '
        'background) e «Attiva le notifiche», senza il tasto delle '
        'impostazioni di sistema.',
  ),
  _Shot(
    'impostazioni-notifiche-cover',
    _View.cover,
    _settingsNotifications,
    how:
        'Sulla Cover, la sezione «Notifiche» delle impostazioni che scorrono '
        'nella finestra bassa.',
  ),
  _Shot(
    'impostazioni-cover',
    _View.cover,
    _settings,
    how:
        'Sulla Cover, tocco sull\'intestazione («N da te»): le impostazioni '
        'scorrono nella finestra bassa.',
  ),

  // Banner di notifica.
  _Shot(
    'banner-notifica-richiesta',
    _View.full,
    _notificationBanner,
    how:
        'Richiesta di approvazione pubblicata dal vivo su una sessione in '
        'lavorazione: banner in alto con «Rifiuta» e «Approva».',
  ),
];

void main() {
  setUpAll(() async {
    await _loadFonts();
    _lostIdentityRecords = await _pairOnceForLostIdentity();
    _openGallery();
  });
  tearDownAll(_writeManifest);

  final shots = _shots();
  for (var index = 0; index < shots.length; index++) {
    final shot = shots[index];
    final number = (index + 1).toString().padLeft(2, '0');
    for (final colors in _themes) {
      final theme = colors.isDark ? 'dark' : 'light';
      testWidgets(
        '$number ${shot.name} ($theme)',
        // Dieci minuti predefiniti sono troppi per una ripresa che si perde.
        timeout: const Timeout(Duration(minutes: 2)),
        (tester) async {
          final stage = _Stage(
            number: number,
            name: shot.name,
            view: shot.view,
            colors: colors,
            how: shot.how,
          );
          try {
            await shot.reach(tester, stage);
            await stage.capture(tester);
          } finally {
            await stage.teardown(tester);
          }
        },
      );
    }
  }
}
