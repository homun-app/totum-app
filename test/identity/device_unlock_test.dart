import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:totum_flutter/identity/device_unlock.dart';

import '../support/language_harness.dart';

DeviceUnlock _returning(bool value, {List<Object?>? calls}) {
  return DeviceUnlock(
    authenticate: ({
      required String localizedReason,
      required bool biometricOnly,
    }) async {
      calls?.add([localizedReason, biometricOnly]);
      return value;
    },
  );
}

DeviceUnlock _throwing(Object error) {
  return DeviceUnlock(
    authenticate: ({
      required String localizedReason,
      required bool biometricOnly,
    }) async {
      throw error;
    },
  );
}

Future<void> _expectOutcome(
  LocalAuthExceptionCode code,
  UnlockOutcome expected,
) async {
  expect(
    await _throwing(LocalAuthException(code: code)).unlock(reason: 'Prova'),
    expected,
    reason: 'codice ${code.name}',
  );
}

void main() {
  test('C1-P15: la riuscita riporta success', () async {
    expect(
      await _returning(true).unlock(reason: 'Prova'),
      UnlockOutcome.success,
    );
  });

  test('C1-P15: un esito false senza errore è annullato', () async {
    expect(
      await _returning(false).unlock(reason: 'Prova'),
      UnlockOutcome.cancelled,
    );
  });

  test('C1-P15: il gate chiede solo biometria e passa il motivo', () async {
    final calls = <Object?>[];
    await _returning(true, calls: calls).unlock(reason: 'Prova di sblocco');
    expect(calls, [
      ['Prova di sblocco', true],
    ]);
  });

  test('C1-P15: il motivo lo passa chi chiama, nella lingua dell\'app', () async {
    // Il gate non ha un motivo predefinito: la frase che il telefono mostra
    // arriva dall'app, già nella sua lingua.
    final calls = <Object?>[];
    await _returning(true, calls: calls)
        .unlock(reason: itL10n.biometricConfirmReason);
    expect(calls.single, [itL10n.biometricConfirmReason, true]);
    expect(itL10n.biometricConfirmReason, 'Conferma che sei tu');
    expect(
      enL10n.biometricConfirmReason,
      'Confirm it\'s you',
    );
  });

  test('C1-P15: l\'annullamento dell\'utente e del sistema è annullato',
      () async {
    await _expectOutcome(
      LocalAuthExceptionCode.userCanceled,
      UnlockOutcome.cancelled,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.systemCanceled,
      UnlockOutcome.cancelled,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.timeout,
      UnlockOutcome.cancelled,
    );
  });

  test('C1-P15: hardware, iscrizioni e blocco sono non disponibili',
      () async {
    await _expectOutcome(
      LocalAuthExceptionCode.noBiometricHardware,
      UnlockOutcome.unavailable,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.noBiometricsEnrolled,
      UnlockOutcome.unavailable,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.noCredentialsSet,
      UnlockOutcome.unavailable,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable,
      UnlockOutcome.unavailable,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.temporaryLockout,
      UnlockOutcome.unavailable,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.biometricLockout,
      UnlockOutcome.unavailable,
    );
  });

  test('C1-P15: gli altri errori del dispositivo restano error', () async {
    await _expectOutcome(
      LocalAuthExceptionCode.authInProgress,
      UnlockOutcome.error,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.uiUnavailable,
      UnlockOutcome.error,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.deviceError,
      UnlockOutcome.error,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.unknownError,
      UnlockOutcome.error,
    );
    await _expectOutcome(
      LocalAuthExceptionCode.userRequestedFallback,
      UnlockOutcome.error,
    );
  });

  test('C1-P15: un\'eccezione non del plugin è error senza dettagli',
      () async {
    expect(
      await _throwing(Exception('guasto fittizio')).unlock(reason: 'Prova'),
      UnlockOutcome.error,
    );
  });
}
