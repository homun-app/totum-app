// La decisione «notificare o no», pura: niente plugin, niente provider.
//
// Una notifica dice che cosa è successo e con quale strumento: «OpenCode ha
// finito». Nessun nome di computer o progetto, nessun titolo, comando o testo
// dell'agente e nessun identificativo lasciano il processo (TB-15, AD-076).
// Lo stesso vale per la memoria qui sotto, che pure resta nel processo:
// identificativi e nomi di strumenti, mai contenuti.

import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';

/// Ciò che le notifiche ricordano. Vive soltanto nella memoria del processo
/// (TB-15) e non contiene che identificativi.
@immutable
class NotificationMemory {
  const NotificationMemory({
    this.seen = const <String>{},
    this.notified = const <String, SessionNotice>{},
    this.recent = const <String>[],
  });

  /// Ciò che è già comparso, per identificativo: la prima comparsa vale
  /// una volta sola, poi revisioni e risincronizzazioni non la rifanno
  /// comparire.
  final Set<String> seen;

  /// Ciò che si è notificato e vale ancora, nell'ordine in cui è arrivato: è
  /// quello che la notifica conta.
  final Map<String, SessionNotice> notified;

  /// Le sessioni notificate, dalla più vecchia alla più recente. È dove il
  /// tocco sulla notifica può portare l'app, e sopravvive al ritorno in primo
  /// piano perché il tocco arriva anche dopo.
  final List<String> recent;
}

/// Cosa c'è da fare sul telefono dopo un cambiamento dello store.
sealed class NotificationEffect {
  const NotificationEffect();
}

/// Mostra la notifica delle richieste, o aggiorna il suo testo.
final class ShowRequests extends NotificationEffect {
  const ShowRequests(this.body);

  /// Uno dei corpi fissi, nella lingua di quando lo si mostra: la notifica
  /// cambia lingua insieme all'app.
  final LocalizedText body;
}

/// Toglie la notifica: le richieste notificate sono risolte, oppure la
/// persona è tornata sull'app.
final class ClearRequests extends NotificationEffect {
  const ClearRequests();
}

/// Nulla da cambiare.
final class KeepRequests extends NotificationEffect {
  const KeepRequests();
}

/// La memoria dopo la decisione e cosa c'è da fare.
@immutable
class NotificationStep {
  const NotificationStep(this.memory, this.effect);

  final NotificationMemory memory;
  final NotificationEffect effect;
}

/// Il corpo della notifica per [notified]: di una sessione si dice che cosa è
/// successo e con quale strumento, più sessioni si
/// contano, con i nomi degli strumenti.
LocalizedText notificationBodyFor(Iterable<SessionNotice> notified) {
  final sessions = <String>{
    for (final notice in notified) notice.sessionId,
  };
  if (sessions.length > 1) {
    final count = sessions.length;
    final waiting = notified.every((notice) => notice.kind.waits);
    final agents = <String>{for (final notice in notified) notice.agentName};
    return (AppLocalizations l10n) {
      final counted = waiting
          ? l10n.notificationGroupedBody(count)
          : l10n.notificationNewsBody(count);
      return '$counted: ${agents.join(', ')}';
    };
  }
  final SessionNotice(:kind, agentName: agent) = notified.last;
  return (AppLocalizations l10n) => switch (kind) {
        NoticeKind.authorization => l10n.noticeAuthorization(agent),
        NoticeKind.answer => l10n.noticeAnswer(agent),
        NoticeKind.finished => l10n.noticeFinished(agent),
        NoticeKind.failed => l10n.noticeFailed(agent),
      };
}

/// Quando finisce il silenzio della notte in cui cade [now], o `null` di
/// giorno. Va dalle 22 alle 8, nell'ora del telefono.
DateTime? quietEnd(DateTime now) => switch (now.hour) {
  >= 22 => DateTime(now.year, now.month, now.day + 1, 8),
  < 8 => DateTime(now.year, now.month, now.day, 8),
  _ => null,
};

/// Ciò di cui la persona vuole essere avvisata adesso. Il resto si tace senza
/// darlo per visto, così la mattina si dice ciò che vale ancora. Con l'app
/// davanti invece si vede tutto, e ciò che è già a schermo non si toglie.
List<SessionNotice> noticesToSay(
  Iterable<SessionNotice> notices, {
  required NotificationMemory memory,
  required bool foreground,
  required Set<NoticeKind> kinds,
  required bool quietNights,
  required DateTime now,
}) {
  final quiet = quietNights && quietEnd(now) != null;
  return <SessionNotice>[
    for (final notice in notices)
      if (foreground ||
          memory.notified.containsKey(notice.id) ||
          (kinds.contains(notice.kind) &&
              (!quiet || notice.kind == NoticeKind.authorization)))
        notice,
  ];
}

