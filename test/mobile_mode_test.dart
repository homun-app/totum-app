import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/flex_view.dart';
import 'package:totum_flutter/views/mobile_home.dart';

import 'support/home_harness.dart' show coverHome, fullHome;
import 'support/fake_notification_center.dart';
import 'support/language_harness.dart';

Widget _harness(
  ScenarioHub hub, {
  List<DisplayFeature> features = const [],
  EdgeInsets viewInsets = EdgeInsets.zero,
  EdgeInsets padding = EdgeInsets.zero,
}) {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  return ProviderScope(
    overrides: [
      appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
      totumTransportProvider.overrideWithValue(hub.transport),
      notificationCenterProvider.overrideWithValue(FakeNotificationCenter()),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
    ],
    // L'app vera (`TotumApp`), con la lingua letta dallo stato.
    child: TotumApp(
      builder: (context, child) => MediaQuery(
        data: MediaQueryData.fromView(view).copyWith(
          displayFeatures: features,
          viewInsets: viewInsets,
          padding: padding,
        ),
        child: child!,
      ),
    ),
  );
}

Future<void> _pumpHome(
  WidgetTester tester,
  ScenarioHub hub, {
  required Size size,
  List<DisplayFeature> features = const [],
  EdgeInsets viewInsets = EdgeInsets.zero,
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    _harness(
      hub,
      features: features,
      viewInsets: viewInsets,
      padding: padding,
    ),
  );
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

// Geometria del Galaxy Z Flip in piega a metà: finestra intera, piega
// orizzontale al centro.
const DisplayFeature _tabletopFold = DisplayFeature(
  bounds: Rect.fromLTWH(0, 420, 360, 0),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

const DisplayFeature _bookFold = DisplayFeature(
  bounds: Rect.fromLTWH(420, 0, 0, 360),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

// Piega reale non centrale e senza spessore, come una cerniera a filo.
const DisplayFeature _offCenterFold = DisplayFeature(
  bounds: Rect.fromLTWH(0, 300, 360, 0),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

// Cerniera con spessore reale e posizione non centrale.
const DisplayFeature _thickOffCenterHinge = DisplayFeature(
  bounds: Rect.fromLTWH(0, 260, 360, 36),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('in piega orizzontale socchiusa l\'app mostra Flex',
      (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(
      tester,
      hub,
      size: const Size(360, 840),
      features: const [_tabletopFold],
    );
    expect(find.byType(FlexView), findsOneWidget);
    expect(coverHome, findsNothing);
    expect(fullHome, findsNothing);
  });

  testWidgets('senza piega la finestra intera resta Full', (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(tester, hub, size: const Size(360, 840));
    expect(fullHome, findsOneWidget);
    expect(find.byType(FlexView), findsNothing);
  });

  testWidgets('con la tastiera aperta un telefono 360x840 resta Full',
      (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(
      tester,
      hub,
      size: const Size(360, 840),
      viewInsets: const EdgeInsets.only(bottom: 470),
    );
    expect(fullHome, findsOneWidget);
    expect(coverHome, findsNothing);
  });

  testWidgets('la finestra compatta senza piega resta Cover', (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(tester, hub, size: const Size(399, 431));
    expect(coverHome, findsOneWidget);
    expect(find.byType(FlexView), findsNothing);
  });

  testWidgets('sulla Cover bassa le impostazioni restano raggiungibili',
      (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(tester, hub, size: const Size(474, 419.7));
    expect(coverHome, findsOneWidget);
    await tester.tap(find.byKey(const Key('home.brand')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    // Il foglio scorre fino in fondo, dove stanno gli strumenti di sviluppo.
    await tester.ensureVisible(find.text('Sblocco biometrico di prova'));
    await tester.pump();
    expect(find.text('Sblocco biometrico di prova'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Flex segue la piega reale non centrale e porta la domanda e i tasti sotto',
      (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(
      tester,
      hub,
      size: const Size(360, 840),
      features: const [_offCenterFold],
    );
    expect(find.byType(FlexView), findsOneWidget);
    final top = tester.getRect(find.byKey(const Key('flex.top')));
    final hinge = tester.getRect(find.byKey(const Key('flex.hinge')));
    final bottom = tester.getRect(find.byKey(const Key('flex.bottom')));
    expect(top.top, 0);
    expect(top.height, 289);
    expect(hinge.top, 289);
    expect(hinge.height, 22);
    expect(bottom.top, 311);
    expect(bottom.bottom, 840);

    await tester.tap(
      find
          .descendant(
            of: find.byKey(const Key('flex.top')),
            matching: find.byWidgetPredicate(
                (w) => '${w.key}'.startsWith("[<'card.totum"),
              ),
          )
          .first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    expect(tester.takeException(), isNull);
    // Sopra la piega si legge, sotto si agisce.
    final title = tester.getRect(find.byKey(const Key('detail.title')));
    expect(title.bottom, lessThanOrEqualTo(top.bottom));
    expect(
      tester.getRect(find.byKey(const Key('detail.approve'))).top,
      greaterThanOrEqualTo(bottom.top),
    );
  });

  testWidgets('Flex segue i bounds reali anche con cerniera spessa e inset superiore',
      (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(
      tester,
      hub,
      size: const Size(360, 840),
      features: const [_thickOffCenterHinge],
      padding: const EdgeInsets.only(top: 24),
    );
    final top = tester.getRect(find.byKey(const Key('flex.top')));
    final hinge = tester.getRect(find.byKey(const Key('flex.hinge')));
    final bottom = tester.getRect(find.byKey(const Key('flex.bottom')));
    expect(top.top, 24);
    expect(top.height, 236);
    expect(hinge.top, 260);
    expect(hinge.height, 36);
    expect(bottom.top, 296);
    expect(bottom.bottom, 840);
  });

  testWidgets('in orizzontale la piega verticale non attiva Flex',
      (tester) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    await _pumpHome(
      tester,
      hub,
      size: const Size(840, 360),
      features: const [_bookFold],
    );
    expect(fullHome, findsOneWidget);
    expect(find.byType(FlexView), findsNothing);
  });

  group('resolveFlexRegions', () {
    test('senza piega usa la cerniera centrale predefinita', () {
      final regions = resolveFlexRegions(
        viewport: const Size(360, 840),
        displayFeatures: const [],
      );
      expect(regions.topHeight, 409);
      expect(regions.hingeHeight, 22);
      expect(regions.bottomHeight, 409);
    });

    test('piega a filo non centrale: fascia sicura centrata sulla linea', () {
      final regions = resolveFlexRegions(
        viewport: const Size(360, 840),
        displayFeatures: const [_offCenterFold],
      );
      expect(regions.topHeight, 289);
      expect(regions.hingeHeight, 22);
      expect(regions.bottomHeight, 529);
    });

    test('cerniera spessa non centrale: usa i bounds effettivi', () {
      final regions = resolveFlexRegions(
        viewport: const Size(360, 840),
        displayFeatures: const [_thickOffCenterHinge],
      );
      expect(regions.topHeight, 260);
      expect(regions.hingeHeight, 36);
      expect(regions.bottomHeight, 544);
    });

    test('traduce i bounds globali nello spazio del viewport insettato', () {
      final regions = resolveFlexRegions(
        viewport: const Size(360, 816),
        displayFeatures: const [
          DisplayFeature(
            bounds: Rect.fromLTWH(0, 420, 360, 0),
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ],
        topInset: 24,
      );
      expect(regions.topHeight, 385);
      expect(regions.hingeHeight, 22);
      expect(regions.bottomHeight, 409);
    });

    test('i bounds fuori viewport vengono limitati senza inversioni', () {
      final regions = resolveFlexRegions(
        viewport: const Size(360, 840),
        displayFeatures: const [
          DisplayFeature(
            bounds: Rect.fromLTWH(0, 835, 360, 0),
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ],
      );
      expect(regions.topHeight, 824);
      expect(regions.hingeHeight, 16);
      expect(regions.bottomHeight, 0);
    });
  });

  group('resolveMobileMode', () {
    test('sul display esterno la Cover vince anche a 399x441', () {
      expect(
        resolveMobileMode(
          window: const Size(399.16, 441.26),
          flexPosture: false,
          externalDisplay: true,
        ),
        MobileMode.cover,
      );
    });

    test('il display esterno vince sulla postura Flex', () {
      expect(
        resolveMobileMode(
          window: const Size(360, 840),
          flexPosture: true,
          externalDisplay: true,
        ),
        MobileMode.cover,
      );
    });

    test('la piega orizzontale socchiusa resta Flex', () {
      expect(
        resolveMobileMode(
          window: const Size(360, 840),
          flexPosture: true,
          externalDisplay: false,
        ),
        MobileMode.flex,
      );
    });

    test('la finestra interna alta resta Full', () {
      expect(
        resolveMobileMode(
          window: const Size(360, 840),
          flexPosture: false,
          externalDisplay: false,
        ),
        MobileMode.full,
      );
    });

    test('la finestra compatta senza display esterno resta Cover', () {
      expect(
        resolveMobileMode(
          window: const Size(399, 431),
          flexPosture: false,
          externalDisplay: false,
        ),
        MobileMode.cover,
      );
    });

    test('la finestra di continuità 474x419.7 sul display esterno è Cover',
        () {
      expect(
        resolveMobileMode(
          window: const Size(474, 419.7),
          flexPosture: false,
          externalDisplay: false,
        ),
        MobileMode.cover,
      );
    });

    test('la Cover esterna espansa 474x524 resta Cover', () {
      expect(
        resolveMobileMode(
          window: const Size(474, 524),
          flexPosture: false,
          externalDisplay: false,
        ),
        MobileMode.cover,
      );
    });

    test('un interno quadrato grande resta Full', () {
      expect(
        resolveMobileMode(
          window: const Size(673, 841),
          flexPosture: false,
          externalDisplay: false,
        ),
        MobileMode.full,
      );
    });

    test('in orizzontale 840x360 resta Full', () {
      expect(
        resolveMobileMode(
          window: const Size(840, 360),
          flexPosture: false,
          externalDisplay: false,
        ),
        MobileMode.full,
      );
    });
  });
}
