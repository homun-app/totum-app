import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Accesso minimo all'archivio protetto della piattaforma.
///
/// L'interfaccia esiste per poter provare la custodia senza il canale nativo:
/// la produzione usa soltanto [PlatformSecureRecords].
abstract interface class SecureRecords {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Archivio della piattaforma: Keychain `ThisDeviceOnly` su iOS, cifratura con
/// chiave del Keystore su Android.
///
/// `resetOnError` è disattivato: una cancellazione silenziosa dell'identità
/// non è accettabile.
FlutterSecureStorage defaultSecureStorage() => const FlutterSecureStorage(
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.unlocked_this_device,
      ),
      aOptions: AndroidOptions(resetOnError: false),
    );

final class PlatformSecureRecords implements SecureRecords {
  PlatformSecureRecords({FlutterSecureStorage? storage})
      : _storage = storage ?? defaultSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
