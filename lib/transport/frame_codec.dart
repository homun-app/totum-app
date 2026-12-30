import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

const int frameHeaderBytes = 4;
const int maxFramePayloadBytes = 64 * 1024;
const Duration defaultExchangeTimeout = Duration(seconds: 5);

sealed class FrameException implements Exception {
  const FrameException();
}

final class EmptyFrameException extends FrameException {
  const EmptyFrameException();

  @override
  String toString() => 'FrameException: zero-length frame body';
}

final class OversizedFrameException extends FrameException {
  const OversizedFrameException({
    required this.found,
    this.limit = maxFramePayloadBytes,
  });

  final int found;
  final int limit;

  @override
  String toString() =>
      'FrameException: frame declares $found bytes (limit $limit)';
}

final class TruncatedFrameException extends FrameException {
  const TruncatedFrameException();

  @override
  String toString() => 'FrameException: frame truncated before declared end';
}

final class FrameTimeoutException extends FrameException {
  const FrameTimeoutException({this.timeout = defaultExchangeTimeout});

  final Duration timeout;

  @override
  String toString() =>
      'FrameException: frame exchange exceeded ${timeout.inMilliseconds} ms';
}

final class InvalidFrameJsonException extends FrameException {
  const InvalidFrameJsonException(this.reason);

  final String reason;

  @override
  String toString() => 'FrameException: invalid UTF-8 JSON document ($reason)';
}

/// Valida il prefisso big-endian a 4 byte senza allocare il payload.
int parseDeclaredFrameLength(Uint8List header) {
  if (header.length != frameHeaderBytes) {
    throw ArgumentError.value(
      header.length,
      'header.length',
      'Must be $frameHeaderBytes bytes',
    );
  }
  final view = ByteData.sublistView(header);
  final length = view.getUint32(0, Endian.big);
  if (length == 0) {
    throw const EmptyFrameException();
  }
  if (length > maxFramePayloadBytes) {
    throw OversizedFrameException(found: length);
  }
  return length;
}

/// Costruisce il prefisso big-endian a 4 byte per [length] byte.
Uint8List encodeFrameLengthHeader(int length) {
  if (length == 0) {
    throw const EmptyFrameException();
  }
  if (length < 0 || length > maxFramePayloadBytes) {
    throw OversizedFrameException(found: length);
  }
  final header = Uint8List(frameHeaderBytes);
  ByteData.sublistView(header).setUint32(0, length, Endian.big);
  return header;
}

/// Incornicia un payload UTF-8 in 4 byte big-endian + payload.
Uint8List encodeFrameBytes(Uint8List payload) {
  final header = encodeFrameLengthHeader(payload.length);
  final frame = Uint8List(frameHeaderBytes + payload.length);
  frame.setRange(0, frameHeaderBytes, header);
  frame.setRange(frameHeaderBytes, frame.length, payload);
  return frame;
}

/// Incornicia un documento JSON (mappa) verificando i limiti prima di allocare il frame.
Uint8List encodeJsonFrame(Map<String, Object?> document) {
  final utf8Bytes = Uint8List.fromList(utf8.encode(jsonEncode(document)));
  return encodeFrameBytes(utf8Bytes);
}

/// Decodifica un payload UTF-8 in oggetto JSON.
Map<String, Object?> decodeJsonDocument(Uint8List payload) {
  if (payload.isEmpty) {
    throw const EmptyFrameException();
  }
  if (payload.length > maxFramePayloadBytes) {
    throw OversizedFrameException(found: payload.length);
  }
  try {
    final text = utf8.decode(payload);
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, Object?>) {
      throw const InvalidFrameJsonException('root must be a JSON object');
    }
    return decoded;
  } on FrameException {
    rethrow;
  } on FormatException catch (e) {
    throw InvalidFrameJsonException(e.message);
  }
}

/// Lettore incrementale di frame su stream di chunk arbitrari (anche 1 byte alla volta).
///
/// L'attesa del primo byte di un frame non ha scadenza (connessione di watch muta),
/// mentre dal primo byte del prefisso l'intero frame deve completarsi entro [exchangeTimeout].
/// Il prefisso di 4 byte viene validato non appena ricevuto, prima di allocare il buffer del corpo.
final class FrameStreamReader {
  FrameStreamReader(
    Stream<List<int>> byteStream, {
    this.exchangeTimeout = defaultExchangeTimeout,
  }) {
    _subscription = byteStream.listen(
      _onChunk,
      onError: _onError,
      onDone: _onDone,
      cancelOnError: true,
    );
  }

