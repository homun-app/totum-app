import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui'
    show DisplayFeature, DisplayFeatureState, DisplayFeatureType, Locale;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_identity.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';
import 'package:totum_flutter/storage/later_store.dart';
import 'package:totum_flutter/storage/replies_seen_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/biometric_status.dart';
import 'package:totum_flutter/state/mobile_mode.dart';
import 'package:totum_flutter/state/new_devices.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/totum_transport.dart';
import 'package:totum_flutter/views/home_view.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/widgets/settings_page.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show listTapSettle;
import 'package:totum_flutter/voice/voice_platform.dart';
import 'package:totum_flutter/widgets/cover_work.dart' show CoverWork;
import 'package:totum_flutter/widgets/work_page.dart' show WorkPage;

import 'fake_dictation_engine.dart';
import 'fake_notification_center.dart';
import 'fake_secure_records.dart';
import 'fixture_channel.dart';
import 'language_harness.dart';

export 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderContainer;
export 'package:flutter_riverpod/misc.dart' show Override;
export 'package:totum_flutter/l10n/l10n.dart' show AppLanguage;
export 'package:totum_flutter/state/mobile_mode.dart';
export 'language_harness.dart';

/// Il tasto [kind] (`approve`, `reject`, `reply`, `read`, `mic`, `send`…)
/// della pagina aperta o, dall'elenco, della prima scheda che lo mostra.
Finder workKey(String kind) => find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> &&
          (key.value == 'detail.$kind' || key.value.startsWith('card.$kind.'));
    }).hitTestable();

/// Tocca [finder], passato l'istante in cui un tasto appena comparso o
/// spostato non risponde.
Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.pump(listTapSettle);
  await tester.tap(finder.first);
  await settle(tester);
}

/// Apre i progetti chiusi e i loro lavori fermi: nell'elenco si vede tutto.
Future<void> openProjects(WidgetTester tester) async {
  Iterable<Key> closed() => find
      .byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> && key.value.startsWith('project.');
      })
      .evaluate()
      .map((element) => element.widget.key!)
      .where(
        (key) => find
            .descendant(
              of: find.byKey(key),
              matching: find.byIcon(Icons.keyboard_arrow_down_rounded),
            )
            .evaluate()
            .isNotEmpty,
      )
      .toList();
  for (var keys = closed(); keys.isNotEmpty; keys = closed()) {
    await tester.ensureVisible(find.byKey(keys.first));
    await tester.tap(find.byKey(keys.first));
    await settle(tester);
  }
}

/// Un testo nella pagina di un lavoro: l'elenco, sotto, può dire lo stesso.
Finder inWork(Finder matching) =>
    find.descendant(
      of: find.byWidgetPredicate((w) => w is WorkPage || w is CoverWork),
      matching: matching,
    );

/// Un testo dentro le impostazioni: la barra sotto ne porta il titolo.
Finder inSettings(String text) => find.descendant(
      of: find.byType(SettingsPage),
      matching: find.text(text),
    );

/// L'elenco sullo schermo interno e su quello esterno.
final Finder fullHome = find.byWidgetPredicate(
  (widget) => widget is HomeView && !widget.cover,
);
final Finder coverHome = find.byWidgetPredicate(
  (widget) => widget is HomeView && widget.cover,
);

