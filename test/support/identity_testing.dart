import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/identity_exception.dart';

void expectIdentityError(
  void Function() body,
  IdentityErrorCode code,
) {
  try {
    body();
    fail('attesa IdentityException con codice ${code.name}');
  } on IdentityException catch (error) {
    expect(error.code, code, reason: error.detail);
  }
}

/// Punto compresso sintatticamente valido ma diverso da qualunque chiave
/// generata dalle prove.
const otherCompressedPublicKey = '02abababababababababababababababab'
    'abababababababababababababababab';

const otherCertificateSha256 = 'aa0f9a1c2b3d4e5f60718293a4b5c6d7'
    'e8f90a1b2c3d4e5f60718293a4b5c6d7';
