// Le schermate per gli store: l'app vera in «Prova senza computer», quindi solo
// dati inventati. Non sta fra le prove: si lancia a mano.
//
//   STORE_OUT=<cartella> flutter test tool/store_screens.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/demo/demo.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart' show AppTheme;
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';
import 'package:totum_flutter/storage/later_store.dart';
import 'package:totum_flutter/storage/outbox_store.dart';
import 'package:totum_flutter/storage/replies_seen_store.dart';

import '../test/flutter_test_config.dart' as fonts;
import '../test/support/fake_secure_records.dart';
import '../test/support/home_harness.dart';

const double _ratio = 2.5;

/// Un telefono, un pieghevole aperto e lo schermo esterno di un pieghevole.
const Size _phone = Size(400, 795);
const Size _cover = Size(474, 524);

void main() {
  final out = Directory(Platform.environment['STORE_OUT']!);
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await fonts.testExecutable(() {});
    final sdk = Platform.environment['FLUTTER_ROOT']!;
    final icons = File(
      '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ).readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(icons)))).load();
  });

  for (final language in [AppLanguage.it, AppLanguage.en]) {
    testWidgets('schermate ${language.name}', (tester) async {
      tester.view.physicalSize = _phone * _ratio;
      tester.view.devicePixelRatio = _ratio;
      addTearDown(tester.view.reset);

      final records = FakeSecureRecords()
        ..values[preferencesRecordKey] = encodeLanguagePreference(language)!;
      List<Override> phone() => <Override>[
        hubBindingProvider.overrideWith((ref) async => null),
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: records),
        ),
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(records: records),
        ),
        languagePreferenceStoreProvider.overrideWithValue(
          CustodyLanguagePreferenceStore(records: records),
        ),
        laterStoreProvider.overrideWithValue(LaterStore(records: records)),
        outboxStoreProvider.overrideWithValue(OutboxStore(records: records)),
        repliesSeenStoreProvider.overrideWithValue(
          CustodyRepliesSeenStore(records: records),
        ),
      ];
      final paper = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: paper,
          child: DemoSwitch(
            first: await openContainer(phone()),
            reopen: () => openContainer(phone()),
            child: const TotumApp(),
          ),
        ),
      );
      await settle(tester);
      final demo = find.byKey(const Key('onboarding.demo'));
      await tester.ensureVisible(demo);
      await tester.tap(demo);

      ProviderContainer shown() =>
          ProviderScope.containerOf(tester.element(find.byType(TotumApp)));
      await waitFor(
        tester,
        () =>
            find.byType(TotumApp).evaluate().isNotEmpty &&
            shown().read(totumProvider).sessions.length == 4,
        because: 'i quattro lavori',
      );

      Future<void> shoot(String name) async {
        for (var i = 0; i < 6; i++) {
          await settle(tester);
        }
        expect(tester.takeException(), isNull);
        final boundary =
            paper.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: _ratio);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${out.path}/${language.name}-$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      }

      final notifier = shown().read(totumProvider.notifier);
      Future<void> theme(AppTheme theme) => shown()
          .read(appSettingsProvider.notifier)
          .change((now) => now.copyWith(theme: theme));

      await theme(AppTheme.light);
      await shoot('elenco');
      notifier.setSheet(const DetailSheet('demo.search'));
      await shoot('domanda');
      await notifier.refreshProjects(force: true);
      notifier.setSheet(const NewTaskSheet());
      await settle(tester);
      await tester.enterText(
        find.byType(TextField).first,
        language == AppLanguage.it
            ? 'Aggiungi una pagina con le foto del giardino, divise per stagione'
            : 'Add a page with the garden photos, grouped by season',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await shoot('affida');
      await theme(AppTheme.dark);
      notifier.setSheet(const DetailSheet('demo.deploy'));
      await shoot('permesso');
      notifier.setSheet(const DetailSheet('demo.photos'));
      await shoot('risultato');
      notifier.closeSheet();

      // Piegato a metà.
      tester.view.displayFeatures = <ui.DisplayFeature>[
        ui.DisplayFeature(
          bounds: Rect.fromLTWH(0, _phone.height / 2, _phone.width, 0),
          type: ui.DisplayFeatureType.fold,
          state: ui.DisplayFeatureState.postureHalfOpened,
        ),
      ];
      // La piega si legge insieme alle misure, quando queste cambiano.
      tester.view.physicalSize = (_phone + const Offset(0, 1)) * _ratio;
      await settle(tester);
      expect(find.byKey(const Key('flex.bottom')), findsOneWidget);
      await shoot('piegato');

      // Chiuso: prima chi aspetta, poi chi lavora, poi il riepilogo.
      tester.view.displayFeatures = const <ui.DisplayFeature>[];
      tester.view.physicalSize = _cover * _ratio;
      await shoot('chiuso-1');
      for (var page = 2; page <= 4; page++) {
        await tester.fling(
          find.byKey(const Key('cover.pages')),
          const Offset(-300, 0),
          1200,
        );
        await shoot('chiuso-$page');
      }

      await tester.tap(find.byKey(const Key('demo.exit')));
      await settle(tester);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
