// Quanta conferma serve per mandare qualcosa dal telefono, scelta dalla
// persona il 24 dicembre 2026: rispondere è un tocco, avviare vuole l'impronta.
//
// Non riguarda i permessi: un comando rischioso, che il rischio lo dica il
// computer, vuole sempre pressione e impronta.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_settings.dart';

enum SendConfirmation {
  /// Un tocco per rispondere, l'impronta per avviare un lavoro nuovo.
  start,

  /// Un tocco per tutto.
  none,

  /// L'impronta per tutto.
  all;

  /// Vero se scegliere questa invece di [current] toglie una protezione.
  bool weakens(SendConfirmation current) =>
      _strength[this]! < _strength[current]!;

  static const Map<SendConfirmation, int> _strength = <SendConfirmation, int>{
    none: 0,
    start: 1,
    all: 2,
  };
}

final class SendConfirmationNotifier extends Notifier<SendConfirmation> {
  @override
  SendConfirmation build() =>
      ref.watch(appSettingsProvider.select((settings) => settings.sends));
}

final sendConfirmationProvider =
    NotifierProvider<SendConfirmationNotifier, SendConfirmation>(
      SendConfirmationNotifier.new,
    );