/// Piega orizzontale socchiusa che attiva Flex, come nelle prove di parità.
const DisplayFeature tabletopFold = DisplayFeature(
  bounds: Rect.fromLTWH(0, 380, 390, 36),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

/// Le tre modalità della shell sulle finestre delle prove di parità.
const Map<MobileMode, Size> modeWindows = <MobileMode, Size>{
  MobileMode.full: Size(390, 844),
  MobileMode.flex: Size(390, 844),
  MobileMode.cover: Size(360, 360),
};

List<DisplayFeature> modeFeatures(MobileMode mode) =>
    mode == MobileMode.flex ? const <DisplayFeature>[tabletopFold] : const [];

final Expando<bool> _closed = Expando<bool>();

/// Smonta l'albero e rilascia il contenitore prima della fine della prova.
///
/// Serve quando lo store ha un timer in corso (la riconnessione con backoff,
/// una consultazione di un avvio): il controllo dei timer pendenti scatta
/// prima dei `tearDown`, e a rilasciarli è il contenitore.
Future<void> closeHome(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  if (_closed[container] != true) {
    _closed[container] = true;
    container.dispose();
  }
}

/// Vero se [overrides] sostituisce già [provider]: Riverpod non ammette lo
/// stesso override due volte in un contenitore.
bool _isOverridden(List<Override> overrides, Object provider) =>
    overrides.any((override) => override.origin == provider);

/// Monte la shell dell'app (`MobileHome`) sopra un contenitore con il tema e
/// gli override dati, con le animazioni ferme come nelle golden.
Future<ProviderContainer> pumpHome(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  List<DisplayFeature> features = const <DisplayFeature>[],

  /// La piega che cambia durante la prova, al posto di [features].
  ValueNotifier<List<DisplayFeature>>? fold,
  TotumTransport? transport,
  List<Override> overrides = const <Override>[],
  double textScale = 1,
  bool accessibleNavigation = false,
  bool dark = true,
  EdgeInsets viewInsets = EdgeInsets.zero,

  /// Stato della biometria mostrato nelle impostazioni; `null` lascia il
  /// provider vero, che in prova non riesce a verificare.
  BiometricStatus? biometrics = BiometricStatus.available,

  /// Le lingue preferite del telefono: l'italiano, così l'app parla italiano
  /// come nelle prove di oggi. Chi cerca testi in un'altra lingua dichiara
  /// qui il telefono che la parla.
  List<Locale> deviceLocales = italianLocales,

  /// La lingua scelta nelle impostazioni in un'esecuzione precedente, letta
  /// dalla custodia prima del primo fotogramma.
  AppLanguage? savedLanguage,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final languageStore = FakeLanguagePreferenceStore(savedLanguage);
  final container = ProviderContainer(
    overrides: <Override>[
      // Le scelte delle impostazioni passano da una custodia in memoria.
      if (!_isOverridden(overrides, appSettingsProvider))
        appSettingsProvider.overrideWithBuild(
          (ref, _) =>
              AppSettings(theme: dark ? AppTheme.dark : AppTheme.light),
        ),
      if (!_isOverridden(overrides, appSettingsStoreProvider))
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(records: FakeSecureRecords()),
        ),
      if (transport != null)
        totumTransportProvider.overrideWithValue(transport),
      if (!_isOverridden(overrides, deviceUnlockProvider))
        deviceUnlockProvider.overrideWithValue(
        DeviceUnlock(
          authenticate: ({
            required String localizedReason,
            required bool biometricOnly,
          }) async =>
              true,
        ),
      ),
      if (biometrics != null)
        biometricStatusProvider.overrideWith((ref) async => biometrics),
      // La lingua passa da una custodia in memoria: il telefono non c'è.
      if (!_isOverridden(overrides, languagePreferenceStoreProvider))
        languagePreferenceStoreProvider.overrideWithValue(languageStore),
      // Le risposte viste passano da una custodia in memoria.
      if (!_isOverridden(overrides, knownDevicesStoreProvider))
        knownDevicesStoreProvider.overrideWithValue(
          CustodyKnownDevicesStore(records: FakeSecureRecords()),
        ),
      if (!_isOverridden(overrides, repliesSeenStoreProvider))
        repliesSeenStoreProvider.overrideWithValue(
          CustodyRepliesSeenStore(records: FakeSecureRecords()),
        ),
      if (!_isOverridden(overrides, laterStoreProvider))
        laterStoreProvider.overrideWithValue(
          LaterStore(records: FakeSecureRecords()),
        ),
      // La dettatura passa da un motore finto e dalle lingue di una finestra
      // di prova: il canale nativo non c'è. Chi passa un override proprio in
      // [overrides] per uno di questi provider prende il suo.
      if (!_isOverridden(overrides, dictationEngineProvider))
        dictationEngineProvider.overrideWithValue(FakeDictationEngine()),
      if (!_isOverridden(overrides, voicePlatformProvider))
        voicePlatformProvider.overrideWithValue(FakeVoicePlatform()),
      if (!_isOverridden(overrides, deviceLocalesProvider))
        deviceLocalesProvider.overrideWithBuild((ref, _) => deviceLocales),
      // Anche le notifiche passano da un centro finto: il plugin non c'è.
      if (!_isOverridden(overrides, notificationCenterProvider))
        notificationCenterProvider.overrideWithValue(FakeNotificationCenter()),
      ...overrides,
    ],
  );
  addTearDown(() {
    if (_closed[container] != true) container.dispose();
  });
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  // L'app vera (`TotumApp`), con la lingua letta dallo stato: le prove
  // passano dalla stessa strada dell'app, non da un `MaterialApp` scritto a
  // mano.
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TotumApp(
        builder: (context, child) => ValueListenableBuilder<List<DisplayFeature>>(
          valueListenable: fold ?? ValueNotifier(features),
          builder: (context, features, _) => MediaQuery(
          data: MediaQueryData.fromView(view).copyWith(
            displayFeatures: features,
            textScaler: TextScaler.linear(textScale),
            accessibleNavigation: accessibleNavigation,
            // Senza un valore fisso segue la tastiera della finestra.
            viewInsets: viewInsets == EdgeInsets.zero
                ? MediaQuery.viewInsetsOf(context)
                : viewInsets,
            disableAnimations: true,
          ),
          child: child!,
        ),
        ),
      ),
    ),
  );
  await settle(tester);
  return container;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

