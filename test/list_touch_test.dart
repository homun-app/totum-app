// L'elenco non si sposta sotto il dito, e un tocco apre la scheda che c'era.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show listTapSettle;

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

Finder card(String id) => find.byKey(Key('card.$id'));

void main() {
  late ScenarioHub hub;
  late ProviderContainer container;

  void job(String id, ProtocolSessionState state, int revision) =>
      hub.publishSession(
        SessionView(
          sessionId: id,
          productId: 'claude-code',
          projectId: 'proj.alpha',
          projectLabel: 'negozio',
          revision: revision,
          mode: SessionMode.observed,
          state: state,
          capabilities: const <String>['readStatus', 'decideApproval'],
          unavailableCapabilities: const <UnavailableCapability>[],
        ),
      );

  Future<void> open(WidgetTester tester) async {
    hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    container = await pumpHome(
      tester,
      size: const Size(360, 840),
      transport: CountingChannel(FixtureChannel(hub.transport)),
    );
    job('s.uno', ProtocolSessionState.working, 1);
    job('s.due', ProtocolSessionState.working, 1);
    await settle(tester);
    await tester.pump(listTapSettle);
  }

  /// Ora «s.due» chiede un permesso: la sua scheda va in cima, più alta.
  Future<void> asks(WidgetTester tester) async {
    hub.raiseApprovalRequest(sessionId: 's.due', action: 'rm -rf build');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  }

  String? opened() => switch (container.read(totumProvider).sheet) {
    DetailSheet(:final id) => id,
    _ => null,
  };

  testWidgets('con il dito giù niente si sposta, e si apre quella toccata', (
    tester,
  ) async {
    await open(tester);
    final place = tester.getRect(card('s.uno'));
    final finger = await tester.startGesture(place.center);
    await tester.pump(const Duration(milliseconds: 20));
    await asks(tester);
    expect(tester.getRect(card('s.uno')), place);
    await finger.up();
    await settle(tester);
    expect(opened(), 's.uno');
    container.read(totumProvider.notifier).closeSheet();
    await settle(tester);
    // Alzato il dito, l'elenco si aggiorna.
    expect(tester.getRect(card('s.uno')), isNot(place));
    await closeHome(tester, container);
  });

  testWidgets('appena spostate, le schede non rispondono al tocco', (
    tester,
  ) async {
    await open(tester);
    final place = tester.getRect(card('s.uno')).center;
    final other = tester.getRect(card('s.due')).center;
    await asks(tester);
    // Dove si mirava adesso c'è altro.
    await tester.tapAt(place);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(other);
    await tester.pump(const Duration(milliseconds: 50));
    expect(opened(), isNull);
    await tester.pump(listTapSettle);
    await tester.tap(card('s.uno'));
    await settle(tester);
    expect(opened(), 's.uno');
    await closeHome(tester, container);
  });

  testWidgets('scorrere non blocca il tocco dopo', (tester) async {
    await open(tester);
    await tester.drag(card('s.uno'), const Offset(0, -30));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(card('s.uno'));
    await settle(tester);
    expect(opened(), 's.uno');
    await closeHome(tester, container);
  });
}
