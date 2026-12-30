import 'package:totum_flutter/storage/secure_records.dart';

/// Archivio in memoria che conta le scritture e le cancellazioni.
final class FakeSecureRecords implements SecureRecords {
  final Map<String, String> values = {};

  int writes = 0;
  int deletes = 0;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    writes++;
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    deletes++;
    values.remove(key);
  }
}