/// Attende una condizione facendo avanzare il tempo finto, con un tetto.
Future<void> waitFor(
  WidgetTester tester,
  bool Function() ready, {
  required String because,
}) async {
  for (var i = 0; i < 400; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (ready()) return;
  }
  fail('condizione non raggiunta: $because');
}

/// Canale che fallisce sempre con un motivo chiuso del trasporto.
final class FailingChannel implements TotumTransport {
  FailingChannel(this.reason, {this.hubName});

  final ChannelCloseReason reason;
  final String? hubName;
  int connects = 0;

  @override
  bool get isConnected => false;

  @override
  Future<void> connect() async {
    connects += 1;
    throw ChannelTransportException(reason, 'prova');
  }

  @override
  Future<void> send(Map<String, Object?> document) async =>
      throw const NotConnectedException();

  @override
  Future<Map<String, Object?>?> receive() async =>
      throw const NotConnectedException();

  @override
  Future<void> close() async {}
}

/// L'hub sintetico visto come canale reale, che può trattenere i documenti in
/// arrivo per fissare gli stati transitori del ciclo di vita.
final class GatedChannel
    implements TotumTransport, ChannelGrantSource, ChannelControllerIdentity {
  GatedChannel(this.inner, {this.hubName = 'Mac di casa'});

  final FixtureChannel inner;

  @override
  String hubName;

  int _delivered = 0;
  int? _holdFrom;
  final List<Map<String, Object?>> _held = <Map<String, Object?>>[];
  Completer<void>? _gate;

  /// Trattiene i documenti dell'hub dopo i primi [documents].
  void holdAfter(int documents) => _holdFrom = documents;

  /// Lascia passare i documenti trattenuti.
  void release() {
    _holdFrom = null;
    final gate = _gate;
    _gate = null;
    final held = List<Map<String, Object?>>.of(_held);
    _held.clear();
    for (final document in held) {
      inner.inner.emitRawDocument(document);
    }
    if (gate != null && !gate.isCompleted) gate.complete();
  }

  @override
  bool get isConnected => inner.isConnected;

  @override
  ControllerGrantConfig get grants => inner.grants;

  @override
  int get grantRevision => inner.grantRevision;

  @override
  String? get controllerId => inner.controllerId;

  @override
  Future<void> connect() => inner.connect();

  @override
  Future<void> close() => inner.close();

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
      return null;
    }
    _delivered += 1;
    return document;
  }
}

