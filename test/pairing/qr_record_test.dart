import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/flow.dart'
    show pairingClockSkewMs, pairingWindowMs;
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/qr_record.dart';

const int _nowMs = 1790000000000;
const String _id = '00112233445566778899aabbccddeeff';
const String _code = '0123456789abcdef0123456789abcdef'
    '0123456789abcdef0123456789abcdef';
const String _salt = 'f0e1d2c3b4a5968778695a4b3c2d1e0f';
const String _pin = 'aa0f9a1c2b3d4e5f60718293a4b5c6d7'
    'e8f90a1b2c3d4e5f60718293a4b5c6d7';
const int _exp = _nowMs + 60000;

String _qr({
  String id = _id,
  String code = _code,
  String salt = _salt,
  String pin = _pin,
  String exp = '$_exp',
  String name = 'Mac%20di%20prova',
  String? tls,
  List<String> addr = const ['192.168.1.10:7777'],
  String extra = '',
}) {
  final parts = <String>[
    'id=$id',
    'code=$code',
    'salt=$salt',
    'exp=$exp',
    'pin=$pin',
    'name=$name',
    if (tls != null) 'tls=$tls',
    for (final value in addr) 'addr=$value',
    if (extra.isNotEmpty) extra,
  ];
  return 'totum://pair/1?${parts.join('&')}';
}

void _expectInvalid(String text) {
  expect(
    () => PairingQr.parse(text, nowMs: _nowMs),
    throwsA(
      isA<PairingException>().having(
        (error) => error.code,
        'code',
        PairingErrorCode.invalidQr,
      ),
    ),
  );
}

void _expectInvalidAddress(String text) {
  expect(
    () => PairingQr.parse(text, nowMs: _nowMs),
    throwsA(
      isA<PairingException>().having(
        (error) => error.code,
        'code',
        PairingErrorCode.invalidAddress,
      ),
    ),
  );
}

void main() {
  test('C1-P11: il QR canonico è accettato e i campi coincidono', () {
    final record = PairingQr.parse(_qr(), nowMs: _nowMs);
    expect(record.pairingId, _id);
    expect(record.code, _code);
    expect(record.salt, _salt);
    expect(record.expiresAtMs, _exp);
    expect(record.certificateSha256, _pin);
    expect(record.hubName, 'Mac di prova');
    expect(record.addresses, ['192.168.1.10:7777']);
    expect(record.toString(), 'PairingQr(..)');
    expect(record.toString(), isNot(contains(_code)));
  });

  test('C1-P11: più indirizzi e IPv6 fra parentesi sono ammessi', () {
    final record = PairingQr.parse(
      _qr(addr: ['192.168.1.10:7777', '[::1]:9000']),
      nowMs: _nowMs,
    );
    expect(record.addresses, ['192.168.1.10:7777', '[::1]:9000']);
  });

  test('C2-P01: la porta del canale è opzionale e canonica', () {
    final without = PairingQr.parse(_qr(), nowMs: _nowMs);
    expect(without.channelPort, isNull);
    expect(without.channelAddresses, isEmpty);

    final record = PairingQr.parse(_qr(tls: '47100'), nowMs: _nowMs);
    expect(record.channelPort, 47100);
    expect(
      record.channelAddresses,
      ['192.168.1.10:47100'],
    );

    final ipv6 = PairingQr.parse(
      _qr(tls: '65535', addr: ['192.168.1.10:7777', '[fe80::1]:9000']),
      nowMs: _nowMs,
    );
    expect(
      ipv6.channelAddresses,
      ['192.168.1.10:65535', '[fe80::1]:65535'],
    );

    expect(PairingQr.parse(_qr(tls: '1024'), nowMs: _nowMs).channelPort, 1024);
  });

  test('C2-P01: porta del canale malformata, duplicata o fuori intervallo',
      () {
    for (final value in ['0', '80', '08080', '65536', '47100x', 'abc', '']) {
      _expectInvalid(_qr(tls: value));
    }
    _expectInvalid('${_qr(tls: '47100')}&tls=47101');
  });

  test('C1-P11: schema, host, versione e frammenti estranei sono rifiutati', () {
    _expectInvalid(_qr().replaceFirst('totum://', 'totumx://'));
    _expectInvalid(_qr().replaceFirst('pair/1', 'pair/2'));
    _expectInvalid('${_qr()}#frammento');
    _expectInvalid('${_qr()}&x=1');
  });

  test('C1-P11: esadecimali non canonici sono rifiutati', () {
    _expectInvalid(_qr(id: _id.toUpperCase()));
    _expectInvalid(_qr(code: _code.substring(2)));
    _expectInvalid(_qr(salt: '0'));
    _expectInvalid(_qr(pin: _pin.substring(4)));
    _expectInvalid(_qr(code: 'g' * 64));
  });

  test('C1-P11: scadenza futura e dentro la finestra', () {
    _expectInvalid(_qr(exp: '$_nowMs'));
    _expectInvalid(
        _qr(exp: '${_nowMs + pairingWindowMs + pairingClockSkewMs + 1}'));
    // Un codice appena aperto vale anche se l'orologio del telefono è un po'
    // indietro: la scadenza la fa rispettare il computer.
    final fresh = _nowMs + 13000 + pairingWindowMs;
    expect(PairingQr.parse(_qr(exp: '$fresh'), nowMs: _nowMs).expiresAtMs, fresh);
    _expectInvalid(_qr(exp: 'domani'));
  });

  test('C1-P11: nome mancante, vuoto o con caratteri di controllo', () {
    _expectInvalid(_qr(name: ''));
    _expectInvalid(_qr(name: '%01'));
    _expectInvalid(_qr(name: 'a' * 65));
  });

  test('C1-P11: parametri sconosciuti, duplicati e mancanti sono rifiutati', () {
    _expectInvalid(_qr(extra: 'extra=1'));
    _expectInvalid('${_qr()}&id=$_id');
    _expectInvalid(
      'totum://pair/1?code=$_code&salt=$_salt&exp=$_exp&pin=$_pin&addr=a:7777',
    );
  });

  test('C1-P11: nessun indirizzo oppure indirizzi non canonici', () {
    _expectInvalid(_qr(addr: []));
    _expectInvalidAddress(_qr(addr: ['192.168.1.10:80']));
    _expectInvalidAddress(_qr(addr: ['192.168.1.10:08080']));
    _expectInvalidAddress(_qr(addr: ['192.168.1.10']));
    _expectInvalidAddress(_qr(addr: ['192.168.1.10 7777']));
    _expectInvalidAddress(_qr(addr: ['[::1]']));
  });

  test('C1-P11: IPv6 validato come indirizzo, non solo nei caratteri', () {
    expect(
      () => validatePairingAddress('[2001:db8::1]:9000'),
      returnsNormally,
    );
    expect(
      () => validatePairingAddress('[::ffff:192.168.1.1]:9000'),
      returnsNormally,
    );
    _expectInvalidAddress(_qr(addr: ['[1:2:3:4:5:6:7:8:9]:7777']));
    _expectInvalidAddress(_qr(addr: ['[:::]:7777']));
    _expectInvalidAddress(_qr(addr: ['[12345::1]:7777']));
    _expectInvalidAddress(_qr(addr: ['[::1::2]:7777']));
  });

  test('C1-P11: la porta 1024 e la 65535 sono ammesse', () {
    expect(() => validatePairingAddress('host:1024'), returnsNormally);
    expect(() => validatePairingAddress('host:65535'), returnsNormally);
    expect(
      () => validatePairingAddress('host:65536'),
      throwsA(isA<PairingException>()),
    );
  });
}
