import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/transport/frame_codec.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

void main() {
  group('Frame codec (4-byte big-endian + JSON)', () {
    test('rejects length 0 before allocation', () {
      final zeroHeader = Uint8List.fromList([0, 0, 0, 0]);
      expect(
        () => parseDeclaredFrameLength(zeroHeader),
        throwsA(isA<EmptyFrameException>()),
      );
      expect(
        () => encodeFrameLengthHeader(0),
        throwsA(isA<EmptyFrameException>()),
      );
      expect(
        () => encodeFrameBytes(Uint8List(0)),
        throwsA(isA<EmptyFrameException>()),
      );
    });

    test('accepts exactly 65536 bytes (64 KiB) and rejects 65537 before allocation', () {
      final maxHeader = Uint8List(4);
      ByteData.sublistView(maxHeader).setUint32(0, 65536, Endian.big);
      expect(parseDeclaredFrameLength(maxHeader), 65536);

      final maxPayload = Uint8List.fromList(List<int>.filled(65536, 0x78));
      final framed = encodeFrameBytes(maxPayload);
      expect(framed.length, 4 + 65536);

      final overHeader = Uint8List(4);
      ByteData.sublistView(overHeader).setUint32(0, 65537, Endian.big);
      expect(
        () => parseDeclaredFrameLength(overHeader),
        throwsA(
          isA<OversizedFrameException>()
              .having((e) => e.found, 'found', 65537)
              .having((e) => e.limit, 'limit', 65536),
        ),
      );
      expect(
        () => encodeFrameLengthHeader(65537),
        throwsA(isA<OversizedFrameException>()),
      );
    });

    test('FrameStreamReader rejects zero and >64 KiB headers immediately without reading body', () async {
      final zeroController = StreamController<List<int>>();
      final zeroReader = FrameStreamReader(zeroController.stream);
      final zeroFuture = zeroReader.readNextFrame();
      zeroController.add([0, 0, 0, 0, 123, 125]);
      await expectLater(zeroFuture, throwsA(isA<EmptyFrameException>()));
      await zeroController.close();

      final overController = StreamController<List<int>>();
      final overReader = FrameStreamReader(overController.stream);
      final overFuture = overReader.readNextFrame();
      // 0x00010001 = 65537
      overController.add([0x00, 0x01, 0x00, 0x01]);
      await expectLater(overFuture, throwsA(isA<OversizedFrameException>()));
      await overController.close();
    });

    test('reassembles partial frames split across 1-byte chunks and merged frames', () async {
      final controller = StreamController<List<int>>();
      final reader = FrameStreamReader(controller.stream);

      final doc1 = <String, Object?>{'ok': true, 'n': 1};
      final doc2 = <String, Object?>{'ok': true, 'n': 2};
      final frame1 = encodeJsonFrame(doc1);
      final frame2 = encodeJsonFrame(doc2);

      // Invia frame1 un byte alla volta
      for (final b in frame1) {
        controller.add([b]);
      }
      final out1 = await reader.readNextFrame();
      expect(out1, isNotNull);
      expect(decodeJsonDocument(out1!), doc1);

      // Invia due frame concatenati nello stesso chunk
      final combined = Uint8List(frame1.length + frame2.length)
        ..setRange(0, frame1.length, frame1)
        ..setRange(frame1.length, frame1.length + frame2.length, frame2);
      controller.add(combined);

      final out2 = await reader.readNextFrame();
      final out3 = await reader.readNextFrame();
      expect(decodeJsonDocument(out2!), doc1);
      expect(decodeJsonDocument(out3!), doc2);

      await controller.close();
      expect(await reader.readNextFrame(), isNull);
    });

    test('reports TruncatedFrameException when stream closes mid-header or mid-body', () async {
      final midHeader = StreamController<List<int>>();
      final reader1 = FrameStreamReader(midHeader.stream);
      final fut1 = reader1.readNextFrame();
      midHeader.add([0, 0]);
      await midHeader.close();
      await expectLater(fut1, throwsA(isA<TruncatedFrameException>()));

      final midBody = StreamController<List<int>>();
      final reader2 = FrameStreamReader(midBody.stream);
      final fut2 = reader2.readNextFrame();
      midBody.add([0, 0, 0, 10, ...utf8.encode('short')]);
      await midBody.close();
      await expectLater(fut2, throwsA(isA<TruncatedFrameException>()));
    });

    test('stays open during idle silence before first byte, enforces timeout once frame starts', () async {
      final controller = StreamController<List<int>>();
      final reader = FrameStreamReader(
        controller.stream,
        exchangeTimeout: const Duration(milliseconds: 60),
      );

      // Nessun byte per 90 ms (> exchangeTimeout): la connessione resta aperta
      await Future<void>.delayed(const Duration(milliseconds: 90));

      final validFrame = encodeJsonFrame({'idle': 'survived'});
      controller.add(validFrame);
      final first = await reader.readNextFrame();
      expect(decodeJsonDocument(first!), {'idle': 'survived'});

      // Ora inizia un secondo frame ma non lo completa entro 60 ms
      final secondFuture = reader.readNextFrame();
      controller.add([0, 0, 0, 20, 0x7B]);
      await expectLater(
        secondFuture,
        throwsA(isA<FrameTimeoutException>()),
      );
      await controller.close();
    });

    test('SocketTransport stub throws UnsupportedError and never opens cleartext sockets', () {
      final stub = SocketTransport(host: '127.0.0.1', port: 9999);
      expect(stub.isConnected, isFalse);
      expect(() => stub.connect(), throwsA(isA<UnsupportedError>()));
      expect(() => stub.send(const {'a': 1}), throwsA(isA<UnsupportedError>()));
      expect(() => stub.receive(), throwsA(isA<UnsupportedError>()));
    });
  });
}