////// Il canale dell'hub sintetico, che conta i comandi che il telefono manda.
final class CountingChannel
    implements TotumTransport, ChannelGrantSource, ChannelControllerIdentity {
  CountingChannel(this.inner);

  final FixtureChannel inner;
  final List<Map<String, Object?>> commands = <Map<String, Object?>>[];

  /// I simboli degli agenti mandati al computer.
  final List<Map<String, Object?>> looks = <Map<String, Object?>>[];

  /// Vero per perdere i comandi per strada, come una rete che cade.
  bool dropsCommands = false;

  /// Vero se il computer riceve i comandi e non ha ancora detto nulla.
  bool holdsCommands = false;

  int get decisions =>
      commands.where((doc) => doc['type'] == 'commandSubmit').length;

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
  Future<void> connect() => inner.connect();

  @override
  Future<void> close() => inner.close();

  @override
  Future<void> send(Map<String, Object?> document) {
    if (document['type'] == 'setAgentLooks') {
      looks.add(document);
      return Future<void>.value();
    }
    if (document['type'] == 'commandSubmit') {
      commands.add(document);
      if (dropsCommands) throw const NotConnectedException();
      if (holdsCommands) return Future<void>.value();
    }
    return inner.send(document);
  }

  @override
  Future<Map<String, Object?>?> receive() => inner.receive();
}

/// Intercetta gli appunti di sistema e ricorda l'ultimo testo copiato.
class ClipboardProbe {
  String? copied;

  void install(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });
  }
}

/// Canale il cui `connect()` non completa mai: lo store resta in
/// «Connessione…».
final class NeverConnects implements TotumTransport {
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

/// Custodia con un telefono associato a un computer: identifica il telefono
/// e nomina il computer anche prima che il canale si apra.
FakeSecureRecords pairedRecords({String computer = 'Mac di casa'}) {
  final identity = DeviceIdentity.generate(
    random: Random(7),
    now: DateTime.fromMillisecondsSinceEpoch(1790000000000),
  );
  final hub = HubRecord(
    hubPublicKey: '02${List<String>.filled(32, 'ab').join()}',
    certificateSha256: List<String>.filled(32, 'cd').join(),
    name: computer,
    addresses: const <String>['192.168.1.10:7777'],
    controllerId: '00112233445566778899aabbccddeeff',
    pairingId: 'ffeeddccbbaa99887766554433221100',
    pairedAtMs: 1790000000000,
  );
  return FakeSecureRecords()
    ..values[DeviceIdentityRepository.deviceRecordKey] = jsonEncode(
      identity.toJson(),
    )
    ..values[DeviceIdentityRepository.hubsRecordKey] = jsonEncode(
      HubsRegistry(<HubRecord>[hub]).toJson(),
    );
}

/// Custodia di un telefono che ha perso le chiavi ma ha ancora un computer
/// associato.
FakeSecureRecords lostIdentityRecords() {
  final hub = HubRecord(
    hubPublicKey: '02${List<String>.filled(32, 'ab').join()}',
    certificateSha256: List<String>.filled(32, 'cd').join(),
    name: 'Mac di casa',
    addresses: const <String>['192.168.1.10:7777'],
    controllerId: '00112233445566778899aabbccddeeff',
    pairingId: 'ffeeddccbbaa99887766554433221100',
    pairedAtMs: 1790000000000,
  );
  return FakeSecureRecords()
    ..values[DeviceIdentityRepository.hubsRecordKey] = jsonEncode(
      HubsRegistry(<HubRecord>[hub]).toJson(),
    );
}

/// Fa compiere qualche giro al ciclo di eventi vero: servono le chiusure dei
/// canali veri, i cui future nascono fuori dal tempo finto.
Future<void> turnEventLoop(WidgetTester tester, {int turns = 3}) async {
  for (var i = 0; i < turns; i++) {
    await tester.runAsync<void>(
      () => Future<void>.delayed(const Duration(milliseconds: 1)),
    );
    await tester.pump();
  }
}
