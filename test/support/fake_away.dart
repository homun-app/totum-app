import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:totum_flutter/transport/away_road.dart';

import 'fake_secure_records.dart';

/// Il componente nativo finto: un socket che porta dritto al computer di prova.
final class FakeAwayNative implements AwayNative {
  FakeAwayNative._(this._folder, this._target);

  static Future<FakeAwayNative> start({required int target}) async =>
      FakeAwayNative._(
        await Directory('/tmp').createTemp('totum-away-'),
        target,
      );

  final Directory _folder;
  final int _target;
  final FakeSecureRecords keys = FakeSecureRecords();
  final String secret = '1' * 64;
  final String public = '2' * 64;

  final List<Map<String, Object?>> opened = <Map<String, Object?>>[];
  int closed = 0;
  int changes = 0;
  int keysMade = 0;

  /// Chiude chi arriva, come quando il computer non si trova.
  bool refuses = false;
  int stageNow = AwayNative.idle;

  /// Accetta e tace, come quando la ricerca va per le lunghe.
  bool hangs = false;

  ServerSocket? _server;

  Future<String?> folder() async => _folder.path;

  AwayRoad road() => AwayRoad(native: this, keys: keys, folder: folder);

  Future<void> stop() async {
    await _server?.close();
    await _folder.delete(recursive: true);
  }

  @override
  Future<String> newKey() async {
    keysMade++;
    return secret + public;
  }

  @override
  Future<int> open(String config) async {
    final read = jsonDecode(config) as Map<String, Object?>;
    opened.add(read);
    final path = read['socket']! as String;
    if (File(path).existsSync()) await File(path).delete();
    final server = await ServerSocket.bind(
      InternetAddress(path, type: InternetAddressType.unix),
      0,
    );
    _server = server;
    server.listen((near) async {
      if (hangs) return;
      if (refuses) {
        near.destroy();
        return;
      }
      final far = await Socket.connect(InternetAddress.loopbackIPv4, _target);
      unawaited(near.cast<List<int>>().pipe(far).catchError((_) {}));
      unawaited(far.cast<List<int>>().pipe(near).catchError((_) {}));
    });
    return 0;
  }

  @override
  Future<void> close() async {
    closed++;
    await _server?.close();
    _server = null;
  }

  @override
  void networkChanged() => changes++;

  @override
  int stage() => stageNow;
}

/// Il componente c'è, e non fa nulla.
final class QuietAwayNative implements AwayNative {
  @override
  Future<String> newKey() async => '1' * 64 + '2' * 64;

  @override
  Future<int> open(String config) async => 1;

  @override
  Future<void> close() async {}

  @override
  void networkChanged() {}

  @override
  int stage() => AwayNative.idle;
}
