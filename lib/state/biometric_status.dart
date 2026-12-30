import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/device_unlock.dart';

/// Biometria del telefono per lo sblocco delle azioni a rischio alto (Q21).
enum BiometricStatus {
  /// Face ID, Touch ID o una biometria equivalente sono configurati.
  available,

  /// Il telefono non ha una biometria configurata.
  unavailable,

  /// Non si è potuto verificare.
  unknown,
}

/// Disponibilità della biometria sul telefono, per le impostazioni: si limita
/// a chiederlo al sistema, senza mostrare alcun prompt.
final biometricStatusProvider = FutureProvider<BiometricStatus>((ref) async {
  try {
    return await DeviceUnlock.isDeviceSupported()
        ? BiometricStatus.available
        : BiometricStatus.unavailable;
  } on Object {
    return BiometricStatus.unknown;
  }
});
