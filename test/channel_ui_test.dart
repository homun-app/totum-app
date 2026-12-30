import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/totum_transport.dart';
import 'package:totum_flutter/views/mobile_home.dart';
import 'package:totum_flutter/views/onboarding_view.dart';
import 'package:totum_flutter/widgets/home_bar.dart';
import 'package:totum_flutter/widgets/settings_page.dart';
import 'package:totum_flutter/widgets/surfaces.dart';

import 'support/home_harness.dart' show inSettings, workKey;
import 'support/language_harness.dart';

SessionUpdateMessage _approvalEvent() => const SessionUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.event.ui.snap.1',
        type: 'sessionUpdate',
      ),
      session: SessionView(
        sessionId: 'totum.session.ui.1',
        productId: 'claude-code',
        projectId: 'p1',
        revision: 1,
        mode: SessionMode.managed,
        state: ProtocolSessionState.approval,
        capabilities: ['readStatus', 'decideApproval', 'reply'],
      ),
    );

RequestUpdateMessage _pendingApproval() => const RequestUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.event.ui.snap.2',
        type: 'requestUpdate',
      ),
      request: RequestDescriptor(
        requestId: 'req.ui.1',
        sessionId: 'totum.session.ui.1',
        sessionRevision: 1,
        kind: RequestKind.approval,
        action: StructuredAction(
          description: 'Aggiorna la documentazione API',
          digest: '0123456789abcdef',
        ),
        risk: RiskClass.low,
        riskBasis: RiskBasis.reported,
        reportedRisk: RiskClass.low,
      ),
      state: RequestState.pending,
      revision: 1,
    );

Widget _app(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    // L'app vera (`TotumApp`), con la lingua letta dallo stato.
    child: const TotumApp(home: MobileHome()),
  );
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'C2-P07/C3-P01: la UI mostra hub, sessioni del canale e decisioni abilitate',
      (tester) async {
    final transport = _ScriptedChannel();
    final container = ProviderContainer(
      overrides: [
        // Il tema scuro e l'app in italiano, come l'app di prima delle lingue.
        appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
        totumTransportProvider.overrideWithValue(transport),
        ...italianLanguage(),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_app(container));
    await _pumpFrames(tester);

    expect(
      container.read(totumProvider).connectionState,
      ConnectionLifecycleState.streaming,
    );

    // Nome del computer e stato reale del canale nell'intestazione.
    expect(
      find.bySemanticsLabel('Hub di prova · Connesso'),
      findsOneWidget,
    );

    // Sessione reale dallo snapshot; con grant e capability la decisione è
    // abilitata e il motivo di sola lettura di C2 non compare più.
    expect(find.text('Aggiorna la documentazione API'), findsOneWidget);
    await tester.tap(find.text('Aggiorna la documentazione API'));
    await _pumpFrames(tester);
    expect(find.text('decisioni non ancora disponibili'), findsNothing);
    expect(workKey('approve'), findsOneWidget);
    await tester.tap(find.byKey(const Key('detail.back')));
    await _pumpFrames(tester);

    // Le impostazioni riportano il computer associato e il suo stato.
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await _pumpFrames(tester);
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(inSettings('Hub di prova'), findsOneWidget);
    expect(find.text('Connesso'), findsWidgets);
    expect(inSettings('Impostazioni'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('C2-P07: senza hub associato c\'è il benvenuto, senza barra',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
        hubBindingProvider.overrideWith((ref) async => null),
        ...italianLanguage(),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_app(container));
    await _pumpFrames(tester);

    // Il benvenuto prende il posto della home...
    expect(find.byType(OnboardingView), findsOneWidget);
    expect(find.byType(InstrumentSurface), findsNothing);
    expect(find.text(itL10n.welcomeSentence), findsOneWidget);
    for (final step in welcomeStepsIn(itL10n)) {
      expect(find.text(step), findsOneWidget);
    }
    // ...con un solo tasto, quello per associare il computer.
    expect(find.text(itL10n.actionPairComputer), findsOneWidget);
    expect(find.bySemanticsLabel(itL10n.actionPairComputer), findsOneWidget);
    // La barra non c'è: senza computer non c'è nulla da affidare.
    expect(find.byType(HomeBar), findsNothing);
  });

  testWidgets('C2-P07: revoca e cambio computer mostrano l\'avviso di pairing',
      (tester) async {
    final revoked = _FailingTransport(
      const ChannelTransportException(ChannelCloseReason.revoked, 'revocato'),
    );
    final container = ProviderContainer(
      overrides: [
        appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
        totumTransportProvider.overrideWithValue(revoked),
        ...italianLanguage(),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_app(container));
    await _pumpFrames(tester);
    expect(
      find.text('Il computer non autorizza più questo telefono.'),
      findsOneWidget,
    );
    expect(find.text('Associa di nuovo'), findsOneWidget);

    final mismatch = _FailingTransport(
      const ChannelTransportException(
        ChannelCloseReason.pinMismatch,
        'pin diverso',
      ),
    );
    final pinContainer = ProviderContainer(
      overrides: [
        appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
        totumTransportProvider.overrideWithValue(mismatch),
        ...italianLanguage(),
      ],
    );
    addTearDown(pinContainer.dispose);

    await tester.pumpWidget(_app(pinContainer));
    await _pumpFrames(tester);
    expect(
      find.text('Il computer associato ha cambiato identità.'),
      findsOneWidget,
    );
    expect(find.text('Associa di nuovo'), findsOneWidget);
  });
}

/// Canale scriptato in-process: prima consegna una snapshot finale e poi
/// resta in attesa di eventi live, con i grant della `welcome`.
final class _ScriptedChannel implements TotumTransport, ChannelGrantSource {
  bool _connected = false;
  Map<String, Object?>? _open;
  int _receives = 0;
  final Completer<Map<String, Object?>?> _idle =
      Completer<Map<String, Object?>?>();

  @override
  bool get isConnected => _connected;

  @override
  ControllerGrantConfig get grants => const ControllerGrantConfig(
        destinations: <String>{'hub', 'project:p1'},
        allowedKinds: <RequestKind>{RequestKind.approval, RequestKind.input},
        maxClass: RiskClass.medium,
      );

  @override
  int get grantRevision => 3;

  @override
  String get hubName => 'Hub di prova';

  @override
  Future<void> connect() async {
    _connected = true;
  }

  @override
  Future<void> send(Map<String, Object?> document) async {
    if (document['type'] == 'streamOpen') _open = document;
  }

  @override
  Future<Map<String, Object?>?> receive() {
    _receives += 1;
    if (_receives == 1) {
      return Future<Map<String, Object?>?>.value(
        StreamSnapshotMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'hub.ui.snapshot',
            type: 'streamSnapshot',
            correlationId: _open?['id'] as String?,
          ),
          events: [_approvalEvent(), _pendingApproval()],
          isFinal: true,
          cursor: 'c1.g1.s9',
        ).toJson(),
      );
    }
    return _idle.future;
  }

  @override
  Future<void> close() async {
    _connected = false;
    if (!_idle.isCompleted) _idle.complete(null);
  }
}

final class _FailingTransport implements TotumTransport {
  _FailingTransport(this.error);

  final ChannelTransportException error;

  @override
  bool get isConnected => false;

  @override
  Future<void> connect() async => throw error;

  @override
  Future<Map<String, Object?>?> receive() async => throw error;

  @override
  Future<void> send(Map<String, Object?> document) async => throw error;

  @override
  Future<void> close() async {}
}
