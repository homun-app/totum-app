import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/mobile_home.dart';

import 'support/fake_notification_center.dart';
import 'support/fixture_channel.dart';
import 'support/language_harness.dart';

const DisplayFeature _tabletopFold = DisplayFeature(
  bounds: Rect.fromLTWH(0, 380, 390, 36),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

enum _View { cover, full, flex }

/// Golden del foglio «Nuova attività» (C4): l'elenco arrivato, l'istruzione
/// scritta e il tasto abilitato. Si aggiornano soltanto dopo una revisione
/// esplicita con `flutter test --update-goldens test/start_sheet_golden_test.dart`.
Future<void> _pumpSheet(
  WidgetTester tester,
  _View view,
  TotumColors colors,
) async {
  tester.view.physicalSize = view == _View.cover
      ? const Size(360, 360)
      : const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final hub = ScenarioHub.sessionStart();
  addTearDown(hub.transport.close);
  // Il canale con il nome dell'hub associato: è quello che il tasto nomina.
  final container = ProviderContainer(
    overrides: [
      appThemeProvider.overrideWithBuild(
        (ref, _) => colors.isDark ? AppTheme.dark : AppTheme.light,
      ),
      totumTransportProvider.overrideWithValue(
        FixtureChannel(hub.transport),
      ),
      notificationCenterProvider.overrideWithValue(FakeNotificationCenter()),
      deviceUnlockProvider.overrideWithValue(
        DeviceUnlock(
          authenticate: ({
            required String localizedReason,
            required bool biometricOnly,
          }) async => true,
        ),
      ),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
    ],
  );
  addTearDown(container.dispose);
  final platformView = WidgetsBinding.instance.platformDispatcher.views.first;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      // L'app vera (`TotumApp`), con la lingua letta dallo stato.
      child: TotumApp(
        builder: (context, child) => MediaQuery(
          data: MediaQueryData.fromView(platformView).copyWith(
            displayFeatures: view == _View.flex
                ? const <DisplayFeature>[_tabletopFold]
                : const <DisplayFeature>[],
            disableAnimations: true,
          ),
          child: child!,
        ),
      ),
    ),
  );
  for (var i = 0; i < 300; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (container.read(totumProvider).connectionState ==
        ConnectionLifecycleState.streaming) {
      break;
    }
  }
  expect(
    container.read(totumProvider).connectionState,
    ConnectionLifecycleState.streaming,
  );

  container.read(totumProvider.notifier).setStartDraft(
        const StartDraft(prompt: 'Spiega cosa cambia in questa branch.'),
      );
  container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
  for (var i = 0; i < 300; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (container.read(totumProvider).projects.status ==
        ProjectCatalogStatus.ready) {
      break;
    }
  }
  expect(
    container.read(totumProvider).projects.status,
    ProjectCatalogStatus.ready,
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final weight in <FontWeight>[
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ]) {
      TotumFonts.sans(fontWeight: weight);
    }
    TotumFonts.mono();
    TotumFonts.brand();
    GoogleFonts.geistTextTheme();
    await GoogleFonts.pendingFonts();
  });

  final cases = <(String, _View, TotumColors)>[
    ('full_light', _View.full, TotumColors.light),
    ('full_dark', _View.full, TotumColors.dark),
    ('cover_dark', _View.cover, TotumColors.dark),
    ('flex_dark', _View.flex, TotumColors.dark),
  ];

  for (final (name, view, colors) in cases) {
    testWidgets('il foglio Nuova attività $name corrisponde alla golden',
        (tester) async {
      await _pumpSheet(tester, view, colors);
      await expectLater(
        find.byType(MobileHome),
        matchesGoldenFile('goldens/new_task_$name.png'),
      );
    });
  }
}
