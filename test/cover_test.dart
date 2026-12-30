import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/views/home_view.dart';

import 'support/language_harness.dart';

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('la fascia di sistema resta libera, anche col dettaglio aperto',
      (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(411, 411)
      ..padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          totumTransportProvider.overrideWith((ref) => FixtureTransport()),
          ...italianLanguage(),
        ],
        child: const TotumApp(home: Scaffold(body: HomeView(cover: true))),
      ),
    );
    await _pumpFrames(tester);
    final brand = find.byKey(const Key('home.brand'));
    expect(tester.getTopLeft(brand).dy, greaterThanOrEqualTo(24));
    await tester.tap(find.byKey(const Key('card.totum.session.1')));
    await _pumpFrames(tester);
    final back = find.byKey(const Key('detail.back'));
    expect(tester.getTopLeft(back).dy, greaterThanOrEqualTo(24));
  });
}
