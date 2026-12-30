import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/pairing/controller_name.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/views/pairing/pairing_screen.dart';
import 'package:totum_flutter/widgets/ui.dart';

import '../support/custody_channel.dart';
import '../support/fake_secure_records.dart';
import '../support/language_harness.dart';
import 'support/simulated_hub.dart';

/// L'esito del primo contatto riuscito, con il computer della prova.
const String _connected = 'Collegato a Mac di prova.';

const int _now = 1790000000000;
const String _pairingId = '00112233445566778899aabbccddeeff';
const String _longCode = '0123456789abcdef0123456789abcdef'
    '0123456789abcdef0123456789abcdef';
const String _salt = 'f0e1d2c3b4a5968778695a4b3c2d1e0f';
const int _expiresAt = _now + 60000;
const String _address = '192.168.1.10:7777';

/// Il telefono della prova: dice un nome fissato, o fa finta di non averlo.
final class _PhoneName implements DeviceNameSource {
  _PhoneName(this.name);

  String? name;

  @override
  Future<String?> deviceName() async => name;
}

DeviceIdentityRepository _repository(FakeSecureRecords records) =>
    DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.fromMillisecondsSinceEpoch(_now),
      random: Random(2),
    );

SimulatedPairingHub _qrHub({
  bool autoConfirm = true,
  bool alreadyRegistered = false,
}) =>
    SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      hubName: 'Mac di prova',
      addresses: const [_address],
      autoConfirm: autoConfirm,
      alreadyRegistered: alreadyRegistered,
    );

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 400; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 5));
  }
  final texts = find
      .byType(Text)
      .evaluate()
      .map((element) => (element.widget as Text).data)
      .toList();
  fail('elemento non comparso: $finder; testi presenti: $texts');
}

Widget _screen({
  required DeviceIdentityRepository repository,
  required SimulatedPairingHub hub,
  PairingScannerBuilder? scannerBuilder,
  String? phoneName = 'Galaxy Z Flip6',
  CustodyChannel? channel,
  List<Override> extra = const <Override>[],
}) {
  // L'app vera (`TotumApp`), in italiano come l'app di prima delle lingue.
  return ProviderScope(
    overrides: <Override>[
      appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
      // Il nome del telefono, come lo darebbe il canale nativo (che in prova
      // non c'è): è quello che l'hub riceve alla cerimonia.
      deviceNameSourceProvider.overrideWithValue(_PhoneName(phoneName)),
      // Il canale dopo il pairing: rilegga l'associazione dalla stessa
      // custodia della cerimonia, come in produzione.
      channelRepositoryProvider.overrideWithValue(repository),
      totumTransportProvider.overrideWithValue(
        channel ?? CustodyChannel(repository),
      ),
      ...italianLanguage(),
      ...extra,
    ],
    child: TotumApp(
      home: PairingScreen(
        repository: repository,
        clock: () => _now,
        random: Random(11),
        linkFactory: (_) => hub,
        scannerBuilder: scannerBuilder,
      ),
    ),
  );
}

Widget _fakeScanner(
  BuildContext context,
  ValueChanged<String> onDetect,
  String text,
) {
  return Center(
    child: TotumKey(
      onPressed: () => onDetect(text),
      child: const Text('Emetti QR'),
    ),
  );
}

