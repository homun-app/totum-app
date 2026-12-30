// La conversazione del lavoro aperto (AD-090): i pezzi arrivati dal computer
// messi insieme. Vive soltanto in memoria, finché il lavoro è aperto.

import 'package:flutter/foundation.dart';

import '../protocol/protocol_models.dart';

@immutable
class Conversation {
  const Conversation(
    this.sessionId, {
    this.messages = const <SpokenMessage>[],
    this.before,
    this.partial = false,
    this.loadingEarlier = false,
    this.failed = false,
  });

  final String sessionId;

  /// Dal più vecchio al più recente.
  final List<SpokenMessage> messages;

  /// Da dove chiedere i precedenti, se ce ne sono.
  final String? before;

  /// L'inizio c'era, ma l'agente non lo lascia più leggere.
  final bool partial;
  final bool loadingEarlier;

  /// L'ultima lettura non è riuscita.
  final bool failed;

  Conversation _with({
    List<SpokenMessage>? messages,
    bool loadingEarlier = false,
    bool failed = false,
  }) => Conversation(
    sessionId,
    messages: messages ?? this.messages,
    before: before,
    partial: partial,
    loadingEarlier: loadingEarlier,
    failed: failed,
  );

  Conversation get askingEarlier => _with(loadingEarlier: true);
  Conversation get notRead => _with(failed: true);

  /// Sono arrivati gli ultimi messaggi. Quelli già letti prima restano, se il
  /// pezzo nuovo li tocca; altrimenti in mezzo ne mancherebbero.
  Conversation withLatest(ConversationPage page) {
    if (page.messages.isEmpty && messages.isNotEmpty) return _with();
    final ids = <String>{for (final message in page.messages) message.id};
    final joint = messages.indexWhere((message) => ids.contains(message.id));
    if (joint < 0) return _from(page);
    return _with(
      messages: List<SpokenMessage>.unmodifiable(<SpokenMessage>[
        ...messages.take(joint),
        ...page.messages,
      ]),
    );
  }

  /// Sono arrivati i messaggi prima di [before].
  Conversation withEarlier(ConversationPage page) {
    final ids = <String>{for (final message in messages) message.id};
    return _from(
      ConversationPage(
        messages: List<SpokenMessage>.unmodifiable(<SpokenMessage>[
          ...page.messages.where((message) => !ids.contains(message.id)),
          ...messages,
        ]),
        before: page.before,
        partial: page.partial,
      ),
    );
  }

  Conversation _from(ConversationPage page) => Conversation(
    sessionId,
    messages: page.messages,
    before: page.before,
    partial: page.partial,
  );

  /// Dove comincia ciò che serve adesso: l'ultima cosa detta. Il resto si
  /// legge scorrendo indietro.
  String? get newestId => messages.lastOrNull?.id;

  /// Vero se l'agente ha già detto [text], l'ultimo messaggio dei testi della
  /// sessione, che può essere accorciato.
  bool agentSaid(String text) {
    final wanted = _plain(text);
    final cut = wanted.indexOf('…');
    final head = cut < 0 ? null : wanted.substring(0, cut).trimRight();
    return _recent(Speaker.agent).any((message) {
      final said = _plain(message.text);
      return said.endsWith(wanted) ||
          (head != null && head.isNotEmpty && said.contains(head));
    });
  }

  /// Vero se [text], mandato da questo telefono a [atMs], è già fra i
  /// messaggi. Gli orologi del telefono e del computer non sono lo stesso.
  bool personSaid(String text, int atMs) {
    final wanted = _plain(text);
    return _recent(Speaker.person).any(
      (message) =>
          (message.atUnixMs ?? atMs) >= atMs - _clockSkewMs &&
          _plain(message.text) == wanted,
    );
  }

  Iterable<SpokenMessage> _recent(Speaker from) =>
      messages.reversed.take(12).where((message) => message.from == from);

  static const int _clockSkewMs = 2 * 60 * 1000;
  static final RegExp _spaces = RegExp(r'\s+');
  static String _plain(String text) => text.replaceAll(_spaces, ' ').trim();

  @override
  String toString() => 'Conversation($sessionId, ${messages.length} messages)';
}