/// La decisione dopo un cambiamento dello store.
///
/// [notices] è ciò di cui avvisare adesso. [complete] dice se
/// l'elenco è la verità intera (stream aperto) oppure un momento in cui può
/// essere incompleto (snapshot a parti, risincronizzazione): finché non lo è,
/// una richiesta scomparsa non si dà per risolta. [foreground] dice se la
/// persona sta guardando l'app; [withoutTexts] sono le sessioni in elenco di cui
/// i testi non sono ancora arrivati: di loro ciò che i testi dicevano resta.
///
/// Si notifica una richiesta nuova in attesa, alla sua prima comparsa,
/// soltanto mentre l'app non è in primo piano. Una richiesta comparsa in primo
/// piano è stata vista e non si notifica mai.
NotificationStep decideNotification(
  NotificationMemory memory, {
  required Iterable<SessionNotice> notices,
  required bool complete,
  Set<String> withoutTexts = const <String>{},
  required bool foreground,
}) {
  final current = <String, SessionNotice>{
    for (final notice in notices) notice.id: notice,
  };

  // La persona sta guardando l'app: ciò che è in attesa l'ha visto, e le
  // notifiche si tolgono. Dove può portare il tocco lo si ricorda ancora,
  // perché il tocco su una notifica arriva anche dopo il ritorno.
  if (foreground) {
    final recent = <String>[...memory.recent];
    if (complete) {
      final sessions = <String>{
        for (final request in current.values) request.sessionId,
      };
      recent.removeWhere((sessionId) => !sessions.contains(sessionId));
    }
    return NotificationStep(
      NotificationMemory(
        seen: <String>{...memory.seen, ...current.keys},
        recent: List<String>.unmodifiable(recent),
      ),
      memory.notified.isEmpty
          ? const KeepRequests()
          : const ClearRequests(),
    );
  }

  final seen = <String>{...memory.seen};
  final notified = <String, SessionNotice>{...memory.notified};
  final recent = <String>[...memory.recent];
  var touched = false;
  var countChanged = false;

  for (final request in current.values) {
    // Già comparsa: una revisione o una risincronizzazione non la rifà
    // comparire, e una vista in primo piano non si notifica mai.
    if (!seen.add(request.id)) continue;
    touched = true;
    if (request.said) continue;
    notified[request.id] = request;
    recent
      ..remove(request.sessionId)
      ..add(request.sessionId);
    countChanged = true;
  }

  // Risolte, scadute o scomparse dal journal: si tolgono soltanto quando
  // l'elenco è la verità intera, altrimenti una risincronizzazione (che
  // svuota l'elenco un istante) toglierebbe una notifica ancora vera.
  if (complete) {
    for (final notice in notified.values.toList(growable: false)) {
      if (current.containsKey(notice.id)) continue;
      if (notice.fromTexts && withoutTexts.contains(notice.sessionId)) continue;
      notified.remove(notice.id);
      touched = true;
      countChanged = true;
    }
    final sessions = <String>{
      for (final notice in current.values) notice.sessionId,
      for (final notice in notified.values) notice.sessionId,
    };
    final before = recent.length;
    recent.removeWhere((sessionId) => !sessions.contains(sessionId));
    if (recent.length != before) touched = true;
  }

  if (!touched) return NotificationStep(memory, const KeepRequests());
  return NotificationStep(
    NotificationMemory(
      seen: Set<String>.unmodifiable(seen),
      notified: Map<String, SessionNotice>.unmodifiable(notified),
      recent: List<String>.unmodifiable(recent),
    ),
    switch ((countChanged, notified.isEmpty)) {
      (false, _) => const KeepRequests(),
      (true, true) => const ClearRequests(),
      (true, false) => ShowRequests(notificationBodyFor(notified.values)),
    },
  );
}

/// Non c'è più un computer associato: delle richieste di prima non resta
/// nulla, e la notifica si toglie.
NotificationStep forgetNotifications() =>
    const NotificationStep(NotificationMemory(), ClearRequests());

/// La sessione su cui portare l'app al tocco sulla notifica: l'ultima che è
/// stata notificata e aspetta ancora. `null` se non ce n'è nessuna: la
/// richiesta nel frattempo è stata risolta, oppure il processo è ripartito e
/// non ricorda più nulla, e si resta dov'era l'app.
String? notificationTapTarget(
  NotificationMemory memory,
  Iterable<SessionNotice> notices,
) {
  final sessions = <String>{for (final notice in notices) notice.sessionId};
  for (final sessionId in memory.recent.reversed) {
    if (sessions.contains(sessionId)) return sessionId;
  }
  return null;
}
