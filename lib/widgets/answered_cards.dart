import 'dart:async';

import '../models/models.dart';

/// Per quanto resta una scheda a cui si è appena risposto.
const Duration sentStays = Duration(milliseconds: 1500);

/// Le schede a cui si è appena risposto, com'erano dopo l'invio: restano dove
/// sono un momento, così si legge che cosa è partito e la prossima non prende
/// il loro posto sotto il dito.
class AnsweredCards {
  AnsweredCards({required this.onGone});

  /// Una scheda ha finito di restare: l'elenco si ridisegna.
  final void Function() onGone;

  final Map<String, Session> _sent = <String, Session>{};
  final Map<String, Timer> _staying = <String, Timer>{};

  List<Session> hold(List<Session> sessions) {
    final shown = <Session>[
      for (final s in sessions)
        if (_sent[s.id] case final before? when !s.needsPerson)
          _stay(before)
        else
          s,
    ];
    _sent.removeWhere((id, _) => !_staying.containsKey(id));
    for (final s in shown) {
      if (s.needsPerson && s.requestSent) {
        _sent[s.id] = s;
      } else {
        _leave(s.id);
      }
    }
    return shown;
  }

  Session _stay(Session s) {
    _staying[s.id] ??= Timer(sentStays, () {
      _leave(s.id);
      onGone();
    });
    return s;
  }

  void _leave(String id) {
    _sent.remove(id);
    _staying.remove(id)?.cancel();
  }

  /// Da chiamare anche quando l'elenco se ne va: ferma i timer.
  void forget() {
    for (final id in <String>{..._sent.keys, ..._staying.keys}) {
      _leave(id);
    }
  }
}
