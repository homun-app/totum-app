import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/widgets/desk_theme.dart' show deskClockProvider;
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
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

Future<void> _pumpView(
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

  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  // Il canale con il nome del computer associato, come in produzione.
  final container = ProviderContainer(
    overrides: [
      deskClockProvider.overrideWithValue(
        () => DateTime(2026, 1, 1, 10, 8).millisecondsSinceEpoch,
      ),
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
            required localizedReason,
            required biometricOnly,
          }) async =>
              true,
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

  test('i token semantici light e dark restano distinti e stabili', () {
    expect(TotumColors.light.isDark, isFalse);
    expect(TotumColors.dark.isDark, isTrue);
    expect(TotumColors.light.background, isNot(TotumColors.dark.background));
    expect(TotumColors.light.card, isNot(TotumColors.dark.card));
    expect(TotumColors.light.primary, TotumColors.dark.primary);
    expect(TotumColors.light.stWorking, isNot(TotumColors.dark.stWorking));
    expect(TotumColors.light.stApproval, isNot(TotumColors.dark.stApproval));
  });

  for (final view in _View.values) {
    for (final colors in <(String, TotumColors)>[
      ('light', TotumColors.light),
      ('dark', TotumColors.dark),
    ]) {
      testWidgets(
        '${view.name} ${colors.$1} corrisponde alla golden approvata',
        (tester) async {
          await _pumpView(tester, view, colors.$2);
          await expectLater(
            find.byType(MobileHome),
            matchesGoldenFile(
              'goldens/parity_${view.name}_${colors.$1}.png',
            ),
          );
        },
      );
    }
  }
}
