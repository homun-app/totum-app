import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/connection_status.dart';
import 'package:totum_flutter/state/totum_store.dart';

import '../support/language_harness.dart';

ConnectionPresentation _describe(
  ConnectionLifecycleState state, {
  bool hubMissing = false,
  bool identityLost = false,
  bool hasSessions = false,
  String? hubName = 'Mac di casa',
}) =>
    describeConnection(itL10n, 
      state: state,
      hubMissing: hubMissing,
      identityLost: identityLost,
      hasSessions: hasSessions,
      hubName: hubName,
    );

void main() {
  test('a stream aperto i dati sono correnti e non c\'è nulla da dire', () {
    final live = _describe(ConnectionLifecycleState.streaming);
    expect(live.face, ConnectionFace.live);
    expect(live.label, 'Connesso');
    expect(live.title, isNull);
    expect(live.detail, isNull);
    expect(live.canRetry, isFalse);
    expect(live.showsData, isFalse);
  });

  test('prima connessione e prima sincronizzazione: righe scheletro', () {
    for (final (state, face, label) in <(ConnectionLifecycleState, ConnectionFace, String)>[
      (ConnectionLifecycleState.connecting, ConnectionFace.connecting, 'Connessione…'),
      (
        ConnectionLifecycleState.syncingSnapshot,
        ConnectionFace.syncing,
        'Sincronizzazione…',
      ),
      (ConnectionLifecycleState.resyncing, ConnectionFace.syncing, 'Aggiornamento…'),
    ]) {
      final presentation = _describe(state);
      expect(presentation.face, face, reason: '$state');
      expect(presentation.label, label);
      expect(presentation.title, isNull, reason: 'nessun avviso senza dati');
    }
  });

  test('con dati a schermo la riconnessione è uno stato di dati vecchi', () {
    for (final state in <ConnectionLifecycleState>[
      ConnectionLifecycleState.connecting,
      ConnectionLifecycleState.syncingSnapshot,
      ConnectionLifecycleState.resyncing,
      ConnectionLifecycleState.reconnecting,
      ConnectionLifecycleState.disconnected,
    ]) {
      final presentation = _describe(state, hasSessions: true);
      expect(presentation.face, ConnectionFace.stale, reason: '$state');
      expect(presentation.showsData, isTrue);
    }
    expect(
      _describe(ConnectionLifecycleState.connecting, hasSessions: true).label,
      'Riconnessione…',
    );
    expect(
      _describe(ConnectionLifecycleState.resyncing, hasSessions: true).retrying,
      isTrue,
    );
    expect(
      _describe(ConnectionLifecycleState.disconnected, hasSessions: true).retrying,
      isFalse,
    );
  });

  test('computer irraggiungibile: titolo con il nome, consigli e Riprova', () {
    final presentation = _describe(ConnectionLifecycleState.reconnecting);
    expect(presentation.face, ConnectionFace.unreachable);
    expect(presentation.label, 'Riconnessione…');
    expect(presentation.title, 'Non riesco a raggiungere Mac di casa.');
    expect(presentation.detail, allOf(contains('acceso'), contains('Totum'), contains('stessa rete')));
    expect(presentation.canRetry, isTrue);
    expect(presentation.retrying, isTrue);

    // Senza nome associato non si inventa.
    expect(
      _describe(ConnectionLifecycleState.reconnecting, hubName: null).title,
      'Non riesco a raggiungere il computer.',
    );
  });

  test('canale chiuso: lo si dice e si può riprovare', () {
    final presentation = _describe(ConnectionLifecycleState.disconnected);
    expect(presentation.face, ConnectionFace.unreachable);
    expect(presentation.title, 'La connessione con Mac di casa è chiusa.');
    expect(presentation.detail, contains('Aggiorna'));
    expect(presentation.canRetry, isTrue);
  });

  test('revoca, cambio di computer e identità persa chiedono di associare di nuovo', () {
    final revoked = _describe(ConnectionLifecycleState.revoked);
    expect(revoked.face, ConnectionFace.revoked);
    expect(revoked.title, 'Mac di casa non autorizza più questo telefono.');
    expect(revoked.needsPairing, isTrue);
    expect(revoked.canRetry, isFalse);

    final changed = _describe(ConnectionLifecycleState.pinMismatch);
    expect(changed.face, ConnectionFace.computerChanged);
    expect(changed.title, 'Mac di casa ha cambiato identità.');
    expect(changed.needsPairing, isTrue);

    final lost = _describe(ConnectionLifecycleState.disconnected, identityLost: true, hubMissing: true);
    expect(lost.face, ConnectionFace.identityLost);
    expect(lost.title, itL10n.identityLostTitle);
    expect(lost.detail, itL10n.identityLostDetail);
    expect(lost.needsPairing, isTrue);

    // Senza nome le frasi restano grammaticali.
    expect(
      _describe(ConnectionLifecycleState.revoked, hubName: null).title,
      'Il computer non autorizza più questo telefono.',
    );
    expect(
      _describe(ConnectionLifecycleState.pinMismatch, hubName: null).title,
      'Il computer associato ha cambiato identità.',
    );
  });

  test('protocollo non supportato: da aggiornare, senza il motivo grezzo', () {
    final presentation = _describe(ConnectionLifecycleState.unsupportedProtocol);
    expect(presentation.face, ConnectionFace.unsupported);
    expect(presentation.title, 'Versione non compatibile.');
    expect(presentation.detail, contains('Aggiorna'));
    expect(presentation.canRetry, isTrue);
    expect(presentation.detail, isNot(contains('future protocol')));
  });

  test('senza computer associato c\'è solo l\'etichetta', () {
    final presentation = _describe(
      ConnectionLifecycleState.disconnected,
      hubMissing: true,
    );
    expect(presentation.face, ConnectionFace.unpaired);
    expect(presentation.label, 'Nessun computer associato');
    expect(presentation.title, isNull);
  });

  test('l\'età dei dati dice quando e perché sono vecchi', () {
    const now = 1790000000000;
    const tenMinutes = Duration(minutes: 10);
    expect(
      updatedLabel(itL10n, nowMs: now, liveAtMs: now - tenMinutes.inMilliseconds, retrying: true),
      'Aggiornato 10 min fa · riconnessione…',
    );
    expect(
      updatedLabel(itL10n, nowMs: now, liveAtMs: now - tenMinutes.inMilliseconds, retrying: false),
      'Aggiornato 10 min fa · connessione chiusa',
    );
    expect(
      updatedLabel(itL10n, nowMs: now, liveAtMs: null, retrying: true),
      'Aggiornato · riconnessione…',
    );
  });
}
