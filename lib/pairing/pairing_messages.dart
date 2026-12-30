import '../identity/identity_exception.dart';
import '../l10n/l10n.dart';
import 'pairing_exception.dart';
import 'pairing_link.dart';

/// Impronta del computer come la mostra il pairing: le prime sedici cifre a
/// gruppi di quattro, con i puntini a dire che continua.
String groupFingerprint(String pin) {
  final head = pin.substring(0, pin.length < 16 ? pin.length : 16);
  final groups = <String>[];
  for (var i = 0; i < head.length; i += 4) {
    groups.add(head.substring(i, i + 4 > head.length ? head.length : i + 4));
  }
  final more = pin.length > 16 ? '…' : '';
  return '${groups.join(' ')}$more';
}

/// Motivo chiuso e leggibile di un errore del pairing o dell'identità.
///
/// Non riporta mai valori della cerimonia: codici, QR, chiavi, nonce e MAC
/// restano fuori dai messaggi mostrati o registrati. [computer] è il nome
/// del computer della cerimonia, per il motivo che lo nomina; con [typedCode]
/// il codice l'ha scritto la persona, che può averlo sbagliato.
String pairingFailureMessage(
  AppLocalizations l10n,
  Object? error, {
  String? computer,
  bool typedCode = false,
}) {
  if (error is PairingException) {
    return switch (error.code) {
      PairingErrorCode.invalidHex ||
      PairingErrorCode.invalidCode =>
        l10n.pairingInvalidCode,
      PairingErrorCode.invalidQr => l10n.pairingInvalidQr,
      PairingErrorCode.invalidAddress => l10n.pairingInvalidAddress,
      PairingErrorCode.invalidSalt ||
      PairingErrorCode.invalidWindow =>
        l10n.pairingAskNewCode,
      PairingErrorCode.expired => l10n.pairingExpired,
      PairingErrorCode.cancelled => l10n.pairingCancelled,
      PairingErrorCode.attemptsExhausted => l10n.pairingAttemptsExhausted,
      PairingErrorCode.invalidMessage => l10n.pairingInvalidMessage,
      PairingErrorCode.unsupportedSchema => l10n.pairingUnsupportedSchema,
      PairingErrorCode.unexpectedMessage => l10n.pairingUnexpectedMessage,
      PairingErrorCode.confirmationFailed =>
        typedCode ? l10n.pairingWrongCode : l10n.pairingConfirmationFailed,
      PairingErrorCode.channelRejected => l10n.pairingChannelRejected,
      PairingErrorCode.invalidPayload ||
      PairingErrorCode.invalidPublicKey =>
        l10n.pairingInvalidData,
      PairingErrorCode.verificationMismatch => l10n.pairingVerificationMismatch,
      PairingErrorCode.outcomeMismatch => l10n.pairingOutcomeMismatch,
      PairingErrorCode.invalidState => l10n.pairingInvalidState,
      PairingErrorCode.channelUnavailable => l10n.pairingChannelUnavailable,
      PairingErrorCode.connectionLost => l10n.pairingConnectionLost,
      PairingErrorCode.lineTooLong => l10n.pairingMessageTooLarge,
      PairingErrorCode.alreadyAssociated => l10n.pairingAlreadyAssociated(
          computer ?? l10n.computerGeneric,
        ),
    };
  }
  if (error is PairingLinkException) {
    return switch (error.reason) {
      PairingLinkFailure.unreachable => l10n.pairingUnreachable,
      PairingLinkFailure.closed => l10n.pairingConnectionLost,
      PairingLinkFailure.lineTooLong => l10n.pairingMessageTooLarge,
      PairingLinkFailure.invalidMessage => l10n.pairingInvalidMessage,
    };
  }
  if (error is IdentityException) {
    return switch (error.code) {
      IdentityErrorCode.identityLost => l10n.identityLostTitle,
      IdentityErrorCode.unsupportedSchema => l10n.pairingIdentityNewerApp,
      _ => l10n.pairingIdentityUnreadable,
    };
  }
  return l10n.pairingFailed;
}
