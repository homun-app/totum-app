// Di che cosa avvisare, e il silenzio della notte.

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_policy.dart';

SessionNotice notice(NoticeKind kind) => SessionNotice(
  id: kind.name,
  sessionId: 's.${kind.name}',
  kind: kind,
  agentName: 'Claude Code',
);

void main() {
  final all = <SessionNotice>[for (final k in NoticeKind.values) notice(k)];
  final day = DateTime(2026, 12, 24, 15);
  final night = DateTime(2026, 12, 24, 23, 30);

  Iterable<NoticeKind> said({
    Set<NoticeKind>? kinds,
    bool quiet = false,
    DateTime? now,
    bool foreground = false,
    NotificationMemory memory = const NotificationMemory(),
  }) => noticesToSay(
    all,
    memory: memory,
    foreground: foreground,
    kinds: kinds ?? NoticeKind.values.toSet(),
    quietNights: quiet,
    now: now ?? day,
  ).map((n) => n.kind);

  test('solo i tipi scelti', () {
    expect(said(), NoticeKind.values);
    expect(
      said(kinds: <NoticeKind>{NoticeKind.finished}),
      <NoticeKind>[NoticeKind.finished],
    );
  });

  test('di notte arrivano solo i permessi, se lo si è chiesto', () {
    expect(said(quiet: true, now: night), <NoticeKind>[
      NoticeKind.authorization,
    ]);
    expect(said(quiet: true, now: DateTime(2026, 12, 25, 7, 59)), hasLength(1));
    expect(said(quiet: true, now: DateTime(2026, 12, 25, 8)), hasLength(4));
    expect(said(quiet: true, now: DateTime(2026, 12, 24, 21, 59)), hasLength(4));
    expect(said(now: night), hasLength(4));
  });

  test('un permesso spento tace anche di notte', () {
    expect(
      said(quiet: true, now: night, kinds: <NoticeKind>{NoticeKind.finished}),
      isEmpty,
    );
  });

  test('con l\'app davanti si vede tutto: nulla torna fuori la mattina', () {
    expect(said(quiet: true, now: night, foreground: true), hasLength(4));
  });

  test('una notifica già a schermo non sparisce alle 22', () {
    final shown = notice(NoticeKind.finished);
    expect(
      said(
        quiet: true,
        now: night,
        memory: NotificationMemory(
          notified: <String, SessionNotice>{shown.id: shown},
        ),
      ),
      <NoticeKind>[NoticeKind.authorization, NoticeKind.finished],
    );
  });

  test('il silenzio finisce alle 8 del mattino dopo', () {
    expect(quietEnd(night), DateTime(2026, 12, 25, 8));
    expect(quietEnd(DateTime(2026, 12, 25, 3)), DateTime(2026, 12, 25, 8));
    expect(quietEnd(day), isNull);
  });
}
