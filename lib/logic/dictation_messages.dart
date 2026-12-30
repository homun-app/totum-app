// Cosa dice la dettatura in parole: perché non parte, perché si è fermata e
// dove va l'audio. Stessa forma delle altre ricevute ([UserMessage]): titolo,
// cosa fare e, soltanto per chi diagnostica, il codice del motore.

import '../voice/dictation.dart';
import 'user_messages.dart';

/// Perché il telefono non può dettare, con il motivo chiuso.
UserMessage dictationBlockedMessage(DictationUnavailableReason reason) {
  return switch (reason) {
    DictationUnavailableReason.permissionDenied => UserMessage(
      (l10n) => l10n.dictationNoMicrophoneTitle,
      action: (l10n) => l10n.dictationNoMicrophoneAction,
    ),
    DictationUnavailableReason.speechServiceMissing => UserMessage(
      (l10n) => l10n.dictationNoServiceTitle,
      action: (l10n) => l10n.dictationNoServiceAction,
    ),
    DictationUnavailableReason.serviceNotChosen => UserMessage(
      (l10n) => l10n.dictationAskServiceTitle,
      action: (l10n) => l10n.dictationAskServiceAction,
    ),
  };
}

/// L'ascolto si è interrotto prima di un risultato: cosa è successo e cosa
/// fare. Il codice del motore sta a parte, per chi diagnostica.
UserMessage dictationFailureMessage(DictationFailure failure) {
  final code = failure.code;
  return switch (failure.kind) {
    DictationFailureKind.noSpeech => UserMessage(
      (l10n) => l10n.dictationNoSpeechTitle,
      action: (l10n) => l10n.dictationNoSpeechAction,
      code: code,
    ),
    DictationFailureKind.network => UserMessage(
      (l10n) => l10n.dictationNetworkTitle,
      action: (l10n) => l10n.dictationNetworkAction,
      code: code,
    ),
    DictationFailureKind.audio => UserMessage(
      (l10n) => l10n.dictationAudioTitle,
      action: (l10n) => l10n.dictationAudioAction,
      code: code,
    ),
    DictationFailureKind.busy => UserMessage(
      (l10n) => l10n.dictationBusyTitle,
      action: (l10n) => l10n.dictationBusyAction,
      code: code,
    ),
    DictationFailureKind.languageNotSupported => UserMessage(
      (l10n) => l10n.dictationLanguageTitle,
      action: (l10n) => l10n.dictationLanguageAction,
      code: code,
    ),
    DictationFailureKind.speechDisabled => UserMessage(
      (l10n) => l10n.dictationDisabledTitle,
      action: (l10n) => l10n.dictationDisabledAction,
      code: code,
    ),
    // Il permesso è stato tolto mentre si dettava: le stesse parole del
    // blocco, con il codice del motore.
    DictationFailureKind.permissionDenied => UserMessage(
      (l10n) => l10n.dictationNoMicrophoneTitle,
      action: (l10n) => l10n.dictationNoMicrophoneAction,
      code: code,
    ),
    DictationFailureKind.listenFailed => UserMessage(
      (l10n) => l10n.dictationListenFailedTitle,
      action: (l10n) => l10n.dictationListenFailedAction,
      code: code,
    ),
    DictationFailureKind.unknown => UserMessage(
      (l10n) => l10n.dictationInterruptedTitle,
      action: (l10n) => l10n.dictationInterruptedAction,
      code: code,
    ),
  };
}

/// Quando le impostazioni del telefono possono cambiare qualcosa: un
/// permesso negato o il riconoscimento vocale spento.
bool dictationSettingsCanHelp(DictationFailureKind kind) => switch (kind) {
  DictationFailureKind.permissionDenied ||
  DictationFailureKind.speechDisabled => true,
  _ => false,
};
