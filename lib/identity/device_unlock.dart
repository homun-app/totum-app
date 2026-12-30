import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

/// Esito chiuso dello sblocco biometrico locale.
enum UnlockOutcome { success, cancelled, unavailable, error }

/// Firma del gate, sostituibile in prova al posto del plugin.
typedef BiometricAuthenticate = Future<bool> Function({
  required String localizedReason,
  required bool biometricOnly,
});

/// Gate biometrico applicativo sopra `local_auth`.
///
/// Il pairing non richiede biometria: in C1 il modulo è provato da solo e il
/// suo uso prima delle operazioni sensibili resta Q21/C2.
class DeviceUnlock {
  DeviceUnlock({BiometricAuthenticate? authenticate})
      : _authenticate = authenticate ?? _authenticateWithPlatform;

  final BiometricAuthenticate _authenticate;

  /// [reason] è la frase che il telefono mostra nella domanda: la passa chi
  /// chiama, nella lingua dell'app (`AppLocalizations`), perché qui non c'è
  /// un contesto da cui leggerla.
  Future<UnlockOutcome> unlock({required String reason}) async {
    try {
      final authenticated = await _authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
      return authenticated ? UnlockOutcome.success : UnlockOutcome.cancelled;
    } on LocalAuthException catch (exception) {
      return switch (exception.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout => UnlockOutcome.cancelled,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => UnlockOutcome.unavailable,
        _ => UnlockOutcome.error,
      };
    } on Exception {
      return UnlockOutcome.error;
    }
  }

  /// Dice se il telefono può chiedere una biometria, senza mostrare alcun
  /// prompt. Con un lettore di schermo o senza hardware configurato è falso.
  static Future<bool> isDeviceSupported() =>
      LocalAuthentication().isDeviceSupported();

  static Future<bool> _authenticateWithPlatform({
    required String localizedReason,
    required bool biometricOnly,
  }) {
    return LocalAuthentication().authenticate(
      localizedReason: localizedReason,
      biometricOnly: biometricOnly,
      // Senza, Android aggiunge due righe sue in inglese.
      authMessages: const <AuthMessages>[
        AndroidAuthMessages(signInTitle: 'Totum', signInHint: ''),
      ],
    );
  }
}