/// Il lettore vero con la fotocamera finta: rende i comandi che riceve e
/// parla al suo posto.
class _FakeCamera {
  _FakeCamera(WidgetTester tester) {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform_views,
        (call) async {
      if (call.method != 'create') {
        return call.method == 'resize' ? {'width': 300.0, 'height': 300.0} : null;
      }
      final id = (call.arguments as Map)['id'] as int;
      _channel = 'net.touchcapture.qr.flutterqrplus/qrview_$id';
      messenger.setMockMethodCallHandler(MethodChannel(_channel!), (call) async {
        commands.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(
          MethodChannel(_channel!), null));
      return 1;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(
        SystemChannels.platform_views, null));
    _messenger = messenger;
  }

  late final TestDefaultBinaryMessenger _messenger;
  String? _channel;
  final List<String> commands = [];

  Future<void> says(String method, Object arguments) =>
      _messenger.handlePlatformMessage(
        _channel!,
        const StandardMethodCodec()
            .encodeMethodCall(MethodCall(method, arguments)),
        (_) {},
      );
}

/// Qualche fotogramma: la vista della fotocamera ridisegna sempre.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('il lettore vero comincia a leggere e avvia la cerimonia',
      (tester) async {
    final camera = _FakeCamera(tester);
    final hub = _qrHub(autoConfirm: false);
    await tester.pumpWidget(
        _screen(repository: _repository(FakeSecureRecords()), hub: hub));
    await tester.tap(find.text('Scansiona il codice QR'));
    await _frames(tester);
    expect(camera.commands, contains('startScan'));
    await camera.says('onRecognizeQR',
        {'code': hub.qrText, 'type': 'QR_CODE', 'rawBytes': null});
    await _pumpUntil(tester, find.byKey(const Key('pairing-code')));
  });

  testWidgets('senza la fotocamera lo dice e porta al codice breve',
      (tester) async {
    final camera = _FakeCamera(tester);
    await tester.pumpWidget(_screen(
        repository: _repository(FakeSecureRecords()),
        hub: _qrHub(autoConfirm: false)));
    await tester.tap(find.text('Scansiona il codice QR'));
    await _frames(tester);
    await camera.says('onPermissionSet', false);
    await _frames(tester);
    expect(find.text('La fotocamera serve a leggere il codice QR del pairing.'),
        findsOneWidget);
    await tester.tap(find.text('Inserisci il codice breve'));
    await _frames(tester);
    expect(find.byType(EditableText), findsWidgets);
  });

  testWidgets(
      'C1-P13: scansione, codice grande, attesa della conferma e associazione',
      (tester) async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub(autoConfirm: false);
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
    ));

    expect(find.text('Associa un computer'), findsOneWidget);
    // La conferma sul computer è il consenso: niente permessi da configurare.
    expect(find.textContaining('non concede permessi'), findsNothing);
    expect(find.textContaining('Connessioni'), findsNothing);

    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.text('Emetti QR'));
    await _pumpUntil(tester, find.byKey(const Key('pairing-code')));

    final code = tester.widget<Text>(find.byKey(const Key('pairing-code')));
    // Otto cifre in due gruppi da quattro, come sul computer.
    expect(code.data, matches(RegExp(r'^\d{4} \d{4}$')));
    expect(code.style!.fontSize, greaterThanOrEqualTo(40));
    expect(find.text('Mac di prova'), findsOneWidget);
    expect(find.textContaining('Impronta'), findsOneWidget);
    expect(find.textContaining('Conferma sul computer'), findsOneWidget);

    hub.confirm();
    // L'esito confermato apre subito il canale: il primo contatto col
    // computer, e la schermata lo dice.
    await _pumpUntil(tester, find.text(_connected));
    expect(find.byKey(const Key('pairing.connected')), findsOneWidget);

    // Il telefono si è annunciato col proprio nome: è quello che il computer
    // ha mostrato alla conferma e che resta nel suo registro. L'associazione
    // era in custodia prima del contatto: è da lì che il canale l'ha letta.
    expect(hub.announcedName, 'Galaxy Z Flip6');
    expect((await repository.readHubs()).hubs, hasLength(1));
    expect(find.text('Approva'), findsNothing);
    expect(find.text('Rifiuta'), findsNothing);

    // Nessun «prossimo passo» sui permessi e nessun comando: si va dritti
    // alla lista delle sessioni.
    expect(find.textContaining('PROSSIMO PASSO'), findsNothing);
    expect(find.textContaining('Concedi i permessi'), findsNothing);
    expect(find.textContaining('totum '), findsNothing);
    // A associazione conclusa il codice di verifica non si ripete più.
    expect(find.byKey(const Key('pairing-code')), findsNothing);
    expect(find.textContaining('non concede permessi'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets(
      'chiavi del telefono perdute: l\'associazione precedente si rimuove '
      'solo dopo la conferma',
      (tester) async {
    final records = FakeSecureRecords();
    final repository = _repository(records);

    // Una prima associazione, poi le chiavi del telefono vanno perdute.
    final first = _qrHub();
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: first,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, first.qrText),
    ));
    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.text('Emetti QR'));
    await _pumpUntil(tester, find.text(_connected));
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    records.values.remove(DeviceIdentityRepository.deviceRecordKey);
    final previous =
        (await repository.readHubs()).hubs.single.hubPublicKey;
    final previousIdentity = await repository.open();
    expect(previousIdentity, isA<DeviceIdentityLost>());

    final hub = _qrHub();
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
    ));
    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.text('Emetti QR'));
    await _pumpUntil(tester, find.byKey(const Key('pairing.repair')));

    expect(find.text('Le chiavi di questo telefono sono andate perdute.'), findsOneWidget);
    expect(find.textContaining('rimuovere l\'associazione precedente'), findsOneWidget);

    // «Annulla» non tocca nulla.
    await tester.tap(find.byKey(const Key('pairing.repair')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('confirm.accept')), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm.cancel')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(records.deletes, 0);
    expect((await repository.readHubs()).hubs.single.hubPublicKey, previous);

    // La conferma esplicita rimuove l'associazione precedente e riparte
    // dall'ultimo tentativo: la nuova associazione va a buon fine.
    await tester.tap(find.byKey(const Key('pairing.repair')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('confirm.accept')));
    await _pumpUntil(tester, find.text(_connected));

    expect(records.deletes, 1);
    expect(records.values.containsKey(DeviceIdentityRepository.deviceRecordKey), isTrue);
    final hubs = (await repository.readHubs()).hubs;
    expect(hubs, hasLength(1));
    expect(hubs.single.hubPublicKey, previous);
    expect(await repository.open(), isA<DeviceIdentityReady>());

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('C1-P13: il percorso manuale usa indirizzo e codice breve',
      (tester) async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.manual(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      address: _address,
    );
    // Un telefono senza nome (il canale nativo risponde null).
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      phoneName: null,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
    ));

    await tester.tap(find.text('Inserisci il codice breve'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('pairing-address-input')),
      _address,
    );
    await tester.enterText(
      find.byKey(const Key('pairing-code-input')),
      hub.shortCode,
    );
    await tester.tap(find.text("Avvia l'associazione"));
    // Da qui in poi è come col QR: si arriva fino al computer.
    await _pumpUntil(tester, find.byKey(const Key('pairing.connected')));
    expect(hub.announcedName, 'Telefono Totum');
    final record = (await repository.readHubs()).hubs.single;
    expect(record.name, 'Mac di prova');
    expect(record.certificateSha256, hub.certificateSha256);
    expect(record.addresses, contains('192.168.1.10:47100'));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('un codice sbagliato si dice tale, e «Riprova» torna al modulo',
      (tester) async {
    final repository = _repository(FakeSecureRecords());
    final hub = SimulatedPairingHub.manual(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      address: _address,
    );
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
    ));
    await tester.tap(find.text('Inserisci il codice breve'));
    await tester.pump();
    final address = find.byKey(const Key('pairing-address-input'));
    final code = find.byKey(const Key('pairing-code-input'));
    await tester.enterText(address, _address);
    final wrong = (int.parse(hub.shortCode) + 1) % 1000000;
    await tester.enterText(code, '$wrong'.padLeft(6, '0'));
    await tester.tap(find.text("Avvia l'associazione"));
    await _pumpUntil(tester, find.textContaining('Il codice non corrisponde'));
    expect((await repository.readHubs()).hubs, isEmpty);

    await tester.tap(find.text('Riprova'));
    await _pumpUntil(tester, address);
    // La porta cambia a ogni finestra: resta soltanto il computer.
    final host = _address.substring(0, _address.lastIndexOf(':') + 1);
    expect(tester.widget<TextField>(address).controller!.text, host);
    expect(tester.widget<TextField>(code).controller!.text, isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('il codice breve: due gruppi da tre mentre si digita, e l\'incolla con gli spazi va bene',
      (tester) async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.manual(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      address: _address,
    );
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
    ));

    await tester.tap(find.text('Inserisci il codice breve'));
    await tester.pump();
    final field = find.byKey(const Key('pairing-code-input'));
    String text() => tester.widget<TextField>(field).controller!.text;
    final digits = hub.shortCode;
    final grouped = '${digits.substring(0, 3)} ${digits.substring(3)}';

    // Una cifra alla volta: lo spazio entra da solo dopo la terza, e oltre la
    // sesta non si scrive.
    final shown = <String>[];
    for (var i = 1; i <= digits.length + 1; i++) {
      final typed = i <= digits.length ? digits.substring(0, i) : '${digits}7';
      await tester.enterText(field, typed);
      shown.add(text());
    }
    expect(shown, <String>[
      digits.substring(0, 1),
      digits.substring(0, 2),
      digits.substring(0, 3),
      '${digits.substring(0, 3)} ${digits.substring(3, 4)}',
      '${digits.substring(0, 3)} ${digits.substring(3, 5)}',
      grouped,
      grouped,
    ]);

    // Il codice incollato dal computer, con gli spazi: vale lo stesso.
    await tester.enterText(
      find.byKey(const Key('pairing-address-input')),
      _address,
    );
    await tester.enterText(field, grouped);
    expect(text(), grouped);
    await tester.tap(find.text("Avvia l'associazione"));
    await _pumpUntil(tester, find.byKey(const Key('pairing.connected')));
    expect((await repository.readHubs()).hubs, hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('il telefono già associato: lo dice col nome del computer, offre «Riprova» e non salva nulla',
      (tester) async {
    // Il computer accetta la richiesta, la conferma arriva, ma al commit la
    // chiave di questo telefono è già nel registro (PR 70): chiude senza
    // dire nulla. Il telefono lo dice lo stesso.
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub(alreadyRegistered: true);
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
    ));

    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.text('Emetti QR'));
    await _pumpUntil(tester, find.textContaining('risulta già associato'));

    expect(
      find.text(
        'Questo telefono risulta già associato a Mac di prova. '
        'Revocalo in Totum → Connessioni e riprova.',
      ),
      findsOneWidget,
    );
    expect(find.text('Riprova'), findsOneWidget);
    expect(find.text('Computer associato.'), findsNothing);
    expect(
      records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
      isFalse,
    );

    // «Riprova» riparte dalla scelta del percorso, con un codice nuovo.
    await tester.tap(find.text('Riprova'));
    await tester.pump();
    expect(find.text('Associa un computer'), findsOneWidget);
    expect(find.textContaining('risulta già associato'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('il computer non risponde al primo contatto: lo dice, e «Riprova» riprende finché si collega',
      (tester) async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub(autoConfirm: false);
    final channel = CustodyChannel(repository)..failNext = 1;
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      channel: channel,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
      // Un tempo breve: la prova non aspetta trenta secondi.
      extra: <Override>[
        firstContactBudgetProvider.overrideWithValue(
          const Duration(milliseconds: 300),
        ),
      ],
    ));

    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.text('Emetti QR'));
    await _pumpUntil(tester, find.byKey(const Key('pairing-code')));
    hub.confirm();
    // Subito dopo l'esito: in attesa, con l'indicatore.
    await _pumpUntil(tester, find.byKey(const Key('pairing.waiting')));
    expect(find.text('Associato, in attesa di conferma dal computer…'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('pairing.waiting')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    // L'associazione è in custodia, ma non è ancora detta riuscita.
    expect((await repository.readHubs()).hubs, hasLength(1));
    expect(find.text(_connected), findsNothing);

    // Il tempo passa senza che il computer risponda: lo si dice, con Riprova.
    await _pumpUntil(tester, find.byKey(const Key('pairing.contact-failed')));
    expect(find.text('Il computer non ha ancora risposto.'), findsOneWidget);
    expect(
      find.text(
        'L\'associazione è salvata. Controlla che Mac di prova sia acceso e '
        'sulla stessa rete, poi riprova.',
      ),
      findsOneWidget,
    );
    expect(find.text(_connected), findsNothing);
    expect(find.byKey(const Key('pairing.waiting')), findsNothing);

    // «Riprova»: il canale si riapre e il computer stavolta risponde.
    await tester.tap(find.text('Riprova'));
    await _pumpUntil(tester, find.byKey(const Key('pairing.connected')));
    expect(find.text(_connected), findsOneWidget);
    expect(find.byKey(const Key('pairing.contact-failed')), findsNothing);
    expect(channel.connects, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('C1-P13: QR non valido mostra il motivo chiuso e non associa',
      (tester) async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub(autoConfirm: false);
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      scannerBuilder: (context, onDetect) => _fakeScanner(
        context,
        onDetect,
        'totum://pair/2?id=$_pairingId',
      ),
    ));

    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.text('Emetti QR'));
    await _pumpUntil(
      tester,
      find.textContaining('Il codice QR non è valido'),
    );

    expect(
      records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
      isFalse,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('C1-P13: l\'annullamento dal computer chiude con motivo chiuso',
      (tester) async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub(autoConfirm: false);
    await tester.pumpWidget(_screen(
      repository: repository,
      hub: hub,
      scannerBuilder: (context, onDetect) =>
          _fakeScanner(context, onDetect, hub.qrText),
    ));

    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.text('Emetti QR'));
    await _pumpUntil(tester, find.byKey(const Key('pairing-code')));

    hub.cancel();
    await _pumpUntil(
      tester,
      find.textContaining('ha annullato'),
    );

    expect(
      records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
      isFalse,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
