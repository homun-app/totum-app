// Il simbolo e il colore di un agente: distinti in partenza, scelti dalla
// persona, uguali ovunque e ancora lì dopo un riavvio.

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/data/agent_looks.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/pairing/controller_name.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/agent_pictures.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/agent_logo.dart';
import 'package:totum_flutter/widgets/work_card.dart';

import 'filters_page_test.dart' show job;
import 'support/fake_secure_records.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('in partenza nessun agente ha il simbolo o il colore di un altro', () {
    final looks = <AgentLook>[
      for (final agent in AgentId.values)
        if (!hasOwnLogo(agent)) firstLook(agent),
    ];
    expect(looks.map((it) => it.sign).toSet(), hasLength(looks.length));
    expect(looks.map((it) => it.tint).toSet(), hasLength(looks.length));
  });

  test('la scelta si salva, e ciò che non si capisce si salta', () {
    const chosen = AppSettings(
      agentLooks: <String, AgentLook>{
        'Goose': AgentLook(AgentSign.bug, AgentTint.pink),
        'Totum Reference': AgentLook(null, AgentTint.teal),
      },
    );
    expect(decodeAppSettings(encodeAppSettings(chosen)), chosen);
    final odd = decodeAppSettings(
      '{"agentLooks":{"A":{"sign":"mai visto","tint":"pink"},'
      '"B":{"sign":"bug"},"C":3,"D":{"sign":"cloud","tint":"blue"}}}',
    );
    expect(odd.agentLooks, const <String, AgentLook>{
      'D': AgentLook(AgentSign.cloud, AgentTint.blue),
    });
    expect(decodeAppSettings('{"agentLooks":[1]}').agentLooks, isEmpty);
  });

  Future<ProviderContainer> open(WidgetTester tester, {Size? size}) async {
    final hub = ScenarioHub(
      journal: <ProtocolMessage>[
        job('s.1', 'goose'),
        job('s.2', 'opencode'),
        job('s.3', 'agente-nuovo'),
      ],
    );
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: size ?? const Size(390, 844),
      transport: FixtureChannel(hub.transport),
    );
    await settle(tester);
    return container;
  }

  Finder mark(String name) => find.byWidgetPredicate(
    (it) => it is AgentLogo && it.name == name,
    skipOffstage: false,
  );
  AgentLook shown(WidgetTester tester, String name) => tester
      .widget<AgentMark>(
        find.descendant(of: mark(name).last, matching: find.byType(AgentMark)),
      )
      .look;

  testWidgets('dalle impostazioni si sceglie, e l\'elenco cambia', (
    tester,
  ) async {
    final container = await open(tester);
    expect(shown(tester, 'Goose'), firstLook(AgentId.goose));
    container.read(totumProvider.notifier).setSheet(const SettingsSheet());
    await settle(tester);
    Future<void> tap(String key) async {
      final it = find.byKey(Key(key));
      await tester.ensureVisible(it);
      await settle(tester);
      await tester.tap(it);
      await settle(tester);
    }

    await tap('settings.agent.Goose');
    expect(find.byKey(const Key('look.logo')), findsNothing);
    expect(find.byKey(const Key('look.reset')), findsNothing);
    await tap('look.sign.bug');
    await tap('look.tint.pink');
    const bug = AgentLook(AgentSign.bug, AgentTint.pink);
    expect(container.read(appSettingsProvider).agentLooks, <String, AgentLook>{
      'Goose': bug,
    });
    // Gli altri restano come sono, anche quello che l'app non conosce.
    await tap('look.works');
    expect(
      find.descendant(of: find.byType(WorkCard), matching: mark('Goose')),
      findsOneWidget,
    );
    expect(shown(tester, 'Goose'), bug);

    container.read(totumProvider.notifier).setSheet(const SettingsSheet());
    await settle(tester);
    await tap('settings.agent.Goose');
    await tap('look.reset');
    expect(container.read(appSettingsProvider).agentLooks, isEmpty);
    expect(tester.takeException(), isNull);
    await tap('page.close');
    await closeHome(tester, container);
  });

  testWidgets('OpenCode parte dal suo logo, che tiene i suoi colori', (
    tester,
  ) async {
    final container = await open(tester);
    container.read(totumProvider.notifier).setSheet(const SettingsSheet());
    await settle(tester);
    final row = find.byKey(const Key('settings.agent.OpenCode'));
    await tester.ensureVisible(row);
    await settle(tester);
    await tester.tap(row);
    await settle(tester);
    expect(find.byKey(const Key('look.logo')), findsOneWidget);
    expect(find.byKey(const Key('look.tint.pink')), findsNothing);
    await tester.tap(find.byKey(const Key('look.sign.cloud')));
    await settle(tester);
    expect(find.byKey(const Key('look.tint.pink')), findsOneWidget);
    await tester.tap(find.byKey(const Key('look.logo')));
    await settle(tester);
    expect(container.read(appSettingsProvider).agentLooks, isEmpty);
    // Anche tornare al logo è una scelta, con la sua ora.
    expect(
      container.read(appSettingsProvider).agentLooksAt.keys,
      contains('OpenCode'),
    );
    await tester.tap(find.byKey(const Key('page.close')));
    await settle(tester);
    await closeHome(tester, container);
  });

  testWidgets('sullo schermo esterno il segno è quello scelto, con il nome', (
    tester,
  ) async {
    final container = await open(tester, size: const Size(316, 349));
    const cloud = AgentLook(AgentSign.cloud, AgentTint.blue);
    await container
        .read(appSettingsProvider.notifier)
        .change(
          (now) => now.copyWith(
            agentLooks: const <String, AgentLook>{'Goose': cloud},
          ),
        );
    await settle(tester);
    expect(shown(tester, 'Goose'), cloud);
    expect(find.textContaining('Goose, '), findsOneWidget);
    await closeHome(tester, container);
  });

  Future<Uint8List> drawing(int width, int height) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(Colors.red, BlendMode.src);
    final image = await recorder.endRecording().toImage(width, height);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  }

  Future<(int, int)> measure(Uint8List picture) async {
    final codec = await ui.instantiateImageCodec(picture);
    final image = (await codec.getNextFrame()).image;
    return (image.width, image.height);
  }

  testWidgets('un\'immagine si rimpicciolisce intera', (tester) async {
    await tester.runAsync(() async {
      Future<(int, int)> after(int width, int height) async =>
          measure(await shrinkPicture(await drawing(width, height)));
      expect(await after(800, 400), (192, 96));
      expect(await after(300, 600), (96, 192));
      expect(await after(64, 40), (64, 40));
    });
  });

  test('le immagini si salvano a parte, e una rovinata si salta', () async {
    final records = FakeSecureRecords();
    final store = AppSettingsStore(records: records);
    expect(await store.loadPictures(), isEmpty);
    await store.savePictures(<String, Uint8List>{
      'Goose': Uint8List.fromList(<int>[1, 2]),
    });
    expect(await store.loadPictures(), <String, Object>{
      'Goose': <int>[1, 2],
    });
    records.values[agentPicturesRecordKey] = jsonEncode(<String, Object>{
      'A': '%%',
      'B': 3,
      'C': base64Encode(<int>[7]),
    });
    expect((await store.loadPictures()).keys, <String>['C']);
    records.values[agentPicturesRecordKey] = 'no';
    expect(await store.loadPictures(), isEmpty);
    await store.savePictures(const <String, Uint8List>{});
    expect(records.values, isNot(contains(agentPicturesRecordKey)));
  });

  testWidgets('una propria immagine prende il posto del simbolo', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(
      () => messenger.setMockMethodCallHandler(deviceNameChannel, null),
    );
    Object? answer;
    messenger.setMockMethodCallHandler(deviceNameChannel, (call) async {
      expect(call.method, 'pickPicture');
      return answer;
    });
    final container = await open(tester);
    container.read(totumProvider.notifier).setSheet(const SettingsSheet());
    await settle(tester);
    Future<void> tap(String key) async {
      final it = find.byKey(Key(key));
      await tester.ensureVisible(it);
      await settle(tester);
      // L'immagine si legge e si riscrive fuori dal tempo della prova.
      await tester.runAsync(() async {
        await tester.tap(it);
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await settle(tester);
    }

    await tap('settings.agent.Goose');
    // Annullare non cambia niente e non è un errore.
    await tap('look.picture');
    expect(container.read(agentPicturesProvider), isEmpty);
    expect(find.textContaining('Non sono riuscito'), findsNothing);
    answer = Uint8List.fromList(<int>[1, 2, 3]);
    await tap('look.picture');
    expect(container.read(agentPicturesProvider), isEmpty);
    expect(find.textContaining('Non sono riuscito'), findsOneWidget);
    answer = await tester.runAsync(() => drawing(400, 400));
    await tap('look.picture');
    expect(container.read(agentPicturesProvider).keys, <String>['Goose']);
    expect(find.byKey(const Key('look.tint.pink')), findsNothing);
    expect(find.text('Cambia'), findsOneWidget);
    // Un simbolo la toglie.
    await tap('look.sign.bug');
    expect(container.read(agentPicturesProvider), isEmpty);
    expect(find.byKey(const Key('look.tint.pink')), findsOneWidget);
    await tap('look.picture');
    await tap('look.reset');
    expect(container.read(agentPicturesProvider), isEmpty);
    expect(container.read(appSettingsProvider).agentLooks, isEmpty);
    expect(tester.takeException(), isNull);
    await tap('page.close');
    await closeHome(tester, container);
  });
}