  final Duration exchangeTimeout;
  late final StreamSubscription<List<int>> _subscription;
  final List<_PendingRead> _waiters = <_PendingRead>[];
  final List<Uint8List> _completedFrames = <Uint8List>[];

  final Uint8List _headerBuffer = Uint8List(frameHeaderBytes);
  int _headerFilled = 0;

  Uint8List? _bodyBuffer;
  int _bodyFilled = 0;

  Timer? _frameDeadlineTimer;
  Object? _terminalError;
  bool _done = false;
  bool _closed = false;

  bool get isClosed => _closed;

  /// Legge il prossimo frame completo (restituisce `null` a fine stream pulita senza byte residui).
  Future<Uint8List?> readNextFrame() {
    if (_terminalError != null) {
      return Future<Uint8List?>.error(_terminalError!);
    }
    if (_completedFrames.isNotEmpty) {
      return Future<Uint8List?>.value(_completedFrames.removeAt(0));
    }
    if (_done || _closed) {
      return Future<Uint8List?>.value(null);
    }
    final completer = Completer<Uint8List?>();
    _waiters.add(_PendingRead(completer));
    return completer.future;
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _cancelDeadline();
    await _subscription.cancel();
    for (final waiter in _waiters) {
      if (!waiter.completer.isCompleted) {
        waiter.completer.complete(null);
      }
    }
    _waiters.clear();
  }

  void _startDeadlineIfNeeded() {
    if (_frameDeadlineTimer != null) return;
    _frameDeadlineTimer = Timer(exchangeTimeout, () {
      _failAll(FrameTimeoutException(timeout: exchangeTimeout));
    });
  }

  void _cancelDeadline() {
    _frameDeadlineTimer?.cancel();
    _frameDeadlineTimer = null;
  }

  void _onChunk(List<int> chunk) {
    if (_closed || _terminalError != null || chunk.isEmpty) return;

    var offset = 0;
    while (offset < chunk.length) {
      if (_bodyBuffer == null) {
        if (_headerFilled == 0) {
          _startDeadlineIfNeeded();
        }
        while (_headerFilled < frameHeaderBytes && offset < chunk.length) {
          _headerBuffer[_headerFilled++] = chunk[offset++] & 0xFF;
        }
        if (_headerFilled == frameHeaderBytes) {
          final int declaredLength;
          try {
            declaredLength = parseDeclaredFrameLength(_headerBuffer);
          } on Object catch (error) {
            _failAll(error);
            return;
          }
          // Allocazione solo dopo aver validato 1 <= declaredLength <= 65536.
          _bodyBuffer = Uint8List(declaredLength);
          _bodyFilled = 0;
        }
      } else {
        final body = _bodyBuffer!;
        final needed = body.length - _bodyFilled;
        final available = chunk.length - offset;
        final toCopy = needed < available ? needed : available;
        for (var i = 0; i < toCopy; i++) {
          body[_bodyFilled + i] = chunk[offset + i] & 0xFF;
        }
        _bodyFilled += toCopy;
        offset += toCopy;

        if (_bodyFilled == body.length) {
          _cancelDeadline();
          _headerFilled = 0;
          _bodyBuffer = null;
          _bodyFilled = 0;
          _deliverFrame(body);
          if (_terminalError != null || _closed) return;
        }
      }
    }
  }

  void _deliverFrame(Uint8List frame) {
    if (_waiters.isNotEmpty) {
      final waiter = _waiters.removeAt(0);
      if (!waiter.completer.isCompleted) {
        waiter.completer.complete(frame);
      }
    } else {
      _completedFrames.add(frame);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    _failAll(error, stackTrace);
  }

  void _onDone() {
    _done = true;
    _cancelDeadline();
    if (_headerFilled > 0 || _bodyBuffer != null) {
      _failAll(const TruncatedFrameException());
      return;
    }
    for (final waiter in _waiters) {
      if (!waiter.completer.isCompleted) {
        waiter.completer.complete(null);
      }
    }
    _waiters.clear();
  }

  void _failAll(Object error, [StackTrace? stackTrace]) {
    if (_terminalError != null) return;
    _terminalError = error;
    _cancelDeadline();
    _headerFilled = 0;
    _bodyBuffer = null;
    _bodyFilled = 0;
    unawaited(_subscription.cancel());
    for (final waiter in _waiters) {
      if (!waiter.completer.isCompleted) {
        waiter.completer.completeError(error, stackTrace);
      }
    }
    _waiters.clear();
  }
}

final class _PendingRead {
  const _PendingRead(this.completer);
  final Completer<Uint8List?> completer;
}
